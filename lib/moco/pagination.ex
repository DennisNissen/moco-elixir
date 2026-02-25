defmodule Moco.Pagination do
  @moduledoc """
  Pagination metadata extracted from MOCO API response headers.

  MOCO returns pagination information in HTTP response headers:

  - `X-Page` — current page number
  - `X-Per-Page` — entries per page (default 100)
  - `X-Total` — total number of entries

  ## Example

      {:ok, response} = Moco.Projects.list(client, page: 2)
      response.pagination
      #=> %Moco.Pagination{page: 2, per_page: 100, total: 250, next_page: 3}

  """

  @type t :: %__MODULE__{
          page: integer(),
          per_page: integer(),
          total: integer(),
          next_page: integer() | nil
        }

  defstruct [:page, :per_page, :total, :next_page]

  @doc false
  def from_headers(headers) when is_list(headers) do
    header_map =
      Enum.reduce(headers, %{}, fn {key, value}, acc ->
        Map.put(acc, String.downcase(to_string(key)), to_string(value))
      end)

    from_header_map(header_map)
  end

  def from_headers(headers) when is_map(headers) do
    header_map =
      Enum.reduce(headers, %{}, fn {key, value}, acc ->
        Map.put(acc, String.downcase(to_string(key)), to_string(value))
      end)

    from_header_map(header_map)
  end

  defp from_header_map(header_map) do
    page = parse_int(header_map["x-page"], 1)
    per_page = parse_int(header_map["x-per-page"], 100)
    total = parse_int(header_map["x-total"], 0)

    next_page =
      if page * per_page < total do
        page + 1
      else
        nil
      end

    %__MODULE__{
      page: page,
      per_page: per_page,
      total: total,
      next_page: next_page
    }
  end

  defp parse_int(nil, default), do: default

  defp parse_int(value, default) when is_binary(value) do
    case Integer.parse(value) do
      {int, _} -> int
      :error -> default
    end
  end

  defp parse_int(value, _default) when is_integer(value), do: value
end
