defmodule HelloWeb.PageControllerNewUserLanguageTest do
  use HelloWeb.ConnCase
  import Ecto.Query, warn: false
  import Hello.AccountsFixtures

  describe "new user without language preference" do
    setup [:seed_languages, :log_in_new_user]

    test "GET /dashboard shows default language for new user", %{conn: conn} do
      # Visit dashboard - should automatically set first language
      conn = get(conn, "/dashboard")
      
      # Should show a language (the first one from the database)
      html = html_response(conn, 200)
      assert html =~ "Current Language:"
      # Should show one of the seeded languages
      assert html =~ "English" or html =~ "Spanish" or html =~ "French"
    end

    test "POST /create-text uses user's preferred language", %{conn: conn, user: user} do
      # User should already have a preferred language from registration
      preferred_lang = Hello.Accounts.get_user_preferred_language(user)
      assert preferred_lang in ["English", "Spanish", "French"]
      
      # Create text without specifying language
      conn = post(conn, "/create-text", %{"text" => "Test text"})
      
      # Check if we were redirected (success) or if there's an error
      if redirected_to(conn) == "/dashboard" do
        # Follow redirect
        conn = get(conn, "/dashboard")
        
        # Check that text was created with the user's preferred language
        texts = Hello.Repo.all(from(t in Hello.Text, order_by: [desc: :inserted_at]))
        assert length(texts) > 0
        text = List.first(texts)
        assert text.language != nil
        assert text.language == preferred_lang
      else
        # Check flash messages for errors
        IO.inspect(conn.assigns[:flash], label: "Flash messages")
        flunk("Text creation failed, not redirected to dashboard")
      end
    end

    test "POST /change-language works for new user", %{conn: conn} do
      # Change to Spanish
      conn = post(conn, "/change-language", %{"language" => "Spanish"})
      
      assert redirected_to(conn) == "/dashboard"
      
      # Follow redirect
      conn = get(conn, "/dashboard")
      
      # Should show Spanish as preferred language
      assert html_response(conn, 200) =~ "Spanish"
    end

    test "multiple language switches work correctly", %{conn: conn} do
      # Change to Spanish
      conn = post(conn, "/change-language", %{"language" => "Spanish"})
      conn = get(conn, "/dashboard")
      assert html_response(conn, 200) =~ "Spanish"
      
      # Change to French
      conn = post(conn, "/change-language", %{"language" => "French"})
      conn = get(conn, "/dashboard")
      assert html_response(conn, 200) =~ "French"
      
      # Change back to English
      conn = post(conn, "/change-language", %{"language" => "English"})
      conn = get(conn, "/dashboard")
      assert html_response(conn, 200) =~ "English"
    end
  end

  defp log_in_new_user(%{conn: conn}) do
    # Create a new user without setting a preferred language
    user = user_fixture()
    conn = do_log_in_user(conn, user)
    {:ok, conn: conn, user: user}
  end

  defp do_log_in_user(conn, user) do
    token = Hello.Accounts.generate_user_session_token(user)
    conn
    |> Phoenix.ConnTest.init_test_session(%{user_token: token})
  end

  defp seed_languages(_) do
    # Seed languages if they don't exist
    languages = Hello.Accounts.list_languages()
    
    if Enum.empty?(languages) do
      languages_to_seed = [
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
      
      for lang <- languages_to_seed do
        Hello.Accounts.create_language(lang)
      end
    end
    
    :ok
  end
end
