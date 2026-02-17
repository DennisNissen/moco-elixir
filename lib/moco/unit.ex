defmodule Moco.Unit do
  @moduledoc "Struct representing a MOCO unit (team/department)."
  use Moco.Schema, fields: [:id, :name, :users, :created_at, :updated_at]
end
