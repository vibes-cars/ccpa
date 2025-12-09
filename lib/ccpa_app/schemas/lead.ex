defmodule CcpaApp.Schemas.Lead do
  @moduledoc """
  Schema for the leads table
  """
  use Ecto.Schema

  @primary_key {:id, :id, autogenerate: true}
  schema "leads" do
    field :email, :string
    field :address, :string
    field :phone, :string
    field :name_first, :string
    field :name_last, :string
    # Add other fields as needed
  end
end
