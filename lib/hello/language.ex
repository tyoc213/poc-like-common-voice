defmodule Hello.Language do
  use Ecto.Schema
  import Ecto.Changeset

  schema "languages" do
    field :name, :string
    field :code, :string
    field :is_active, :boolean, default: true

    timestamps(type: :utc_datetime)
  end

  @doc """
  Creates a changeset for creating/updating a language.
  """
  def changeset(language, params) do
    language
    |> cast(params, [:name, :code, :is_active])
    |> validate_required([:name, :code])
    |> unique_constraint(:code)
  end
end