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
    Client.get(client, @base_path, params)
  end
end
