defmodule Moco.Account.FixedCosts do
  @moduledoc """
  Read-only operations on MOCO Account Fixed Costs.

  ## Example

      {:ok, response} = Moco.Account.FixedCosts.list(client, year: 2024)

  """

  alias Moco.Client

  @base_path "/account/fixed_costs"

  @doc "Lists fixed costs. Parameter: `:year`."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Account.FixedCost.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Account.FixedCost.from_list(response.body), response.pagination}
    end
  end
end
