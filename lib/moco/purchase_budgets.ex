defmodule Moco.PurchaseBudgets do
  @moduledoc """
  Read-only operations on MOCO Purchase Budgets.

  ## Example

      {:ok, response} = Moco.PurchaseBudgets.list(client, year: 2024)

  """

  alias Moco.Client

  @base_path "/purchases/budgets"

  @doc "Lists purchase budgets. Parameter: `:year`."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end
end
