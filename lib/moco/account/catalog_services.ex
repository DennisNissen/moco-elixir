defmodule Moco.Account.CatalogServices do
  @moduledoc """
  Operations on MOCO Account Catalog Services.

  Catalog services are predefined service definitions with nested items
  that can be used in invoices and offers.

  ## Example

      {:ok, response} = Moco.Account.CatalogServices.create(client, %{
        name: "Standard Consulting",
        items: [
          %{title: "Hour", unit: "h", unit_price: 150.00}
        ]
      })

  """

  alias Moco.Client

  @base_path "/account/catalog_services"

  @doc "Lists all catalog services."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Account.CatalogService.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Account.CatalogService.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single catalog service by ID."
  @spec get(Client.t(), integer()) ::
          {:ok, Moco.Account.CatalogService.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Account.CatalogService.from_map(response.body)}
    end
  end

  @doc "Creates a new catalog service with items."
  @spec create(Client.t(), map()) ::
          {:ok, Moco.Account.CatalogService.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Account.CatalogService.from_map(response.body)}
    end
  end

  @doc "Updates a catalog service (items are managed separately)."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Account.CatalogService.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Account.CatalogService.from_map(response.body)}
    end
  end

  @doc "Deletes a catalog service."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end

  # -- Nested Items --

  @doc "Gets a single item within a catalog service."
  @spec get_item(Client.t(), integer(), integer()) ::
          {:ok, Moco.Account.CatalogService.t()} | {:error, Moco.Error.t()}
  def get_item(client, service_id, item_id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{service_id}/items/#{item_id}") do
      {:ok, Moco.Account.CatalogService.from_map(response.body)}
    end
  end

  @doc "Creates a new item within a catalog service."
  @spec create_item(Client.t(), integer(), map()) ::
          {:ok, Moco.Account.CatalogService.t()} | {:error, Moco.Error.t()}
  def create_item(client, service_id, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/#{service_id}/items", attrs) do
      {:ok, Moco.Account.CatalogService.from_map(response.body)}
    end
  end

  @doc "Updates an item within a catalog service."
  @spec update_item(Client.t(), integer(), integer(), map()) ::
          {:ok, Moco.Account.CatalogService.t()} | {:error, Moco.Error.t()}
  def update_item(client, service_id, item_id, attrs) do
    with {:ok, response} <-
           Client.put(client, "#{@base_path}/#{service_id}/items/#{item_id}", attrs) do
      {:ok, Moco.Account.CatalogService.from_map(response.body)}
    end
  end

  @doc "Deletes an item from a catalog service."
  @spec delete_item(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete_item(client, service_id, item_id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{service_id}/items/#{item_id}") do
      {:ok, response.body}
    end
  end
end
