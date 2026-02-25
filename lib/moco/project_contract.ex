defmodule Moco.ProjectContract do
  @moduledoc "Struct representing a MOCO project contract (staff assignment)."
  use Moco.Schema,
    fields: [
      :id,
      :user_id,
      :firstname,
      :lastname,
      :billable,
      :active,
      :budget,
      :hourly_rate,
      :created_at,
      :updated_at
    ]
end
