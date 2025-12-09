defmodule CcpaApp.RepoSiteNC do
  use Ecto.Repo,
    otp_app: :ccpa_app,
    adapter: Ecto.Adapters.MyXQL
end
