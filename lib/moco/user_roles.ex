defmodule Moco.UserRoles do
  @moduledoc """
  Read-only operations on MOCO User Permission Roles.

  ## Example

      {:ok, response} = Moco.UserRoles.list(client)

  """

  alias Moco.Client

  @base_path "/users/roles"

  @doc "Lists all user permission roles."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, %{response | body: Moco.UserRole.from_list(response.body)}}
    end
  end
end
