defmodule HelloWeb.Router do
  use HelloWeb, :router

  import HelloWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {HelloWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", HelloWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/dashboard", PageController, :dashboard
    post "/change-language", PageController, :change_language
    post "/create-text", PageController, :create_text
    post "/create-voice", VoiceController, :create
    get "/get-text-for-recording", VoiceController, :get_text_for_recording
    post "/create-vote", PageController, :create_vote
  end

  scope "/api", HelloWeb do
    pipe_through :api

    post "/texts", TextController, :create
    get "/texts/pending/:language", TextController, :list_pending
    get "/texts/:language", TextController, :list_all
    
    post "/voices", VoiceController, :create
    get "/voices/text/:text_id", VoiceController, :list_by_text
    
    post "/votes", VoteController, :create
  end

  # Other scopes may use custom stacks.
  # scope "/api", HelloWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:hello, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: HelloWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  ## Authentication routes

  scope "/", HelloWeb do
    pipe_through [:browser, :redirect_if_user_is_authenticated]

    get "/users/register", UserRegistrationController, :new
    post "/users/register", UserRegistrationController, :create
  end

  scope "/", HelloWeb do
    pipe_through [:browser, :require_authenticated_user]

    get "/users/settings", UserSettingsController, :edit
    put "/users/settings", UserSettingsController, :update
    get "/users/settings/confirm-email/:token", UserSettingsController, :confirm_email
  end

  scope "/", HelloWeb do
    pipe_through [:browser]

    get "/users/login", UserSessionController, :new
    get "/users/login/:token", UserSessionController, :confirm
    post "/users/login", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end
end
