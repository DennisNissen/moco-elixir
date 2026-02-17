defmodule Moco.Profile do
  @moduledoc """
  Retrieve the current user's profile from the MOCO API.

  Returns the profile of the authenticated user, or the impersonated user
  if the `X-IMPERSONATE-USER-ID` header is set.

  ## Example

      {:ok, response} = Moco.Profile.get(client)
      response.body.firstname  #=> "John"
      response.body.lastname   #=> "Doe"

  """

  alias Moco.Client

  @base_path "/profile"

  @doc """
  Returns the current (or impersonated) user's profile.
  """
  @spec get(Client.t()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client) do
    with {:ok, response} <- Client.get(client, @base_path) do
      {:ok, %{response | body: Moco.User.from_map(response.body)}}
    end
  end
end
