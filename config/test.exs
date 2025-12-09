import Config

# Configure your test databases
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :ccpa_app, CcpaApp.RepoSiteNC,
  username: "root",
  password: "password",
  hostname: "localhost",
  database: "site_nc_test#{System.get_env("MIX_TEST_PARTITION")}",
  port: 3306,
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

config :ccpa_app, CcpaApp.RepoReportingNC,
  username: "root",
  password: "password",
  hostname: "localhost",
  database: "reporting_nc_test#{System.get_env("MIX_TEST_PARTITION")}",
  port: 3306,
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

config :ccpa_app, CcpaApp.RepoLeads,
  username: "root",
  password: "password",
  hostname: "localhost",
  database: "leads_test#{System.get_env("MIX_TEST_PARTITION")}",
  port: 3306,
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

config :ccpa_app, CcpaApp.RepoReportingLeads,
  username: "root",
  password: "password",
  hostname: "localhost",
  database: "reporting_leads_test#{System.get_env("MIX_TEST_PARTITION")}",
  port: 3306,
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :ccpa_app, CcpaAppWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "9GivHjU+bolTnZLxXQ1R0hTg+VtJ17jva2+AKimSmXrmBndlyUFm0jWUyQcscy2c",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true
