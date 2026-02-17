defmodule Moco.InvoiceBookkeepingExport do
  @moduledoc "Struct representing a MOCO invoice bookkeeping export."
  use Moco.Schema, fields: [:id, :date, :created_at, :updated_at]
end
