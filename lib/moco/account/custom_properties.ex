defmodule Moco.Account.CustomProperties do
  @moduledoc """
  Operations on MOCO Account Custom Properties.

  Custom properties add custom fields to entities. Property kinds: `String`,
  `Textarea`, `Link`, `Boolean`, `Select`, `MultiSelect`, `Date`.

  ## Example

      {:ok, response} = Moco.Account.CustomProperties.create(client, %{
        name: "Priority Level",
        kind: "Select",
        entity: "Project"
      })

  ## Filters for `list/2`

  - `:entity` — Filter by entity type

  """

  alias Moco.Client

  @base_path "/account/custom_properties"

  @doc "Lists all custom properties."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Account.CustomProperty.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Account.CustomProperty.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single custom property by ID."
  @spec get(Client.t(), integer()) ::
          {:ok, Moco.Account.CustomProperty.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Account.CustomProperty.from_map(response.body)}
    end
  end

  @doc "Creates a new custom property. Required fields: `name`, `kind`, `entity`."
  @spec create(Client.t(), map()) ::
          {:ok, Moco.Account.CustomProperty.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Account.CustomProperty.from_map(response.body)}
    end
  end

  @doc "Updates a custom property. Note: `kind` and `entity` are immutable."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Account.CustomProperty.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.patch(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Account.CustomProperty.from_map(response.body)}
    end
  end

  @doc "Deletes a custom property."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
