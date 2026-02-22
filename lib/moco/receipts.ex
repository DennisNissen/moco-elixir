defmodule Moco.Receipts do
  @moduledoc """
  Operations on MOCO Receipts (Expense Receipts).

  ## Example

      {:ok, response} = Moco.Receipts.create(client, %{
        date: "2024-01-15",
        title: "Business Lunch",
        currency: "EUR",
        items: [
          %{vat_code_id: 1, gross_total: 45.50}
        ]
      })

  ## Filters for `list/2`

  - `:from` / `:to` — Date range
  - `:project_id` — Filter by project
  - `:user_id` — Filter by user
  - `:purchase_category_id` — Filter by purchase category

  """

  alias Moco.Client

  @base_path "/receipts"

  @doc "Lists receipts (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Receipt.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Receipt.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single receipt by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Receipt.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Receipt.from_map(response.body)}
    end
  end

  @doc """
  Creates a new receipt.

  Required fields: `date`, `title`, `currency`, `items` (each with `vat_code_id` and `gross_total`).
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Receipt.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Receipt.from_map(response.body)}
    end
  end

  @doc "Updates an existing receipt. Note: items are fully replaced."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Receipt.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.patch(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Receipt.from_map(response.body)}
    end
  end

  @doc "Deletes a receipt. Only possible before a refund request."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
