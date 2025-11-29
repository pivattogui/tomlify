defmodule TomlifyWeb.HealthControllerTest do
  use TomlifyWeb.ConnCase, async: true

  describe "GET /health" do
    test "returns ok status", %{conn: conn} do
      conn = get(conn, ~p"/health")

      assert json_response(conn, 200) == %{
               "status" => "ok",
               "service" => "tomlify",
               "timestamp" => json_response(conn, 200)["timestamp"]
             }
    end

    test "returns ISO8601 timestamp", %{conn: conn} do
      conn = get(conn, ~p"/health")
      response = json_response(conn, 200)

      assert {:ok, _datetime, _offset} = DateTime.from_iso8601(response["timestamp"])
    end
  end
end
