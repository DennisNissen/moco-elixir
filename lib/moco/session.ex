defmodule Moco.Session do
  @moduledoc """
  Authentication and session management for the MOCO API.

  The session endpoint allows you to verify API key validity and obtain
  a user API key via email/password authentication.

  ## Verifying a Key

      {:ok, response} = Moco.Session.verify(client)
      # Returns %{id: 123, uuid: "..."} on success, or 401 error

  ## Obtaining an API Key

      {:ok, response} = Moco.Session.create(client, %{
        email: "user@example.com",
        password: "secret"
      })
      api_key = response.body[:api_key]

  """

  alias Moco.Client

  @base_path "/session"

  @doc """
  Verifies the current API key validity.

  Returns `{:ok, response}` with `%{id: ..., uuid: ...}` on success,
  or `{:error, %Moco.Error{status: 401}}` if the key is invalid.
  """
  @spec verify(Client.t()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def verify(client) do
    with {:ok, response} <- Client.get(client, @base_path) do
      {:ok, %{response | body: Moco.Schema.atomize_keys(response.body)}}
    end
  end

  @doc """
  Obtains a user API key via email and password.

  ## Parameters

  - `attrs` - Map with `:email` and `:password`

  ## Example

      {:ok, response} = Moco.Session.create(client, %{
        email: "user@example.com",
        password: "secret"
      })

  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, %{response | body: Moco.Schema.atomize_keys(response.body)}}
    end
  end
end
