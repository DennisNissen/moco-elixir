defmodule Moco.Units do
  @moduledoc """
  Operations on MOCO Units (Teams/Departments).

  Units are organizational groups that users belong to.

  ## Example

      {:ok, units, _pagination} = Moco.Units.list(client)
      {:ok, unit} = Moco.Units.create(client, %{name: "Engineering"})

  """

  alias Moco.Client

  @base_path "/units"

  @doc "Lists all units."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Unit.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Unit.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single unit by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Unit.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Unit.from_map(response.body)}
    end
  end

  @doc "Creates a new unit. Required fields: `name`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Unit.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Unit.from_map(response.body)}
    end
  end

  @doc "Updates an existing unit."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Unit.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Unit.from_map(response.body)}
    end
  end

  @doc "Deletes a unit. Only possible if no users are assigned."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
