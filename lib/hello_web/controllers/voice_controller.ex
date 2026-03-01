defmodule HelloWeb.VoiceController do
  use HelloWeb, :controller
  import Ecto.Query, warn: false

  def create(conn, %{"voice_blob" => voice_blob, "text_id" => text_id}) do
    user_id = conn.assigns[:current_scope].user.id

    # Save the voice blob using the configured storage backend
    timestamp = DateTime.utc_now() |> DateTime.to_iso8601()
    filename = "voice_#{text_id}_#{timestamp}.wav"
    
    # Upload to storage (works with local or S3)
    voice_url = Hello.Storage.upload(voice_blob, filename)

    attrs = %{
      voice_url: voice_url,
      text_id: text_id,
      user_id: user_id
    }

    case AppBusinessContext.create_voice(attrs) do
      {:ok, _voice} -> 
        conn
        |> put_flash(:info, "Voice recording uploaded successfully!")
        |> redirect(to: "/dashboard")
      {:error, _changeset} -> 
        conn
        |> put_flash(:error, "Failed to upload voice recording")
        |> redirect(to: "/dashboard")
    end
  end

  def get_text_for_recording(conn, _params) do
    user = conn.assigns[:current_scope].user
    
    # Get user's preferred language
    preferred_language = Hello.Accounts.get_user_preferred_language(user)
    
    if preferred_language do
      # Get a random text from the user's language that doesn't have a voice recording yet
      text = 
        from(t in Hello.Text, 
          left_join: v in Hello.Voice, on: v.text_id == t.id,
          where: t.language == ^preferred_language and t.user_id == ^user.id,
          where: is_nil(v.id),
          order_by: fragment("RANDOM()"),
          limit: 1
        )
        |> Hello.Repo.one()
      
      if text do
        conn
        |> put_resp_header("content-type", "application/json")
        |> send_resp(200, Jason.encode!(%{text: text}))
      else
        conn
        |> put_resp_header("content-type", "application/json")
        |> send_resp(200, Jason.encode!(%{text: nil}))
      end
    else
      conn
      |> put_resp_header("content-type", "application/json")
      |> send_resp(200, Jason.encode!(%{text: nil}))
    end
  end

  def list_by_text(conn, %{"text_id" => text_id}) do
    voices = AppBusinessContext.list_voices_by_text(String.to_integer(text_id))
    
    conn
    |> put_resp_header("content-type", "application/json")
    |> send_resp(200, Jason.encode!(%{voices: voices}))
  end
end