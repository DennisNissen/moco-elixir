defmodule Moco.Account.ExpenseTemplates do
  @moduledoc """
  Operations on MOCO Account Expense Templates.

  Expense templates define reusable expense definitions.

  ## Example

      {:ok, response} = Moco.Account.ExpenseTemplates.list(client)

  """

  alias Moco.Client

  @base_path "/account/expense_templates"

  @doc "Lists all expense templates."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single expense template by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc "Creates a new expense template."
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end

  @doc "Updates an existing expense template."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    Client.put(client, "#{@base_path}/#{id}", attrs)
  end

  @doc "Deletes an expense template."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
