defmodule Moco.PurchaseDraft do
  @moduledoc "Struct representing a MOCO purchase draft."
  use Moco.Schema,
    fields: [:id, :title, :email_from, :email_body, :user, :file_url, :created_at, :updated_at]
end
