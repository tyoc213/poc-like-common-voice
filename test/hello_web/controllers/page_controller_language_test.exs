defmodule HelloWeb.PageControllerLanguageTest do
  use HelloWeb.ConnCase
  import Ecto.Query, warn: false
  import Hello.AccountsFixtures

  describe "language preference flow" do
    setup [:log_in_user]

    test "GET /dashboard shows user's preferred language", %{conn: conn, user: user} do
      # Set user's preferred language to Spanish
      {:ok, _} = Hello.Accounts.set_user_preferred_language(user, "Spanish")
      
      # Visit dashboard
      conn = get(conn, "/dashboard")
      
      # Should show Spanish as preferred language
      assert html_response(conn, 200) =~ "Spanish"
    end

    test "POST /change-language updates user's preferred language", %{conn: conn, user: user} do
      # Change to French
      conn = post(conn, "/change-language", %{"language" => "French"})
      
      assert redirected_to(conn) == "/dashboard"
      
      # Follow redirect
      conn = get(conn, "/dashboard")
      
      # Should show French as preferred language
      assert html_response(conn, 200) =~ "French"
      
      # Verify user's preferred_language field is updated
      updated_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert updated_user.preferred_language == "French"
      
      # Verify a new record was created in user_languages table
      french_record = Hello.Repo.get_by(Hello.UserLanguage, user_id: user.id, language: "French", is_preferred: true)
      assert french_record != nil
      assert french_record.changed_at != nil
    end

    test "POST /create-text uses user's preferred language when not specified", %{conn: conn, user: user} do
      # Set preferred language to Spanish
      {:ok, _} = Hello.Accounts.set_user_preferred_language(user, "Spanish")
      
      # Create text without specifying language
      conn = post(conn, "/create-text", %{"text" => "Hola mundo"})
      
      assert redirected_to(conn) == "/dashboard"
      
      # Check that text was created with Spanish language
      text = Hello.Repo.one!(from(t in Hello.Text, order_by: [desc: :inserted_at]))
      assert text.language == "Spanish"
    end
  end

  defp log_in_user(%{conn: conn}) do
    user = user_fixture()
    conn = do_log_in_user(conn, user)
    {:ok, conn: conn, user: user}
  end

  defp do_log_in_user(conn, user) do
    token = Hello.Accounts.generate_user_session_token(user)
    conn
    |> Phoenix.ConnTest.init_test_session(%{user_token: token})
  end
end