defmodule Moco.Schedule do
  @moduledoc "Struct representing a MOCO schedule (absence)."
  use Moco.Schema,
    fields: [
      :id,
      :date,
      :comment,
      :am,
      :pm,
      :symbol,
      :assignment,
      :user,
      :created_at,
      :updated_at
    ]
end
