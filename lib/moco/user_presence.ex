defmodule Moco.UserPresence do
  @moduledoc "Struct representing a MOCO user presence (work clock entry)."
  use Moco.Schema,
    fields: [:id, :date, :from, :to, :is_home_office, :user, :created_at, :updated_at]
end
