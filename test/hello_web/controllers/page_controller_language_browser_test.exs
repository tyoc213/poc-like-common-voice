defmodule HelloWeb.PageControllerLanguageBrowserTest do
  use HelloWeb.ConnCase
  import Ecto.Query, warn: false
  import Hello.AccountsFixtures

  describe "language change in browser" do
    setup [:log_in_user]

    test "changing language via browser form updates database", %{conn: conn, user: user} do
      # Verify user starts with no preferred language
      assert Hello.Accounts.get_user_preferred_language(user) == nil
      
      # Visit dashboard
      conn = get(conn, "/dashboard")
      
      # Change language to French via form submission
      conn = post(conn, "/change-language", %{"language" => "French"})
      
      # Should redirect to dashboard
      assert redirected_to(conn) == "/dashboard"
      
      # Follow redirect
      conn = get(conn, "/dashboard")
      
      # Verify French is displayed
      assert html_response(conn, 200) =~ "French"
      
      # Verify user's preferred_language field is updated in database
      updated_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert updated_user.preferred_language == "French"
      
      # Verify a record was created in user_languages table
      french_record = Hello.Repo.get_by(Hello.UserLanguage, user_id: user.id, language: "French", is_preferred: true)
      assert french_record != nil
      assert french_record.changed_at != nil
      
      # Change to Spanish
      conn = post(conn, "/change-language", %{"language" => "Spanish"})
      conn = get(conn, "/dashboard")
      
      # Verify Spanish is now displayed
      assert html_response(conn, 200) =~ "Spanish"
      
      # Verify user's preferred_language is updated
      updated_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert updated_user.preferred_language == "Spanish"
      
      # Verify both French and Spanish records exist
      french_history = Hello.Repo.get_by(Hello.UserLanguage, user_id: user.id, language: "French")
      assert french_history != nil
      assert french_history.is_preferred == false  # No longer preferred
      
      spanish_current = Hello.Repo.get_by(Hello.UserLanguage, user_id: user.id, language: "Spanish", is_preferred: true)
      assert spanish_current != nil
      assert spanish_current.is_preferred == true
      
      # Verify we have 2 language records
      all_languages = Hello.Repo.all(from ul in Hello.UserLanguage, where: ul.user_id == ^user.id)
      assert length(all_languages) == 2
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
