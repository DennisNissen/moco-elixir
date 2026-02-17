defmodule Moco.InvoicePayments do
  @moduledoc """
  Operations on MOCO Invoice Payments.

  ## Example

      {:ok, response} = Moco.InvoicePayments.create(client, %{
        invoice_id: 42,
        date: "2024-02-01",
        paid_total: 1500.00
      })

  ## Filters for `list/2`

  - `:invoice_id` — Filter by invoice
  - `:date_from` / `:date_to` — Date range

  """

  alias Moco.Client

  @base_path "/invoices/payments"

  @doc "Lists invoice payments (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.InvoicePayment.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.InvoicePayment.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single invoice payment by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.InvoicePayment.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.InvoicePayment.from_map(response.body)}
    end
  end

  @doc "Creates a new invoice payment. Required fields: `date`, `paid_total`."
  @spec create(Client.t(), map()) :: {:ok, Moco.InvoicePayment.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.InvoicePayment.from_map(response.body)}
    end
  end

  @doc "Creates multiple invoice payments at once."
  @spec bulk_create(Client.t(), map()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def bulk_create(client, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/bulk", attrs) do
      {:ok, response.body}
    end
  end

  @doc "Updates an existing invoice payment."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.InvoicePayment.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.InvoicePayment.from_map(response.body)}
    end
  end

  @doc "Deletes an invoice payment."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
