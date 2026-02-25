defmodule Moco.InvoiceReminder do
  @moduledoc "Struct representing a MOCO invoice reminder."
  use Moco.Schema,
    fields: [
      :id,
      :title,
      :text,
      :fee,
      :date,
      :due_date,
      :status,
      :file_url,
      :invoice,
      :created_at,
      :updated_at
    ]
end
