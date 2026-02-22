defmodule Moco.Users do
  @moduledoc """
  Operations on MOCO Users (Staff).

  ## Example

      {:ok, users, _pagination} = Moco.Users.list(client, include_archived: true)
      {:ok, user} = Moco.Users.create(client, %{
        firstname: "Jane",
        lastname: "Doe",
        email: "jane@example.com",
        unit_id: 1
      })

  ## Filters for `list/2`

  - `:include_archived` — Include archived/inactive users
  - `:tags` — Filter by tags

  """

  alias Moco.Client

  @base_path "/users"

  @doc "Lists users (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.User.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.User.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all users across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.User.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of users."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.User.from_map/1)
  end

  @doc "Gets a single user by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.User.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.User.from_map(response.body)}
    end
  end

  @doc """
  Creates a new user.

  Required fields: `firstname`, `lastname`, `email`, `unit_id`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.User.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.User.from_map(response.body)}
    end
  end

  @doc "Updates an existing user."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.User.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.User.from_map(response.body)}
    end
  end

  @doc "Deletes a user. Only possible if no hours have been billed."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end

  @doc """
  Gets a user's performance report for a given year.

  ## Example

      {:ok, report} = Moco.Users.performance_report(client, 42, year: 2024)

  """
  @spec performance_report(Client.t(), integer(), keyword()) ::
          {:ok, Moco.PerformanceReport.t()} | {:error, Moco.Error.t()}
  def performance_report(client, id, params \\ []) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}/performance_report", params) do
      {:ok, Moco.PerformanceReport.from_map(response.body)}
    end
  end
end
