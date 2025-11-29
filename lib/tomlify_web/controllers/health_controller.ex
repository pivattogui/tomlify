defmodule TomlifyWeb.HealthController do
  use TomlifyWeb, :controller

  @doc """
  Health check endpoint.
  Returns 200 OK if service is running.
  """
  def index(conn, _params) do
    json(conn, %{
      status: "ok",
      service: "tomlify",
      timestamp: DateTime.utc_now() |> DateTime.to_iso8601()
    })
  end
end
