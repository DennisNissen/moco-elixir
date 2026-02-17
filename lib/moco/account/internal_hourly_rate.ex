defmodule Moco.Account.InternalHourlyRate do
  @moduledoc "Struct representing a MOCO account internal hourly rate entry."
  use Moco.Schema, fields: [:id, :full_name, :rates]
end
