defmodule Moco.PurchaseBookkeepingExports do
  @moduledoc """
  Operations on MOCO Purchase Bookkeeping Exports.

  ## Example

      {:ok, response} = Moco.PurchaseBookkeepingExports.create(client, %{
        purchase_ids: [1, 2, 3]
      })

  """

  alias Moco.Client

  @base_path "/purchases/bookkeeping_exports"

  @doc "Lists all purchase bookkeeping exports."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.PurchaseBookkeepingExport.t()], Moco.Pagination.t()}
          | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.PurchaseBookkeepingExport.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single export by ID."
  @spec get(Client.t(), integer()) ::
          {:ok, Moco.PurchaseBookkeepingExport.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.PurchaseBookkeepingExport.from_map(response.body)}
    end
  end

  @doc "Creates a new export. Required fields: `purchase_ids`."
  @spec create(Client.t(), map()) ::
          {:ok, Moco.PurchaseBookkeepingExport.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.PurchaseBookkeepingExport.from_map(response.body)}
    end
  end
end
