defmodule Moco.DealCategory do
  @moduledoc "Struct representing a MOCO deal category."
  use Moco.Schema, fields: [:id, :name, :probability, :created_at, :updated_at]
end
