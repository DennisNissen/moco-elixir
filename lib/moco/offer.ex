defmodule Moco.Offer do
  @moduledoc "Struct representing a MOCO offer (proposal)."
  use Moco.Schema,
    fields: [
      :id,
      :identifier,
      :invoice_id,
      :date,
      :due_date,
      :title,
      :recipient_address,
      :currency,
      :net_total,
      :tax,
      :vat,
      :gross_total,
      :discount,
      :status,
      :salutation,
      :footer,
      :tags,
      :custom_properties,
      :company,
      :project,
      :deal,
      :user,
      :offer_confirmation,
      :customer_approval,
      :items,
      :created_at,
      :updated_at
    ]
end
