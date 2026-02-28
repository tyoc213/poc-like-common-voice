defmodule HelloWeb.TextController do
  use HelloWeb, :controller

  def create(conn, params) do
    text = params["text"]
    language = params["language"]
    user_id = conn.assigns[:current_user].id

    # Save text to database
    %Text{}
    |> Text.changeset(%{text: text, language: language, user_id: user_id})
    |> Hello.repo().insert()

    json(conn, %{status: "success"})
  end
end