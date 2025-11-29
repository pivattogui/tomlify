import Config

config :tomlify, TomlifyWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "FTmBEqtWprlfz5PRy0LiuoF39y8Dx6lW2YO73xMXb1u7KZZHvmzDeg4Fx/G+IJ+y",
  server: false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime
