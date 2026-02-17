defmodule Moco.Company do
  @moduledoc "Struct representing a MOCO company."
  use Moco.Schema, fields: [:id, :type, :name, :website, :email, :billing_email_cc, :phone, :fax, :address, :tags, :user, :info, :custom_properties, :identifier, :intern, :billing_tax, :customer_vat, :supplier_vat, :currency, :custom_rates, :include_time_report, :billing_notes, :default_discount, :default_cash_discount, :default_cash_discount_days, :country_code, :vat_identifier, :alternative_correspondence_language, :default_invoice_due_days, :footer, :projects, :active, :archived_on, :debit_number, :created_at, :updated_at]
end
