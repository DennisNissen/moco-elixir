defmodule Moco.Purchase do
  @moduledoc "Struct representing a MOCO purchase."
  use Moco.Schema,
    fields: [
      :id,
      :identifier,
      :receipt_identifier,
      :title,
      :info,
      :iban,
      :reference,
      :date,
      :due_date,
      :service_period_from,
      :service_period_to,
      :status,
      :payment_method,
      :net_total,
      :gross_total,
      :currency,
      :file_url,
      :custom_properties,
      :tags,
      :approval_status,
      :company,
      :payments,
      :user,
      :refund_request,
      :credit_card_transaction,
      :items,
      :created_at,
      :updated_at
    ]
end
