defmodule Moco.VatCode do
  @moduledoc "Struct representing a MOCO VAT code."
  use Moco.Schema,
    fields: [
      :id,
      :tax,
      :reverse_charge,
      :intra_eu,
      :active,
      :print_gross_total,
      :notice_tax_exemption,
      :notice_tax_exemption_alt,
      :code,
      :credit_account
    ]
end
