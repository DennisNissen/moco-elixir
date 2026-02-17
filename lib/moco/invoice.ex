defmodule Moco.Invoice do
  @moduledoc "Struct representing a MOCO invoice."
  use Moco.Schema, fields: [:id, :customer_id, :project_id, :offer_id, :identifier, :date, :due_date, :service_period, :service_period_from, :service_period_to, :status, :reversed, :reversal_invoice_id, :reversal, :reversed_invoice_id, :title, :recipient_address, :currency, :net_total, :tax, :vat, :gross_total, :discount, :creditor_reference, :cash_discount, :cash_discount_days, :debit_number, :credit_number, :locked, :activity_hours_modified, :salutation, :footer, :custom_properties, :tags, :file_url, :user, :items, :payments, :reminders, :created_at, :updated_at]
end
