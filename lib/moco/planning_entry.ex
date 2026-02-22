defmodule Moco.PlanningEntry do
  @moduledoc "Struct representing a MOCO planning entry."
  use Moco.Schema,
    fields: [
      :id,
      :title,
      :starts_on,
      :ends_on,
      :hours_per_day,
      :comment,
      :symbol,
      :color,
      :read_only,
      :user,
      :project,
      :task,
      :deal,
      :series_id,
      :tentative,
      :series_repeat,
      :created_at,
      :updated_at
    ]
end
