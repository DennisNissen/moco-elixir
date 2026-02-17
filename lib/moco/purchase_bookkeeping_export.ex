defmodule Moco.PurchaseBookkeepingExport do
  @moduledoc "Struct representing a MOCO purchase bookkeeping export."
  use Moco.Schema, fields: [:id, :date, :created_at, :updated_at]
end
