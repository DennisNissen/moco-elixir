# MOCO Elixir API Client - Architecture

## Overview

An Elixir client library for the [MOCO](https://mocoapp.com) REST API (`/api/v1/`), covering all documented endpoints. The library is idiomatic Elixir with typed structs, automatic pagination, streaming, and full typespecs.

---

## API Summary

- **Base URL**: `https://{subdomain}.mocoapp.com/api/v1/{resource}`
- **Auth**: `Authorization: Token token=API_KEY` header
- **Format**: JSON request/response (`Content-Type: application/json`)
- **Pagination**: 100 items/page, `?page=N`, response headers `X-Page`, `X-Per-Page`, `X-Total`, `Link` with `rel="next"`
- **Rate Limit**: 120 req/2min (standard), 1200 req/2min (unlimited) — `429` on exceeded
- **Errors**: `401`, `403`, `404`, `422`, `423`, `429` with JSON error body
- **Special**: `X-IMPERSONATE-USER-ID` header for impersonation
- **Global Filters**: `?ids=`, `?updated_after=`, `?custom_properties[Field]=`, `?sort_by=`

---

## Architecture & Design Decisions

### Dependencies

| Dependency | Purpose |
|---|---|
| `req` (~> 0.5) | HTTP client (modern, built on Finch, good middleware support) |
| `jason` (~> 1.4) | JSON encoding/decoding |

`Req` is chosen over Tesla/HTTPoison for its modern design, built-in retry support, and active maintenance.

### Module Structure

```
lib/
  moco.ex                          # Top-level module, client factory
  moco/
    client.ex                      # Client struct & HTTP request execution
    response.ex                    # Internal response struct (status, body, headers, pagination)
    error.ex                       # Error struct & exception
    pagination.ex                  # Pagination struct & helpers (list_all, stream)
    schema.ex                      # Shared struct helpers (atomize_keys, from_map, from_list)
    # --- Typed structs (one per API resource) ---
    project.ex                     # %Moco.Project{}
    activity.ex                    # %Moco.Activity{}
    company.ex                     # %Moco.Company{}
    contact.ex                     # %Moco.Contact{}
    ...                            # (one struct module per resource type)
    # --- Resource modules (one per API resource group) ---
    activities.ex                  # Activities (time entries)
    companies.ex                   # Companies
    comments.ex                    # Comments
    contacts.ex                    # Contacts (people)
    deals.ex                       # Deals / Leads
    deal_categories.ex             # Deal categories
    invoices.ex                    # Invoices
    invoice_payments.ex            # Invoice payments
    invoice_reminders.ex           # Invoice reminders
    invoice_bookkeeping_exports.ex # Invoice bookkeeping exports
    offers.ex                      # Offers
    planning_entries.ex            # Planning entries
    projects.ex                    # Projects
    project_tasks.ex               # Project tasks (services)
    project_contracts.ex           # Project contracts (staff assignments)
    project_expenses.ex            # Project expenses (additional services)
    project_recurring_expenses.ex  # Project recurring expenses
    project_payment_schedules.ex   # Project payment schedules
    project_groups.ex              # Project groups
    purchases.ex                   # Purchases
    purchase_categories.ex         # Purchase categories
    purchase_drafts.ex             # Purchase drafts
    purchase_payments.ex           # Purchase payments
    purchase_bookkeeping_exports.ex # Purchase bookkeeping exports
    purchase_budgets.ex            # Purchase budgets
    receipts.ex                    # Receipts
    schedules.ex                   # Schedules (absences)
    session.ex                     # Session (auth verification, key retrieval)
    tags.ex                        # Tags
    taggings.ex                    # Taggings (tag associations)
    units.ex                       # Units / Teams
    users.ex                       # Users (staff)
    user_presences.ex              # User presences (clock in/out)
    user_employments.ex            # User employments (work patterns)
    user_holidays.ex               # User holidays (vacation)
    user_work_time_adjustments.ex  # Work time adjustments
    user_roles.ex                  # User permission roles
    vat_codes.ex                   # VAT codes (sales + purchases)
    reports.ex                     # Reports (absences, cashflow, finance, utilization)
    profile.ex                     # Profile (current user)
    account/
      fixed_costs.ex               # Account fixed costs
      hourly_rates.ex              # Account hourly rates
      internal_hourly_rates.ex     # Account internal hourly rates
      custom_properties.ex         # Account custom properties
      task_templates.ex            # Account task templates
      expense_templates.ex         # Account expense templates
      catalog_services.ex          # Account catalog services
      web_hooks.ex                 # Account web hooks
test/
  moco/
    client_test.exs                # Client unit tests
    pagination_test.exs            # Pagination tests
    # One test file per resource module...
  moco_test.exs                    # Integration tests for all resource modules
  test_helper.exs
  support/
    mock_server.ex                 # Plug-based mock for integration tests
```

### Client Design

```elixir
# Create a client
client = Moco.client("mycompany", "my-api-key")

# Optionally with impersonation
client = Moco.client("mycompany", "my-api-key", impersonate_user_id: 123)

# Use resource functions — responses are unwrapped
{:ok, projects, pagination} = Moco.Projects.list(client, leader_id: 5)
{:ok, project} = Moco.Projects.get(client, 42)
{:ok, project} = Moco.Projects.create(client, %{name: "New Project", ...})
{:ok, project} = Moco.Projects.update(client, 42, %{name: "Updated"})
{:ok, _body} = Moco.Projects.delete(client, 42)
{:ok, _} = Moco.Projects.archive(client, 42)

# Nested resources
{:ok, tasks, _pagination} = Moco.ProjectTasks.list(client, 42)
{:ok, task} = Moco.ProjectTasks.create(client, 42, %{name: "Design"})

# Pagination
{:ok, all_projects} = Moco.Projects.list_all(client)          # fetch all pages
stream = Moco.Projects.stream(client, leader_id: 5)           # lazy Stream
```

### Client Struct (`Moco.Client`)

```elixir
defstruct [:subdomain, :api_key, :base_url, :req, opts: []]
```

The client pre-builds a `Req` request struct with base URL, auth header, and JSON handling. Each resource function calls through `Moco.Client.request/4` which handles the actual HTTP call, error wrapping, and pagination header parsing.

### Response Patterns

The internal `Moco.Response` struct wraps raw HTTP responses:

```elixir
%Moco.Response{status: 200, body: %{...}, headers: [...], pagination: %Moco.Pagination{}}
```

Each API module unwraps the response before returning to the caller. There are five patterns:

#### 1. List (paginated) — returns `{:ok, [struct], pagination}`

```elixir
def list(client, params \\ []) do
  with {:ok, response} <- Client.get(client, @base_path, params) do
    {:ok, Moco.Project.from_list(response.body), response.pagination}
  end
end
```

#### 2. Single struct — returns `{:ok, struct}`

```elixir
def get(client, id) do
  with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
    {:ok, Moco.Project.from_map(response.body)}
  end
end
```

#### 3. Pass-through — returns `{:ok, map()}`

For deletes, bulk operations, and other actions:

```elixir
def delete(client, id) do
  with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
    {:ok, response.body}
  end
end
```

#### 4. List atomized — returns `{:ok, [map()], pagination}`

For endpoints without dedicated struct types (reports, hourly rates):

```elixir
def absences(client, params \\ []) do
  with {:ok, response} <- Client.get(client, "#{@base_path}/absences", params) do
    {:ok, Enum.map(response.body, &Moco.Schema.atomize_keys/1), response.pagination}
  end
end
```

#### 5. Single atomized — returns `{:ok, map()}`

For endpoints returning a single untyped map:

```elixir
def verify(client) do
  with {:ok, response} <- Client.get(client, @base_path) do
    {:ok, Moco.Schema.atomize_keys(response.body)}
  end
end
```

### Error Handling

```elixir
# Error
{:error, %Moco.Error{status: 422, message: "Name can't be blank", body: %{...}}}

# Rate limited (automatic retry with backoff, configurable)
{:error, %Moco.Error{status: 429, message: "Rate limit exceeded"}}
```

### Typed Structs

Each API resource has a dedicated struct module with `from_map/1` and `from_list/1` functions:

```elixir
defmodule Moco.Project do
  use Moco.Schema

  defstruct [:id, :name, :active, :customer, :leader, ...]

  @type t :: %__MODULE__{id: integer(), name: String.t(), ...}
end
```

The `use Moco.Schema` macro provides `from_map/1` (atomize keys + struct) and `from_list/1` (maps over a list).

### Pagination

The `Moco.Pagination` struct extracts from response headers:

```elixir
%Moco.Pagination{page: 1, per_page: 100, total: 342, next_page: 2}
```

Helper functions:
- `list_all/2` — eagerly fetches all pages and concatenates results
- `stream/2` — returns a `Stream` that lazily fetches pages on demand

### Rate Limiting

Uses `Req`'s built-in retry middleware configured to retry on 429 responses with exponential backoff. Configurable via client options.

---

## Key Technical Considerations

1. **Typed structs for API responses** — Each resource type has a dedicated struct (e.g., `%Moco.Project{}`, `%Moco.Activity{}`) for type safety and dot-access.
2. **Keyword list params** — Filter/query parameters are passed as keyword lists for ergonomic Elixir usage, converted to query strings internally.
3. **Map attrs** — Create/update bodies are passed as maps, encoded to JSON internally.
4. **PDF endpoints** — For `/invoices/{id}.pdf` etc., return raw binary response body.
5. **Multipart upload** — `Moco.Purchases.store_document/3` must use `multipart/form-data` (the only endpoint that does).
6. **Bulk endpoints** — Accept lists of items, POST to `/resource/bulk`.
