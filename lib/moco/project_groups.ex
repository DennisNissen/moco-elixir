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
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single project group by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end
end
