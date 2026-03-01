#!/usr/bin/env elixir

# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Hello.Repo.insert!(%Hello.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias Hello.Accounts
alias Hello.Repo

# Clear existing languages (in case re-running)
Repo.delete_all(Hello.Language)

# Seed initial languages
languages = [
  %{
    name: "English",
    code: "en",
    is_active: true
  },
  %{
    name: "Spanish", 
    code: "es",
    is_active: true
  },
  %{
    name: "French",
    code: "fr",
    is_active: true
  }
]

for lang <- languages do
  case Accounts.create_language(lang) do
    {:ok, _} -> IO.puts("Created language: #{lang.name}")
    {:error, changeset} -> IO.puts("Error creating #{lang.name}: #{inspect(changeset.errors)}")
  end
end

IO.puts("Language seeding complete!")
