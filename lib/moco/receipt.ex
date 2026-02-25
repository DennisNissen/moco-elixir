defmodule Moco.Receipt do
  @moduledoc "Struct representing a MOCO receipt."
  use Moco.Schema,
    fields: [
      :id,
      :title,
      :date,
      :billable,
      :pending,
      :gross_total,
      :currency,
      :items,
      :project,
      :refund_request,
      :info,
      :user,
      :attachment_url,
      :created_at,
      :updated_at
    ]
end
