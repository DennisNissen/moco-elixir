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
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end
end
