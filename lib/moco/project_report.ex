defmodule Moco.ProjectReport do
  @moduledoc "Struct representing a MOCO project report."
  use Moco.Schema,
    fields: [
      :budget_total,
      :budget_progress_in_percentage,
      :budget_remaining,
      :invoiced_total,
      :currency,
      :hours_total,
      :hours_billable,
      :hours_remaining,
      :costs_expenses,
      :costs_activities,
      :costs_by_task
    ]
end
