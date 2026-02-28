defmodule Hello.Text do
  use Ecto.Schema
  import Ecto.Changeset

  schema "texts" do
    field :text, :string
    field :language, :string
    field :status, :string, default: "pending"
    field :user_id, :integer

    timestamps()
  end

  def changeset(text, params \\%{}) do
    text
    |> cast(params, [:text, :language, :user_id])
    |> validate_required([:text, :language, :user_id])
  end

  def approve(_text_id) do
    # Implementation will be added later
    :ok
  end

  def reject(_text_id) do
    # Implementation will be added later
    :ok
  end
end