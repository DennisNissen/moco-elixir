defmodule Moco.Contact do
  @moduledoc "Struct representing a MOCO contact person."
  use Moco.Schema,
    fields: [
      :id,
      :gender,
      :firstname,
      :lastname,
      :title,
      :job_position,
      :mobile_phone,
      :work_fax,
      :work_phone,
      :work_email,
      :work_address,
      :home_email,
      :home_address,
      :birthday,
      :info,
      :avatar_url,
      :tags,
      :company,
      :created_at,
      :updated_at
    ]
end
