defmodule HelloWeb.VoiceController do
  use HelloWeb, :controller

  def create(conn, params) do
    voice_url = params["voice_url"]
    text_id = params["text_id"]
    user_id = conn.assigns[:current_user].id

    # Save voice recording to database
    %Voice{}
    |> Voice.changeset(%{voice_url: voice_url, text_id: text_id, user_id: user_id})
    |> Hello.repo().insert()

    json(conn, %{status: "success"})
  end
end