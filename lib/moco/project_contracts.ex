defmodule Moco.ProjectContracts do
  @moduledoc """
  Operations on MOCO Project Contracts (Staff Assignments).

  Contracts assign users to projects with optional budget constraints.

  ## Example

      {:ok, response} = Moco.ProjectContracts.create(client, 42, %{
        user_id: 1,
        billable: true,
        budget: 160.0
      })

  """

  alias Moco.Client

  defp base_path(project_id), do: "/projects/#{project_id}/contracts"

  @doc "Lists all contracts for a project."
  @spec list(Client.t(), integer(), keyword()) ::
          {:ok, [Moco.ProjectContract.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, project_id, params \\ []) do
    with {:ok, response} <- Client.get(client, base_path(project_id), params) do
      {:ok, Moco.ProjectContract.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single contract."
  @spec get(Client.t(), integer(), integer()) ::
          {:ok, Moco.ProjectContract.t()} | {:error, Moco.Error.t()}
  def get(client, project_id, contract_id) do
    with {:ok, response} <- Client.get(client, "#{base_path(project_id)}/#{contract_id}") do
      {:ok, Moco.ProjectContract.from_map(response.body)}
    end
  end

  @doc "Creates a new contract. Required fields: `user_id`."
  @spec create(Client.t(), integer(), map()) ::
          {:ok, Moco.ProjectContract.t()} | {:error, Moco.Error.t()}
  def create(client, project_id, attrs) do
    with {:ok, response} <- Client.post(client, base_path(project_id), attrs) do
      {:ok, Moco.ProjectContract.from_map(response.body)}
    end
  end

  @doc "Updates an existing contract."
  @spec update(Client.t(), integer(), integer(), map()) ::
          {:ok, Moco.ProjectContract.t()} | {:error, Moco.Error.t()}
  def update(client, project_id, contract_id, attrs) do
    with {:ok, response} <- Client.put(client, "#{base_path(project_id)}/#{contract_id}", attrs) do
      {:ok, Moco.ProjectContract.from_map(response.body)}
    end
  end

  @doc "Deletes a contract. Only possible if no hours have been tracked."
  @spec delete(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, project_id, contract_id) do
    with {:ok, response} <- Client.delete(client, "#{base_path(project_id)}/#{contract_id}") do
      {:ok, response.body}
    end
  end
end
