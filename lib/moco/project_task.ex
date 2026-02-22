defmodule Moco.ProjectTask do
  @moduledoc "Struct representing a MOCO project task (service)."
  use Moco.Schema,
    fields: [
      :id,
      :name,
      :billable,
      :active,
      :budget,
      :hourly_rate,
      :revenue_category,
      :description,
      :created_at,
      :updated_at
    ]
end
