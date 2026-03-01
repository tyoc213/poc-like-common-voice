defmodule Hello.Repo.Migrations.CreateLanguagesTable do
  use Ecto.Migration

  def change do
    create table(:languages) do
      add :name, :string, null: false
      add :code, :string, null: false
      add :is_active, :boolean, default: true

      timestamps(type: :utc_datetime)
    end

    create unique_index(:languages, [:code])
  end
end