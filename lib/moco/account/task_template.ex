defmodule Moco.Account.TaskTemplate do
  @moduledoc "Struct representing a MOCO account task template."
  use Moco.Schema,
    fields: [:id, :name, :billable, :active, :budget, :hourly_rate, :created_at, :updated_at]
end
