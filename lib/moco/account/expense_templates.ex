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
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Account.ExpenseTemplate.t()], Moco.Pagination.t()}
          | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Account.ExpenseTemplate.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single expense template by ID."
  @spec get(Client.t(), integer()) ::
          {:ok, Moco.Account.ExpenseTemplate.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Account.ExpenseTemplate.from_map(response.body)}
    end
  end

  @doc "Creates a new expense template."
  @spec create(Client.t(), map()) ::
          {:ok, Moco.Account.ExpenseTemplate.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Account.ExpenseTemplate.from_map(response.body)}
    end
  end

  @doc "Updates an existing expense template."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Account.ExpenseTemplate.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Account.ExpenseTemplate.from_map(response.body)}
    end
  end

  @doc "Deletes an expense template."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
