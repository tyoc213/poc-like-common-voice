defmodule HelloWeb.PageController do
  use HelloWeb, :controller

  def home(conn, _params) do
    if conn.assigns[:current_user] do
      redirect(conn, to: "/dashboard")
    else
      render(conn, :home)
    end
  end

  def dashboard(conn, _params) do
    render(conn, :dashboard)
  end
end
