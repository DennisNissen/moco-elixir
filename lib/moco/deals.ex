defmodule Moco.Deals do
  @moduledoc """
  Operations on MOCO Deals (Leads/Opportunities).

  Deal statuses: `"potential"`, `"pending"`, `"won"`, `"lost"`, `"dropped"`.

  ## Example

      {:ok, response} = Moco.Deals.create(client, %{
        name: "Website Redesign",
        currency: "EUR",
        money: 50000,
        reminder_date: "2024-02-01",
        user_id: 1,
        deal_category_id: 3
      })

  ## Filters for `list/2`

  - `:status` — Deal status
  - `:tags` — Filter by tags
  - `:closed_from` / `:closed_to` — Closed date range
  - `:company_id` — Filter by company

  """

  alias Moco.Client

  @base_path "/deals"

  @doc "Lists deals (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Deal.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Deal.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all deals across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Deal.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of deals."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Deal.from_map/1)
  end

  @doc "Gets a single deal by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Deal.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Deal.from_map(response.body)}
    end
  end

  @doc """
  Creates a new deal.

  Required fields: `name`, `currency`, `money`, `reminder_date`, `user_id`, `deal_category_id`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Deal.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Deal.from_map(response.body)}
    end
  end

  @doc "Updates an existing deal."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Deal.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Deal.from_map(response.body)}
    end
  end

  @doc "Deletes a deal."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
