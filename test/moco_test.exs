defmodule MocoTest do
  use ExUnit.Case, async: true

  # Helper to create a test client with the mock Plug server
  defp client do
    Moco.Client.new("test", "test-api-key", base_url: "/api/v1", plug: Moco.MockServer)
  end

  # =============================================
  # Moco (top-level client creation)
  # =============================================

  describe "Moco" do
    test "client/3 creates a client struct" do
      c = Moco.client("mycompany", "my-key")
      assert %Moco.Client{subdomain: "mycompany", api_key: "my-key"} = c
      assert c.base_url == "https://mycompany.mocoapp.com/api/v1"
    end

    test "client/3 with custom base_url" do
      c = Moco.client("mycompany", "my-key", base_url: "http://localhost:4000")
      assert c.base_url == "http://localhost:4000"
    end

    test "client/3 with impersonation" do
      c = Moco.client("mycompany", "my-key", impersonate_user_id: 42)
      assert Keyword.get(c.opts, :impersonate_user_id) == 42
    end
  end

  # =============================================
  # Moco.Client
  # =============================================

  describe "Moco.Client" do
    test "get/3 performs a GET request" do
      {:ok, response} = Moco.Client.get(client(), "/projects")
      assert response.status == 200
      assert is_list(response.body)
    end

    test "post/4 performs a POST request" do
      {:ok, response} = Moco.Client.post(client(), "/projects", %{name: "New"})
      assert response.status == 201
      assert response.body["id"] == 100
    end

    test "put/4 performs a PUT request" do
      {:ok, response} = Moco.Client.put(client(), "/projects/1", %{name: "Updated"})
      assert response.status == 200
      assert response.body["id"] == 1
    end

    test "patch/4 performs a PATCH request" do
      {:ok, response} = Moco.Client.patch(client(), "/activities/1/start_timer")
      assert response.status == 200
      assert response.body["id"] == 1
    end

    test "delete/4 performs a DELETE request" do
      {:ok, response} = Moco.Client.delete(client(), "/projects/1")
      assert response.status == 200
    end

    test "get_all/3 fetches all pages" do
      {:ok, items} = Moco.Client.get_all(client(), "/projects")
      assert is_list(items)
      assert length(items) >= 1
    end

    test "stream/3 returns a lazy stream" do
      stream = Moco.Client.stream(client(), "/projects")
      items = Enum.to_list(stream)
      assert is_list(items)
      assert length(items) >= 1
    end
  end

  # =============================================
  # Moco.Pagination
  # =============================================

  describe "Moco.Pagination" do
    test "from_headers/1 parses pagination from header list" do
      headers = [
        {"x-page", "2"},
        {"x-per-page", "100"},
        {"x-total", "350"}
      ]

      pagination = Moco.Pagination.from_headers(headers)
      assert pagination.page == 2
      assert pagination.per_page == 100
      assert pagination.total == 350
      assert pagination.next_page == 3
    end

    test "from_headers/1 returns nil next_page on last page" do
      headers = [
        {"x-page", "1"},
        {"x-per-page", "100"},
        {"x-total", "50"}
      ]

      pagination = Moco.Pagination.from_headers(headers)
      assert pagination.page == 1
      assert pagination.total == 50
      assert pagination.next_page == nil
    end

    test "from_headers/1 handles missing headers with defaults" do
      pagination = Moco.Pagination.from_headers([])
      assert pagination.page == 1
      assert pagination.per_page == 100
      assert pagination.total == 0
      assert pagination.next_page == nil
    end

    test "from_headers/1 accepts a map" do
      headers = %{"x-page" => "1", "x-per-page" => "50", "x-total" => "200"}
      pagination = Moco.Pagination.from_headers(headers)
      assert pagination.page == 1
      assert pagination.per_page == 50
      assert pagination.total == 200
      assert pagination.next_page == 2
    end
  end

  # =============================================
  # Moco.Error
  # =============================================

  describe "Moco.Error" do
    test "from_response/1 extracts error from 404 response" do
      error = Moco.Error.from_response(%{status: 404, body: %{"message" => "Not Found"}})
      assert error.status == 404
      assert error.message == "Not Found"
    end

    test "from_response/1 extracts error from 422 response" do
      error =
        Moco.Error.from_response(%{status: 422, body: %{"message" => "Name can't be blank"}})

      assert error.status == 422
      assert error.message == "Name can't be blank"
    end

    test "from_response/1 falls back to HTTP status when no message" do
      error = Moco.Error.from_response(%{status: 500, body: %{}})
      assert error.message == "HTTP 500"
    end

    test "from_exception/1 wraps an exception" do
      error = Moco.Error.from_exception(%RuntimeError{message: "connection refused"})
      assert error.status == nil
      assert error.message == "connection refused"
      assert error.body == nil
    end

    test "error handling via client returns {:error, ...} for 404" do
      c = Moco.Client.new("test", "test-api-key", base_url: "", plug: Moco.MockServer)
      {:error, error} = Moco.Client.get(c, "/api/v1/error/404")
      assert error.status == 404
      assert error.message == "Not Found"
    end

    test "error handling via client returns {:error, ...} for 422" do
      c = Moco.Client.new("test", "test-api-key", base_url: "", plug: Moco.MockServer)
      {:error, error} = Moco.Client.get(c, "/api/v1/error/422")
      assert error.status == 422
      assert error.message == "Name can't be blank"
    end

    test "error handling via client returns {:error, ...} for 429" do
      c = Moco.Client.new("test", "test-api-key", base_url: "", plug: Moco.MockServer)
      {:error, error} = Moco.Client.get(c, "/api/v1/error/429")
      assert error.status == 429
      assert error.message == "Rate limit exceeded"
    end
  end

  # =============================================
  # Moco.Session
  # =============================================

  describe "Moco.Session" do
    test "verify/1 returns session info" do
      {:ok, session} = Moco.Session.verify(client())
      assert session[:id] == 1
      assert session[:uuid] == "abc-123"
    end

    test "create/2 returns an API key" do
      {:ok, session} =
        Moco.Session.create(client(), %{email: "user@example.com", password: "secret"})

      assert session[:api_key] == "returned-api-key"
    end
  end

  # =============================================
  # Moco.Profile
  # =============================================

  describe "Moco.Profile" do
    test "get/1 returns the current user profile" do
      {:ok, profile} = Moco.Profile.get(client())
      assert profile.id == 1
      assert profile.firstname == "John"
      assert profile.lastname == "Doe"
    end
  end

  # =============================================
  # Moco.Projects
  # =============================================

  describe "Moco.Projects" do
    test "list/2 returns paginated projects" do
      {:ok, projects, pagination} = Moco.Projects.list(client())
      assert is_list(projects)
      assert hd(projects).name == "Project A"
      assert pagination != nil
    end

    test "list_all/2 returns all projects" do
      {:ok, items} = Moco.Projects.list_all(client())
      assert is_list(items)
      assert hd(items).name == "Project A"
    end

    test "stream/2 returns a stream of projects" do
      items = Moco.Projects.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "assigned/2 returns assigned projects" do
      {:ok, projects, _pagination} = Moco.Projects.assigned(client())
      assert is_list(projects)
      assert hd(projects).name == "My Project"
    end

    test "get/2 returns a single project" do
      {:ok, project} = Moco.Projects.get(client(), 1)
      assert project.id == 1
      assert project.name == "Project A"
    end

    test "create/2 creates a project" do
      {:ok, project} = Moco.Projects.create(client(), %{name: "New Project"})
      assert project.id == 100
      assert project.name == "New Project"
    end

    test "update/3 updates a project" do
      {:ok, project} = Moco.Projects.update(client(), 1, %{name: "Updated"})
      assert project.id == 1
      assert project.name == "Updated"
    end

    test "delete/2 deletes a project" do
      {:ok, body} = Moco.Projects.delete(client(), 1)
      assert body["message"] == "ok"
    end

    test "archive/2 archives a project" do
      {:ok, project} = Moco.Projects.archive(client(), 1)
      assert project.active == false
    end

    test "unarchive/2 unarchives a project" do
      {:ok, project} = Moco.Projects.unarchive(client(), 1)
      assert project.active == true
    end

    test "report/2 returns project report" do
      {:ok, report} = Moco.Projects.report(client(), 1)
      assert report.budget_total == 10000
    end

    test "share/2 enables sharing" do
      {:ok, body} = Moco.Projects.share(client(), 1)
      assert body["url"] =~ "share.mocoapp.com"
    end

    test "disable_share/2 disables sharing" do
      {:ok, body} = Moco.Projects.disable_share(client(), 1)
      assert body["message"] == "ok"
    end

    test "assign_project_group/3 assigns a project group" do
      {:ok, body} = Moco.Projects.assign_project_group(client(), 1, %{project_group_id: 5})
      assert body["message"] == "ok"
    end

    test "unassign_project_group/2 unassigns a project group" do
      {:ok, body} = Moco.Projects.unassign_project_group(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.ProjectTasks
  # =============================================

  describe "Moco.ProjectTasks" do
    test "list/3 returns tasks for a project" do
      {:ok, tasks, _pagination} = Moco.ProjectTasks.list(client(), 1)
      assert is_list(tasks)
      assert hd(tasks).name == "Design"
    end

    test "get/3 returns a single task" do
      {:ok, task} = Moco.ProjectTasks.get(client(), 1, 2)
      assert task.id == 2
      assert task.name == "Design"
    end

    test "create/3 creates a task" do
      {:ok, task} = Moco.ProjectTasks.create(client(), 1, %{name: "Development"})
      assert task.id == 100
      assert task.name == "Development"
    end

    test "update/4 updates a task" do
      {:ok, task} = Moco.ProjectTasks.update(client(), 1, 2, %{name: "Updated"})
      assert task.id == 2
      assert task.name == "Updated"
    end

    test "delete/3 deletes a task" do
      {:ok, body} = Moco.ProjectTasks.delete(client(), 1, 2)
      assert body["message"] == "ok"
    end

    test "destroy_all/2 deletes all tasks" do
      {:ok, body} = Moco.ProjectTasks.destroy_all(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.ProjectContracts
  # =============================================

  describe "Moco.ProjectContracts" do
    test "list/3 returns contracts" do
      {:ok, contracts, _pagination} = Moco.ProjectContracts.list(client(), 1)
      assert is_list(contracts)
      assert hd(contracts).user_id == 1
    end

    test "get/3 returns a single contract" do
      {:ok, contract} = Moco.ProjectContracts.get(client(), 1, 2)
      assert contract.id == 2
    end

    test "create/3 creates a contract" do
      {:ok, contract} = Moco.ProjectContracts.create(client(), 1, %{user_id: 5})
      assert contract.id == 100
    end

    test "update/4 updates a contract" do
      {:ok, contract} = Moco.ProjectContracts.update(client(), 1, 2, %{billable: true})
      assert contract.id == 2
    end

    test "delete/3 deletes a contract" do
      {:ok, body} = Moco.ProjectContracts.delete(client(), 1, 2)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.ProjectExpenses
  # =============================================

  describe "Moco.ProjectExpenses" do
    test "list/3 returns expenses for a project" do
      {:ok, expenses, _pagination} = Moco.ProjectExpenses.list(client(), 1)
      assert is_list(expenses)
      assert hd(expenses).title == "Travel"
    end

    test "list_all_projects/2 returns expenses across all projects" do
      {:ok, expenses, _pagination} = Moco.ProjectExpenses.list_all_projects(client())
      assert is_list(expenses)
      assert hd(expenses).title == "Travel"
    end

    test "get/3 returns a single expense" do
      {:ok, expense} = Moco.ProjectExpenses.get(client(), 1, 2)
      assert expense.id == 2
      assert expense.title == "Travel"
    end

    test "create/3 creates an expense" do
      {:ok, expense} = Moco.ProjectExpenses.create(client(), 1, %{title: "Travel", quantity: 1})
      assert expense.id == 100
    end

    test "bulk_create/3 bulk creates expenses" do
      {:ok, body} = Moco.ProjectExpenses.bulk_create(client(), 1, %{bulk_data: []})
      assert body["message"] == "ok"
    end

    test "update/4 updates an expense" do
      {:ok, expense} = Moco.ProjectExpenses.update(client(), 1, 2, %{title: "Updated"})
      assert expense.id == 2
    end

    test "delete/3 deletes an expense" do
      {:ok, body} = Moco.ProjectExpenses.delete(client(), 1, 2)
      assert body["message"] == "ok"
    end

    test "disregard/3 marks expenses as disregarded" do
      {:ok, body} =
        Moco.ProjectExpenses.disregard(client(), 1, %{expense_ids: [1], reason: "test"})

      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.ProjectRecurringExpenses
  # =============================================

  describe "Moco.ProjectRecurringExpenses" do
    test "list_all_projects/2 returns all recurring expenses" do
      {:ok, items, _pagination} = Moco.ProjectRecurringExpenses.list_all_projects(client())
      assert is_list(items)
      assert hd(items).title == "Hosting"
    end

    test "list/3 returns recurring expenses for a project" do
      {:ok, items, _pagination} = Moco.ProjectRecurringExpenses.list(client(), 1)
      assert is_list(items)
      assert hd(items).title == "Hosting"
    end

    test "get/3 returns a single recurring expense" do
      {:ok, item} = Moco.ProjectRecurringExpenses.get(client(), 1, 2)
      assert item.id == 2
    end

    test "create/3 creates a recurring expense" do
      {:ok, item} = Moco.ProjectRecurringExpenses.create(client(), 1, %{title: "Hosting"})
      assert item.id == 100
    end

    test "update/4 updates a recurring expense" do
      {:ok, item} = Moco.ProjectRecurringExpenses.update(client(), 1, 2, %{title: "Updated"})
      assert item.id == 2
    end

    test "recur/3 triggers recurrence" do
      {:ok, body} = Moco.ProjectRecurringExpenses.recur(client(), 1, 2)
      assert body["message"] == "ok"
    end

    test "delete/3 deletes a recurring expense" do
      {:ok, body} = Moco.ProjectRecurringExpenses.delete(client(), 1, 2)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.ProjectPaymentSchedules
  # =============================================

  describe "Moco.ProjectPaymentSchedules" do
    test "list_all_projects/2 returns all payment schedules" do
      {:ok, items, _pagination} = Moco.ProjectPaymentSchedules.list_all_projects(client())
      assert is_list(items)
      assert hd(items).net_total == 5000
    end

    test "list/3 returns payment schedules for a project" do
      {:ok, items, _pagination} = Moco.ProjectPaymentSchedules.list(client(), 1)
      assert is_list(items)
      assert hd(items).net_total == 5000
    end

    test "get/3 returns a single payment schedule" do
      {:ok, item} = Moco.ProjectPaymentSchedules.get(client(), 1, 2)
      assert item.id == 2
    end

    test "create/3 creates a payment schedule" do
      {:ok, item} = Moco.ProjectPaymentSchedules.create(client(), 1, %{net_total: 5000})
      assert item.id == 100
    end

    test "update/4 updates a payment schedule" do
      {:ok, item} = Moco.ProjectPaymentSchedules.update(client(), 1, 2, %{net_total: 6000})
      assert item.id == 2
    end

    test "delete/3 deletes a payment schedule" do
      {:ok, body} = Moco.ProjectPaymentSchedules.delete(client(), 1, 2)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.ProjectGroups
  # =============================================

  describe "Moco.ProjectGroups" do
    test "list/2 returns project groups" do
      {:ok, items, _pagination} = Moco.ProjectGroups.list(client())
      assert is_list(items)
      assert hd(items).name == "Group A"
    end

    test "get/2 returns a single project group" do
      {:ok, item} = Moco.ProjectGroups.get(client(), 1)
      assert item.id == 1
      assert item.name == "Group A"
    end
  end

  # =============================================
  # Moco.Activities
  # =============================================

  describe "Moco.Activities" do
    test "list/2 returns paginated activities" do
      {:ok, items, _pagination} = Moco.Activities.list(client())
      assert is_list(items)
      assert hd(items).hours == 2.5
    end

    test "list_all/2 returns all activities" do
      {:ok, items} = Moco.Activities.list_all(client())
      assert is_list(items)
      assert hd(items).hours == 2.5
    end

    test "stream/2 returns a stream of activities" do
      items = Moco.Activities.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "get/2 returns a single activity" do
      {:ok, item} = Moco.Activities.get(client(), 1)
      assert item.id == 1
      assert item.hours == 2.5
    end

    test "create/2 creates an activity" do
      {:ok, item} =
        Moco.Activities.create(client(), %{
          date: "2024-01-15",
          project_id: 1,
          task_id: 1,
          hours: 2.0
        })

      assert item.id == 100
    end

    test "bulk_create/2 bulk creates activities" do
      {:ok, body} = Moco.Activities.bulk_create(client(), %{bulk_data: []})
      assert body["message"] == "ok"
    end

    test "update/3 updates an activity" do
      {:ok, item} = Moco.Activities.update(client(), 1, %{hours: 3.0})
      assert item.id == 1
    end

    test "delete/2 deletes an activity" do
      {:ok, body} = Moco.Activities.delete(client(), 1)
      assert body["message"] == "ok"
    end

    test "start_timer/2 starts a timer" do
      {:ok, item} = Moco.Activities.start_timer(client(), 1)
      assert item.id == 1
      assert item.timer_started_at != nil
    end

    test "stop_timer/2 stops a timer" do
      {:ok, item} = Moco.Activities.stop_timer(client(), 1)
      assert item.id == 1
      assert item.timer_started_at == nil
    end

    test "disregard/2 marks activities as disregarded" do
      {:ok, body} =
        Moco.Activities.disregard(client(), %{activity_ids: [1], reason: "test", company_id: 1})

      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Users
  # =============================================

  describe "Moco.Users" do
    test "list/2 returns paginated users" do
      {:ok, items, _pagination} = Moco.Users.list(client())
      assert is_list(items)
      assert hd(items).firstname == "John"
    end

    test "list_all/2 returns all users" do
      {:ok, items} = Moco.Users.list_all(client())
      assert is_list(items)
    end

    test "stream/2 returns a stream of users" do
      items = Moco.Users.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "get/2 returns a single user" do
      {:ok, item} = Moco.Users.get(client(), 1)
      assert item.id == 1
      assert item.firstname == "John"
    end

    test "create/2 creates a user" do
      {:ok, item} =
        Moco.Users.create(client(), %{
          firstname: "Jane",
          lastname: "Doe",
          email: "jane@example.com",
          unit_id: 1
        })

      assert item.id == 100
    end

    test "update/3 updates a user" do
      {:ok, item} = Moco.Users.update(client(), 1, %{firstname: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a user" do
      {:ok, body} = Moco.Users.delete(client(), 1)
      assert body["message"] == "ok"
    end

    test "performance_report/3 returns a performance report" do
      {:ok, item} = Moco.Users.performance_report(client(), 1, year: 2024)
      assert item.user_id == 1
    end
  end

  # =============================================
  # Moco.UserPresences
  # =============================================

  describe "Moco.UserPresences" do
    test "list/2 returns presences" do
      {:ok, items, _pagination} = Moco.UserPresences.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single presence" do
      {:ok, item} = Moco.UserPresences.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a presence" do
      {:ok, item} = Moco.UserPresences.create(client(), %{date: "2024-01-15", from: "09:00"})
      assert item.id == 100
    end

    test "touch/2 clocks in/out" do
      {:ok, item} = Moco.UserPresences.touch(client())
      assert item.id == 1
    end

    test "update/3 updates a presence" do
      {:ok, item} = Moco.UserPresences.update(client(), 1, %{to: "17:30"})
      assert item.id == 1
    end

    test "delete/2 deletes a presence" do
      {:ok, body} = Moco.UserPresences.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.UserEmployments
  # =============================================

  describe "Moco.UserEmployments" do
    test "list/2 returns employments" do
      {:ok, items, _pagination} = Moco.UserEmployments.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single employment" do
      {:ok, item} = Moco.UserEmployments.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates an employment" do
      {:ok, item} = Moco.UserEmployments.create(client(), %{user_id: 42, pattern: %{}})
      assert item.id == 100
    end

    test "update/3 updates an employment" do
      {:ok, item} = Moco.UserEmployments.update(client(), 1, %{pattern: %{}})
      assert item.id == 1
    end

    test "delete/2 deletes an employment" do
      {:ok, body} = Moco.UserEmployments.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.UserHolidays
  # =============================================

  describe "Moco.UserHolidays" do
    test "list/2 returns holidays" do
      {:ok, items, _pagination} = Moco.UserHolidays.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single holiday" do
      {:ok, item} = Moco.UserHolidays.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a holiday" do
      {:ok, item} =
        Moco.UserHolidays.create(client(), %{year: 2024, title: "PTO", days: 25, user_id: 42})

      assert item.id == 100
    end

    test "update/3 updates a holiday" do
      {:ok, item} = Moco.UserHolidays.update(client(), 1, %{days: 30})
      assert item.id == 1
    end

    test "delete/2 deletes a holiday" do
      {:ok, body} = Moco.UserHolidays.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.UserWorkTimeAdjustments
  # =============================================

  describe "Moco.UserWorkTimeAdjustments" do
    test "list/2 returns work time adjustments" do
      {:ok, items, _pagination} = Moco.UserWorkTimeAdjustments.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single adjustment" do
      {:ok, item} = Moco.UserWorkTimeAdjustments.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates an adjustment" do
      {:ok, item} =
        Moco.UserWorkTimeAdjustments.create(client(), %{
          user_id: 42,
          description: "Overtime",
          date: "2024-01-15",
          hours: -8.0
        })

      assert item.id == 100
    end

    test "update/3 updates an adjustment" do
      {:ok, item} = Moco.UserWorkTimeAdjustments.update(client(), 1, %{hours: -4.0})
      assert item.id == 1
    end

    test "delete/2 deletes an adjustment" do
      {:ok, body} = Moco.UserWorkTimeAdjustments.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.UserRoles
  # =============================================

  describe "Moco.UserRoles" do
    test "list/2 returns user roles" do
      {:ok, items, _pagination} = Moco.UserRoles.list(client())
      assert is_list(items)
      assert hd(items).name == "Admin"
    end
  end

  # =============================================
  # Moco.Companies
  # =============================================

  describe "Moco.Companies" do
    test "list/2 returns paginated companies" do
      {:ok, items, _pagination} = Moco.Companies.list(client())
      assert is_list(items)
      assert hd(items).name == "Acme"
    end

    test "list_all/2 returns all companies" do
      {:ok, items} = Moco.Companies.list_all(client())
      assert is_list(items)
    end

    test "stream/2 returns a stream of companies" do
      items = Moco.Companies.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "get/2 returns a single company" do
      {:ok, item} = Moco.Companies.get(client(), 1)
      assert item.id == 1
      assert item.name == "Acme"
    end

    test "create/2 creates a company" do
      {:ok, item} =
        Moco.Companies.create(client(), %{name: "Acme", type: "customer", currency: "EUR"})

      assert item.id == 100
    end

    test "update/3 updates a company" do
      {:ok, item} = Moco.Companies.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a company" do
      {:ok, body} = Moco.Companies.delete(client(), 1)
      assert body["message"] == "ok"
    end

    test "archive/2 archives a company" do
      {:ok, item} = Moco.Companies.archive(client(), 1)
      assert item.id == 1
    end

    test "unarchive/2 unarchives a company" do
      {:ok, item} = Moco.Companies.unarchive(client(), 1)
      assert item.id == 1
    end
  end

  # =============================================
  # Moco.Contacts
  # =============================================

  describe "Moco.Contacts" do
    test "list/2 returns paginated contacts" do
      {:ok, items, _pagination} = Moco.Contacts.list(client())
      assert is_list(items)
      assert hd(items).lastname == "Doe"
    end

    test "list_all/2 returns all contacts" do
      {:ok, items} = Moco.Contacts.list_all(client())
      assert is_list(items)
    end

    test "stream/2 returns a stream of contacts" do
      items = Moco.Contacts.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "get/2 returns a single contact" do
      {:ok, item} = Moco.Contacts.get(client(), 1)
      assert item.id == 1
      assert item.lastname == "Doe"
    end

    test "create/2 creates a contact" do
      {:ok, item} = Moco.Contacts.create(client(), %{lastname: "Smith", gender: "M"})
      assert item.id == 100
    end

    test "update/3 updates a contact" do
      {:ok, item} = Moco.Contacts.update(client(), 1, %{lastname: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a contact" do
      {:ok, body} = Moco.Contacts.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Units
  # =============================================

  describe "Moco.Units" do
    test "list/2 returns units" do
      {:ok, items, _pagination} = Moco.Units.list(client())
      assert is_list(items)
      assert hd(items).name == "Engineering"
    end

    test "get/2 returns a single unit" do
      {:ok, item} = Moco.Units.get(client(), 1)
      assert item.id == 1
      assert item.name == "Engineering"
    end

    test "create/2 creates a unit" do
      {:ok, item} = Moco.Units.create(client(), %{name: "Design"})
      assert item.id == 100
    end

    test "update/3 updates a unit" do
      {:ok, item} = Moco.Units.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a unit" do
      {:ok, body} = Moco.Units.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Invoices
  # =============================================

  describe "Moco.Invoices" do
    test "list/2 returns paginated invoices" do
      {:ok, items, _pagination} = Moco.Invoices.list(client())
      assert is_list(items)
      assert hd(items).title == "Invoice 1"
    end

    test "list_all/2 returns all invoices" do
      {:ok, items} = Moco.Invoices.list_all(client())
      assert is_list(items)
    end

    test "stream/2 returns a stream of invoices" do
      items = Moco.Invoices.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "locked/2 returns locked invoices" do
      {:ok, items, _pagination} = Moco.Invoices.locked(client())
      assert is_list(items)
    end

    test "get/2 returns a single invoice" do
      {:ok, item} = Moco.Invoices.get(client(), 1)
      assert item.id == 1
    end

    test "timesheet/2 returns timesheet activities" do
      {:ok, items, _pagination} = Moco.Invoices.timesheet(client(), 1)
      assert is_list(items)
    end

    test "expenses/2 returns invoice expenses" do
      {:ok, items, _pagination} = Moco.Invoices.expenses(client(), 1)
      assert is_list(items)
    end

    test "create/2 creates an invoice" do
      {:ok, item} = Moco.Invoices.create(client(), %{customer_id: 1, title: "Test Invoice"})
      assert item.id == 100
    end

    test "update_status/3 updates invoice status" do
      {:ok, item} = Moco.Invoices.update_status(client(), 1, %{status: "sent"})
      assert item.id == 1
    end

    test "send_email/3 sends invoice via email" do
      {:ok, body} = Moco.Invoices.send_email(client(), 1, %{emails_to: "client@example.com"})
      assert body["message"] == "ok"
    end

    test "delete/2 deletes an invoice" do
      {:ok, body} = Moco.Invoices.delete(client(), 1)
      assert body["message"] == "ok"
    end

    test "list_attachments/2 returns attachments" do
      {:ok, body} = Moco.Invoices.list_attachments(client(), 1)
      assert is_list(body)
    end

    test "create_attachment/3 creates an attachment" do
      {:ok, body} =
        Moco.Invoices.create_attachment(client(), 1, %{filename: "doc.pdf", base64: "..."})

      assert body["id"] == 1
    end

    test "delete_attachment/3 deletes an attachment" do
      {:ok, body} = Moco.Invoices.delete_attachment(client(), 1, 2)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.InvoicePayments
  # =============================================

  describe "Moco.InvoicePayments" do
    test "list/2 returns invoice payments" do
      {:ok, items, _pagination} = Moco.InvoicePayments.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single payment" do
      {:ok, item} = Moco.InvoicePayments.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a payment" do
      {:ok, item} = Moco.InvoicePayments.create(client(), %{date: "2024-02-01", paid_total: 1500})
      assert item.id == 100
    end

    test "bulk_create/2 bulk creates payments" do
      {:ok, body} = Moco.InvoicePayments.bulk_create(client(), %{bulk_data: []})
      assert body["message"] == "ok"
    end

    test "update/3 updates a payment" do
      {:ok, item} = Moco.InvoicePayments.update(client(), 1, %{paid_total: 2000})
      assert item.id == 1
    end

    test "delete/2 deletes a payment" do
      {:ok, body} = Moco.InvoicePayments.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.InvoiceReminders
  # =============================================

  describe "Moco.InvoiceReminders" do
    test "list/2 returns invoice reminders" do
      {:ok, items, _pagination} = Moco.InvoiceReminders.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single reminder" do
      {:ok, item} = Moco.InvoiceReminders.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a reminder" do
      {:ok, item} = Moco.InvoiceReminders.create(client(), %{invoice_id: 42})
      assert item.id == 100
    end

    test "delete/2 deletes a reminder" do
      {:ok, body} = Moco.InvoiceReminders.delete(client(), 1)
      assert body["message"] == "ok"
    end

    test "send_email/3 sends reminder via email" do
      {:ok, body} =
        Moco.InvoiceReminders.send_email(client(), 1, %{emails_to: "client@example.com"})

      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.InvoiceBookkeepingExports
  # =============================================

  describe "Moco.InvoiceBookkeepingExports" do
    test "list/2 returns exports" do
      {:ok, items, _pagination} = Moco.InvoiceBookkeepingExports.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single export" do
      {:ok, item} = Moco.InvoiceBookkeepingExports.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates an export" do
      {:ok, item} = Moco.InvoiceBookkeepingExports.create(client(), %{invoice_ids: [1, 2]})
      assert item.id == 100
    end
  end

  # =============================================
  # Moco.Offers
  # =============================================

  describe "Moco.Offers" do
    test "list/2 returns paginated offers" do
      {:ok, items, _pagination} = Moco.Offers.list(client())
      assert is_list(items)
    end

    test "list_all/2 returns all offers" do
      {:ok, items} = Moco.Offers.list_all(client())
      assert is_list(items)
    end

    test "stream/2 returns a stream of offers" do
      items = Moco.Offers.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "get/2 returns a single offer" do
      {:ok, item} = Moco.Offers.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates an offer" do
      {:ok, item} = Moco.Offers.create(client(), %{title: "Consulting Offer"})
      assert item.id == 100
    end

    test "assign/3 assigns an offer" do
      {:ok, item} = Moco.Offers.assign(client(), 1, %{project_id: 42})
      assert item.id == 1
    end

    test "update_status/3 updates offer status" do
      {:ok, item} = Moco.Offers.update_status(client(), 1, %{status: "sent"})
      assert item.id == 1
    end

    test "send_email/3 sends offer via email" do
      {:ok, body} = Moco.Offers.send_email(client(), 1, %{emails_to: "client@example.com"})
      assert body["message"] == "ok"
    end

    test "customer_approval/2 gets approval status" do
      {:ok, body} = Moco.Offers.customer_approval(client(), 1)
      assert body["active"] == true
    end

    test "activate_customer_approval/2 activates approval" do
      {:ok, body} = Moco.Offers.activate_customer_approval(client(), 1)
      assert body["message"] == "ok"
    end

    test "deactivate_customer_approval/2 deactivates approval" do
      {:ok, body} = Moco.Offers.deactivate_customer_approval(client(), 1)
      assert body["message"] == "ok"
    end

    test "list_attachments/2 returns attachments" do
      {:ok, body} = Moco.Offers.list_attachments(client(), 1)
      assert is_list(body)
    end

    test "create_attachment/3 creates an attachment" do
      {:ok, body} =
        Moco.Offers.create_attachment(client(), 1, %{filename: "doc.pdf", base64: "..."})

      assert body["id"] == 1
    end

    test "delete_attachment/3 deletes an attachment" do
      {:ok, body} = Moco.Offers.delete_attachment(client(), 1, 2)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Purchases
  # =============================================

  describe "Moco.Purchases" do
    test "list/2 returns paginated purchases" do
      {:ok, items, _pagination} = Moco.Purchases.list(client())
      assert is_list(items)
    end

    test "list_all/2 returns all purchases" do
      {:ok, items} = Moco.Purchases.list_all(client())
      assert is_list(items)
    end

    test "stream/2 returns a stream of purchases" do
      items = Moco.Purchases.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "get/2 returns a single purchase" do
      {:ok, item} = Moco.Purchases.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a purchase" do
      {:ok, item} = Moco.Purchases.create(client(), %{date: "2024-01-15", currency: "EUR"})
      assert item.id == 100
    end

    test "update/3 updates a purchase" do
      {:ok, item} = Moco.Purchases.update(client(), 1, %{description: "Updated"})
      assert item.id == 1
    end

    test "assign_to_project/3 assigns to project" do
      {:ok, body} = Moco.Purchases.assign_to_project(client(), 1, %{project_id: 42})
      assert body["message"] == "ok"
    end

    test "update_status/3 updates purchase status" do
      {:ok, item} = Moco.Purchases.update_status(client(), 1, %{status: "archived"})
      assert item.id == 1
    end

    test "store_document/3 stores a document" do
      {:ok, item} = Moco.Purchases.store_document(client(), 1, %{file_content: "base64data"})
      assert item.id == 1
    end

    test "delete/2 deletes a purchase" do
      {:ok, body} = Moco.Purchases.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.PurchaseCategories
  # =============================================

  describe "Moco.PurchaseCategories" do
    test "list/2 returns categories" do
      {:ok, items, _pagination} = Moco.PurchaseCategories.list(client())
      assert is_list(items)
      assert hd(items).name == "Office"
    end

    test "get/2 returns a single category" do
      {:ok, item} = Moco.PurchaseCategories.get(client(), 1)
      assert item.id == 1
    end
  end

  # =============================================
  # Moco.PurchaseDrafts
  # =============================================

  describe "Moco.PurchaseDrafts" do
    test "list/2 returns drafts" do
      {:ok, items, _pagination} = Moco.PurchaseDrafts.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single draft" do
      {:ok, item} = Moco.PurchaseDrafts.get(client(), 1)
      assert item.id == 1
    end

    test "delete/2 deletes a draft" do
      {:ok, body} = Moco.PurchaseDrafts.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.PurchasePayments
  # =============================================

  describe "Moco.PurchasePayments" do
    test "list/2 returns purchase payments" do
      {:ok, items, _pagination} = Moco.PurchasePayments.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single payment" do
      {:ok, item} = Moco.PurchasePayments.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a payment" do
      {:ok, item} = Moco.PurchasePayments.create(client(), %{date: "2024-02-01", total: 299.99})
      assert item.id == 100
    end

    test "bulk_create/2 bulk creates payments" do
      {:ok, body} = Moco.PurchasePayments.bulk_create(client(), %{bulk_data: []})
      assert body["message"] == "ok"
    end

    test "update/3 updates a payment" do
      {:ok, item} = Moco.PurchasePayments.update(client(), 1, %{total: 500})
      assert item.id == 1
    end

    test "delete/2 deletes a payment" do
      {:ok, body} = Moco.PurchasePayments.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.PurchaseBookkeepingExports
  # =============================================

  describe "Moco.PurchaseBookkeepingExports" do
    test "list/2 returns exports" do
      {:ok, items, _pagination} = Moco.PurchaseBookkeepingExports.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single export" do
      {:ok, item} = Moco.PurchaseBookkeepingExports.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates an export" do
      {:ok, item} = Moco.PurchaseBookkeepingExports.create(client(), %{purchase_ids: [1, 2]})
      assert item.id == 100
    end
  end

  # =============================================
  # Moco.PurchaseBudgets
  # =============================================

  describe "Moco.PurchaseBudgets" do
    test "list/2 returns purchase budgets" do
      {:ok, items, _pagination} = Moco.PurchaseBudgets.list(client(), year: 2024)
      assert is_list(items)
      assert hd(items).year == 2024
    end
  end

  # =============================================
  # Moco.Receipts
  # =============================================

  describe "Moco.Receipts" do
    test "list/2 returns receipts" do
      {:ok, items, _pagination} = Moco.Receipts.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single receipt" do
      {:ok, item} = Moco.Receipts.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a receipt" do
      {:ok, item} =
        Moco.Receipts.create(client(), %{date: "2024-01-15", title: "Lunch", currency: "EUR"})

      assert item.id == 100
    end

    test "update/3 updates a receipt" do
      {:ok, item} = Moco.Receipts.update(client(), 1, %{title: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a receipt" do
      {:ok, body} = Moco.Receipts.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Deals
  # =============================================

  describe "Moco.Deals" do
    test "list/2 returns paginated deals" do
      {:ok, items, _pagination} = Moco.Deals.list(client())
      assert is_list(items)
      assert hd(items).name == "Deal A"
    end

    test "list_all/2 returns all deals" do
      {:ok, items} = Moco.Deals.list_all(client())
      assert is_list(items)
    end

    test "stream/2 returns a stream of deals" do
      items = Moco.Deals.stream(client()) |> Enum.to_list()
      assert length(items) >= 1
    end

    test "get/2 returns a single deal" do
      {:ok, item} = Moco.Deals.get(client(), 1)
      assert item.id == 1
      assert item.name == "Deal A"
    end

    test "create/2 creates a deal" do
      {:ok, item} =
        Moco.Deals.create(client(), %{name: "New Deal", currency: "EUR", money: 50000})

      assert item.id == 100
    end

    test "update/3 updates a deal" do
      {:ok, item} = Moco.Deals.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a deal" do
      {:ok, body} = Moco.Deals.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.DealCategories
  # =============================================

  describe "Moco.DealCategories" do
    test "list/2 returns deal categories" do
      {:ok, items, _pagination} = Moco.DealCategories.list(client())
      assert is_list(items)
      assert hd(items).name == "Inbound"
    end

    test "get/2 returns a single category" do
      {:ok, item} = Moco.DealCategories.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a category" do
      {:ok, item} = Moco.DealCategories.create(client(), %{name: "Outbound", probability: 30})
      assert item.id == 100
    end

    test "update/3 updates a category" do
      {:ok, item} = Moco.DealCategories.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a category" do
      {:ok, body} = Moco.DealCategories.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Schedules
  # =============================================

  describe "Moco.Schedules" do
    test "list/2 returns schedules" do
      {:ok, items, _pagination} = Moco.Schedules.list(client())
      assert is_list(items)
    end

    test "list_all/2 returns all schedules" do
      {:ok, items} = Moco.Schedules.list_all(client())
      assert is_list(items)
    end

    test "get/2 returns a single schedule" do
      {:ok, item} = Moco.Schedules.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a schedule" do
      {:ok, item} = Moco.Schedules.create(client(), %{date: "2024-01-15", absence_code: 4})
      assert item.id == 100
    end

    test "update/3 updates a schedule" do
      {:ok, item} = Moco.Schedules.update(client(), 1, %{absence_code: 3})
      assert item.id == 1
    end

    test "delete/2 deletes a schedule" do
      {:ok, body} = Moco.Schedules.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.PlanningEntries
  # =============================================

  describe "Moco.PlanningEntries" do
    test "list/2 returns planning entries" do
      {:ok, items, _pagination} = Moco.PlanningEntries.list(client())
      assert is_list(items)
    end

    test "list_all/2 returns all planning entries" do
      {:ok, items} = Moco.PlanningEntries.list_all(client())
      assert is_list(items)
    end

    test "get/2 returns a single planning entry" do
      {:ok, item} = Moco.PlanningEntries.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a planning entry" do
      {:ok, item} =
        Moco.PlanningEntries.create(client(), %{
          project_id: 42,
          user_id: 1,
          starts_on: "2024-01-15",
          ends_on: "2024-01-19",
          hours_per_day: 4.0
        })

      assert item.id == 100
    end

    test "update/3 updates a planning entry" do
      {:ok, item} = Moco.PlanningEntries.update(client(), 1, %{hours_per_day: 6.0})
      assert item.id == 1
    end

    test "delete/2 deletes a planning entry" do
      {:ok, body} = Moco.PlanningEntries.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Comments
  # =============================================

  describe "Moco.Comments" do
    test "list/2 returns paginated comments" do
      {:ok, items, _pagination} = Moco.Comments.list(client())
      assert is_list(items)
      assert hd(items).text == "Hello"
    end

    test "list_all/2 returns all comments" do
      {:ok, items} = Moco.Comments.list_all(client())
      assert is_list(items)
    end

    test "get/2 returns a single comment" do
      {:ok, item} = Moco.Comments.get(client(), 1)
      assert item.id == 1
      assert item.text == "Hello"
    end

    test "create/2 creates a comment" do
      {:ok, item} =
        Moco.Comments.create(client(), %{
          commentable_id: 42,
          commentable_type: "Project",
          text: "Test"
        })

      assert item.id == 100
    end

    test "bulk_create/2 bulk creates comments" do
      {:ok, body} = Moco.Comments.bulk_create(client(), %{bulk_data: []})
      assert body["message"] == "ok"
    end

    test "update/3 updates a comment" do
      {:ok, item} = Moco.Comments.update(client(), 1, %{text: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a comment" do
      {:ok, body} = Moco.Comments.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Tags
  # =============================================

  describe "Moco.Tags" do
    test "list/2 returns tags" do
      {:ok, items, _pagination} = Moco.Tags.list(client())
      assert is_list(items)
      assert hd(items).name == "Priority"
    end

    test "get/2 returns a single tag" do
      {:ok, item} = Moco.Tags.get(client(), 1)
      assert item.id == 1
      assert item.name == "Priority"
    end

    test "create/2 creates a tag" do
      {:ok, item} = Moco.Tags.create(client(), %{name: "Urgent", context: "Project"})
      assert item.id == 100
    end

    test "update/3 updates a tag" do
      {:ok, item} = Moco.Tags.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a tag" do
      {:ok, body} = Moco.Tags.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Taggings
  # =============================================

  describe "Moco.Taggings" do
    test "list/3 returns tags on an entity" do
      {:ok, body} = Moco.Taggings.list(client(), "projects", 1)
      assert is_list(body)
      assert hd(body)["name"] == "urgent"
    end

    test "add/4 adds tags to an entity" do
      {:ok, body} = Moco.Taggings.add(client(), "projects", 1, %{tags: ["urgent"]})
      assert body["message"] == "ok"
    end

    test "replace/4 replaces tags on an entity" do
      {:ok, body} = Moco.Taggings.replace(client(), "projects", 1, %{tags: ["v2"]})
      assert body["message"] == "ok"
    end

    test "remove/4 removes tags from an entity" do
      {:ok, body} = Moco.Taggings.remove(client(), "projects", 1, %{tags: ["urgent"]})
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.VatCodes
  # =============================================

  describe "Moco.VatCodes" do
    test "sales/2 returns sales VAT codes" do
      {:ok, items, _pagination} = Moco.VatCodes.sales(client())
      assert is_list(items)
      assert hd(items).tax == 19.0
    end

    test "get_sale/2 returns a single sales VAT code" do
      {:ok, item} = Moco.VatCodes.get_sale(client(), 1)
      assert item.id == 1
    end

    test "purchases/2 returns purchase VAT codes" do
      {:ok, items, _pagination} = Moco.VatCodes.purchases(client())
      assert is_list(items)
      assert hd(items).tax == 19.0
    end

    test "get_purchase/2 returns a single purchase VAT code" do
      {:ok, item} = Moco.VatCodes.get_purchase(client(), 1)
      assert item.id == 1
    end
  end

  # =============================================
  # Moco.Reports
  # =============================================

  describe "Moco.Reports" do
    test "absences/2 returns absences report" do
      {:ok, items, _pagination} = Moco.Reports.absences(client(), year: 2024)
      assert is_list(items)
      assert hd(items)[:user_id] == 1
    end

    test "cashflow/2 returns cashflow report" do
      {:ok, item} = Moco.Reports.cashflow(client())
      assert item[:income] == 50000
    end

    test "finance/2 returns finance report" do
      {:ok, item} = Moco.Reports.finance(client())
      assert item[:revenue] == 100_000
    end

    test "utilization/2 returns utilization report" do
      {:ok, items, _pagination} =
        Moco.Reports.utilization(client(), from: "2024-01-01", to: "2024-12-31")

      assert is_list(items)
      assert hd(items)[:hours] == 160
    end
  end

  # =============================================
  # Moco.Account.FixedCosts
  # =============================================

  describe "Moco.Account.FixedCosts" do
    test "list/2 returns fixed costs" do
      {:ok, items, _pagination} = Moco.Account.FixedCosts.list(client(), year: 2024)
      assert is_list(items)
    end
  end

  # =============================================
  # Moco.Account.HourlyRates
  # =============================================

  describe "Moco.Account.HourlyRates" do
    test "list/2 returns hourly rates" do
      {:ok, items, _pagination} = Moco.Account.HourlyRates.list(client())
      assert is_list(items)
      assert hd(items)[:rate] == 150
    end
  end

  # =============================================
  # Moco.Account.InternalHourlyRates
  # =============================================

  describe "Moco.Account.InternalHourlyRates" do
    test "list/2 returns internal hourly rates" do
      {:ok, items, _pagination} = Moco.Account.InternalHourlyRates.list(client())
      assert is_list(items)
      assert hd(items)[:rate] == 80
    end

    test "update/2 updates internal hourly rates" do
      {:ok, body} = Moco.Account.InternalHourlyRates.update(client(), %{rates: []})
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Account.CustomProperties
  # =============================================

  describe "Moco.Account.CustomProperties" do
    test "list/2 returns custom properties" do
      {:ok, items, _pagination} = Moco.Account.CustomProperties.list(client())
      assert is_list(items)
      assert hd(items).name == "Priority"
    end

    test "get/2 returns a single custom property" do
      {:ok, item} = Moco.Account.CustomProperties.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a custom property" do
      {:ok, item} =
        Moco.Account.CustomProperties.create(client(), %{
          name: "Level",
          kind: "Select",
          entity: "Project"
        })

      assert item.id == 100
    end

    test "update/3 updates a custom property" do
      {:ok, item} = Moco.Account.CustomProperties.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a custom property" do
      {:ok, body} = Moco.Account.CustomProperties.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Account.TaskTemplates
  # =============================================

  describe "Moco.Account.TaskTemplates" do
    test "list/2 returns task templates" do
      {:ok, items, _pagination} = Moco.Account.TaskTemplates.list(client())
      assert is_list(items)
      assert hd(items).name == "Design"
    end

    test "get/2 returns a single task template" do
      {:ok, item} = Moco.Account.TaskTemplates.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a task template" do
      {:ok, item} = Moco.Account.TaskTemplates.create(client(), %{name: "Development"})
      assert item.id == 100
    end

    test "update/3 updates a task template" do
      {:ok, item} = Moco.Account.TaskTemplates.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a task template" do
      {:ok, body} = Moco.Account.TaskTemplates.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Account.ExpenseTemplates
  # =============================================

  describe "Moco.Account.ExpenseTemplates" do
    test "list/2 returns expense templates" do
      {:ok, items, _pagination} = Moco.Account.ExpenseTemplates.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single expense template" do
      {:ok, item} = Moco.Account.ExpenseTemplates.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates an expense template" do
      {:ok, item} = Moco.Account.ExpenseTemplates.create(client(), %{name: "Travel"})
      assert item.id == 100
    end

    test "update/3 updates an expense template" do
      {:ok, item} = Moco.Account.ExpenseTemplates.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes an expense template" do
      {:ok, body} = Moco.Account.ExpenseTemplates.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Account.CatalogServices
  # =============================================

  describe "Moco.Account.CatalogServices" do
    test "list/2 returns catalog services" do
      {:ok, items, _pagination} = Moco.Account.CatalogServices.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single catalog service" do
      {:ok, item} = Moco.Account.CatalogServices.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a catalog service" do
      {:ok, item} = Moco.Account.CatalogServices.create(client(), %{name: "Standard Consulting"})
      assert item.id == 100
    end

    test "update/3 updates a catalog service" do
      {:ok, item} = Moco.Account.CatalogServices.update(client(), 1, %{name: "Updated"})
      assert item.id == 1
    end

    test "delete/2 deletes a catalog service" do
      {:ok, body} = Moco.Account.CatalogServices.delete(client(), 1)
      assert body["message"] == "ok"
    end

    test "get_item/3 returns a single catalog service item" do
      {:ok, item} = Moco.Account.CatalogServices.get_item(client(), 1, 2)
      assert item.id == 2
    end

    test "create_item/3 creates a catalog service item" do
      {:ok, item} = Moco.Account.CatalogServices.create_item(client(), 1, %{title: "Hour"})
      assert item.id == 100
    end

    test "update_item/4 updates a catalog service item" do
      {:ok, item} = Moco.Account.CatalogServices.update_item(client(), 1, 2, %{title: "Updated"})
      assert item.id == 2
    end

    test "delete_item/3 deletes a catalog service item" do
      {:ok, body} = Moco.Account.CatalogServices.delete_item(client(), 1, 2)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Moco.Account.WebHooks
  # =============================================

  describe "Moco.Account.WebHooks" do
    test "list/2 returns webhooks" do
      {:ok, items, _pagination} = Moco.Account.WebHooks.list(client())
      assert is_list(items)
    end

    test "get/2 returns a single webhook" do
      {:ok, item} = Moco.Account.WebHooks.get(client(), 1)
      assert item.id == 1
    end

    test "create/2 creates a webhook" do
      {:ok, item} =
        Moco.Account.WebHooks.create(client(), %{
          target: "Activity",
          event: "create",
          hook: "https://example.com/hook"
        })

      assert item.id == 100
    end

    test "update/3 updates a webhook" do
      {:ok, item} =
        Moco.Account.WebHooks.update(client(), 1, %{hook: "https://example.com/updated"})

      assert item.id == 1
    end

    test "enable/2 enables a webhook" do
      {:ok, item} = Moco.Account.WebHooks.enable(client(), 1)
      assert item.id == 1
    end

    test "disable/2 disables a webhook" do
      {:ok, item} = Moco.Account.WebHooks.disable(client(), 1)
      assert item.id == 1
    end

    test "delete/2 deletes a webhook" do
      {:ok, body} = Moco.Account.WebHooks.delete(client(), 1)
      assert body["message"] == "ok"
    end
  end

  # =============================================
  # Pagination metadata on list responses
  # =============================================

  describe "Pagination metadata on responses" do
    test "list responses include pagination struct" do
      {:ok, _projects, pagination} = Moco.Projects.list(client())
      assert %Moco.Pagination{} = pagination
      assert pagination.page == 1
      assert pagination.per_page == 100
      assert pagination.total == 1
      assert pagination.next_page == nil
    end
  end

  # =============================================
  # Client impersonation header
  # =============================================

  describe "Client impersonation" do
    test "client with impersonate_user_id includes the option" do
      c =
        Moco.Client.new("test", "test-api-key",
          base_url: "/api/v1",
          plug: Moco.MockServer,
          impersonate_user_id: 42
        )

      assert Keyword.get(c.opts, :impersonate_user_id) == 42

      # Verify the client still works with the mock server
      {:ok, projects, _pagination} = Moco.Projects.list(c)
      assert is_list(projects)
    end
  end
end
