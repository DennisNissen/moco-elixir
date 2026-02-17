defmodule Moco.Project do
  @moduledoc "Struct representing a MOCO project."
  use Moco.Schema, fields: [:id, :identifier, :name, :active, :billable, :fixed_price, :retainer, :start_date, :finish_date, :color, :currency, :billing_variant, :billing_address, :billing_email_to, :billing_email_cc, :billing_notes, :setting_include_time_report, :budget, :budget_monthly, :budget_expenses, :hourly_rate, :info, :tags, :customer_report_url, :custom_properties, :leader, :co_leader, :customer, :deal, :tasks, :contracts, :project_group, :billing_contact, :contact, :secondary_contact, :created_at, :updated_at]
end
