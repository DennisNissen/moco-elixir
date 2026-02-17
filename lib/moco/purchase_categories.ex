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
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, %{response | body: Moco.PurchaseCategory.from_list(response.body)}}
    end
  end

  @doc "Gets a single purchase category by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, %{response | body: Moco.PurchaseCategory.from_map(response.body)}}
    end
  end
end
