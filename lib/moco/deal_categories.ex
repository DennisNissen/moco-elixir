defmodule Moco.DealCategories do
  @moduledoc """
  Operations on MOCO Deal Categories.

  ## Example

      {:ok, response} = Moco.DealCategories.list(client)
      {:ok, response} = Moco.DealCategories.create(client, %{
        name: "Inbound Lead",
        probability: 50
      })

  """

  alias Moco.Client

  @base_path "/deal_categories"

  @doc "Lists all deal categories."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.DealCategory.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.DealCategory.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single deal category by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.DealCategory.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.DealCategory.from_map(response.body)}
    end
  end

  @doc "Creates a new deal category. Required fields: `name`, `probability`."
  @spec create(Client.t(), map()) :: {:ok, Moco.DealCategory.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.DealCategory.from_map(response.body)}
    end
  end

  @doc "Updates an existing deal category."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.DealCategory.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.DealCategory.from_map(response.body)}
    end
  end

  @doc "Deletes a deal category. Fails if it's currently in use."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
