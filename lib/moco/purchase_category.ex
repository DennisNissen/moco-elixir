defmodule Moco.PurchaseCategory do
  @moduledoc "Struct representing a MOCO purchase category."
  use Moco.Schema, fields: [:id, :name, :credit_account, :active, :created_at, :updated_at]
end
