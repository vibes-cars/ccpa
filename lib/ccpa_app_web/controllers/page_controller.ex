defmodule CcpaAppWeb.PageController do
  use CcpaAppWeb, :controller

  def home(conn, _params) do
    # The home page is often custom made,
    # so skip the default app layout.
    render(conn, :home, layout: false)
  end

  def submit_form(conn, %{"emails" => emails}) do
    # Process the emails using the CCPA module
    # Handle both newline-separated and comma-separated emails
    email_list = emails
    |> String.split(~r/[,\n]/)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))

    results = CCPA.CCPA.process_emails(email_list)

    conn

    |> put_flash(:info, inspect(results))
    |> redirect(to: ~p"/")
  end

  def submit_form(conn, _params) do
    conn
    |> put_flash(:error, "Please enter some emails")
    |> redirect(to: ~p"/")
  end
end
