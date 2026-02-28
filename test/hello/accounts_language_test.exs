defmodule Hello.AccountsLanguageTest do
  use Hello.DataCase

  alias Hello.Accounts
  alias Hello.UserLanguage

  describe "language preference tracking" do
    setup do
      %{
        user: insert_user()
      }
    end

    test "sets user's preferred language and creates record", %{user: user} do
      # Set first language
      {:ok, updated_user} = Accounts.set_user_preferred_language(user, "English")
      
      assert updated_user.preferred_language == "English"
      
      # Check that a record was created in user_languages table
      lang_record = Hello.Repo.get_by(UserLanguage, user_id: user.id, language: "English", is_preferred: true)
      assert lang_record != nil
      assert lang_record.changed_at != nil
    end

    test "updating language preference creates new record and updates most recent", %{user: user} do
      # Set first language
      {:ok, _user1} = Accounts.set_user_preferred_language(user, "English")
      
      # Get the first record
      first_record = Hello.Repo.get_by(UserLanguage, user_id: user.id, language: "English", is_preferred: true)
      assert first_record != nil
      
      # Set second language
      {:ok, updated_user2} = Accounts.set_user_preferred_language(user, "Spanish")
      
      assert updated_user2.preferred_language == "Spanish"
      
      # Check that the first record is no longer preferred
      first_record_after = Hello.Repo.get(UserLanguage, first_record.id)
      assert first_record_after.is_preferred == false
      
      # Check that a new record was created for Spanish
      spanish_record = Hello.Repo.get_by(UserLanguage, user_id: user.id, language: "Spanish", is_preferred: true)
      assert spanish_record != nil
      assert spanish_record.changed_at >= first_record.changed_at
    end

    test "getting preferred language returns most recent", %{user: user} do
      # Set multiple languages
      {:ok, _} = Accounts.set_user_preferred_language(user, "English")
      {:ok, _} = Accounts.set_user_preferred_language(user, "Spanish")
      {:ok, _} = Accounts.set_user_preferred_language(user, "French")
      
      # Get preferred language - should return most recent
      preferred_lang = Accounts.get_user_preferred_language(user)
      assert preferred_lang == "French"
    end
  end

  defp insert_user do
    %{
      email: unique_email(),
      password: "hello123456789",
      confirmed_at: DateTime.utc_now()
    }
    |> Hello.Accounts.register_user()
    |> case do
      {:ok, user} -> user
      {:error, _changeset} -> flunk("Could not register user")
    end
  end

  defp unique_email do
    "test#{System.unique_integer([:positive])}@example.com"
  end
end