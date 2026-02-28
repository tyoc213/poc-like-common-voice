defmodule Hello.UserLanguage do
  use Ecto.Schema
  import Ecto.Changeset

  schema "user_languages" do
    field :language, :string
    field :is_preferred, :boolean, default: false
    field :changed_at, :utc_datetime
    
    belongs_to :user, Hello.Accounts.User
    
    timestamps()
  end

  def changeset(user_language, params) do
    user_language
    |> cast(params, [:language, :is_preferred, :changed_at, :user_id])
    |> validate_required([:language, :user_id, :changed_at])
  end
end