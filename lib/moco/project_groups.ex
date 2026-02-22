defmodule Moco.ProjectGroups do
  @moduledoc """
  Read-only operations on MOCO Project Groups.

  ## Example

      {:ok, response} = Moco.ProjectGroups.list(client, user_id: 1)

  ## Filters for `list/2`

  - `:user_id` — Filter by user
  - `:company_id` — Filter by company

  """

  alias Moco.Client

  @base_path "/projects/groups"

  @doc "Lists all project groups."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.ProjectGroup.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.ProjectGroup.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single project group by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.ProjectGroup.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.ProjectGroup.from_map(response.body)}
    end
  end
end
