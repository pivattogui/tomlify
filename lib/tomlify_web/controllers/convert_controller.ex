defmodule TomlifyWeb.ConvertController do
  use(TomlifyWeb, :controller)
  alias(Tomlify.Converter)

  @doc """
  Convert json to toml endpoint.
  """
  def create(conn, params) do
    case Converter.json_to_toml(params) do
      {:ok, toml_string} ->
        conn
        |> put_resp_content_type("text/plain")
        |> send_resp(200, toml_string)

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: reason})
    end
  end
end
