defmodule Moco.UserEmployment do
  @moduledoc "Struct representing a MOCO user employment (work pattern)."
  use Moco.Schema,
    fields: [:id, :weekly_target_hours, :pattern, :from, :to, :user, :created_at, :updated_at]
end
