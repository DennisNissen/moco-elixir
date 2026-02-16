defmodule Moco.ProjectPaymentSchedules do
  @moduledoc """
  Operations on MOCO Project Payment Schedules.

  Payment schedules define planned payment milestones for projects.

  ## Example

      {:ok, response} = Moco.ProjectPaymentSchedules.create(client, 42, %{
        net_total: 5000.00,
        date: "2024-03-01",
        title: "Milestone 1"
      })

  ## Filters for `list_all_projects/2`

  - `:from` / `:to` — Date range
  - `:checked` — Filter by checked status
  - `:company_id` — Filter by company
  - `:project_id` — Filter by project

  """

  alias Moco.Client

  defp base_path(project_id), do: "/projects/#{project_id}/payment_schedules"

  @doc "Lists all payment schedules across all projects."
  @spec list_all_projects(Client.t(), keyword()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list_all_projects(client, params \\ []) do
    Client.get(client, "/projects/payment_schedules", params)
  end

  @doc "Lists payment schedules for a project."
  @spec list(Client.t(), integer(), keyword()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, project_id, params \\ []) do
    Client.get(client, base_path(project_id), params)
  end

  @doc "Gets a single payment schedule."
  @spec get(Client.t(), integer(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, project_id, schedule_id) do
    Client.get(client, "#{base_path(project_id)}/#{schedule_id}")
  end

  @doc "Creates a new payment schedule. Required fields: `net_total`, `date`."
  @spec create(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, project_id, attrs) do
    Client.post(client, base_path(project_id), attrs)
  end

  @doc "Updates an existing payment schedule."
  @spec update(Client.t(), integer(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, project_id, schedule_id, attrs) do
    Client.put(client, "#{base_path(project_id)}/#{schedule_id}", attrs)
  end

  @doc "Deletes a payment schedule."
  @spec delete(Client.t(), integer(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, project_id, schedule_id) do
    Client.delete(client, "#{base_path(project_id)}/#{schedule_id}")
  end
end
