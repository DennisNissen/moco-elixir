defmodule Moco.UserRoles do
  @moduledoc """
  Read-only operations on MOCO User Permission Roles.

  ## Example

      {:ok, response} = Moco.UserRoles.list(client)

  """

  alias Moco.Client

  @base_path "/users/roles"

  @doc "Lists all user permission roles."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.UserRole.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.UserRole.from_list(response.body), response.pagination}
    end
  end
end
