defmodule Moco.Schedules do
  @moduledoc """
  Operations on MOCO Schedules (Absences).

  Absence codes:
  - `1` — Unplannable
  - `2` — Public holiday
  - `3` — Sick day
  - `4` — Holiday/vacation
  - `5` — Absence

  ## Example

      {:ok, response} = Moco.Schedules.create(client, %{
        date: "2024-01-15",
        absence_code: 4
      })

  ## Filters for `list/2`

  - `:from` / `:to` — Date range
  - `:user_id` — Filter by user
  - `:absence_code` — Filter by absence type

  """

  alias Moco.Client

  @base_path "/schedules"

  @doc "Lists schedules (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Schedule.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Schedule.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all schedules across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Schedule.from_list(items)}
    end
  end

  @doc "Gets a single schedule entry by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Schedule.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Schedule.from_map(response.body)}
    end
  end

  @doc "Creates a new schedule entry. Required fields: `date`, `absence_code`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Schedule.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Schedule.from_map(response.body)}
    end
  end

  @doc "Updates an existing schedule entry."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Schedule.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Schedule.from_map(response.body)}
    end
  end

  @doc "Deletes a schedule entry."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
