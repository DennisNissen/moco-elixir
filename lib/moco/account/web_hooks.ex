defmodule Moco.Account.WebHooks do
  @moduledoc """
  Operations on MOCO Account Web Hooks.

  Webhooks notify external systems of create/update/delete events on
  Activities, Companies, Contacts, Projects, Invoices, Offers, Deals, and Expenses.

  ## Example

      {:ok, response} = Moco.Account.WebHooks.create(client, %{
        target: "Activity",
        event: "create",
        hook: "https://example.com/webhooks/moco"
      })

  ## Targets

  Activity, Company, Contact, Project, Invoice, Offer, Deal, Expense

  ## Events

  `"create"`, `"update"`, `"delete"`

  """

  alias Moco.Client

  @base_path "/account/web_hooks"

  @doc "Lists all webhooks."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single webhook by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc "Creates a new webhook. Required fields: `target`, `event`, `hook`."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end

  @doc "Updates a webhook (hook URL only)."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    Client.put(client, "#{@base_path}/#{id}", attrs)
  end

  @doc "Enables a disabled webhook."
  @spec enable(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def enable(client, id) do
    Client.put(client, "#{@base_path}/#{id}/enable")
  end

  @doc "Disables a webhook."
  @spec disable(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def disable(client, id) do
    Client.put(client, "#{@base_path}/#{id}/disable")
  end

  @doc "Deletes a webhook."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
