defmodule Moco.PurchaseBudgets do
  @moduledoc """
  Read-only operations on MOCO Purchase Budgets.

  ## Example

      {:ok, response} = Moco.PurchaseBudgets.list(client, year: 2024)

  """

  alias Moco.Client

  @base_path "/purchases/budgets"

  @doc "Lists purchase budgets. Parameter: `:year`."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.PurchaseBudget.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.PurchaseBudget.from_list(response.body), response.pagination}
    end
  end
end
