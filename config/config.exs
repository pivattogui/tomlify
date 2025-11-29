import Config

config :tomlify,
  generators: [timestamp_type: :utc_datetime]

config :tomlify, TomlifyWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: TomlifyWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Tomlify.PubSub,
  live_view: [signing_salt: "JBDXx/h1"]

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

import_config "#{config_env()}.exs"
