defmodule Moco.User do
  @moduledoc "Struct representing a MOCO user (staff member)."
  use Moco.Schema,
    fields: [
      :id,
      :firstname,
      :lastname,
      :active,
      :extern,
      :email,
      :mobile_phone,
      :work_phone,
      :home_address,
      :info,
      :birthday,
      :iban,
      :avatar_url,
      :tags,
      :custom_properties,
      :unit,
      :role,
      :created_at,
      :updated_at
    ]
end
