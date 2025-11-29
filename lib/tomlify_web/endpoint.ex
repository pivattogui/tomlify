defmodule TomlifyWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :tomlify

  @session_options [
    store: :cookie,
    key: "_tomlify_key",
    signing_salt: "8B71/Ish",
    same_site: "Lax"
  ]

  plug(Plug.Static,
    at: "/",
    from: :tomlify,
    gzip: false,
    only: TomlifyWeb.static_paths()
  )

  if code_reloading? do
    plug(Phoenix.CodeReloader)
  end

  plug(Plug.RequestId)
  plug(Plug.Telemetry, event_prefix: [:phoenix, :endpoint])

  plug(Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()
  )

  plug(Plug.MethodOverride)
  plug(Plug.Head)
  plug(Plug.Session, @session_options)
  plug(TomlifyWeb.Router)
end
