defmodule Moco.ProjectExpense do
  @moduledoc "Struct representing a MOCO project expense."
  use Moco.Schema, fields: [:id, :date, :title, :description, :quantity, :unit, :unit_price, :unit_cost, :price, :cost, :currency, :budget_relevant, :billable, :billed, :purchase_assignment_locked, :cost_total_planned, :planned_purchase_date, :invoice_id, :recurring_expense_id, :service_period, :service_period_from, :service_period_to, :file_url, :revenue_category, :custom_properties, :company, :project, :group, :purchase_items, :created_at, :updated_at]
end
