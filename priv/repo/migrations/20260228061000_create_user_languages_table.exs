defmodule Hello.Repo.Migrations.CreateUserLanguagesTable do
  use Ecto.Migration

  def change do
    create table(:user_languages) do
      add :user_id, references(:users, on_delete: :nothing), null: false
      add :language, :string, null: false
      add :is_preferred, :boolean, default: false
      add :changed_at, :utc_datetime, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:user_languages, [:user_id])
    create index(:user_languages, [:language])
  end
end