defmodule Moco.Account.FixedCost do
  @moduledoc "Struct representing a MOCO account fixed cost."
  use Moco.Schema, fields: [:id, :title, :description, :costs, :created_at, :updated_at]
end
