defmodule Moco.Account.WebHook do
  @moduledoc "Struct representing a MOCO webhook."
  use Moco.Schema,
    fields: [:id, :target, :event, :hook, :disabled, :disabled_at, :created_at, :updated_at]
end
