defmodule HelloWeb.PageController do
  use HelloWeb, :controller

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
    user = conn.assigns[:current_user]
    preferred_language = if user do
      Accounts.get_user_preferred_language(user)
    else
      nil
    end
    
    conn
    |> assign(:preferred_language, preferred_language)
    |> render(:dashboard)
  end

  def change_language(conn, %{"language" => language}) do
    user = conn.assigns[:current_user]
    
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
end
