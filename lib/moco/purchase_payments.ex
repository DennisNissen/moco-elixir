defmodule Moco.PurchasePayments do
  @moduledoc """
  Operations on MOCO Purchase Payments.

  ## Example

      {:ok, response} = Moco.PurchasePayments.create(client, %{
        purchase_id: 42,
        date: "2024-02-01",
        total: 299.99
      })

  ## Filters for `list/2`

  - `:purchase_id` — Filter by purchase
  - `:date_from` / `:date_to` — Date range

  """

  alias Moco.Client

  @base_path "/purchases/payments"

  @doc "Lists purchase payments (paginated)."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, %{response | body: Moco.PurchasePayment.from_list(response.body)}}
    end
  end

  @doc "Gets a single purchase payment by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, %{response | body: Moco.PurchasePayment.from_map(response.body)}}
    end
  end

  @doc "Creates a new purchase payment. Required fields: `date`, `total`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, %{response | body: Moco.PurchasePayment.from_map(response.body)}}
    end
  end

  @doc "Creates multiple purchase payments at once."
  @spec bulk_create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def bulk_create(client, attrs) do
    Client.post(client, "#{@base_path}/bulk", attrs)
  end

  @doc "Updates an existing purchase payment."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, %{response | body: Moco.PurchasePayment.from_map(response.body)}}
    end
  end

  @doc "Deletes a purchase payment."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
