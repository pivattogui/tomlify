import Config

config :tomlify, TomlifyWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4000],
  check_origin: false,
  code_reloader: true,
  debug_errors: false,
  secret_key_base: "S812sysLPEDzT/WCKu4QVUVGozIpj4r3JqNYvyV0eDTubXuARQWobHvE/TzjS4YP",
  watchers: []

config :tomlify, dev_routes: true

config :logger, :console, format: "[$level] $message\n"

config :phoenix, :stacktrace_depth, 20

config :phoenix, :plug_init_mode, :runtime
