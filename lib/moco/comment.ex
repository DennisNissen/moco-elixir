defmodule Moco.Comment do
  @moduledoc "Struct representing a MOCO comment."
  use Moco.Schema,
    fields: [
      :id,
      :commentable_id,
      :commentable_type,
      :text,
      :manual,
      :user,
      :created_at,
      :updated_at
    ]
end
