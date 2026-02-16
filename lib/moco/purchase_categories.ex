defmodule Moco.PurchaseCategories do
  @moduledoc """
  Read-only operations on MOCO Purchase Categories.

  ## Example

      {:ok, response} = Moco.PurchaseCategories.list(client)

  """

  alias Moco.Client

  @base_path "/purchases/categories"

  @doc "Lists all purchase categories."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Gets a single purchase category by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end
end
