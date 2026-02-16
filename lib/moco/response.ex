defmodule Moco.Response do
  @moduledoc """
  Wraps a successful response from the MOCO API.

  ## Fields

  - `:status` - HTTP status code (e.g., `200`, `201`)
  - `:body` - Decoded JSON response body (map or list)
  - `:headers` - Raw response headers
  - `:pagination` - `%Moco.Pagination{}` struct with page metadata (only for list endpoints)

  ## Example

      {:ok, response} = Moco.Projects.list(client)
      response.body       #=> [%{"id" => 1, "name" => "Project A"}, ...]
      response.pagination #=> %Moco.Pagination{page: 1, per_page: 100, total: 42}

  """

  @type t :: %__MODULE__{
          status: integer(),
          body: map() | list() | binary() | nil,
          headers: list() | map(),
          pagination: Moco.Pagination.t() | nil
        }

  defstruct [:status, :body, :headers, :pagination]
end
