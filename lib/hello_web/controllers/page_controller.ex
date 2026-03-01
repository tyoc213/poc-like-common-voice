defmodule HelloWeb.PageController do
  use HelloWeb, :controller
  import Ecto.Query, warn: false

  alias Hello.Accounts

  def home(conn, _params) do
    if conn.assigns[:current_user] do
      redirect(conn, to: "/dashboard")
    else
      render(conn, :home)
    end
  end

  def dashboard(conn, _params) do
    # Get user's preferred language for the view
    user = conn.assigns[:current_scope].user
    preferred_language = if user do
      Accounts.get_user_preferred_language(user)
    else
      nil
    end
    
    # Get all available languages for the dropdown
    languages = Accounts.list_languages()
    
    # Get a text for voice recording (if user is logged in)
    text_for_recording = if user do
      preferred_language = Accounts.get_user_preferred_language(user)
      
      if preferred_language do
        from(t in Hello.Text, 
          left_join: v in Hello.Voice, on: v.text_id == t.id,
          where: t.language == ^preferred_language and t.user_id == ^user.id,
          where: is_nil(v.id),
          order_by: fragment("RANDOM()"),
          limit: 1
        )
        |> Hello.Repo.one()
      else
        nil
      end
    else
      nil
    end
    
    conn
    |> assign(:preferred_language, preferred_language)
    |> assign(:languages, languages)
    |> assign(:text_for_recording, text_for_recording)
    |> render(:dashboard)
  end

  def change_language(conn, %{"language" => language}) do
    user = conn.assigns[:current_scope].user
    
    case Accounts.set_user_preferred_language(user, language) do
      {:ok, _user} ->
        conn
        |> put_flash(:info, "Language preference updated!")
        |> redirect(to: "/dashboard")
      {:error, _reason} ->
        conn
        |> put_flash(:error, "Failed to update language preference")
        |> redirect(to: "/dashboard")
    end
  end

  def create_text(conn, %{"text" => text}) do
    user = conn.assigns[:current_scope].user
    
    attrs = %{
      text: text,
      language: nil,  # Will use user's preferred language
      user_id: user.id
    }
    
    case AppBusinessContext.create_text(attrs) do
      {:ok, _text} ->
        conn
        |> put_flash(:info, "Text submitted successfully!")
        |> redirect(to: "/dashboard")
      {:error, _reason} ->
        conn
        |> put_flash(:error, "Failed to submit text")
        |> redirect(to: "/dashboard")
    end
  end

  def create_voice(conn, %{"text_id" => text_id, "voice_url" => voice_url}) do
    user = conn.assigns[:current_user]
    
    attrs = %{
      voice_url: voice_url,
      text_id: String.to_integer(text_id),
      user_id: user.id
    }
    
    case AppBusinessContext.create_voice(attrs) do
      {:ok, _voice} ->
        conn
        |> put_flash(:info, "Voice recording uploaded successfully!")
        |> redirect(to: "/dashboard")
      {:error, _reason} ->
        conn
        |> put_flash(:error, "Failed to upload voice recording")
        |> redirect(to: "/dashboard")
    end
  end

  def create_vote(conn, %{"target_id" => target_id, "target_type" => target_type, "vote_type" => vote_type}) do
    user = conn.assigns[:current_user]
    
    attrs = %{
      target_id: String.to_integer(target_id),
      target_type: target_type,
      vote_type: vote_type,
      user_id: user.id
    }
    
    case AppBusinessContext.create_vote(attrs) do
      {:ok, _vote} ->
        conn
        |> put_flash(:info, "Vote cast successfully!")
        |> redirect(to: "/dashboard")
      {:error, _reason} ->
        conn
        |> put_flash(:error, "Failed to cast vote")
        |> redirect(to: "/dashboard")
    end
  end
end
