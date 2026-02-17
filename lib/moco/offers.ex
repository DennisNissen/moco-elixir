defmodule Moco.Offers do
  @moduledoc """
  Operations on MOCO Offers (Proposals/Quotes).

  Offers can have statuses: `"created"`, `"sent"`, `"accepted"`,
  `"partially_billed"`, `"billed"`, `"archived"`.

  ## Example

      {:ok, response} = Moco.Offers.create(client, %{
        deal_id: 5,
        recipient_address: "Acme Corp\\n123 Main St",
        date: "2024-01-15",
        due_date: "2024-02-15",
        title: "Consulting Offer",
        tax: 19.0,
        currency: "EUR",
        items: [
          %{title: "Consulting", quantity: 40, unit: "h", unit_price: 150.0}
        ]
      })

  ## Filters for `list/2`

  - `:status` — Offer status
  - `:from` / `:to` — Date range
  - `:identifier` — Filter by offer number
  - `:deal_id` — Filter by deal
  - `:project_id` — Filter by project
  - `:company_id` — Filter by customer

  """

  alias Moco.Client

  @base_path "/offers"

  @doc "Lists offers (paginated)."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, %{response | body: Moco.Offer.from_list(response.body)}}
    end
  end

  @doc "Fetches all offers across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Offer.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of offers."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Offer.from_map/1)
  end

  @doc "Gets a single offer by ID (includes items)."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, %{response | body: Moco.Offer.from_map(response.body)}}
    end
  end

  @doc "Downloads the offer as PDF binary."
  @spec pdf(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def pdf(client, id) do
    Client.get_raw(client, "#{@base_path}/#{id}.pdf")
  end

  @doc """
  Creates a new offer.

  Required fields: `recipient_address`, `date`, `due_date`, `title`, `tax`, `items`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, %{response | body: Moco.Offer.from_map(response.body)}}
    end
  end

  @doc "Assigns an offer to a company, project, or deal."
  @spec assign(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def assign(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/assign", attrs) do
      {:ok, %{response | body: Moco.Offer.from_map(response.body)}}
    end
  end

  @doc "Updates the status of an offer."
  @spec update_status(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update_status(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/update_status", attrs) do
      {:ok, %{response | body: Moco.Offer.from_map(response.body)}}
    end
  end

  @doc "Sends the offer via email."
  @spec send_email(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def send_email(client, id, attrs) do
    Client.post(client, "#{@base_path}/#{id}/send_email", attrs)
  end

  @doc "Gets the customer approval status for an offer."
  @spec customer_approval(Client.t(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def customer_approval(client, id) do
    Client.get(client, "#{@base_path}/#{id}/customer_approval")
  end

  @doc "Activates customer approval for an offer."
  @spec activate_customer_approval(Client.t(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def activate_customer_approval(client, id) do
    Client.post(client, "#{@base_path}/#{id}/customer_approval/activate")
  end

  @doc "Deactivates customer approval for an offer."
  @spec deactivate_customer_approval(Client.t(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def deactivate_customer_approval(client, id) do
    Client.post(client, "#{@base_path}/#{id}/customer_approval/deactivate")
  end

  @doc "Lists attachments for an offer."
  @spec list_attachments(Client.t(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list_attachments(client, id) do
    Client.get(client, "#{@base_path}/#{id}/attachments")
  end

  @doc "Adds a base64-encoded PDF attachment to an offer."
  @spec create_attachment(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create_attachment(client, id, attrs) do
    Client.post(client, "#{@base_path}/#{id}/attachments", attrs)
  end

  @doc "Removes an attachment from an offer."
  @spec delete_attachment(Client.t(), integer(), integer()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete_attachment(client, offer_id, attachment_id) do
    Client.delete(client, "#{@base_path}/#{offer_id}/attachments/#{attachment_id}")
  end
end
