defmodule Moco.Account.TaskTemplates do
  @moduledoc """
  Operations on MOCO Account Task Templates.

  Task templates define reusable task definitions that can be applied to projects.

  ## Example

      {:ok, response} = Moco.Account.TaskTemplates.create(client, %{name: "Design"})

  """

  alias Moco.Client

  @base_path "/account/task_templates"

  @doc "Lists all task templates."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Account.TaskTemplate.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Account.TaskTemplate.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single task template by ID."
  @spec get(Client.t(), integer()) ::
          {:ok, Moco.Account.TaskTemplate.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Account.TaskTemplate.from_map(response.body)}
    end
  end

  @doc "Creates a new task template. Required fields: `name`."
  @spec create(Client.t(), map()) ::
          {:ok, Moco.Account.TaskTemplate.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Account.TaskTemplate.from_map(response.body)}
    end
  end

  @doc "Updates an existing task template."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Account.TaskTemplate.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}", attrs) do
      {:ok, Moco.Account.TaskTemplate.from_map(response.body)}
    end
  end

  @doc "Deletes a task template."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end
end
