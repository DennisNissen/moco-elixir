defmodule Moco.Account.ExpenseTemplate do
  @moduledoc "Struct representing a MOCO account expense template."
  use Moco.Schema,
    fields: [
      :id,
      :title,
      :description,
      :unit,
      :unit_price,
      :unit_cost,
      :quantity,
      :billable,
      :budget_relevant,
      :created_at,
      :updated_at
    ]
end
