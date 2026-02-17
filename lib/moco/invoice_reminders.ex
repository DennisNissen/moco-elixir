defmodule Moco.InvoiceReminders do
  @moduledoc """
  Operations on MOCO Invoice Reminders.

  ## Example

      {:ok, response} = Moco.InvoiceReminders.create(client, %{invoice_id: 42})
      {:ok, _} = Moco.InvoiceReminders.send_email(client, reminder_id, %{
        emails_to: "client@example.com",
        subject: "Payment reminder"
      })

  ## Filters for `list/2`

  - `:invoice_id` — Filter by invoice
  - `:date_from` / `:date_to` — Date range

  """

  alias Moco.Client

  @base_path "/invoice_reminders"

  @doc "Lists invoice reminders (paginated)."
  @spec list(Client.t(), keyword()) ::
          {:ok, [Moco.InvoiceReminder.t()], Moco.Pagination.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    with {:ok, response} <- Client.get(client, @base_path, params) do
      {:ok, Moco.InvoiceReminder.from_list(response.body), response.pagination}
    end
  end

  @doc "Gets a single invoice reminder by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.InvoiceReminder.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/#{id}") do
      {:ok, Moco.InvoiceReminder.from_map(response.body)}
    end
  end

  @doc "Creates a new invoice reminder. Required fields: `invoice_id`."
  @spec create(Client.t(), map()) :: {:ok, Moco.InvoiceReminder.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    with {:ok, response} <- Client.post(client, @base_path, attrs) do
      {:ok, Moco.InvoiceReminder.from_map(response.body)}
    end
  end

  @doc "Deletes an invoice reminder."
  @spec delete(Client.t(), integer()) :: {:ok, map()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    with {:ok, response} <- Client.delete(client, "#{@base_path}/#{id}") do
      {:ok, response.body}
    end
  end

  @doc "Sends an invoice reminder via email."
  @spec send_email(Client.t(), integer(), map()) ::
          {:ok, map()} | {:error, Moco.Error.t()}
  def send_email(client, id, attrs) do
    with {:ok, response} <- Client.post(client, "#{@base_path}/#{id}/send_email", attrs) do
      {:ok, response.body}
    end
  end
end
