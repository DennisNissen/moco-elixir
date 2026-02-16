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
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Updates internal hourly rates."
  @spec update(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, attrs) do
    Client.patch(client, @base_path, attrs)
  end
end
