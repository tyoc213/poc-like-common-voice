defmodule HelloWeb.PageControllerLanguageHistoryTest do
  use HelloWeb.ConnCase
  import Ecto.Query, warn: false
  import Hello.AccountsFixtures

  describe "language history tracking" do
    setup [:log_in_user_with_language_history]

    test "language history maintains all previous languages including duplicates", %{conn: conn, user: user} do
      # User starts with Spanish as preferred language
      assert Hello.Accounts.get_user_preferred_language(user) == "Spanish"
      
      # Change to French
      conn = post(conn, "/change-language", %{"language" => "French"})
      conn = get(conn, "/dashboard")
      
      # Verify French is now preferred
      assert html_response(conn, 200) =~ "French"
      updated_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert updated_user.preferred_language == "French"
      
      # Larger delay to ensure different timestamps
      Process.sleep(500)
      
      # Change to English
      conn = post(conn, "/change-language", %{"language" => "English"})
      conn = get(conn, "/dashboard")
      
      # Verify English is now preferred
      assert html_response(conn, 200) =~ "English"
      updated_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert updated_user.preferred_language == "English"
      
      # Small delay to ensure different timestamps
      Process.sleep(10)
      
      # Change back to Spanish (should create a new record, not update the old one)
      conn = post(conn, "/change-language", %{"language" => "Spanish"})
      conn = get(conn, "/dashboard")
      
      # Verify Spanish is now preferred again
      assert html_response(conn, 200) =~ "Spanish"
      updated_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert updated_user.preferred_language == "Spanish"
      
      # Verify we have 4 language records (including the duplicate Spanish)
      # Use both changed_at and id for deterministic ordering
      all_languages = Hello.Repo.all(from ul in Hello.UserLanguage, where: ul.user_id == ^user.id, order_by: [desc: ul.changed_at, desc: ul.id])
      assert length(all_languages) == 4
      
      # Verify all expected languages are present
      languages = all_languages |> Enum.map(&(&1.language))
      assert "Spanish" in languages
      assert "English" in languages
      assert "French" in languages
      
      # Verify only one record is preferred (the newest Spanish)
      preferred_records = Hello.Repo.all(from ul in Hello.UserLanguage, where: ul.user_id == ^user.id and ul.is_preferred == true)
      assert length(preferred_records) == 1
      assert hd(preferred_records).language == "Spanish"
      
      # Verify the preferred record is the newest one
      newest_record = hd(all_languages)
      preferred_record = hd(preferred_records)
      assert newest_record.id == preferred_record.id
    end

    test "changing language multiple times maintains complete history", %{conn: conn, user: user} do
      # Start with Spanish
      assert Hello.Accounts.get_user_preferred_language(user) == "Spanish"
      
      # Change through multiple languages
      languages = ["French", "English", "Spanish", "French", "English"]
      
      for lang <- languages do
        conn = post(conn, "/change-language", %{"language" => lang})
        conn = get(conn, "/dashboard")
        
        # Larger delay to ensure different timestamps
        Process.sleep(500)
        
        # Verify the current language is displayed
        assert html_response(conn, 200) =~ lang
        
        # Verify the user's preferred_language is updated
        updated_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
        assert updated_user.preferred_language == lang
        
        # Verify only the current language is preferred
        preferred_count = Hello.Repo.all(from ul in Hello.UserLanguage, where: ul.user_id == ^user.id and ul.is_preferred == true) |> length()
        assert preferred_count == 1
      end
      
      # Final verification: English should be preferred and all history preserved
      final_user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert final_user.preferred_language == "English"
      
      # We should have 6 language records (1 initial + 5 changes)
      # Use both changed_at and id for deterministic ordering
      all_languages = Hello.Repo.all(from ul in Hello.UserLanguage, where: ul.user_id == ^user.id, order_by: [desc: ul.changed_at, desc: ul.id])
      assert length(all_languages) == 6
      
      # Verify all expected languages are present
      languages = all_languages |> Enum.map(&(&1.language))
      assert "English" in languages
      assert "Spanish" in languages
      assert "French" in languages
      
      # Verify only one record is preferred (the newest English)
      preferred_records = Hello.Repo.all(from ul in Hello.UserLanguage, where: ul.user_id == ^user.id and ul.is_preferred == true)
      assert length(preferred_records) == 1
      assert hd(preferred_records).language == "English"
      
      # Verify the preferred record is the newest one
      newest_record = hd(all_languages)
      preferred_record = hd(preferred_records)
      assert newest_record.id == preferred_record.id
    end
  end

  defp log_in_user_with_language_history(%{conn: conn}) do
    user = user_fixture()
    
    # Set up initial language with proper history
    {:ok, _} = Hello.Accounts.set_user_preferred_language(user, "Spanish")
    
    conn = do_log_in_user(conn, user)
    {:ok, conn: conn, user: user}
  end

  defp do_log_in_user(conn, user) do
    token = Hello.Accounts.generate_user_session_token(user)
    conn
    |> Phoenix.ConnTest.init_test_session(%{user_token: token})
  end
end
