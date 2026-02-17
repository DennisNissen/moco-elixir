defmodule Moco.Taggings do
  @moduledoc """
  Operations on MOCO Taggings (Tag Associations).

  Manages the association between tags and entities.

  ## Entity Types

  `"companies"`, `"contacts"`, `"projects"`, `"deals"`, `"purchases"`,
  `"invoices"`, `"offers"`, `"users"`

  ## Example

      # List tags on a project
      {:ok, response} = Moco.Taggings.list(client, "projects", 42)

      # Add tags (merge with existing)
      {:ok, _} = Moco.Taggings.add(client, "projects", 42, %{tags: ["urgent", "priority"]})

      # Replace all tags
      {:ok, _} = Moco.Taggings.replace(client, "projects", 42, %{tags: ["v2"]})

      # Remove specific tags
      {:ok, _} = Moco.Taggings.remove(client, "projects", 42, %{tags: ["urgent"]})

  """

  alias Moco.Client

  defp base_path(entity, entity_id), do: "/taggings/#{entity}/#{entity_id}"

  @doc "Lists tags on an entity."
  @spec list(Client.t(), String.t(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def list(client, entity, entity_id) do
    with {:ok, response} <- Client.get(client, base_path(entity, entity_id)) do
      {:ok, response.body}
    end
  end

  @doc "Adds tags to an entity (merges with existing tags)."
  @spec add(Client.t(), String.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def add(client, entity, entity_id, attrs) do
    with {:ok, response} <- Client.patch(client, base_path(entity, entity_id), attrs) do
      {:ok, response.body}
    end
  end

  @doc "Replaces all tags on an entity."
  @spec replace(Client.t(), String.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def replace(client, entity, entity_id, attrs) do
    with {:ok, response} <- Client.put(client, base_path(entity, entity_id), attrs) do
      {:ok, response.body}
    end
  end

  @doc "Removes specific tags from an entity."
  @spec remove(Client.t(), String.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def remove(client, entity, entity_id, attrs) do
    with {:ok, response} <- Client.delete(client, base_path(entity, entity_id), attrs) do
      {:ok, response.body}
    end
  end
end
