defmodule Moco.Activity do
  @moduledoc "Struct representing a MOCO activity (time entry)."
  use Moco.Schema,
    fields: [
      :id,
      :date,
      :hours,
      :seconds,
      :worked_seconds,
      :description,
      :billed,
      :invoice_id,
      :billable,
      :tag,
      :remote_service,
      :remote_id,
      :remote_url,
      :project,
      :task,
      :customer,
      :user,
      :hourly_rate,
      :timer_started_at,
      :created_at,
      :updated_at
    ]
end
