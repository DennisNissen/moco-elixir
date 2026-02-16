# MOCO Elixir API Client - Implementation Plan

## Overview

Build an Elixir client library for the [MOCO](https://mocoapp.com) REST API (`/api/v1/`), covering all documented endpoints. The library should be idiomatic Elixir, well-tested, and easy to use.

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
  moco.ex                          # Top-level module, client struct, convenience
  moco/
    client.ex                      # Client struct & HTTP request execution
    config.ex                      # Configuration (subdomain, api_key, options)
    response.ex                    # Response struct wrapping status, body, headers, pagination
    error.ex                       # Error struct & exception
    pagination.ex                  # Pagination helpers (auto-paginate, stream)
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

# Use resource functions
{:ok, projects} = Moco.Projects.list(client, leader_id: 5)
{:ok, project} = Moco.Projects.get(client, 42)
{:ok, project} = Moco.Projects.create(client, %{name: "New Project", ...})
{:ok, project} = Moco.Projects.update(client, 42, %{name: "Updated"})
{:ok, _} = Moco.Projects.delete(client, 42)
{:ok, _} = Moco.Projects.archive(client, 42)

# Nested resources
{:ok, tasks} = Moco.ProjectTasks.list(client, project_id: 42)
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

### Response & Error Handling

```elixir
# Success
{:ok, %Moco.Response{status: 200, body: %{...}, headers: %{}, pagination: %Moco.Pagination{}}}

# Error
{:error, %Moco.Error{status: 422, message: "Name can't be blank", body: %{...}}}

# Rate limited (automatic retry with backoff, configurable)
{:error, %Moco.Error{status: 429, message: "Rate limit exceeded"}}
```

### Pagination

The `Moco.Pagination` struct extracts from response headers:

```elixir
%Moco.Pagination{page: 1, per_page: 100, total: 342, next_page: 2}
```

Helper functions:
- `list_all/2` — eagerly fetches all pages and concatenates results
- `stream/2` — returns a `Stream` that lazily fetches pages on demand

### Rate Limiting

Use `Req`'s built-in retry middleware configured to retry on 429 responses with exponential backoff. Configurable via client options.

---

## Implementation Phases

### Phase 1: Project Scaffolding
1. Create `mix.exs` with project metadata and dependencies (`req`, `jason`)
2. Create `.gitignore`, `.formatter.exs`
3. Create `config/config.exs`
4. Create `test/test_helper.exs`
5. Run `mix deps.get`

### Phase 2: Core Infrastructure
1. `Moco` — top-level module with `client/2,3` convenience function
2. `Moco.Client` — client struct, `request/4-5` function that executes HTTP calls
3. `Moco.Response` — response struct with pagination metadata
4. `Moco.Error` — error struct/exception
5. `Moco.Pagination` — pagination struct + `list_all` and `stream` helpers
6. Tests for core infrastructure using a mock/stub approach

### Phase 3: Resource Modules (High Priority)
Implement the most commonly used endpoints first:
1. `Moco.Session` — authentication verification
2. `Moco.Profile` — current user
3. `Moco.Projects` — full CRUD + archive/unarchive/report
4. `Moco.ProjectTasks` — full CRUD
5. `Moco.Activities` — full CRUD + timer + bulk + disregard
6. `Moco.Users` — full CRUD + performance report
7. `Moco.Companies` — full CRUD + archive/unarchive
8. `Moco.Contacts` — full CRUD
9. `Moco.Units` — full CRUD

### Phase 4: Resource Modules (Financial)
1. `Moco.Invoices` — full CRUD + PDF + status + email + attachments
2. `Moco.InvoicePayments` — full CRUD + bulk
3. `Moco.InvoiceReminders` — full CRUD + email
4. `Moco.Offers` — full CRUD + PDF + status + email + attachments + customer approval
5. `Moco.Purchases` — full CRUD + document upload + status
6. `Moco.PurchaseCategories` — read-only
7. `Moco.PurchaseDrafts` — list + get + PDF + delete
8. `Moco.PurchasePayments` — full CRUD + bulk
9. `Moco.Receipts` — full CRUD

### Phase 5: Resource Modules (Planning & HR)
1. `Moco.Deals` — full CRUD
2. `Moco.DealCategories` — full CRUD
3. `Moco.Schedules` — full CRUD (absences)
4. `Moco.PlanningEntries` — full CRUD
5. `Moco.UserPresences` — full CRUD + touch (clock in/out)
6. `Moco.UserEmployments` — full CRUD
7. `Moco.UserHolidays` — full CRUD
8. `Moco.UserWorkTimeAdjustments` — full CRUD
9. `Moco.UserRoles` — read-only
10. `Moco.ProjectContracts` — full CRUD
11. `Moco.ProjectExpenses` — full CRUD + bulk + disregard
12. `Moco.ProjectRecurringExpenses` — full CRUD + manual recurrence
13. `Moco.ProjectPaymentSchedules` — full CRUD
14. `Moco.ProjectGroups` — read-only

### Phase 6: Resource Modules (Metadata & Settings)
1. `Moco.Comments` — full CRUD + bulk
2. `Moco.Tags` — full CRUD
3. `Moco.Taggings` — get + add + replace + remove
4. `Moco.VatCodes` — read-only (sales + purchases)
5. `Moco.Reports` — absences, cashflow, finance, utilization
6. `Moco.Account.FixedCosts` — read-only
7. `Moco.Account.HourlyRates` — read-only
8. `Moco.Account.InternalHourlyRates` — get + update
9. `Moco.Account.CustomProperties` — full CRUD
10. `Moco.Account.TaskTemplates` — full CRUD
11. `Moco.Account.ExpenseTemplates` — full CRUD
12. `Moco.Account.CatalogServices` — full CRUD (with nested items)
13. `Moco.Account.WebHooks` — full CRUD + enable/disable
14. `Moco.Invoices.BookkeepingExports` — list + get + create
15. `Moco.Purchases.BookkeepingExports` — list + get + create
16. `Moco.Purchases.Budgets` — read-only

### Phase 7: Documentation & Polish
1. Add `@moduledoc` and `@doc` with `@spec` typespecs to all public functions
2. Write a comprehensive `README.md` with usage examples
3. Add `ex_doc` dependency for documentation generation
4. Ensure consistent error handling across all modules
5. Publish to Hex (optional, user decision)

---

## Resource Module Pattern

Each resource module follows a consistent pattern using a shared helper to reduce boilerplate:

```elixir
defmodule Moco.Projects do
  @moduledoc "Operations on MOCO Projects."

  alias Moco.Client

  @base_path "/projects"

  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  def list_all(client, params \\ []) do
    Client.get_all(client, @base_path, params)
  end

  def stream(client, params \\ []) do
    Client.stream(client, @base_path, params)
  end

  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end

  def update(client, id, attrs) do
    Client.put(client, "#{@base_path}/#{id}", attrs)
  end

  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end

  def archive(client, id) do
    Client.put(client, "#{@base_path}/#{id}/archive")
  end

  def unarchive(client, id) do
    Client.put(client, "#{@base_path}/#{id}/unarchive")
  end

  def report(client, id) do
    Client.get(client, "#{@base_path}/#{id}/report")
  end
end
```

Nested resources follow the same pattern with parent ID:

```elixir
defmodule Moco.ProjectTasks do
  alias Moco.Client

  defp base_path(project_id), do: "/projects/#{project_id}/tasks"

  def list(client, project_id, params \\ []) do
    Client.get(client, base_path(project_id), params)
  end

  def create(client, project_id, attrs) do
    Client.post(client, base_path(project_id), attrs)
  end

  # ...
end
```

---

## Key Technical Considerations

1. **No typespecs for API response bodies** — The API returns dynamic JSON. We return decoded maps, not custom structs, to stay flexible and avoid breaking on API changes.
2. **Keyword list params** — Filter/query parameters are passed as keyword lists for ergonomic Elixir usage, converted to query strings internally.
3. **Map attrs** — Create/update bodies are passed as maps, encoded to JSON internally.
4. **PDF endpoints** — For `/invoices/{id}.pdf` etc., return raw binary response body.
5. **Multipart upload** — `Moco.Purchases.store_document/3` must use `multipart/form-data` (the only endpoint that does).
6. **Bulk endpoints** — Accept lists of items, POST to `/resource/bulk`.
