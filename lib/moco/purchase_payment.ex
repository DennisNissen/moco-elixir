defmodule Moco.PurchasePayment do
  @moduledoc "Struct representing a MOCO purchase payment."
  use Moco.Schema,
    fields: [
      :id,
      :date,
      :purchase,
      :paid_total,
      :paid_total_in_account_currency,
      :currency,
      :description,
      :created_at,
      :updated_at
    ]
end
