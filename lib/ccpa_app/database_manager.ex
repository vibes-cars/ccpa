defmodule CcpaApp.DatabaseManager do
  @moduledoc """
  Manager module to demonstrate usage of multiple database connections
  """

  alias CcpaApp.{Repo, RepoRequests, RepoLeads, RepoAnalytics, RepoReporting}

  @doc """
  Example function showing how to query multiple databases
  """
  def get_user_data(email) do
    # Query different databases in parallel
    tasks = [
      Task.async(fn -> get_from_requests(email) end),
      Task.async(fn -> get_from_leads(email) end),
      Task.async(fn -> get_from_analytics(email) end),
      Task.async(fn -> get_from_reporting(email) end)
    ]

    # Wait for all results
    results = Task.await_many(tasks, 5000)

    %{
      requests: Enum.at(results, 0),
      leads: Enum.at(results, 1),
      analytics: Enum.at(results, 2),
      reporting: Enum.at(results, 3)
    }
  end

  defp get_from_requests(email) do
    query = "SELECT * FROM requests WHERE email = ?"
    case Ecto.Adapters.SQL.query(RepoRequests, query, [email]) do
      {:ok, result} -> {:ok, result}
      {:error, reason} -> {:error, reason}
    end
  end

  defp get_from_leads(email) do
    query = "SELECT * FROM leads WHERE email = ?"
    case Ecto.Adapters.SQL.query(RepoLeads, query, [email]) do
      {:ok, result} -> {:ok, result}
      {:error, reason} -> {:error, reason}
    end
  end

  defp get_from_analytics(email) do
    query = "SELECT * FROM user_events WHERE email = ?"
    case Ecto.Adapters.SQL.query(RepoAnalytics, query, [email]) do
      {:ok, result} -> {:ok, result}
      {:error, reason} -> {:error, reason}
    end
  end

  defp get_from_reporting(email) do
    query = "SELECT * FROM reports WHERE email = ?"
    case Ecto.Adapters.SQL.query(RepoReporting, query, [email]) do
      {:ok, result} -> {:ok, result}
      {:error, reason} -> {:error, reason}
    end
  end

  @doc """
  Test all database connections
  """
  def test_all_connections do
    repos = [
      {Repo, "Main DB"},
      {RepoRequests, "Requests DB"},
      {RepoLeads, "Leads DB"},
      {RepoAnalytics, "Analytics DB"},
      {RepoReporting, "Reporting DB"}
    ]

    for {repo, name} <- repos do
      case Ecto.Adapters.SQL.query(repo, "SELECT 1", []) do
        {:ok, _} ->
          IO.puts("✅ #{name} connected successfully")
        {:error, reason} ->
          IO.puts("❌ #{name} connection failed: #{inspect(reason)}")
      end
    end
  end
end
