defmodule Moco.Profile do
  @moduledoc """
  Retrieve the current user's profile from the MOCO API.

  Returns the profile of the authenticated user, or the impersonated user
  if the `X-IMPERSONATE-USER-ID` header is set.

  ## Example

      {:ok, profile} = Moco.Profile.get(client)
      profile.firstname  #=> "John"
      profile.lastname   #=> "Doe"

  """

  alias Moco.Client

  @base_path "/profile"

  @doc """
  Returns the current (or impersonated) user's profile.
  """
  @spec get(Client.t()) :: {:ok, Moco.User.t()} | {:error, Moco.Error.t()}
  def get(client) do
    with {:ok, response} <- Client.get(client, @base_path) do
      {:ok, Moco.User.from_map(response.body)}
    end
  end
end
