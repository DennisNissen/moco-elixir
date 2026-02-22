defmodule Moco.ProjectRecurringExpense do
  @moduledoc "Struct representing a MOCO project recurring expense."
  use Moco.Schema,
    fields: [
      :id,
      :date,
      :title,
      :description,
      :quantity,
      :unit,
      :unit_price,
      :unit_cost,
      :price,
      :cost,
      :currency,
      :budget_relevant,
      :billable,
      :billed,
      :recurring_expense_id,
      :service_period,
      :service_period_from,
      :service_period_to,
      :file_url,
      :custom_properties,
      :company,
      :project,
      :created_at,
      :updated_at
    ]
end
