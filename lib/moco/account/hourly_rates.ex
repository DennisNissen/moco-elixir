defmodule Moco.Account.HourlyRates do
  @moduledoc """
  Read-only operations on MOCO Account Hourly Rates.

  ## Example

      {:ok, response} = Moco.Account.HourlyRates.list(client, company_id: 42)

  ## Parameters

  - `:company_id` — Filter by company
  - `:include_archived_users` — Include archived users

  """

  alias Moco.Client

  @base_path "/account/hourly_rates"

  @doc "Gets hourly rates."
  @spec list(Client.t(), keyword()) ::
          {:ok, list(map()), Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Enum.map(response.body, &Moco.Schema.atomize_keys/1), response.pagination}
    end
  end
end
