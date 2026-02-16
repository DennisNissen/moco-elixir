defmodule Moco.Comments do
  @moduledoc """
  Operations on MOCO Comments (Notes).

  Comments can be attached to many entity types including Company, Contact, Deal,
  Invoice, Offer, Project, User, and more.

  ## Example

      {:ok, response} = Moco.Comments.create(client, %{
        commentable_id: 42,
        commentable_type: "Project",
        text: "Project kickoff meeting scheduled."
      })

  ## Commentable Types

  Company, Contact, Deal, DeliveryNote, Expense, Invoice,
  InvoiceBookkeepingExport, InvoiceDeletion, InvoiceReminder, Offer,
  OfferConfirmation, Project, ProjectGroup, Purchase,
  PurchaseBookkeepingExport, PurchaseDraft, Receipt,
  ReceiptRefundRequest, RecurringExpense, Unit, User, UserHolidayRequest

  ## Filters for `list/2`

  - `:commentable_type` — Filter by entity type
  - `:commentable_id` — Filter by entity ID
  - `:user_id` — Filter by commenter
  - `:manual` — Filter manual vs. system comments

  """

  alias Moco.Client

  @base_path "/comments"

  @doc "Lists comments (paginated)."
  @spec list(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def list(client, params \\ []) do
    Client.get(client, @base_path, params)
  end

  @doc "Fetches all comments across all pages."
  @spec list_all(Client.t(), keyword()) :: {:ok, list()} | {:error, Moco.Error.t()}
  def list_all(client, params \\ []) do
    Client.get_all(client, @base_path, params)
  end

  @doc "Gets a single comment by ID."
  @spec get(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def get(client, id) do
    Client.get(client, "#{@base_path}/#{id}")
  end

  @doc """
  Creates a new comment.

  Required fields: `commentable_id`, `commentable_type`, `text`.
  """
  @spec create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def create(client, attrs) do
    Client.post(client, @base_path, attrs)
  end

  @doc "Creates comments for multiple entities at once."
  @spec bulk_create(Client.t(), map()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def bulk_create(client, attrs) do
    Client.post(client, "#{@base_path}/bulk", attrs)
  end

  @doc "Updates an existing comment."
  @spec update(Client.t(), integer(), map()) ::
          {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def update(client, id, attrs) do
    Client.put(client, "#{@base_path}/#{id}", attrs)
  end

  @doc "Deletes a comment. Only manual comments can be deleted."
  @spec delete(Client.t(), integer()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def delete(client, id) do
    Client.delete(client, "#{@base_path}/#{id}")
  end
end
