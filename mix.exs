defmodule Moco.MixProject do
  use Mix.Project

  @version "1.0.2"
  @source_url "https://github.com/DennisNissen/moco-elixir"

  def project do
    [
      app: :moco,
      version: @version,
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      name: "Moco",
      description: "Elixir client for the MOCO REST API (mocoapp.com)",
      source_url: @source_url,
      docs: docs(),
      package: package(),
      elixirc_paths: elixirc_paths(Mix.env())
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:req, "~> 0.5"},
      {:jason, "~> 1.4"}
    ]
  end

  defp docs do
    [
      main: "Moco",
      extras: ["README.md", "PLAN.md"],
      groups_for_modules: [
        Core: [
          Moco,
          Moco.Client,
          Moco.Response,
          Moco.Pagination,
          Moco.Error
        ],
        "Projects & Tasks": [
          Moco.Projects,
          Moco.ProjectTasks,
          Moco.ProjectContracts,
          Moco.ProjectExpenses,
          Moco.ProjectRecurringExpenses,
          Moco.ProjectPaymentSchedules,
          Moco.ProjectGroups
        ],
        "Time Tracking": [
          Moco.Activities,
          Moco.UserPresences
        ],
        "Users & Teams": [
          Moco.Users,
          Moco.UserEmployments,
          Moco.UserHolidays,
          Moco.UserWorkTimeAdjustments,
          Moco.UserRoles,
          Moco.Units
        ],
        CRM: [
          Moco.Companies,
          Moco.Contacts,
          Moco.Deals,
          Moco.DealCategories
        ],
        "Invoicing & Offers": [
          Moco.Invoices,
          Moco.InvoicePayments,
          Moco.InvoiceReminders,
          Moco.Offers
        ],
        Purchasing: [
          Moco.Purchases,
          Moco.PurchaseCategories,
          Moco.PurchaseDrafts,
          Moco.PurchasePayments,
          Moco.Receipts
        ],
        "Planning & Scheduling": [
          Moco.Schedules,
          Moco.PlanningEntries
        ],
        "Tags & Comments": [
          Moco.Tags,
          Moco.Taggings,
          Moco.Comments
        ],
        "Reports & Finance": [
          Moco.Reports,
          Moco.VatCodes
        ],
        "Account Settings": [
          Moco.Account.FixedCosts,
          Moco.Account.HourlyRates,
          Moco.Account.InternalHourlyRates,
          Moco.Account.CustomProperties,
          Moco.Account.TaskTemplates,
          Moco.Account.ExpenseTemplates,
          Moco.Account.CatalogServices,
          Moco.Account.WebHooks
        ],
        Authentication: [
          Moco.Session,
          Moco.Profile
        ]
      ]
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url}
    ]
  end
end
