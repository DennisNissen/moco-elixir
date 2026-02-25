defmodule Moco.Account.InternalHourlyRates do
  @moduledoc """
  Operations on MOCO Account Internal Hourly Rates.

  ## Example

      {:ok, response} = Moco.Account.InternalHourlyRates.list(client, years: "2024")
      {:ok, _} = Moco.Account.InternalHourlyRates.update(client, %{...})

  ## Parameters for `list/2`

  - `:years` — Year(s) to query
  - `:unit_id` — Filter by unit
  - `:include_archived` — Include archived users

  """

  alias Moco.Client

  @base_path "/account/internal_hourly_rates"

  @doc "Gets internal hourly rates."
  @spec list(Client.t(), keyword()) ::
          {:ok, list(map()), Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Enum.map(response.body, &Moco.Schema.atomize_keys/1), response.pagination}
    end
  end

  @doc "Updates internal hourly rates."
  @spec update(Client.t(), map()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def update(client, attrs) do
    with {:ok, response} <- Client.patch(client, @base_path, attrs) do
      {:ok, response.body}
    end
  end
end
