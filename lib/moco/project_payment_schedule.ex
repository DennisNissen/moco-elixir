defmodule Moco.ProjectPaymentSchedule do
  @moduledoc "Struct representing a MOCO project payment schedule entry."
  use Moco.Schema,
    fields: [
      :id,
      :date,
      :title,
      :description,
      :net_total,
      :checked,
      :project,
      :created_at,
      :updated_at
    ]
end
