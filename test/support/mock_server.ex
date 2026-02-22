defmodule Moco.MockServer do
  @moduledoc """
  A Plug-based mock server for testing the MOCO API client.

  Used with Req's built-in `plug:` option, which routes HTTP requests
  through this Plug without starting a real HTTP server.

  ## Usage in tests

      client = Moco.MockServer.client()
      {:ok, response} = Moco.Projects.list(client)

  """

  use Plug.Router

  plug(:match)

  plug(Plug.Parsers,
    parsers: [:json],
    json_decoder: Jason
  )

  plug(:dispatch)

  # -- Helper to create a test client pointing at this plug --

  @doc """
  Creates a `Moco.Client` that routes all requests through the mock server.
  """
  def client(opts \\ []) do
    impersonate = Keyword.get(opts, :impersonate_user_id)

    client_opts =
      [base_url: ""] ++ if(impersonate, do: [impersonate_user_id: impersonate], else: [])

    client = Moco.Client.new("test", "test-api-key", client_opts)

    # We'll override requests in tests by setting up the plug adapter
    client
  end

  # Returns pagination headers for a list response
  defp paginated_json(conn, data, page \\ 1, per_page \\ 100, total \\ nil) do
    total = total || length(data)

    conn
    |> put_resp_header("x-page", to_string(page))
    |> put_resp_header("x-per-page", to_string(per_page))
    |> put_resp_header("x-total", to_string(total))
    |> set_content_type("application/json")
    |> send_resp(200, Jason.encode!(data))
  end

  defp json_resp(conn, status, body) do
    conn
    |> set_content_type("application/json")
    |> send_resp(status, Jason.encode!(body))
  end

  defp set_content_type(conn, content_type) do
    put_resp_header(conn, "content-type", content_type)
  end

  # =============================================
  # Session
  # =============================================

  get "/api/v1/session" do
    json_resp(conn, 200, %{"id" => 1, "uuid" => "abc-123"})
  end

  post "/api/v1/session" do
    json_resp(conn, 200, %{"api_key" => "returned-api-key"})
  end

  # =============================================
  # Profile
  # =============================================

  get "/api/v1/profile" do
    json_resp(conn, 200, %{
      "id" => 1,
      "firstname" => "John",
      "lastname" => "Doe",
      "email" => "john@example.com"
    })
  end

  # =============================================
  # Projects
  # =============================================

  get "/api/v1/projects/assigned" do
    paginated_json(conn, [%{"id" => 1, "name" => "My Project"}])
  end

  get "/api/v1/projects/groups/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "name" => "Group A"})
  end

  get "/api/v1/projects/groups" do
    paginated_json(conn, [%{"id" => 1, "name" => "Group A"}])
  end

  get "/api/v1/projects/payment_schedules" do
    paginated_json(conn, [%{"id" => 1, "net_total" => 5000}])
  end

  get "/api/v1/projects/expenses" do
    paginated_json(conn, [%{"id" => 1, "title" => "Travel"}])
  end

  get "/api/v1/projects/:project_id/tasks/:task_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(task_id), "name" => "Design"})
  end

  delete "/api/v1/projects/:project_id/tasks/destroy_all" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/projects/:project_id/tasks" do
    paginated_json(conn, [%{"id" => 1, "name" => "Design"}])
  end

  post "/api/v1/projects/:project_id/tasks" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/projects/:project_id/tasks/:task_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(task_id), "name" => "Updated"})
  end

  delete "/api/v1/projects/:project_id/tasks/:task_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/projects/:project_id/contracts/:contract_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(contract_id)})
  end

  get "/api/v1/projects/:project_id/contracts" do
    paginated_json(conn, [%{"id" => 1, "user_id" => 1}])
  end

  post "/api/v1/projects/:project_id/contracts" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/projects/:project_id/contracts/:contract_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(contract_id)})
  end

  delete "/api/v1/projects/:project_id/contracts/:contract_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/projects/:project_id/expenses/disregard" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/projects/:project_id/expenses/bulk" do
    json_resp(conn, 201, %{"message" => "ok"})
  end

  get "/api/v1/projects/:project_id/expenses/:expense_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(expense_id), "title" => "Travel"})
  end

  get "/api/v1/projects/:project_id/expenses" do
    paginated_json(conn, [%{"id" => 1, "title" => "Travel"}])
  end

  post "/api/v1/projects/:project_id/expenses" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/projects/:project_id/expenses/:expense_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(expense_id)})
  end

  delete "/api/v1/projects/:project_id/expenses/:expense_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/projects/:project_id/recurring_expenses/:expense_id/recur" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/projects/:project_id/recurring_expenses/:expense_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(expense_id)})
  end

  get "/api/v1/projects/:project_id/recurring_expenses" do
    paginated_json(conn, [%{"id" => 1, "title" => "Hosting"}])
  end

  post "/api/v1/projects/:project_id/recurring_expenses" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/projects/:project_id/recurring_expenses/:expense_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(expense_id)})
  end

  delete "/api/v1/projects/:project_id/recurring_expenses/:expense_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/projects/:project_id/payment_schedules/:schedule_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(schedule_id)})
  end

  get "/api/v1/projects/:project_id/payment_schedules" do
    paginated_json(conn, [%{"id" => 1, "net_total" => 5000}])
  end

  post "/api/v1/projects/:project_id/payment_schedules" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/projects/:project_id/payment_schedules/:schedule_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(schedule_id)})
  end

  delete "/api/v1/projects/:project_id/payment_schedules/:schedule_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/recurring_expenses" do
    paginated_json(conn, [%{"id" => 1, "title" => "Hosting"}])
  end

  put "/api/v1/projects/:id/archive" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "active" => false})
  end

  put "/api/v1/projects/:id/unarchive" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "active" => true})
  end

  get "/api/v1/projects/:id/report" do
    json_resp(conn, 200, %{"budget_total" => 10000})
  end

  put "/api/v1/projects/:id/share" do
    json_resp(conn, 200, %{"url" => "https://share.mocoapp.com/abc"})
  end

  put "/api/v1/projects/:id/disable_share" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  put "/api/v1/projects/:id/assign_project_group" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  put "/api/v1/projects/:id/unassign_project_group" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/projects/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "name" => "Project A"})
  end

  get "/api/v1/projects" do
    page = conn.query_params["page"] || "1"
    paginated_json(conn, [%{"id" => 1, "name" => "Project A"}], String.to_integer(page), 100, 1)
  end

  post "/api/v1/projects" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/projects/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "name" => "Updated"})
  end

  delete "/api/v1/projects/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Activities
  # =============================================

  post "/api/v1/activities/disregard" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/activities/bulk" do
    json_resp(conn, 201, %{"message" => "ok"})
  end

  patch "/api/v1/activities/:id/start_timer" do
    json_resp(conn, 200, %{
      "id" => String.to_integer(id),
      "timer_started_at" => "2024-01-15T09:00:00Z"
    })
  end

  patch "/api/v1/activities/:id/stop_timer" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "timer_started_at" => nil})
  end

  get "/api/v1/activities/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "hours" => 2.5})
  end

  get "/api/v1/activities" do
    page = conn.query_params["page"] || "1"
    paginated_json(conn, [%{"id" => 1, "hours" => 2.5}], String.to_integer(page), 100, 1)
  end

  post "/api/v1/activities" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/activities/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/activities/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Users
  # =============================================

  get "/api/v1/users/presences/touch" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/users/presences/touch" do
    json_resp(conn, 200, %{"id" => 1, "date" => "2024-01-15"})
  end

  get "/api/v1/users/presences/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/users/presences" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/users/presences" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/users/presences/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/users/presences/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/users/employments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/users/employments" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/users/employments" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/users/employments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/users/employments/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/users/holidays/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/users/holidays" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/users/holidays" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/users/holidays/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/users/holidays/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/users/work_time_adjustments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/users/work_time_adjustments" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/users/work_time_adjustments" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/users/work_time_adjustments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/users/work_time_adjustments/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/users/roles" do
    paginated_json(conn, [%{"id" => 1, "name" => "Admin"}])
  end

  get "/api/v1/users/:id/performance_report" do
    json_resp(conn, 200, %{"user_id" => String.to_integer(id)})
  end

  get "/api/v1/users/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "firstname" => "John"})
  end

  get "/api/v1/users" do
    paginated_json(conn, [%{"id" => 1, "firstname" => "John"}])
  end

  post "/api/v1/users" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/users/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/users/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Companies
  # =============================================

  put "/api/v1/companies/:id/archive" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  put "/api/v1/companies/:id/unarchive" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/companies/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "name" => "Acme"})
  end

  get "/api/v1/companies" do
    paginated_json(conn, [%{"id" => 1, "name" => "Acme"}])
  end

  post "/api/v1/companies" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/companies/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/companies/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Contacts
  # =============================================

  get "/api/v1/contacts/people/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "lastname" => "Doe"})
  end

  get "/api/v1/contacts/people" do
    paginated_json(conn, [%{"id" => 1, "lastname" => "Doe"}])
  end

  post "/api/v1/contacts/people" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/contacts/people/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/contacts/people/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Units
  # =============================================

  get "/api/v1/units/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "name" => "Engineering"})
  end

  get "/api/v1/units" do
    paginated_json(conn, [%{"id" => 1, "name" => "Engineering"}])
  end

  post "/api/v1/units" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/units/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/units/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Invoices
  # =============================================

  get "/api/v1/invoices/locked" do
    paginated_json(conn, [%{"id" => 1}])
  end

  get "/api/v1/invoices/payments/bulk" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/invoices/payments/bulk" do
    json_resp(conn, 201, %{"message" => "ok"})
  end

  get "/api/v1/invoices/payments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/invoices/payments" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/invoices/payments" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/invoices/payments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/invoices/payments/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/invoices/bookkeeping_exports/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/invoices/bookkeeping_exports" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/invoices/bookkeeping_exports" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  post "/api/v1/invoices/:id/send_email" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  put "/api/v1/invoices/:id/update_status" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/invoices/:id/timesheet.pdf" do
    send_resp(conn, 200, "PDF-timesheet-binary")
  end

  get "/api/v1/invoices/:id/timesheet" do
    json_resp(conn, 200, [%{"id" => 1}])
  end

  get "/api/v1/invoices/:id/expenses" do
    json_resp(conn, 200, [%{"id" => 1}])
  end

  get "/api/v1/invoices/:id/attachments" do
    json_resp(conn, 200, [])
  end

  post "/api/v1/invoices/:id/attachments" do
    json_resp(conn, 201, %{"id" => 1})
  end

  delete "/api/v1/invoices/:invoice_id/attachments/:attachment_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/invoices/:id" do
    case String.ends_with?(conn.request_path, ".pdf") do
      true -> send_resp(conn, 200, "PDF-binary-content")
      false -> json_resp(conn, 200, %{"id" => String.to_integer(id)})
    end
  end

  get "/api/v1/invoices" do
    paginated_json(conn, [%{"id" => 1, "title" => "Invoice 1"}])
  end

  post "/api/v1/invoices" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  delete "/api/v1/invoices/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Invoice Reminders
  # =============================================

  post "/api/v1/invoice_reminders/:id/send_email" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/invoice_reminders/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/invoice_reminders" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/invoice_reminders" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  delete "/api/v1/invoice_reminders/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Offers
  # =============================================

  post "/api/v1/offers/:id/customer_approval/activate" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/offers/:id/customer_approval/deactivate" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/offers/:id/customer_approval" do
    json_resp(conn, 200, %{"active" => true})
  end

  post "/api/v1/offers/:id/send_email" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  put "/api/v1/offers/:id/update_status" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  put "/api/v1/offers/:id/assign" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/offers/:id/attachments" do
    json_resp(conn, 200, [])
  end

  post "/api/v1/offers/:id/attachments" do
    json_resp(conn, 201, %{"id" => 1})
  end

  delete "/api/v1/offers/:offer_id/attachments/:attachment_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/offers/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/offers" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/offers" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  # =============================================
  # Purchases
  # =============================================

  get "/api/v1/purchases/categories/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/purchases/categories" do
    paginated_json(conn, [%{"id" => 1, "name" => "Office"}])
  end

  get "/api/v1/purchases/drafts/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/purchases/drafts" do
    paginated_json(conn, [%{"id" => 1}])
  end

  delete "/api/v1/purchases/drafts/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  post "/api/v1/purchases/payments/bulk" do
    json_resp(conn, 201, %{"message" => "ok"})
  end

  get "/api/v1/purchases/payments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/purchases/payments" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/purchases/payments" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/purchases/payments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/purchases/payments/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/purchases/bookkeeping_exports/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/purchases/bookkeeping_exports" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/purchases/bookkeeping_exports" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  get "/api/v1/purchases/budgets" do
    paginated_json(conn, [%{"year" => 2024}])
  end

  post "/api/v1/purchases/:id/assign_to_project" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  patch "/api/v1/purchases/:id/update_status" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  patch "/api/v1/purchases/:id/store_document" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/purchases/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/purchases" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/purchases" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/purchases/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/purchases/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Receipts
  # =============================================

  get "/api/v1/receipts/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/receipts" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/receipts" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  patch "/api/v1/receipts/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/receipts/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Deals
  # =============================================

  get "/api/v1/deals/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "name" => "Deal A"})
  end

  get "/api/v1/deals" do
    paginated_json(conn, [%{"id" => 1, "name" => "Deal A"}])
  end

  post "/api/v1/deals" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/deals/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/deals/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Deal Categories
  # =============================================

  get "/api/v1/deal_categories/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/deal_categories" do
    paginated_json(conn, [%{"id" => 1, "name" => "Inbound"}])
  end

  post "/api/v1/deal_categories" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/deal_categories/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/deal_categories/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Schedules
  # =============================================

  get "/api/v1/schedules/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/schedules" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/schedules" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/schedules/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/schedules/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Planning Entries
  # =============================================

  get "/api/v1/planning_entries/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/planning_entries" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/planning_entries" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/planning_entries/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/planning_entries/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Comments
  # =============================================

  post "/api/v1/comments/bulk" do
    json_resp(conn, 201, %{"message" => "ok"})
  end

  get "/api/v1/comments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "text" => "Hello"})
  end

  get "/api/v1/comments" do
    paginated_json(conn, [%{"id" => 1, "text" => "Hello"}])
  end

  post "/api/v1/comments" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/comments/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/comments/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Tags & Taggings
  # =============================================

  get "/api/v1/tags/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id), "name" => "Priority"})
  end

  get "/api/v1/tags" do
    paginated_json(conn, [%{"id" => 1, "name" => "Priority"}])
  end

  post "/api/v1/tags" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/tags/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/tags/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/taggings/:entity/:entity_id" do
    json_resp(conn, 200, [%{"id" => 1, "name" => "urgent"}])
  end

  patch "/api/v1/taggings/:entity/:entity_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  put "/api/v1/taggings/:entity/:entity_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  delete "/api/v1/taggings/:entity/:entity_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # VAT Codes
  # =============================================

  get "/api/v1/vat_code_sales/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/vat_code_sales" do
    paginated_json(conn, [%{"id" => 1, "tax" => 19.0}])
  end

  get "/api/v1/vat_code_purchases/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/vat_code_purchases" do
    paginated_json(conn, [%{"id" => 1, "tax" => 19.0}])
  end

  # =============================================
  # Reports
  # =============================================

  get "/api/v1/report/absences" do
    json_resp(conn, 200, [%{"user_id" => 1}])
  end

  get "/api/v1/report/cashflow" do
    json_resp(conn, 200, %{"income" => 50000})
  end

  get "/api/v1/report/finance" do
    json_resp(conn, 200, %{"revenue" => 100_000})
  end

  get "/api/v1/report/utilization" do
    json_resp(conn, 200, [%{"user_id" => 1, "hours" => 160}])
  end

  # =============================================
  # Account endpoints
  # =============================================

  get "/api/v1/account/fixed_costs" do
    paginated_json(conn, [%{"id" => 1}])
  end

  get "/api/v1/account/hourly_rates" do
    json_resp(conn, 200, [%{"user_id" => 1, "rate" => 150}])
  end

  get "/api/v1/account/internal_hourly_rates" do
    json_resp(conn, 200, [%{"user_id" => 1, "rate" => 80}])
  end

  patch "/api/v1/account/internal_hourly_rates" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/account/custom_properties/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/account/custom_properties" do
    paginated_json(conn, [%{"id" => 1, "name" => "Priority"}])
  end

  post "/api/v1/account/custom_properties" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  patch "/api/v1/account/custom_properties/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/account/custom_properties/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/account/task_templates/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/account/task_templates" do
    paginated_json(conn, [%{"id" => 1, "name" => "Design"}])
  end

  post "/api/v1/account/task_templates" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/account/task_templates/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/account/task_templates/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/account/expense_templates/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/account/expense_templates" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/account/expense_templates" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/account/expense_templates/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/account/expense_templates/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/account/catalog_services/:service_id/items/:item_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(item_id)})
  end

  post "/api/v1/account/catalog_services/:service_id/items" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/account/catalog_services/:service_id/items/:item_id" do
    json_resp(conn, 200, %{"id" => String.to_integer(item_id)})
  end

  delete "/api/v1/account/catalog_services/:service_id/items/:item_id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  get "/api/v1/account/catalog_services/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/account/catalog_services" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/account/catalog_services" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/account/catalog_services/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/account/catalog_services/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  put "/api/v1/account/web_hooks/:id/enable" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  put "/api/v1/account/web_hooks/:id/disable" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/account/web_hooks/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  get "/api/v1/account/web_hooks" do
    paginated_json(conn, [%{"id" => 1}])
  end

  post "/api/v1/account/web_hooks" do
    json_resp(conn, 201, Map.merge(%{"id" => 100}, conn.body_params))
  end

  put "/api/v1/account/web_hooks/:id" do
    json_resp(conn, 200, %{"id" => String.to_integer(id)})
  end

  delete "/api/v1/account/web_hooks/:id" do
    json_resp(conn, 200, %{"message" => "ok"})
  end

  # =============================================
  # Error simulation endpoint
  # =============================================

  get "/api/v1/error/404" do
    json_resp(conn, 404, %{"message" => "Not Found"})
  end

  get "/api/v1/error/422" do
    json_resp(conn, 422, %{"message" => "Name can't be blank"})
  end

  get "/api/v1/error/429" do
    json_resp(conn, 429, %{"message" => "Rate limit exceeded"})
  end

  # Catch-all
  match _ do
    json_resp(conn, 404, %{"message" => "Not found: #{conn.request_path}"})
  end
end
