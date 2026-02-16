defmodule Moco.PurchaseDrafts do
  @moduledoc """
  Operations on MOCO Purchase Drafts.

  Purchase drafts are automatically created from incoming documents.

  ## Example

      {:ok, response} = Moco.PurchaseDrafts.list(client)
      {:ok, pdf_binary} = Moco.PurchaseDrafts.pdf(client, 42)

  """

  alias Moco.Client

  @base_path "/purchases/drafts"

  @doc "Lists all purchase drafts."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single purchase draft by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc "Downloads the purchase draft as PDF binary."
  @spec pdf(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def pdf(client, id) do
    Client.get_raw(client, "#{@base_path}/#{id}.pdf")
  end

  @doc "Deletes a purchase draft."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
