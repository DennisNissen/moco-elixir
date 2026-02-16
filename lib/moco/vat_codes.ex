defmodule Moco.VatCodes do
  @moduledoc """
  Read-only operations on MOCO VAT Codes.

  Provides access to both sales and purchase VAT codes.

  ## Example

      {:ok, response} = Moco.VatCodes.sales(client, active: true)
      {:ok, response} = Moco.VatCodes.purchases(client)

  ## Filters for `sales/2`

  - `:reverse_charge` — Filter reverse charge codes
  - `:intra_eu` — Filter intra-EU codes
  - `:active` — Filter active codes only

  """

  alias Moco.Client

  @doc "Lists sales VAT codes."
  @spec sales(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def sales(client, params \\ []) do
    Client.get(client, "/vat_code_sales", params)
  end

  @doc "Gets a single sales VAT code by ID."
  @spec get_sale(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get_sale(client, id) do
    Client.get(client, "/vat_code_sales/#{id}")
  end

  @doc "Lists purchase VAT codes."
  @spec purchases(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def purchases(client, params \\ []) do
    Client.get(client, "/vat_code_purchases", params)
  end

  @doc "Gets a single purchase VAT code by ID."
  @spec get_purchase(Client.t(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get_purchase(client, id) do
    Client.get(client, "/vat_code_purchases/#{id}")
  end
end
