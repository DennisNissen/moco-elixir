defmodule Moco.Account.CustomProperty do
  @moduledoc "Struct representing a MOCO account custom property definition."
  use Moco.Schema,
    fields: [
      :id,
      :name,
      :name_alt,
      :placeholder,
      :placeholder_alt,
      :entity,
      :kind,
      :print_on_invoice,
      :print_on_offer,
      :print_on_timesheet,
      :notification_enabled,
      :defaults,
      :created_at,
      :updated_at
    ]
end
