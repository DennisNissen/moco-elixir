defmodule Moco.Reports do
  @moduledoc """
  Operations on MOCO Reports.

  Provides access to various business reports.

  ## Example

      {:ok, response} = Moco.Reports.absences(client, year: 2024)
      {:ok, response} = Moco.Reports.utilization(client, from: "2024-01-01", to: "2024-12-31")

  """

  alias Moco.Client

  @base_path "/report"

  @doc """
  Gets the absences report.

  Parameters: `:active`, `:year`.
  """
  @spec absences(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def absences(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/absences", params) do
      {:ok, %{response | body: Enum.map(response.body, &Moco.Schema.atomize_keys/1)}}
    end
  end

  @doc """
  Gets the cashflow report.

  Parameters: `:from`, `:to`, `:term`.
  """
  @spec cashflow(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def cashflow(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/cashflow", params) do
      {:ok, %{response | body: Moco.Schema.atomize_keys(response.body)}}
    end
  end

  @doc """
  Gets the finance report.

  Parameters: `:from`, `:to`, `:term`.
  """
  @spec finance(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def finance(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/finance", params) do
      {:ok, %{response | body: Moco.Schema.atomize_keys(response.body)}}
    end
  end

  @doc """
  Gets the utilization report.

  Required parameters: `:from`, `:to`.
  """
  @spec utilization(Client.t(), keyword()) :: {:ok, Moco.Response.t()} | {:error, Moco.Error.t()}
  def utilization(client, params \\ []) do
    with {:ok, response} <- Client.get(client, "#{@base_path}/utilization", params) do
      {:ok, %{response | body: Enum.map(response.body, &Moco.Schema.atomize_keys/1)}}
    end
  end
end
