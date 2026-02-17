# Moco

An Elixir client for the [MOCO](https://www.mocoapp.com) REST API — covering **every** documented endpoint.

MOCO is a project management and time tracking tool used by agencies and service companies. This library provides a complete, idiomatic Elixir interface with automatic pagination, streaming, error handling, and full typespecs.

## Installation

Add `moco` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:moco, "~> 0.1.0"}
  ]
end
```

## Quick Start

```elixir
# Create a client
client = Moco.client("yourcompany", "your-api-key")

# List projects
{:ok, response} = Moco.Projects.list(client)
projects = response.body

# Create a time entry
{:ok, response} = Moco.Activities.create(client, %{
  date: "2024-01-15",
  project_id: 42,
  task_id: 10,
  hours: 2.5,
  description: "Working on feature"
})

# Get a single resource
{:ok, response} = Moco.Projects.get(client, 1)
project = response.body
```

## Configuration

### Authentication

The client requires your MOCO **subdomain** and an **API key**:

```elixir
client = Moco.client("yourcompany", "your-api-key")
```

- **Subdomain** — your company's MOCO subdomain (e.g., `"yourcompany"` for `yourcompany.mocoapp.com`)
- **API key** — either a personal user API key (Profile > Integrations) or an account-level API key (Settings > Extensions > API & Webhooks)

### Impersonation

To perform actions on behalf of another user (requires Staff permission):

```elixir
client = Moco.client("yourcompany", "your-api-key", impersonate_user_id: 123)
```

### Custom Base URL

Override the base URL for testing or proxy setups:

```elixir
client = Moco.client("yourcompany", "your-api-key", base_url: "http://localhost:4000/api/v1")
```

## Response Format

All API calls return `{:ok, %Moco.Response{}}` or `{:error, %Moco.Error{}}`.

### Successful Responses

```elixir
{:ok, response} = Moco.Projects.list(client)

response.status     #=> 200
response.body       #=> [%Moco.Project{id: 1, name: "Project A", ...}, ...]
response.headers    #=> [{"x-page", "1"}, {"x-total", "42"}, ...]
response.pagination #=> %Moco.Pagination{page: 1, per_page: 100, total: 42, next_page: nil}

# Access fields with dot notation
project = hd(response.body)
project.name   #=> "Project A"
project.id     #=> 1
```

### Error Responses

```elixir
{:error, error} = Moco.Projects.get(client, 999)

error.status  #=> 404
error.message #=> "Not Found"
error.body    #=> %{"message" => "Not Found"}
```

Common error statuses:

| Status | Meaning                                        |
|--------|------------------------------------------------|
| `401`  | Unauthorized — invalid or missing API key       |
| `403`  | Forbidden — insufficient permissions            |
| `404`  | Not Found — resource does not exist             |
| `422`  | Unprocessable Entity — invalid request payload  |
| `423`  | Locked — resource conflict                      |
| `429`  | Too Many Requests — rate limit exceeded          |

## Pagination

MOCO returns paginated results (100 per page). This library offers three strategies:

### Single Page

```elixir
{:ok, response} = Moco.Projects.list(client, page: 2, per_page: 50)
response.pagination.total     #=> 250
response.pagination.next_page #=> 3
```

### Eager Fetch All

Fetches every page and concatenates all results into a single list:

```elixir
{:ok, all_projects} = Moco.Projects.list_all(client)
length(all_projects) #=> 250
```

### Lazy Streaming

Returns an Elixir `Stream` that fetches pages on demand — ideal for large datasets:

```elixir
Moco.Projects.stream(client)
|> Stream.filter(& &1.active)
|> Stream.take(10)
|> Enum.to_list()
```

## API Modules

Every MOCO API endpoint is mapped to a dedicated Elixir module. All modules follow a consistent pattern:

| Function     | Description                                    |
|-------------|------------------------------------------------|
| `list/2`     | List resources (single page, paginated)        |
| `list_all/2` | Fetch all pages eagerly                        |
| `stream/2`   | Lazy stream across all pages                   |
| `get/2`      | Get a single resource by ID                    |
| `create/2`   | Create a new resource                          |
| `update/3`   | Update an existing resource                    |
| `delete/2`   | Delete a resource                              |

Nested resources (e.g., project tasks) include the parent ID as an additional parameter:

```elixir
Moco.ProjectTasks.list(client, project_id)
Moco.ProjectTasks.create(client, project_id, %{name: "Design"})
```

### Projects & Tasks

| Module | Description |
|--------|-------------|
| `Moco.Projects` | Projects — CRUD, archive/unarchive, reports, sharing |
| `Moco.ProjectTasks` | Tasks (services) within a project |
| `Moco.ProjectContracts` | Staff assignments on projects |
| `Moco.ProjectExpenses` | One-time project expenses |
| `Moco.ProjectRecurringExpenses` | Recurring project expenses |
| `Moco.ProjectPaymentSchedules` | Payment schedule entries |
| `Moco.ProjectGroups` | Project groups for organization |

```elixir
# Create a project
{:ok, _} = Moco.Projects.create(client, %{
  name: "Website Redesign",
  currency: "EUR",
  start_date: "2024-01-01",
  finish_date: "2024-06-30",
  fixed_price: false,
  retainer: false,
  leader_id: 1,
  customer_id: 42
})

# Archive it
{:ok, _} = Moco.Projects.archive(client, 1)

# List tasks for a project
{:ok, response} = Moco.ProjectTasks.list(client, 1)
```

### Time Tracking

| Module | Description |
|--------|-------------|
| `Moco.Activities` | Time entries — CRUD, timers, bulk create, disregard |
| `Moco.UserPresences` | Clock-in/clock-out presences |

```elixir
# Track time
{:ok, _} = Moco.Activities.create(client, %{
  date: "2024-01-15",
  project_id: 42,
  task_id: 10,
  hours: 2.5,
  description: "Implemented login page"
})

# Start/stop timer
{:ok, _} = Moco.Activities.start_timer(client, activity_id)
{:ok, _} = Moco.Activities.stop_timer(client, activity_id)

# Bulk create
{:ok, _} = Moco.Activities.bulk_create(client, %{
  bulk_data: [
    %{date: "2024-01-15", project_id: 42, task_id: 10, hours: 1.0},
    %{date: "2024-01-15", project_id: 42, task_id: 11, hours: 2.0}
  ]
})

# Clock in/out
{:ok, _} = Moco.UserPresences.create(client, %{date: "2024-01-15"})
{:ok, _} = Moco.UserPresences.touch(client)  # toggle clock in/out
```

### Users & Teams

| Module | Description |
|--------|-------------|
| `Moco.Users` | User accounts |
| `Moco.UserEmployments` | Employment contracts and terms |
| `Moco.UserHolidays` | Annual holiday entitlements |
| `Moco.UserWorkTimeAdjustments` | Overtime / work time adjustments |
| `Moco.UserRoles` | Available user roles |
| `Moco.Units` | Teams / departments |

```elixir
{:ok, response} = Moco.Users.list(client, include_archived: false)
{:ok, response} = Moco.UserEmployments.list(client, 123)
{:ok, response} = Moco.Units.list(client)
```

### CRM

| Module | Description |
|--------|-------------|
| `Moco.Companies` | Customer and supplier companies |
| `Moco.Contacts` | Contact persons at companies |
| `Moco.Deals` | Sales deals / opportunities |
| `Moco.DealCategories` | Deal pipeline categories |

```elixir
# Create a company
{:ok, _} = Moco.Companies.create(client, %{
  name: "Acme Corp",
  type: "customer",
  currency: "EUR"
})

# Add a contact
{:ok, _} = Moco.Contacts.create(client, %{
  firstname: "Jane",
  lastname: "Doe",
  company_id: 1
})

# Track a deal
{:ok, _} = Moco.Deals.create(client, %{
  name: "Website Project",
  currency: "EUR",
  money: 50000,
  company_id: 1,
  user_id: 1
})
```

### Invoicing & Offers

| Module | Description |
|--------|-------------|
| `Moco.Invoices` | Invoices — CRUD, PDF, timesheets, email, attachments |
| `Moco.InvoicePayments` | Payments on invoices |
| `Moco.InvoiceReminders` | Payment reminders |
| `Moco.InvoiceBookkeepingExports` | DATEV bookkeeping exports |
| `Moco.Offers` | Proposals / quotes |

```elixir
# Create an invoice
{:ok, _} = Moco.Invoices.create(client, %{
  customer_id: 42,
  recipient_address: "Acme Corp\n123 Main St",
  date: "2024-01-15",
  due_date: "2024-02-15",
  title: "January Services",
  tax: 19.0,
  currency: "EUR",
  items: [
    %{title: "Consulting", quantity: 10, unit: "h", unit_price: 150.0}
  ]
})

# Download PDF
{:ok, response} = Moco.Invoices.pdf(client, 1)
File.write!("invoice.pdf", response.body)

# Send by email
{:ok, _} = Moco.Invoices.send_email(client, 1, %{
  emails_to: "client@example.com",
  subject: "Invoice #001",
  text: "Please find your invoice attached."
})

# Record a payment
{:ok, _} = Moco.InvoicePayments.create(client, 1, %{
  date: "2024-02-10",
  paid_total: 1500.0,
  currency: "EUR"
})
```

### Purchasing

| Module | Description |
|--------|-------------|
| `Moco.Purchases` | Purchase invoices |
| `Moco.PurchaseCategories` | Purchase categories |
| `Moco.PurchaseDrafts` | Purchase drafts (smart scan) |
| `Moco.PurchasePayments` | Payments on purchases |
| `Moco.PurchaseBookkeepingExports` | Purchase bookkeeping exports |
| `Moco.PurchaseBudgets` | Purchase budgets |
| `Moco.Receipts` | Expense receipts |

```elixir
{:ok, response} = Moco.Purchases.list(client, date_from: "2024-01-01")
{:ok, response} = Moco.PurchaseCategories.list(client)
{:ok, response} = Moco.Receipts.list(client, period: "2024-01")
```

### Planning & Scheduling

| Module | Description |
|--------|-------------|
| `Moco.Schedules` | Absences (holidays, sick days, etc.) |
| `Moco.PlanningEntries` | Resource planning entries |

Absence codes: `1` = Unplannable, `2` = Public holiday, `3` = Sick day, `4` = Vacation, `5` = Absence

```elixir
# Schedule a vacation
{:ok, _} = Moco.Schedules.create(client, %{
  date: "2024-07-15",
  absence_code: 4
})

# Plan a resource assignment
{:ok, _} = Moco.PlanningEntries.create(client, %{
  date: "2024-02-01",
  user_id: 1,
  project_id: 42,
  hours_per_day: 6
})
```

### Tags & Comments

| Module | Description |
|--------|-------------|
| `Moco.Tags` | Manage tags |
| `Moco.Taggings` | Assign/remove tags on entities |
| `Moco.Comments` | Comments on any commentable entity |

```elixir
# Add a comment to a project
{:ok, _} = Moco.Comments.create(client, %{
  commentable_type: "Project",
  commentable_id: 42,
  text: "Kickoff meeting scheduled for Monday."
})

# Tag a project
{:ok, _} = Moco.Taggings.create(client, %{
  entity: "Project",
  entity_id: 42,
  tags: ["important", "client-facing"]
})
```

### Reports & Finance

| Module | Description |
|--------|-------------|
| `Moco.Reports` | Business reports (absences, cashflow, finance, utilization) |
| `Moco.VatCodes` | Available VAT code definitions |

```elixir
{:ok, response} = Moco.Reports.absences(client, year: 2024)
{:ok, response} = Moco.Reports.utilization(client, from: "2024-01-01", to: "2024-12-31")
{:ok, response} = Moco.Reports.cashflow(client, from: "2024-01-01", to: "2024-12-31")
{:ok, response} = Moco.VatCodes.list(client)
```

### Account Settings

| Module | Description |
|--------|-------------|
| `Moco.Account.FixedCosts` | Fixed cost entries |
| `Moco.Account.HourlyRates` | External hourly rates |
| `Moco.Account.InternalHourlyRates` | Internal hourly rates |
| `Moco.Account.CustomProperties` | Custom field definitions |
| `Moco.Account.TaskTemplates` | Task (service) templates |
| `Moco.Account.ExpenseTemplates` | Expense templates |
| `Moco.Account.CatalogServices` | Service catalog entries |
| `Moco.Account.WebHooks` | Webhook subscriptions |

```elixir
# Manage webhooks
{:ok, _} = Moco.Account.WebHooks.create(client, %{
  target: "https://example.com/hooks/moco",
  event: "activity"
})
{:ok, _} = Moco.Account.WebHooks.enable(client, 1)
{:ok, _} = Moco.Account.WebHooks.disable(client, 1)

# Custom properties
{:ok, response} = Moco.Account.CustomProperties.list(client)
```

### Authentication

| Module | Description |
|--------|-------------|
| `Moco.Session` | Verify credentials and retrieve API key |
| `Moco.Profile` | Get the authenticated user's profile |

```elixir
# Authenticate and retrieve API key
{:ok, response} = Moco.Session.create(client, %{email: "user@example.com", password: "secret"})
api_key = response.body[:api_key]

# Get current user profile
{:ok, response} = Moco.Profile.get(client)
```

## Error Handling

All functions return tagged tuples for explicit error handling:

```elixir
case Moco.Projects.get(client, id) do
  {:ok, response} ->
    IO.puts("Project: #{response.body.name}")

  {:error, %Moco.Error{status: 404}} ->
    IO.puts("Project not found")

  {:error, %Moco.Error{status: 429}} ->
    IO.puts("Rate limited — slow down")

  {:error, error} ->
    IO.puts("Error: #{error.message}")
end
```

`Moco.Error` is an exception, so you can also `raise` it:

```elixir
{:ok, response} = Moco.Projects.get(client, id)
# or let it raise on error
```

## Rate Limiting

MOCO allows **120 requests per 2-minute window** (standard plan) or **360 requests per 2-minute window** (Plus plan). When the limit is exceeded, the API returns status `429`. The underlying HTTP client (Req) includes built-in retry logic with exponential backoff for `429` responses.

## Testing

The library includes a comprehensive test suite with 292 tests. Tests use a Plug-based mock server (`Moco.MockServer`) injected via Req's `:plug` adapter — no real HTTP server is started.

```bash
mix test
```

### Using the Mock Server in Your Tests

You can reuse the same approach in your application tests:

```elixir
defmodule MyApp.MocoTest do
  use ExUnit.Case

  test "fetches projects" do
    client = Moco.Client.new("test", "test-key", plug: Moco.MockServer)
    {:ok, response} = Moco.Projects.list(client)
    assert is_list(response.body)
  end
end
```

## API Documentation

This library covers the complete MOCO API as documented at [github.com/hundertzehn/mocoapp-api-docs](https://github.com/hundertzehn/mocoapp-api-docs).

Generate local documentation with:

```bash
mix docs
```

## AI-Assisted Development

This repository was created and developed with the help of [Claude](https://www.anthropic.com/claude), an AI assistant by Anthropic. The code, tests, and documentation were generated through collaborative AI-assisted development. The software is provided "as is", without warranty of any kind.

> **Warning**
> AI-generated code can contain subtle bugs, security vulnerabilities, or anti-patterns that look correct at first glance. For open source software that others will depend on, thorough review and testing is essential — treat AI output as you would a junior developer's PR.

## License

MIT
