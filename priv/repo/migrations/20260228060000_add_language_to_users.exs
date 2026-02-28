defmodule Hello.Repo.Migrations.AddLanguageToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :default_language, :string
      add :preferred_language, :string
    end

    create index(:users, [:default_language])
    create index(:users, [:preferred_language])
  end
end