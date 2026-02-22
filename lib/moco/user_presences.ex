defmodule Moco.UserPresences do
  @moduledoc """
  Operations on MOCO User Presences (Work Time Clock).

  Presences track when users clock in and out.

  ## Example

      {:ok, response} = Moco.UserPresences.create(client, %{
        date: "2024-01-15",
        from: "09:00",
        to: "17:30"
      })

      # RFID-style clock in/out toggle
      {:ok, _} = Moco.UserPresences.touch(client)

  ## Filters for `list/2`

  - `:from` / `:to` — Date range
  - `:user_id` — Filter by user
  - `:is_home_office` — Filter home office entries

  """

  alias Moco.Client

  @base_path "/users/presences"

  @doc "Lists user presences (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.UserPresence.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.UserPresence.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single presence entry by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.UserPresence.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.UserPresence.from_map(response.body)}
    end
  end

  @doc """
  Creates a new presence entry. Scoped to the authenticated user.

  Required fields: `date`, `from`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.UserPresence.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.UserPresence.from_map(response.body)}
    end
  end

  @doc """
  Clock in/out toggle (RFID-style).

  If the user is not clocked in, this creates a new presence.
  If already clocked in, this sets the `to` time.
  """
  @spec touch(Client.t(), map()) :: {:ok, Moco.UserPresence.t()} | {:error, Moco.Error.t()}
  def touch(client, attrs \\ %{}) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/touch", attrs) do
      {:ok, Moco.UserPresence.from_map(response.body)}
    end
  end

  @doc "Updates an existing presence entry."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.UserPresence.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.UserPresence.from_map(response.body)}
    end
  end

  @doc "Deletes a presence entry."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
