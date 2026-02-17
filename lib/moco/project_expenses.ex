defmodule Moco.ProjectExpenses do
  @moduledoc """
  Operations on MOCO Project Expenses (Additional Services).

  Project expenses are additional billable or non-billable items on a project.

  ## Example

      {:ok, response} = Moco.ProjectExpenses.create(client, 42, %{
        date: "2024-01-15",
        title: "Travel expenses",
        quantity: 1,
        unit: "flat",
        unit_price: 250.00,
        unit_cost: 200.00
      })

  """

  alias Moco.Client

  defp base_path(project_id), do: "/projects/#{project_id}/expenses"

  @doc "Lists expenses for a project."
  @spec list(Client.t(), integer(), keyword()) ::
          {:ok, [Moco.ProjectExpense.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, project_id, params \\ []) do
    with {:ok, response} <- Client.get(client, base_path(project_id), params) do
      {:ok, Moco.ProjectExpense.from_list(response.body), response.pagination}
    end
  end

  @doc "Lists all expenses across all projects."
  @spec list_all_projects(Client.t(), keyword()) ::
          {:ok, [Moco.ProjectExpense.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list_all_projects(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "/projects/expenses", params) do
      {:ok, Moco.ProjectExpense.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single expense."
  @spec get(Client.t(), integer(), integer()) ::
          {:ok, Moco.ProjectExpense.t()} | {:error, Moco.Error.t()}
  def get(client, project_id, expense_id) do
    with {:ok, response} <- Client.get(client, "#{base_path(project_id)}/#{expense_id}") do
      {:ok, Moco.ProjectExpense.from_map(response.body)}
    end
  end

  @doc """
  Creates a new project expense.

  Required fields: `date`, `title`, `quantity`, `unit`, `unit_price`, `unit_cost`.
  """
  @spec create(Client.t(), integer(), map()) ::
          {:ok, Moco.ProjectExpense.t()} | {:error, Moco.Error.t()}
  def create(client, project_id, attrs) do
    with {:ok, response} <- Client.post(client, base_path(project_id), attrs) do
      {:ok, Moco.ProjectExpense.from_map(response.body)}
    end
  end

  @doc "Creates multiple project expenses at once."
  @spec bulk_create(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def bulk_create(client, project_id, attrs) do
    with {:ok, response} <- Client.post(client, "#{base_path(project_id)}/bulk", attrs) do
      {:ok, response.body}
    end
  end

  @doc "Updates an existing expense. Only possible if not yet billed."
  @spec update(Client.t(), integer(), integer(), map()) ::
          {:ok, Moco.ProjectExpense.t()} | {:error, Moco.Error.t()}
  def update(client, project_id, expense_id, attrs) do
    with {:ok, response} <- Client.put(client, "#{base_path(project_id)}/#{expense_id}", attrs) do
      {:ok, Moco.ProjectExpense.from_map(response.body)}
    end
  end

  @doc "Deletes an expense. Only possible if not yet billed."
  @spec delete(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, project_id, expense_id) do
    with {:ok, response} <- Client.delete(client, "#{base_path(project_id)}/#{expense_id}") do
      {:ok, response.body}
    end
  end

  @doc "Marks expenses as 'already billed' (disregard)."
  @spec disregard(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def disregard(client, project_id, attrs) do
    with {:ok, response} <- Client.post(client, "#{base_path(project_id)}/disregard", attrs) do
      {:ok, response.body}
    end
  end
end
