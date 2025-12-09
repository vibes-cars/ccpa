defmodule CCPA.CCPA do
  @moduledoc """
  CCPA module for processing requests
  """

  alias CcpaApp.Requests
  alias CcpaApp.Leads
  #alias CcpaApp.RepoSiteNC
  alias CcpaApp.RepoReportingNC
  alias CcpaApp.RepoReportingLeads
  #alias CcpaApp.RepoLeads
  require Logger

  def process_emails(emails) do
    Logger.info("Processing #{length(emails)} emails for CCPA compliance")

    results = for email <- emails do
      process_single_email(email)
    end |> List.flatten()

    Logger.info("Results: #{inspect(results)}")

    # Build summary message
    build_simple_results_message(results)
  end

  @doc """
  Process a single email across all configured databases
  Returns a list of results for that email
  """
  def process_single_email(email) do
    Logger.info("Processing email: #{email}")

    results = [
      Requests.obfuscate_requests(email, RepoReportingNC, "ReportingNC"),
      #Requests.obfuscate_requests(email, RepoSiteNC, "SiteNC"),
      Leads.obfuscate_leads(email, RepoReportingLeads, "ReportingLeads"),
      #Leads.obfuscate_leads(email, RepoLeads, "Leads")
    ]

    Logger.info("Results for #{email}: #{inspect(results)}")
    results
  end

  defp build_simple_results_message(results) do
    messages = results
    |> Enum.map(fn
      {:ok, :requests, email, count, repo_name} ->
        "email #{email} had #{count} obfuscated requests in #{repo_name}"

      {:error, :requests, email, reason, repo_name} ->
        reason_str = case reason do
          %{message: msg} -> msg
          other -> inspect(other)
        end
        "email #{email} failed with error: #{reason_str} in #{repo_name}"

      {:ok, :leads, email, count, repo_name} ->
        "email #{email} had #{count} obfuscated leads in #{repo_name}"

      {:error, :leads, email, reason, repo_name} ->
        reason_str = case reason do
          %{message: msg} -> msg
          other -> inspect(other)
        end
        "email #{email} failed with error: #{reason_str} in #{repo_name}"
    end)

    case messages do
      [] -> "No emails processed"
      _ -> Enum.join(messages, ", ")
    end
  end

end
