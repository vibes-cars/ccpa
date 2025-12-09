defmodule CcpaApp.Schemas.Request do
  @moduledoc """
  Schema for the request table
  """
  use Ecto.Schema

  @primary_key {:id, :id, autogenerate: true}
  schema "request" do
    field :post_email, :string
    field :post_address, :string
    field :post_phone, :string
    field :post_name_first, :string
    field :post_name_last, :string
    # Add other fields as needed
  end
end
