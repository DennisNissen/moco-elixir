defmodule Moco.Projects do
  @moduledoc """
  Operations on MOCO Projects.

  Projects are the central resource in MOCO. They belong to a customer (company)
  and contain tasks, contracts, expenses, and time entries.

  ## Listing Projects

      {:ok, projects, _pagination} = Moco.Projects.list(client, include_archived: true)
      {:ok, all} = Moco.Projects.list_all(client, leader_id: 5)

  ## Creating a Project

      {:ok, project} = Moco.Projects.create(client, %{
        name: "Website Redesign",
        currency: "EUR",
        start_date: "2024-01-01",
        finish_date: "2024-06-30",
        fixed_price: false,
        retainer: false,
        leader_id: 1,
        customer_id: 42
      })

  ## Filters for `list/2`

  - `:include_archived` — Include archived projects
  - `:include_company` — Include company in response
  - `:leader_id` — Filter by project leader
  - `:company_id` — Filter by customer company
  - `:created_from` / `:created_to` — Filter by creation date
  - `:updated_after` — Only projects updated after timestamp
  - `:tags` — Filter by tags
  - `:identifier` — Filter by project identifier
  - `:retainer` — Filter retainer projects only

  """

  alias Moco.Client

  @base_path "/projects"

  @doc "Lists projects (paginated). See module docs for available filters."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Project.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Project.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all projects across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Project.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of projects across all pages."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Project.from_map/1)
  end

  @doc "Lists projects assigned to the authenticated user."
  @spec assigned(Client.t(), keyword()) ::
          {:ok, [Moco.Project.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def assigned(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/assigned", params) do
      {:ok, Moco.Project.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single project by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Project.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Project.from_map(response.body)}
    end
  end

  @doc """
  Creates a new project.

  Required fields: `name`, `currency`, `start_date`, `finish_date`,
  `fixed_price`, `retainer`, `leader_id`, `customer_id`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Project.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Project.from_map(response.body)}
    end
  end

  @doc "Updates an existing project."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Project.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Project.from_map(response.body)}
    end
  end

  @doc "Deletes a project. Only possible if it has no activities, invoices, offers, or expenses."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end

  @doc "Archives a project."
  @spec archive(Client.t(), integer()) :: {:ok, Moco.Project.t()} | {:error, Moco.Error.t()}
  def archive(client, id) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/archive") do
      {:ok, Moco.Project.from_map(response.body)}
    end
  end

  @doc "Unarchives a project."
  @spec unarchive(Client.t(), integer()) :: {:ok, Moco.Project.t()} | {:error, Moco.Error.t()}
  def unarchive(client, id) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/unarchive") do
      {:ok, Moco.Project.from_map(response.body)}
    end
  end

  @doc "Gets the project's business report."
  @spec report(Client.t(), integer()) :: {:ok, Moco.ProjectReport.t()} | {:error, Moco.Error.t()}
  def report(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}/report") do
      {:ok, Moco.ProjectReport.from_map(response.body)}
    end
  end

  @doc "Enables report sharing for a project. Returns a public URL."
  @spec share(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def share(client, id) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/share") do
      {:ok, response.body}
    end
  end

  @doc "Disables report sharing for a project."
  @spec disable_share(Client.t(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def disable_share(client, id) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/disable_share") do
      {:ok, response.body}
    end
  end

  @doc "Assigns a project to a project group."
  @spec assign_project_group(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def assign_project_group(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/assign_project_group", attrs) do
      {:ok, response.body}
    end
  end

  @doc "Unassigns a project from its project group."
  @spec unassign_project_group(Client.t(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def unassign_project_group(client, id) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/unassign_project_group") do
      {:ok, response.body}
    end
  end
end
