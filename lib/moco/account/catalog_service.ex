defmodule Moco.Account.CatalogService do
  @moduledoc "Struct representing a MOCO account catalog service."
  use Moco.Schema, fields: [:id, :title, :items, :created_at, :updated_at]
end
