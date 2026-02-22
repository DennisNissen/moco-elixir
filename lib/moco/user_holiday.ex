defmodule Moco.UserHoliday do
  @moduledoc "Struct representing a MOCO user holiday entitlement."
  use Moco.Schema,
    fields: [:id, :year, :title, :days, :hours, :user, :creator, :created_at, :updated_at]
end
