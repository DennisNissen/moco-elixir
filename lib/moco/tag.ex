defmodule Moco.Tag do
  @moduledoc "Struct representing a MOCO tag."
  use Moco.Schema, fields: [:id, :name, :entity, :created_at, :updated_at]
end
