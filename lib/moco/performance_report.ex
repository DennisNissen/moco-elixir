defmodule Moco.PerformanceReport do
  @moduledoc "Struct representing a MOCO user performance report."
  use Moco.Schema, fields: [:user_id, :annually, :monthly]
end
