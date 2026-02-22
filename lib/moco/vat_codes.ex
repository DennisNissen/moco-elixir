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
  @spec sales(Client.t(), keyword()) ::
          {:ok, [Moco.VatCode.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def sales(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "/vat_code_sales", params) do
      {:ok, Moco.VatCode.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single sales VAT code by ID."
  @spec get_sale(Client.t(), integer()) :: {:ok, Moco.VatCode.t()} | {:error, Moco.Error.t()}
  def get_sale(client, id) do
    with {:ok, response} <- Client.get(client, "/vat_code_sales/#{id}") do
      {:ok, Moco.VatCode.from_map(response.body)}
    end
  end

  @doc "Lists purchase VAT codes."
  @spec purchases(Client.t(), keyword()) ::
          {:ok, [Moco.VatCode.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def purchases(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "/vat_code_purchases", params) do
      {:ok, Moco.VatCode.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single purchase VAT code by ID."
  @spec get_purchase(Client.t(), integer()) ::
          {:ok, Moco.VatCode.t()} | {:error, Moco.Error.t()}
  def get_purchase(client, id) do
    with {:ok, response} <- Client.get(client, "/vat_code_purchases/#{id}") do
      {:ok, Moco.VatCode.from_map(response.body)}
    end
  end
end
