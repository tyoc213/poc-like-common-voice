defmodule Hello.Voice do
  use Ecto.Schema
  import Ecto.Changeset

  schema "voices" do
    field :voice_url, :string
    field :text_id, :integer
    field :status, :string, default: "pending"
    field :user_id, :integer

    timestamps()
  end

  def changeset(voice, params \\%{}) do
    voice
    |> cast(params, [:voice_url, :text_id, :user_id])
    |> validate_required([:voice_url, :text_id, :user_id])
  end

  def approve(_voice_id) do
    # Implementation will be added later
    :ok
  end

  def reject(_voice_id) do
    # Implementation will be added later
    :ok
  end
end