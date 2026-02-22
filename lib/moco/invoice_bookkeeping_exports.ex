defmodule Moco.InvoiceBookkeepingExports do
  @moduledoc """
  Operations on MOCO Invoice Bookkeeping Exports.

  ## Example

      {:ok, response} = Moco.InvoiceBookkeepingExports.create(client, %{
        invoice_ids: [1, 2, 3]
      })

  """

  alias Moco.Client

  @base_path "/invoices/bookkeeping_exports"

  @doc "Lists all invoice bookkeeping exports."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.InvoiceBookkeepingExport.t()], Moco.Pagination.t()}
          | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.InvoiceBookkeepingExport.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single export by ID."
  @spec get(Client.t(), integer()) ::
          {:ok, Moco.InvoiceBookkeepingExport.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.InvoiceBookkeepingExport.from_map(response.body)}
    end
  end

  @doc "Creates a new export. Required fields: `invoice_ids`."
  @spec create(Client.t(), map()) ::
          {:ok, Moco.InvoiceBookkeepingExport.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.InvoiceBookkeepingExport.from_map(response.body)}
    end
  end
end
