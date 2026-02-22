defmodule Moco.Tags do
  @moduledoc """
  Operations on MOCO Tags.

  Tags can be applied to various entity types.

  ## Contexts

  Company, Contact, Project, Deal, Purchase, Invoice, Offer, User

  ## Example

      {:ok, response} = Moco.Tags.create(client, %{
        name: "Priority",
        context: "Project"
      })

  ## Filters for `list/2`

  - `:context` — Filter by entity type

  """

  alias Moco.Client

  @base_path "/tags"

  @doc "Lists all tags."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Tag.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Tag.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single tag by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Tag.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Tag.from_map(response.body)}
    end
  end

  @doc "Creates a new tag. Required fields: `name`, `context`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Tag.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Tag.from_map(response.body)}
    end
  end

  @doc "Updates a tag (name and color only)."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Tag.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Tag.from_map(response.body)}
    end
  end

  @doc "Deletes a tag. Optionally merge into another tag via `merge_tag_id`."
  @spec delete(Client.t(), integer(), keyword()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id, params \\ []) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}", nil, params) do
      {:ok, response.body}
    end
  end
end
