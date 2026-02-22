defmodule Moco.Activities do
  @moduledoc """
  Operations on MOCO Activities (Time Entries).

  Activities represent tracked time entries. They are scoped to the authenticated
  user unless impersonation is used.

  ## Tracking Time

      {:ok, activity} = Moco.Activities.create(client, %{
        date: "2024-01-15",
        project_id: 42,
        task_id: 10,
        hours: 2.5,
        description: "Working on feature X"
      })

  ## Timer

      {:ok, _activity} = Moco.Activities.start_timer(client, activity_id)
      {:ok, _activity} = Moco.Activities.stop_timer(client, activity_id)

  ## Filters for `list/2`

  - `:from` / `:to` — Date range (required for non-admin users)
  - `:user_id` — Filter by user
  - `:project_id` — Filter by project
  - `:task_id` — Filter by task
  - `:company_id` — Filter by company
  - `:billable` — Filter billable entries only
  - `:billed` — Filter billed entries only
  - `:term` — Full-text search

  """

  alias Moco.Client

  @base_path "/activities"

  @doc "Lists activities (paginated). See module docs for available filters."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Activity.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Activity.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all activities across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Activity.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of activities across all pages."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Activity.from_map/1)
  end

  @doc "Gets a single activity by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Activity.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Activity.from_map(response.body)}
    end
  end

  @doc """
  Creates a new activity (time entry).

  Required fields: `date`, `project_id`, `task_id`.
  Optional: `hours`, `description`, `billable`, `tag`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Activity.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Activity.from_map(response.body)}
    end
  end

  @doc """
  Creates multiple activities at once.

  Accepts a `%{bulk_data: [%{...}, ...]}` map.
  """
  @spec bulk_create(Client.t(), map()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def bulk_create(client, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/bulk", attrs) do
      {:ok, response.body}
    end
  end

  @doc "Updates an existing activity."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Activity.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Activity.from_map(response.body)}
    end
  end

  @doc "Deletes an activity. Only possible if it hasn't been billed or locked."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end

  @doc """
  Starts the timer on an activity. The activity must be for today.
  """
  @spec start_timer(Client.t(), integer()) ::
          {:ok, Moco.Activity.t()} | {:error, Moco.Error.t()}
  def start_timer(client, id) do
    with {:ok, response} <- Client.patch(client, "#{@base_path}/#{id}/start_timer") do
      {:ok, Moco.Activity.from_map(response.body)}
    end
  end

  @doc "Stops the timer on an activity."
  @spec stop_timer(Client.t(), integer()) :: {:ok, Moco.Activity.t()} | {:error, Moco.Error.t()}
  def stop_timer(client, id) do
    with {:ok, response} <- Client.patch(client, "#{@base_path}/#{id}/stop_timer") do
      {:ok, Moco.Activity.from_map(response.body)}
    end
  end

  @doc """
  Marks activities as "already billed" (disregard).

  Required fields: `activity_ids`, `reason`, `company_id`.
  """
  @spec disregard(Client.t(), map()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def disregard(client, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/disregard", attrs) do
      {:ok, response.body}
    end
  end
end
