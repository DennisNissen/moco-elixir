defmodule Moco.UserRole do
  @moduledoc "Struct representing a MOCO user role."
  use Moco.Schema, fields: [:id, :name, :created_at, :updated_at]
end
