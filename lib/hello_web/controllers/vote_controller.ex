defmodule HelloWeb.VoteController do
  use HelloWeb, :controller

  def create(conn, params) do
    target_id = params["target_id"]
    target_type = params["target_type"]  # "text" or "voice"
    vote_type = params["vote_type"]      # "up" or "down"
    user_id = conn.assigns[:current_user].id

    # Save vote to database
    %Vote{}
    |> Vote.changeset(%{
      target_id: target_id,
      target_type: target_type,
      vote_type: vote_type,
      user_id: user_id
    })
    |> Hello.repo().insert()

    json(conn, %{status: "success"})
  end
end