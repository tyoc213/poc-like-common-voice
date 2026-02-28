defmodule Hello.Repo.Migrations.CreateTextsTable do
  use Ecto.Migration

  def change do
    create table(:texts) do
      add :text, :text, null: false
      add :language, :string, null: false
      add :status, :string, default: "pending", null: false
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:texts, [:language])
    create index(:texts, [:status])
    create index(:texts, [:user_id])
  end
end