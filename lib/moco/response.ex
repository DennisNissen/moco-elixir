defmodule Moco.Response do
  @moduledoc """
  Internal HTTP response struct used by `Moco.Client`.

  This struct is used internally to pass HTTP response data between the client
  and the API modules. Public API modules unwrap the response and return data
  directly:

  - Single resources: `{:ok, %Struct{}}` or `{:ok, map()}`
  - Paginated lists: `{:ok, [items], %Moco.Pagination{}}`
  - Errors: `{:error, %Moco.Error{}}`

  ## Fields

  - `:status` - HTTP status code (e.g., `200`, `201`)
  - `:body` - Decoded JSON response body (map or list)
  - `:headers` - Raw response headers
  - `:pagination` - `%Moco.Pagination{}` struct with page metadata (only for list endpoints)

  """

  @type t :: %__MODULE__{
          status: integer(),
          body: map() | list() | binary() | nil,
          headers: list() | map(),
          pagination: Moco.Pagination.t() | nil
        }

  defstruct [:status, :body, :headers, :pagination]
end
