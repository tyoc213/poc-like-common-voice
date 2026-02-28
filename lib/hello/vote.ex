defmodule Hello.Vote do
  use Ecto.Schema
  import Ecto.Changeset

  schema "votes" do
    field :target_id, :integer
    field :target_type, :string
    field :vote_type, :string
    field :user_id, :integer

    timestamps()
  end

  def changeset(vote, params \\%{}) do
    vote
    |> cast(params, [:target_id, :target_type, :vote_type, :user_id])
    |> validate_required([:target_id, :target_type, :vote_type, :user_id])
  end

  def count_up_votes_for_text(_text_id) do
    # Implementation will be added later
    0
  end

  def count_down_votes_for_text(_text_id) do
    # Implementation will be added later
    0
  end

  def count_up_votes_for_voice(_voice_id) do
    # Implementation will be added later
    0
  end

  def count_down_votes_for_voice(_voice_id) do
    # Implementation will be added later
    0
  end
end