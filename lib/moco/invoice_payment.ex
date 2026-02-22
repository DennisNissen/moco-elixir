defmodule Moco.InvoicePayment do
  @moduledoc "Struct representing a MOCO invoice payment."
  use Moco.Schema,
    fields: [
      :id,
      :date,
      :invoice,
      :paid_total,
      :paid_total_in_account_currency,
      :currency,
      :description,
      :created_at,
      :updated_at
    ]
end
