defmodule HelloWeb.VoteController do
  use HelloWeb, :controller

  def create(conn, %{"target_id" => target_id, "target_type" => target_type, "vote_type" => vote_type}) do
    user_id = conn.assigns[:current_user].id

    attrs = %{
      target_id: target_id,
      target_type: target_type,
      vote_type: vote_type,
      user_id: user_id
    }

    case AppBusinessContext.create_vote(attrs) do
      {:ok, vote} -> json(conn, %{status: "success", id: vote.id})
      {:error, _changeset} -> json(conn, %{errors: "validation failed"})
    end
  end
end