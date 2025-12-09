defmodule CcpaApp.Requests do
  @moduledoc """
  Module to interact with existing request table
  """

  import Ecto.Query
  alias CcpaApp.Schemas.Request

  @doc """
  Find requests by email address
  """
  def find_by_email(email, repo) do
    query = from r in Request,
      where: r.post_email == ^email

    repo.all(query)
  end

  @doc """
  Update requests to obfuscate data for a given email
  """
  def obfuscate_requests(email, repo, repo_name) do
    obfuscated_phone = "***-***-****"
    obfuscated_address = "*** *** ***"
    obfuscated_first_name = "***"
    obfuscated_last_name = "***"

    query = from r in Request,
      where: r.post_email == ^email

    case repo.update_all(query, set: [
      post_address: obfuscated_address,
      post_phone: obfuscated_phone,
      post_name_first: obfuscated_first_name,
      post_name_last: obfuscated_last_name
    ]) do
      {count, _} ->
        {:ok, :requests, email, count, repo_name}

      _error ->
        {:error, :requests, email, "Update failed", repo_name}
    end
  rescue
    error ->
      {:error, :requests, email, error, repo_name}
  end

  @doc """
  Check if requests table exists and is accessible
  """
  def test_connection(repo) do
    query = from r in Request, limit: 1

    case repo.all(query) do
      _ -> :ok
    end
  rescue
    error -> {:error, error}
  end
end
