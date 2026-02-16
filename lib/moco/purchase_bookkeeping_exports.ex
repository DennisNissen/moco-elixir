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
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single export by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc "Creates a new export. Required fields: `purchase_ids`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end
end
