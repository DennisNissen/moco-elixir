defmodule Moco.Invoices do
  @moduledoc """
  Operations on MOCO Invoices.

  Invoices can have statuses: `"draft"`, `"created"`, `"sent"`, `"partially_paid"`,
  `"paid"`, `"overdue"`, `"ignored"`.

  ## Example

      {:ok, response} = Moco.Invoices.create(client, %{
        customer_id: 42,
        recipient_address: "Acme Corp\\n123 Main St",
        date: "2024-01-15",
        due_date: "2024-02-15",
        title: "January Services",
        tax: 19.0,
        currency: "EUR",
        items: [
          %{title: "Consulting", quantity: 10, unit: "h", unit_price: 150.0}
        ]
      })

  ## Filters for `list/2`

  - `:status` — Invoice status
  - `:date_from` / `:date_to` — Date range
  - `:tags` — Filter by tags
  - `:identifier` — Filter by invoice number
  - `:term` — Full-text search
  - `:company_id` — Filter by customer
  - `:project_id` — Filter by project

  """

  alias Moco.Client

  @base_path "/invoices"

  @doc "Lists invoices (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.Invoice.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.Invoice.from_list(response.body), response.pagination}
    end
  end

  @doc "Fetches all invoices across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    with {:ok, items} <- Client.get_all(client, @base_path, params) do
      {:ok, Moco.Invoice.from_list(items)}
    end
  end

  @doc "Returns a lazy `Stream` of invoices."
  @spec stream(Client.t(), keyword()) :: Enumerable.t()
  def stream(client, params \\ []) do
    client |> Client.stream(@base_path, params) |> Stream.map(&Moco.Invoice.from_map/1)
  end

  @doc "Lists locked invoices."
  @spec locked(Client.t(), keyword()) ::
          {:ok, [Moco.Invoice.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def locked(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/locked", params) do
      {:ok, Moco.Invoice.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single invoice by ID (includes items, payments, reminders)."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Invoice.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.Invoice.from_map(response.body)}
    end
  end

  @doc "Downloads the invoice as PDF binary."
  @spec pdf(Client.t(), integer()) :: {:ok, binary()} | {:error, Moco.Error.t()}
  def pdf(client, id) do
    with {:ok, response} <- Client.get_raw(client, "#{@base_path}/#{id}.pdf") do
      {:ok, response.body}
    end
  end

  @doc "Gets the invoiced activities (timesheet) for an invoice."
  @spec timesheet(Client.t(), integer()) ::
          {:ok, [Moco.Activity.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def timesheet(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}/timesheet") do
      {:ok, Moco.Activity.from_list(response.body), response.pagination}
    end
  end

  @doc "Downloads the timesheet as PDF binary."
  @spec timesheet_pdf(Client.t(), integer()) ::
          {:ok, binary()} | {:error, Moco.Error.t()}
  def timesheet_pdf(client, id) do
    with {:ok, response} <- Client.get_raw(client, "#{@base_path}/#{id}/timesheet.pdf") do
      {:ok, response.body}
    end
  end

  @doc "Gets the invoiced expenses for an invoice."
  @spec expenses(Client.t(), integer()) ::
          {:ok, [Moco.ProjectExpense.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def expenses(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}/expenses") do
      {:ok, Moco.ProjectExpense.from_list(response.body), response.pagination}
    end
  end

  @doc """
  Creates a new invoice.

  Required fields: `customer_id`, `recipient_address`, `date`, `due_date`,
  `title`, `tax`, `currency`, `items`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Invoice.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.Invoice.from_map(response.body)}
    end
  end

  @doc """
  Updates the status of an invoice.

  Valid statuses: `"created"`, `"sent"`, `"overdue"`, `"ignored"`.
  """
  @spec update_status(Client.t(), integer(), map()) ::
          {:ok, Moco.Invoice.t()} | {:error, Moco.Error.t()}
  def update_status(client, id, attrs) do
    with {:ok, response} <- Client.put(client, "#{@base_path}/#{id}/update_status", attrs) do
      {:ok, Moco.Invoice.from_map(response.body)}
    end
  end

  @doc "Sends the invoice via email."
  @spec send_email(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def send_email(client, id, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/#{id}/send_email", attrs) do
      {:ok, response.body}
    end
  end

  @doc "Deletes an invoice. Requires a `reason` unless it's a draft."
  @spec delete(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id, body \\ nil) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}", body) do
      {:ok, response.body}
    end
  end

  @doc "Lists attachments for an invoice."
  @spec list_attachments(Client.t(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def list_attachments(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}/attachments") do
      {:ok, response.body}
    end
  end

  @doc "Adds a base64-encoded PDF attachment to an invoice."
  @spec create_attachment(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def create_attachment(client, id, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/#{id}/attachments", attrs) do
      {:ok, response.body}
    end
  end

  @doc "Removes an attachment from an invoice."
  @spec delete_attachment(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def delete_attachment(client, invoice_id, attachment_id) do
    with {:ok, response} <-
           Client.delete(client, "#{@base_path}/#{invoice_id}/attachments/#{attachment_id}") do
      {:ok, response.body}
    end
  end
end
