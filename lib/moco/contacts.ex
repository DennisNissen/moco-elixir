defmodule Moco.Contacts do
  @moduledoc """
  Operations on MOCO Contacts (People).

  Contacts are people associated with companies.

  ## Example

      {:ok, response} = Moco.Contacts.list(client, term: "Jane")
      {:ok, response} = Moco.Contacts.create(client, %{
        firstname: "Jane",
        lastname: "Doe",
        gender: "F",
        company_id: 42
      })

  ## Filters for `list/2`

  - `:tags` — Filter by tags
  - `:term` — Full-text search
  - `:phone` — Search by phone number

  """

  alias Moco.Client

  @base_path "/contacts/people"

  @doc "Lists contacts (paginated)."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Fetches all contacts across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    Client.get_all(client, @base_path, params)
  end

  @doc "Returns a lazy `Stream` of contacts."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    Client.stream(client, @base_path, params)
  end

  @doc "Gets a single contact by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc """
  Creates a new contact.

  Required fields: `lastname`, `gender`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end

  @doc "Updates an existing contact."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    Client.put(client, "#{@base_path}/#{id}", attrs)
  end

  @doc "Deletes a contact."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
