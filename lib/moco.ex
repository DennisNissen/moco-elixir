defmodule Moco do
  @moduledoc """
  Elixir client for the MOCO REST API.

  MOCO is a project management and time tracking tool. This library provides
  a complete Elixir interface to the [MOCO API](https://github.com/hundertzehn/mocoapp-api-docs).

  ## Quick Start

      # Create a client
      client = Moco.client("yourcompany", "your-api-key")

      # List projects
      {:ok, response} = Moco.Projects.list(client)
      projects = response.body

      # Create a time entry
      {:ok, response} = Moco.Activities.create(client, %{
        date: "2024-01-15",
        project_id: 42,
        task_id: 10,
        hours: 2.5,
        description: "Working on feature"
      })

      # Auto-paginate through all results
      {:ok, all_projects} = Moco.Projects.list_all(client)

  ## Configuration

  The client requires your MOCO subdomain and an API key:

  - **Subdomain**: Your company's MOCO subdomain (e.g., `"yourcompany"` for `yourcompany.mocoapp.com`)
  - **API Key**: Either a user API key (from your profile's Integrations tab) or an account API key
    (from Settings > Extensions > API & Webhooks)

  ## Impersonation

  To act on behalf of another user (requires Staff permission):

      client = Moco.client("yourcompany", "your-api-key", impersonate_user_id: 123)

  ## Pagination

  All list endpoints return paginated results (100 per page). You can:

  - Use `list/2` to get a single page with pagination metadata
  - Use `list_all/2` to eagerly fetch all pages
  - Use `stream/2` to lazily stream through all pages

  """

  alias Moco.Client

  @doc """
  Creates a new MOCO API client.

  ## Parameters

  - `subdomain` - Your MOCO subdomain (e.g., `"yourcompany"`)
  - `api_key` - Your MOCO API key
  - `opts` - Optional keyword list:
    - `:impersonate_user_id` - User ID to impersonate (requires Staff permission)
    - `:base_url` - Override the base URL (useful for testing)

  ## Examples

      client = Moco.client("mycompany", "abc123")
      client = Moco.client("mycompany", "abc123", impersonate_user_id: 42)

  """
  @spec client(String.t(), String.t(), keyword()) :: Client.t()
  def client(subdomain, api_key, opts \\ []) do
    Client.new(subdomain, api_key, opts)
  end
end
