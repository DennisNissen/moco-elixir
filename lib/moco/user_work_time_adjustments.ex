defmodule Moco.UserWorkTimeAdjustments do
  @moduledoc """
  Operations on MOCO User Work Time Adjustments.

  Work time adjustments allow manual corrections to tracked work hours.

  ## Example

      {:ok, response} = Moco.UserWorkTimeAdjustments.create(client, %{
        user_id: 42,
        description: "Overtime compensation",
        date: "2024-01-15",
        hours: -8.0
      })

  ## Filters for `list/2`

  - `:from` / `:to` — Date range
  - `:user_id` — Filter by user

  """

  alias Moco.Client

  @base_path "/users/work_time_adjustments"

  @doc "Lists work time adjustments (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.UserWorkTimeAdjustment.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.UserWorkTimeAdjustment.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single work time adjustment by ID."
  @spec get(Client.t(), integer()) ::
          {:ok, Moco.UserWorkTimeAdjustment.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.UserWorkTimeAdjustment.from_map(response.body)}
    end
  end

  @doc """
  Creates a new work time adjustment.

  Required fields: `user_id`, `description`, `date`, `hours`.
  """
  @spec create(Client.t(), map()) ::
          {:ok, Moco.UserWorkTimeAdjustment.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.UserWorkTimeAdjustment.from_map(response.body)}
    end
  end

  @doc "Updates an existing work time adjustment."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.UserWorkTimeAdjustment.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.UserWorkTimeAdjustment.from_map(response.body)}
    end
  end

  @doc "Deletes a work time adjustment."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
