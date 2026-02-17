defmodule Moco.Companies do
  @moduledoc """
  Operations on MOCO Companies.

  Companies can be of type `"customer"`, `"supplier"`, or `"organization"`.

  ## Example

      {:ok, response} = Moco.Companies.list(client, type: "customer")
      {:ok, response} = Moco.Companies.create(client, %{
        name: "Acme Corp",
        type: "customer",
        currency: "EUR"
      })

  ## Filters for `list/2`

  - `:include_archived` — Include archived companies
  - `:type` — `"customer"`, `"supplier"`, or `"organization"`
  - `:tags` — Filter by tags
  - `:identifier` — Filter by company identifier
  - `:term` — Full-text search

  """

  alias Moco.Client

  @base_path "/companies"

  @doc "Lists companies (paginated)."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, %{response | body: Moco.Company.from_list(response.body)}}
    end
  end

  @doc "Fetches all companies across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Company.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of companies."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Company.from_map/1)
  end

  @doc "Gets a single company by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, %{response | body: Moco.Company.from_map(response.body)}}
    end
  end

  @doc """
  Creates a new company.

  Required fields: `name`, `type`. Customers also require `currency`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, %{response | body: Moco.Company.from_map(response.body)}}
    end
  end

  @doc "Updates an existing company."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, %{response | body: Moco.Company.from_map(response.body)}}
    end
  end

  @doc "Deletes a company."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end

  @doc "Archives a company."
  @spec archive(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def archive(client, id) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/archive") do
      {:ok, %{response | body: Moco.Company.from_map(response.body)}}
    end
  end

  @doc "Unarchives a company."
  @spec unarchive(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def unarchive(client, id) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/unarchive") do
      {:ok, %{response | body: Moco.Company.from_map(response.body)}}
    end
  end
end
