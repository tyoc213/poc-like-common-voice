defmodule Hello.AccountsRegistrationLanguageTest do
  use Hello.DataCase
  import Hello.AccountsFixtures

  describe "user registration with language" do
    setup do
      # Seed languages first
      languages = [
        %{
          name: "English",
          code: "en",
          is_active: true
        },
        %{
          name: "Spanish",
          code: "es",
          is_active: true
        }
      ]
      
      for lang <- languages do
        Hello.Accounts.create_language(lang)
      end
      
      :ok
    end

    test "new user gets first language as default preferred language" do
      attrs = %{
        email: "newuser@example.com",
        password: "hello123456789"
      }
      
      {:ok, user} = Hello.Accounts.register_user(attrs)
      
      # Reload user from database to get updated preferred_language
      user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      
      # User should have preferred_language set to first language (English)
      assert user.preferred_language == "English"
      
      # Check that a record was created in user_languages table
      lang_record = Hello.Repo.get_by(Hello.UserLanguage, user_id: user.id, language: "English", is_preferred: true)
      assert lang_record != nil
    end

    test "user registration fails gracefully if no languages exist" do
      # Delete all languages
      Hello.Repo.delete_all(Hello.Language)
      
      attrs = %{
        email: "testuser@example.com",
        password: "hello123456789"
      }
      
      # Should still be able to register even if no languages exist
      {:ok, user} = Hello.Accounts.register_user(attrs)
      
      # User should not have a preferred language set
      user = Hello.Repo.get!(Hello.Accounts.User, user.id)
      assert user.preferred_language == nil
    end
  end
end
