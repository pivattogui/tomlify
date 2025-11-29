defmodule TomlifyWeb.Router do
  use TomlifyWeb, :router

  pipeline :api do
    plug(:accepts, ["json"])
  end

  scope "/", TomlifyWeb do
    pipe_through(:api)

    get("/health", HealthController, :index)
    post("/convert", ConvertController, :create)
  end
end
