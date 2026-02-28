defmodule Hello.Repo.Migrations.CreateVoicesTable do
  use Ecto.Migration

  def change do
    create table(:voices) do
      add :voice_url, :string, null: false
      add :text_id, references(:texts, on_delete: :nothing), null: false
      add :status, :string, default: "pending", null: false
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:voices, [:text_id])
    create index(:voices, [:user_id])
  end
end