defmodule Moco.ProjectRecurringExpenses do
  @moduledoc """
  Operations on MOCO Project Recurring Expenses.

  Recurring expenses are automatically created at regular intervals.

  ## Example

      {:ok, response} = Moco.ProjectRecurringExpenses.create(client, 42, %{
        start_date: "2024-01-01",
        period: "monthly",
        title: "Hosting",
        quantity: 1,
        unit: "flat",
        unit_price: 99.00,
        unit_cost: 50.00
      })

  """

  alias Moco.Client

  defp base_path(project_id), do: "/projects/#{project_id}/recurring_expenses"

  @doc "Lists all recurring expenses (across all projects)."
  @spec list_all_projects(Client.t(), keyword()) ::
          {:ok, [Moco.ProjectRecurringExpense.t()], Moco.Pagination.t()}
          | {:error, Moco.Error.t()}
  def list_all_projects(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "/recurring_expenses", params) do
      {:ok, Moco.ProjectRecurringExpense.from_list(response.body), response.pagination}
    end
  end

  @doc "Lists recurring expenses for a project."
  @spec list(Client.t(), integer(), keyword()) ::
          {:ok, [Moco.ProjectRecurringExpense.t()], Moco.Pagination.t()}
          | {:error, Moco.Error.t()}
  def list(client, project_id, params \\ []) do
    with {:ok, response} <- Client.get(client, base_path(project_id), params) do
      {:ok, Moco.ProjectRecurringExpense.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single recurring expense."
  @spec get(Client.t(), integer(), integer()) ::
          {:ok, Moco.ProjectRecurringExpense.t()} | {:error, Moco.Error.t()}
  def get(client, project_id, expense_id) do
    with {:ok, response} <- Client.get(client, "#{base_path(project_id)}/#{expense_id}") do
      {:ok, Moco.ProjectRecurringExpense.from_map(response.body)}
    end
  end

  @doc """
  Creates a new recurring expense.

  Required fields: `start_date`, `period`, `title`, `quantity`, `unit`, `unit_price`, `unit_cost`.
  """
  @spec create(Client.t(), integer(), map()) ::
          {:ok, Moco.ProjectRecurringExpense.t()} | {:error, Moco.Error.t()}
  def create(client, project_id, attrs) do
    with {:ok, response} <- Client.post(client, base_path(project_id), attrs) do
      {:ok, Moco.ProjectRecurringExpense.from_map(response.body)}
    end
  end

  @doc "Updates an existing recurring expense. Note: `start_date` and `period` are immutable."
  @spec update(Client.t(), integer(), integer(), map()) ::
          {:ok, Moco.ProjectRecurringExpense.t()} | {:error, Moco.Error.t()}
  def update(client, project_id, expense_id, attrs) do
    with {:ok, response} <- Client.put(client, "#{base_path(project_id)}/#{expense_id}", attrs) do
      {:ok, Moco.ProjectRecurringExpense.from_map(response.body)}
    end
  end

  @doc "Triggers a manual recurrence of a recurring expense."
  @spec recur(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def recur(client, project_id, expense_id) do
    with {:ok, response} <- Client.post(client, "#{base_path(project_id)}/#{expense_id}/recur") do
      {:ok, response.body}
    end
  end

  @doc "Deletes a recurring expense."
  @spec delete(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, project_id, expense_id) do
    with {:ok, response} <- Client.delete(client, "#{base_path(project_id)}/#{expense_id}") do
      {:ok, response.body}
    end
  end
end
