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
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single export by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc "Creates a new export. Required fields: `invoice_ids`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end
end
