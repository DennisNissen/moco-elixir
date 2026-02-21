defmodule Moco.ProjectTasks do
  @moduledoc """
  Operations on MOCO Project Tasks (Services).

  Tasks define the types of work that can be tracked on a project.
  Each time entry (activity) is assigned to a specific task.

  ## Example

      {:ok, response} = Moco.ProjectTasks.list(client, 42)
      {:ok, response} = Moco.ProjectTasks.create(client, 42, %{name: "Design"})

  """

  alias Moco.Client

  defp base_path(project_id), do: "/projects/#{project_id}/tasks"

  @doc "Lists all tasks for a project."
  @spec list(Client.t(), integer(), keyword()) ::
          {:ok, [Moco.ProjectTask.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, project_id, params \\ []) do
    with {:ok, response} <- Client.get(client, base_path(project_id), params) do
      {:ok, Moco.ProjectTask.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single task."
  @spec get(Client.t(), integer(), integer()) ::
          {:ok, Moco.ProjectTask.t()} | {:error, Moco.Error.t()}
  def get(client, project_id, task_id) do
    with {:ok, response} <- Client.get(client, "#{base_path(project_id)}/#{task_id}") do
      {:ok, Moco.ProjectTask.from_map(response.body)}
    end
  end

  @doc """
  Creates a new task on a project.

  Required fields: `name`.
  """
  @spec create(Client.t(), integer(), map()) ::
          {:ok, Moco.ProjectTask.t()} | {:error, Moco.Error.t()}
  def create(client, project_id, attrs) do
    with {:ok, response} <- Client.post(client, base_path(project_id), attrs) do
      {:ok, Moco.ProjectTask.from_map(response.body)}
    end
  end

  @doc "Updates an existing task."
  @spec update(Client.t(), integer(), integer(), map()) ::
          {:ok, Moco.ProjectTask.t()} | {:error, Moco.Error.t()}
  def update(client, project_id, task_id, attrs) do
    with {:ok, response} <- Client.put(client, "#{base_path(project_id)}/#{task_id}", attrs) do
      {:ok, Moco.ProjectTask.from_map(response.body)}
    end
  end

  @doc "Deletes a task. Only possible if no hours have been tracked."
  @spec delete(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, project_id, task_id) do
    with {:ok, response} <- Client.delete(client, "#{base_path(project_id)}/#{task_id}") do
      {:ok, response.body}
    end
  end

  @doc "Deletes all deletable tasks from a project."
  @spec destroy_all(Client.t(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def destroy_all(client, project_id) do
    with {:ok, response} <- Client.delete(client, "#{base_path(project_id)}/destroy_all") do
      {:ok, response.body}
    end
  end
end
