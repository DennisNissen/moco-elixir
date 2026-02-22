defmodule Moco.Purchases do
  @moduledoc """
  Operations on MOCO Purchases (Expenses/Bills).

  ## Example

      {:ok, response} = Moco.Purchases.create(client, %{
        date: "2024-01-15",
        currency: "EUR",
        payment_method: "bank_transfer",
        items: [
          %{title: "Office Supplies", total: 299.99, tax_included: true}
        ]
      })

  ## Filters for `list/2`

  - `:category_id` — Purchase category
  - `:term` — Full-text search
  - `:company_id` — Filter by supplier
  - `:status` — `"pending"` or `"archived"`
  - `:tags` — Filter by tags
  - `:date_from` / `:date_to` — Date range
  - `:payment_method` — Payment method used

  """

  alias Moco.Client

  @base_path "/purchases"

  @doc "Lists purchases (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Purchase.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Purchase.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all purchases across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Purchase.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of purchases."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Purchase.from_map/1)
  end

  @doc "Gets a single purchase by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Purchase.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Purchase.from_map(response.body)}
    end
  end

  @doc """
  Creates a new purchase.

  Required fields: `date`, `currency`, `payment_method`, `items`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Purchase.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Purchase.from_map(response.body)}
    end
  end

  @doc "Updates an existing purchase. Note: items are NOT updatable."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Purchase.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Purchase.from_map(response.body)}
    end
  end

  @doc "Assigns a purchase item to a project expense."
  @spec assign_to_project(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def assign_to_project(client, id, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/#{id}/assign_to_project", attrs) do
      {:ok, response.body}
    end
  end

  @doc "Updates the status of a purchase (`pending` or `archived`)."
  @spec update_status(Client.t(), integer(), map()) ::
          {:ok, Moco.Purchase.t()} | {:error, Moco.Error.t()}
  def update_status(client, id, attrs) do
    with {:ok, response} <- Client.patch(client, "#{@base_path}/#{id}/update_status", attrs) do
      {:ok, Moco.Purchase.from_map(response.body)}
    end
  end

  @doc """
  Uploads a document to a purchase (multipart/form-data).

  Note: This is the only endpoint that uses multipart upload rather than JSON.
  Pass `file_path` with the local file path or `file_content` with base64 data.
  """
  @spec store_document(Client.t(), integer(), map()) ::
          {:ok, Moco.Purchase.t()} | {:error, Moco.Error.t()}
  def store_document(client, id, attrs) do
    with {:ok, response} <- Client.patch(client, "#{@base_path}/#{id}/store_document", attrs) do
      {:ok, Moco.Purchase.from_map(response.body)}
    end
  end

  @doc "Deletes a purchase. Only possible if pending and has no payments."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
