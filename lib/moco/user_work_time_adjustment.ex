defmodule Moco.UserWorkTimeAdjustment do
  @moduledoc "Struct representing a MOCO work time adjustment."
  use Moco.Schema, fields: [:id, :date, :seconds, :description, :user, :created_at, :updated_at]
end
