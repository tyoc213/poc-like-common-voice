defmodule Hello.Repo.Migrations.CreateVotesTable do
  use Ecto.Migration

  def change do
    create table(:votes) do
      add :target_id, :integer, null: false
      add :target_type, :string, null: false  # "text" or "voice"
      add :vote_type, :string, null: false     # "up" or "down"
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:votes, [:target_id])
    create index(:votes, [:target_type])
    create index(:votes, [:user_id])
  end
end