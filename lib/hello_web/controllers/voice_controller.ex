defmodule HelloWeb.VoiceController do
  use HelloWeb, :controller

  def create(conn, %{"voice_url" => voice_url, "text_id" => text_id}) do
    user_id = conn.assigns[:current_user].id

    attrs = %{
      voice_url: voice_url,
      text_id: text_id,
      user_id: user_id
    }

    case AppBusinessContext.create_voice(attrs) do
      {:ok, voice} -> json(conn, %{status: "success", id: voice.id})
      {:error, _changeset} -> json(conn, %{errors: "validation failed"})
    end
  end

  def list_by_text(conn, %{"text_id" => text_id}) do
    voices = AppBusinessContext.list_voices_by_text(String.to_integer(text_id))
    
    conn
    |> put_resp_header("content-type", "application/json")
    |> send_resp(200, Jason.encode!(%{voices: voices}))
  end
end