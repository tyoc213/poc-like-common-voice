defmodule HelloWeb.VoiceControllerTest do
  use HelloWeb.ConnCase
  import Ecto.Query, warn: false
  import Hello.AccountsFixtures

  describe "voice recording upload" do
    setup [:log_in_user, :create_text]

    test "POST /create-voice uploads voice recording", %{conn: conn, user: user, text: text} do
      # Create a temporary WAV file for testing
      temp_file = "/tmp/test_recording_#{System.unique_integer()}.wav"
      File.write!(temp_file, "test audio data")
      
      # Create a Plug.Upload struct
      voice_blob = %Plug.Upload{
        content_type: "audio/wav",
        filename: "test_recording.wav",
        path: temp_file
      }
      
      # Upload the voice recording
      conn = post(conn, "/create-voice", %{
        "voice_blob" => voice_blob,
        "text_id" => text.id
      })
      
      # Should redirect to dashboard
      assert redirected_to(conn) == "/dashboard"
      
      # Verify the voice recording was created in the database
      voices = Hello.Repo.all(from v in Hello.Voice, where: v.text_id == ^text.id and v.user_id == ^user.id)
      assert length(voices) == 1
      
      voice = hd(voices)
      assert voice.voice_url =~ "/uploads/voice_#{text.id}_"
      assert voice.voice_url =~ ".wav"
      assert voice.text_id == text.id
      assert voice.user_id == user.id
      assert voice.status == "pending"
      
      # Clean up
      File.rm!(temp_file)
    end
  end

  defp log_in_user(%{conn: conn}) do
    user = user_fixture()
    conn = do_log_in_user(conn, user)
    {:ok, conn: conn, user: user}
  end

  defp create_text(%{conn: conn, user: user}) do
    # Create a text for the user
    attrs = %{
      text: "Test text for voice recording",
      language: "English",
      user_id: user.id
    }
    
    {:ok, text} = AppBusinessContext.create_text(attrs)
    {:ok, conn: conn, text: text}
  end

  defp do_log_in_user(conn, user) do
    token = Hello.Accounts.generate_user_session_token(user)
    conn
    |> Phoenix.ConnTest.init_test_session(%{user_token: token})
  end
end
