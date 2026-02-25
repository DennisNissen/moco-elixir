defmodule Moco.PlanningEntries do
  @moduledoc """
  Operations on MOCO Planning Entries.

  Planning entries represent planned work assignments for users on projects or deals.

  ## Example

      {:ok, response} = Moco.PlanningEntries.create(client, %{
        project_id: 42,
        user_id: 1,
        starts_on: "2024-01-15",
        ends_on: "2024-01-19",
        hours_per_day: 4.0
      })

  ## Filters for `list/2`

  - `:period` — Time period filter
  - `:user_id` — Filter by user
  - `:project_id` — Filter by project
  - `:deal_id` — Filter by deal

  """

  alias Moco.Client

  @base_path "/planning_entries"

  @doc "Lists planning entries (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.PlanningEntry.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.PlanningEntry.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all planning entries across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.PlanningEntry.from_list(items)}
    end
  end

  @doc "Gets a single planning entry by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.PlanningEntry.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.PlanningEntry.from_map(response.body)}
    end
  end

  @doc """
  Creates a new planning entry.

  Required fields: `project_id` or `deal_id`, `starts_on`, `ends_on`, `hours_per_day`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.PlanningEntry.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.PlanningEntry.from_map(response.body)}
    end
  end

  @doc "Updates an existing planning entry."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.PlanningEntry.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.PlanningEntry.from_map(response.body)}
    end
  end

  @doc "Deletes a planning entry."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
