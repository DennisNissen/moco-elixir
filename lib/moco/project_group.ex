defmodule Moco.ProjectGroup do
  @moduledoc "Struct representing a MOCO project group."
  use Moco.Schema,
    fields: [
      :id,
      :name,
      :user,
      :company,
      :budget,
      :currency,
      :info,
      :custom_properties,
      :customer_report_url,
      :projects,
      :created_at,
      :updated_at
    ]
end
