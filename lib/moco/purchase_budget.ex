defmodule Moco.PurchaseBudget do
  @moduledoc "Struct representing a MOCO purchase budget."
  use Moco.Schema, fields: [:id, :year, :budget, :spent, :currency, :created_at, :updated_at]
end
