defmodule Moco.Account.HourlyRate do
  @moduledoc "Struct representing MOCO account hourly rates."
  use Moco.Schema, fields: [:defaults_rates, :tasks, :users]
end
