defmodule CcpaApp.Leads do
  @moduledoc """
  Module to interact with existing leads table
  """

  import Ecto.Query
  alias CcpaApp.Schemas.Lead

  @doc """
  Find leads by email address
  """
  def find_by_email(email, repo) do
    query = from l in Lead,
      where: l.email == ^email

    repo.all(query)
  end

  @doc """
  Update leads to obfuscate data for a given email
  """
  def obfuscate_leads(email, repo, repo_name) do
    obfuscated_phone = "***-***-****"
    obfuscated_address = "*** *** ***"
    obfuscated_first_name = "***"
    obfuscated_last_name = "***"

    query = from l in Lead,
      where: l.email == ^email

    case repo.update_all(query, set: [
      address: obfuscated_address,
      phone: obfuscated_phone,
      name_first: obfuscated_first_name,
      name_last: obfuscated_last_name
    ]) do
      {count, _} ->
        {:ok, :leads, email, count, repo_name}

      _error ->
        {:error, :leads, email, "Update failed", repo_name}
    end
  rescue
    error ->
      {:error, :leads, email, error, repo_name}
  end

  @doc """
  Check if leads table exists and is accessible
  """
  def test_connection(repo) do
    query = from l in Lead, limit: 1

    case repo.all(query) do
      _ -> :ok
    end
  rescue
    error -> {:error, error}
  end
end
