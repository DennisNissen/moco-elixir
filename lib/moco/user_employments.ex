defmodule Moco.UserEmployments do
  @moduledoc """
  Operations on MOCO User Employments (Work Patterns).

  Employments define a user's work schedule pattern.

  ## Example

      {:ok, response} = Moco.UserEmployments.create(client, %{
        user_id: 42,
        pattern: %{
          am: [8, 8, 8, 8, 8, 0, 0],
          pm: [0, 0, 0, 0, 0, 0, 0]
        },
        from: "2024-01-01"
      })

  ## Filters for `list/2`

  - `:from` / `:to` — Date range
  - `:user_id` — Filter by user

  """

  alias Moco.Client

  @base_path "/users/employments"

  @doc "Lists user employments (paginated)."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single employment entry by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc "Creates a new employment entry. Required fields: `user_id`, `pattern`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end

  @doc "Updates an existing employment entry."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    Client.put(client, "#{@base_path}/#{id}", attrs)
  end

  @doc "Deletes an employment entry."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
