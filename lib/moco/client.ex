defmodule Moco.Client do
  @moduledoc """
  HTTP client for the MOCO API.

  Handles request construction, authentication, pagination, and error handling.
  Create a client using `Moco.client/3`.

  ## Example

      client = Moco.client("mycompany", "my-api-key")
      {:ok, response} = Moco.Client.get(client, "/projects")

  """

  alias Moco.{Error, Pagination, Response}

  @type t :: %__MODULE__{
          subdomain: String.t(),
          api_key: String.t(),
          base_url: String.t(),
          opts: keyword()
        }

  defstruct [:subdomain, :api_key, :base_url, opts: []]

  @default_base_url "https://{subdomain}.mocoapp.com/api/v1"

  @doc false
  @spec new(String.t(), String.t(), keyword()) :: t()
  def new(subdomain, api_key, opts \\ []) do
    base_url =
      Keyword.get_lazy(opts, :base_url, fn ->
        String.replace(@default_base_url, "{subdomain}", subdomain)
      end)

    %__MODULE__{
      subdomain: subdomain,
      api_key: api_key,
      base_url: base_url,
      opts: opts
    }
  end

  @doc """
  Performs a GET request.

  ## Parameters

  - `client` - The MOCO client
  - `path` - API path (e.g., `"/projects"`)
  - `params` - Optional query parameters as a keyword list

  """
  @spec get(t(), String.t(), keyword()) :: {:ok, Response.t()} | {:error, Error.t()}
  def get(client, path, params \\ []) do
    request(client, :get, path, nil, params)
  end

  @doc """
  Performs a GET request and returns raw binary response (for PDF endpoints).
  """
  @spec get_raw(t(), String.t(), keyword()) :: {:ok, Response.t()} | {:error, Error.t()}
  def get_raw(client, path, params \\ []) do
    request(client, :get, path, nil, params, raw: true)
  end

  @doc """
  Performs a POST request.

  ## Parameters

  - `client` - The MOCO client
  - `path` - API path
  - `body` - Request body as a map (will be JSON-encoded)
  - `params` - Optional query parameters

  """
  @spec post(t(), String.t(), map() | nil, keyword()) :: {:ok, Response.t()} | {:error, Error.t()}
  def post(client, path, body \\ nil, params \\ []) do
    request(client, :post, path, body, params)
  end

  @doc """
  Performs a PUT request.
  """
  @spec put(t(), String.t(), map() | nil, keyword()) :: {:ok, Response.t()} | {:error, Error.t()}
  def put(client, path, body \\ nil, params \\ []) do
    request(client, :put, path, body, params)
  end

  @doc """
  Performs a PATCH request.
  """
  @spec patch(t(), String.t(), map() | nil, keyword()) ::
          {:ok, Response.t()} | {:error, Error.t()}
  def patch(client, path, body \\ nil, params \\ []) do
    request(client, :patch, path, body, params)
  end

  @doc """
  Performs a DELETE request.
  """
  @spec delete(t(), String.t(), map() | nil, keyword()) ::
          {:ok, Response.t()} | {:error, Error.t()}
  def delete(client, path, body \\ nil, params \\ []) do
    request(client, :delete, path, body, params)
  end

  @doc """
  Fetches all pages for a paginated GET endpoint and concatenates the results.

  Returns `{:ok, [item, ...]}` with all items across all pages,
  or `{:error, error}` on the first error encountered.

  ## Example

      {:ok, all_projects} = Moco.Client.get_all(client, "/projects", leader_id: 5)

  """
  @spec get_all(t(), String.t(), keyword()) :: {:ok, list()} | {:error, Error.t()}
  def get_all(client, path, params \\ []) do
    get_all_recursive(client, path, params, 1, [])
  end

  @doc """
  Returns a `Stream` that lazily fetches pages from a paginated GET endpoint.

  ## Example

      Moco.Client.stream(client, "/projects")
      |> Stream.take(50)
      |> Enum.to_list()

  """
  @spec stream(t(), String.t(), keyword()) :: Enumerable.t()
  def stream(client, path, params \\ []) do
    Stream.resource(
      fn -> 1 end,
      fn
        nil ->
          {:halt, nil}

        page ->
          case get(client, path, Keyword.merge(params, page: page)) do
            {:ok, %Response{body: body, pagination: pagination}} when is_list(body) ->
              next = if pagination && pagination.next_page, do: pagination.next_page, else: nil
              {body, next}

            {:ok, %Response{body: body}} ->
              {List.wrap(body), nil}

            {:error, _} ->
              {:halt, nil}
          end
      end,
      fn _ -> :ok end
    )
  end

  # -- Private --

  defp request(client, method, path, body, params, opts \\ []) do
    url = client.base_url <> path
    raw = Keyword.get(opts, :raw, false)

    req_opts =
      [
        method: method,
        url: url,
        headers: build_headers(client)
      ]
      |> maybe_add_params(params)
      |> maybe_add_body(body)
      |> maybe_add_plug(client)

    try do
      response = Req.request!(Req.new(req_opts))
      handle_response(response, raw)
    rescue
      e -> {:error, Error.from_exception(e)}
    end
  end

  defp build_headers(client) do
    headers = [
      {"authorization", "Token token=#{client.api_key}"},
      {"content-type", "application/json"}
    ]

    case Keyword.get(client.opts, :impersonate_user_id) do
      nil -> headers
      user_id -> [{"x-impersonate-user-id", to_string(user_id)} | headers]
    end
  end

  defp maybe_add_params(req_opts, []), do: req_opts
  defp maybe_add_params(req_opts, params), do: Keyword.put(req_opts, :params, params)

  defp maybe_add_body(req_opts, nil), do: req_opts
  defp maybe_add_body(req_opts, body), do: Keyword.put(req_opts, :json, body)

  defp maybe_add_plug(req_opts, client) do
    case Keyword.get(client.opts, :plug) do
      nil -> req_opts
      plug -> Keyword.put(req_opts, :plug, plug)
    end
  end

  defp handle_response(%Req.Response{status: status, headers: headers, body: body}, raw)
       when status >= 200 and status < 300 do
    pagination = Pagination.from_headers(headers)

    response_body = if raw, do: body, else: body

    {:ok,
     %Response{
       status: status,
       body: response_body,
       headers: headers,
       pagination: pagination
     }}
  end

  defp handle_response(%Req.Response{} = response, _raw) do
    {:error, Error.from_response(%{status: response.status, body: response.body})}
  end

  defp get_all_recursive(_client, _path, _params, nil, acc) do
    {:ok, Enum.reverse(acc) |> List.flatten()}
  end

  defp get_all_recursive(client, path, params, page, acc) do
    case get(client, path, Keyword.merge(params, page: page)) do
      {:ok, %Response{body: body, pagination: pagination}} when is_list(body) ->
        next_page = if pagination, do: pagination.next_page, else: nil
        get_all_recursive(client, path, params, next_page, [body | acc])

      {:ok, %Response{body: body}} ->
        {:ok, List.wrap(body)}

      {:error, _} = error ->
        error
    end
  end
end
