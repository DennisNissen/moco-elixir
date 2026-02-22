defmodule Moco.Contacts do
  @moduledoc """
  Operations on MOCO Contacts (People).

  Contacts are people associated with companies.

  ## Example

      {:ok, contacts, _pagination} = Moco.Contacts.list(client, term: "Jane")
      {:ok, contact} = Moco.Contacts.create(client, %{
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
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Contact.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Contact.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all contacts across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Contact.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of contacts."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Contact.from_map/1)
  end

  @doc "Gets a single contact by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Contact.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Contact.from_map(response.body)}
    end
  end

  @doc """
  Creates a new contact.

  Required fields: `lastname`, `gender`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Contact.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Contact.from_map(response.body)}
    end
  end

  @doc "Updates an existing contact."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Contact.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Contact.from_map(response.body)}
    end
  end

  @doc "Deletes a contact."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
