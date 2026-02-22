defmodule Moco.Deal do
  @moduledoc "Struct representing a MOCO deal (lead)."
  use Moco.Schema,
    fields: [
      :id,
      :name,
      :status,
      :reminder_date,
      :closed_on,
      :money,
      :currency,
      :info,
      :custom_properties,
      :user,
      :company,
      :person,
      :category,
      :service_period_from,
      :service_period_to,
      :inbox_email_address,
      :created_at,
      :updated_at
    ]
end
