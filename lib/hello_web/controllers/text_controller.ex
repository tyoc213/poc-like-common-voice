defmodule HelloWeb.TextController do
  use HelloWeb, :controller

  def create(conn, %{"text" => text, "language" => language}) do
    user_id = conn.assigns[:current_user].id

    _changeset = Ecto.Changeset.change(%Hello.Text{}, %{
      text: text,
      language: language,
      user_id: user_id
    })

    attrs = %{
      text: text,
      language: language,
      user_id: user_id
    }

    case AppBusinessContext.create_text(attrs) do
      {:ok, text} -> json(conn, %{status: "success", id: text.id})
      {:error, changeset} -> json(conn, %{errors: format_errors(changeset)})
    end
  end

  def list_pending(conn, %{"language" => language}) do
    texts = AppBusinessContext.list_pending_texts_by_language(language)
    
    conn
    |> put_resp_header("content-type", "application/json")
    |> send_resp(200, Jason.encode!(%{texts: texts}))
  end

  def list_all(conn, %{"language" => language}) do
    texts = AppBusinessContext.list_texts_by_language(language)
    
    conn
    |> put_resp_header("content-type", "application/json")
    |> send_resp(200, Jason.encode!(%{texts: texts}))
  end

  defp format_errors(_changeset) do
    "validation failed"
  end
end