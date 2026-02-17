defmodule Moco.UserHolidays do
  @moduledoc """
  Operations on MOCO User Holidays (Vacation Entitlements).

  ## Example

      {:ok, response} = Moco.UserHolidays.create(client, %{
        year: 2024,
        title: "Annual Leave",
        days: 25,
        user_id: 42
      })

  ## Filters for `list/2`

  - `:year` — Filter by year
  - `:user_id` — Filter by user

  """

  alias Moco.Client

  @base_path "/users/holidays"

  @doc "Lists user holidays (paginated)."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, %{response | body: Moco.UserHoliday.from_list(response.body)}}
    end
  end

  @doc "Gets a single holiday entry by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, %{response | body: Moco.UserHoliday.from_map(response.body)}}
    end
  end

  @doc "Creates a new holiday entry. Required fields: `year`, `title`, `days`, `user_id`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, %{response | body: Moco.UserHoliday.from_map(response.body)}}
    end
  end

  @doc "Updates an existing holiday entry."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, %{response | body: Moco.UserHoliday.from_map(response.body)}}
    end
  end

  @doc "Deletes a holiday entry."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
