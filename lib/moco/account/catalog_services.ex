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
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single catalog service by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc "Creates a new catalog service with items."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end

  @doc "Updates a catalog service (items are managed separately)."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    Client.put(client, "#{@base_path}/#{id}", attrs)
  end

  @doc "Deletes a catalog service."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end

  # -- Nested Items --

  @doc "Gets a single item within a catalog service."
  @spec get_item(Client.t(), integer(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get_item(client, service_id, item_id) do
    Client.get(client, "#{@base_path}/#{service_id}/items/#{item_id}")
  end

  @doc "Creates a new item within a catalog service."
  @spec create_item(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create_item(client, service_id, attrs) do
    Client.post(client, "#{@base_path}/#{service_id}/items", attrs)
  end

  @doc "Updates an item within a catalog service."
  @spec update_item(Client.t(), integer(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update_item(client, service_id, item_id, attrs) do
    Client.put(client, "#{@base_path}/#{service_id}/items/#{item_id}", attrs)
  end

  @doc "Deletes an item from a catalog service."
  @spec delete_item(Client.t(), integer(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete_item(client, service_id, item_id) do
    Client.delete(client, "#{@base_path}/#{service_id}/items/#{item_id}")
  end
end
