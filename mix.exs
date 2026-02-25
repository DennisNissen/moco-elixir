defmodule Moco.MixProject do
  use Mix.Project

  @version "1.0.1"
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
      {:req, git: "https://github.com/wojtekmach/req.git", tag: "v0.3.11"},
      {:jason, git: "https://github.com/michalmuskala/jason.git", tag: "v1.4.1", override: true},
      {:plug, git: "https://github.com/elixir-plug/plug.git", tag: "v1.14.2", override: true},
      {:plug_crypto,
       git: "https://github.com/elixir-plug/plug_crypto.git", tag: "v1.2.5", override: true},
      {:mime, git: "https://github.com/elixir-plug/mime.git", tag: "v2.0.5", override: true},
      {:telemetry,
       git: "https://github.com/beam-telemetry/telemetry.git", tag: "v1.2.1", override: true},
      {:finch, git: "https://github.com/sneako/finch.git", tag: "v0.16.0", override: true},
      {:castore,
       git: "https://github.com/elixir-mint/castore.git", tag: "v1.0.4", override: true},
      {:mint, git: "https://github.com/elixir-mint/mint.git", tag: "v1.5.2", override: true},
      {:hpax, git: "https://github.com/elixir-mint/hpax.git", tag: "v0.1.2", override: true},
      {:nimble_pool,
       git: "https://github.com/dashbitco/nimble_pool.git", tag: "v1.0.0", override: true},
      {:nimble_options,
       git: "https://github.com/dashbitco/nimble_options.git", tag: "v1.0.2", override: true}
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
