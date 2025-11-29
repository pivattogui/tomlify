defmodule Tomlify.ConverterTest do
  use ExUnit.Case, async: true
  alias Tomlify.Converter

  describe "json_to_toml/1 with simple values" do
    test "converts string values" do
      assert {:ok, toml} = Converter.json_to_toml(%{"name" => "John Doe"})
      assert toml == ~s(name = "John Doe"\n)
    end

    test "converts integer values" do
      assert {:ok, toml} = Converter.json_to_toml(%{"age" => 30})
      assert toml == "age = 30\n"
    end

    test "converts float values" do
      assert {:ok, toml} = Converter.json_to_toml(%{"price" => 19.99})
      assert toml =~ "price = 19.99"
    end

    test "converts boolean true" do
      assert {:ok, toml} = Converter.json_to_toml(%{"active" => true})
      assert toml == "active = true\n"
    end

    test "converts boolean false" do
      assert {:ok, toml} = Converter.json_to_toml(%{"disabled" => false})
      assert toml == "disabled = false\n"
    end

    test "converts null values" do
      assert {:ok, toml} = Converter.json_to_toml(%{"optional" => nil})
      assert toml == "optional = null\n"
    end

    test "converts multiple simple values" do
      input = %{
        "name" => "Alice",
        "age" => 25,
        "active" => true
      }

      assert {:ok, toml} = Converter.json_to_toml(input)
      assert toml =~ ~s(name = "Alice")
      assert toml =~ "age = 25"
      assert toml =~ "active = true"
    end
  end

  describe "json_to_toml/1 with arrays" do
    test "converts array of strings" do
      assert {:ok, toml} = Converter.json_to_toml(%{"tags" => ["elixir", "phoenix", "toml"]})
      assert toml == ~s(tags = ["elixir", "phoenix", "toml"]\n)
    end

    test "converts array of integers" do
      assert {:ok, toml} = Converter.json_to_toml(%{"numbers" => [1, 2, 3, 4, 5]})
      assert toml == "numbers = [1, 2, 3, 4, 5]\n"
    end

    test "converts array of mixed types" do
      assert {:ok, toml} = Converter.json_to_toml(%{"mixed" => [1, "two", true, nil]})
      assert toml == ~s(mixed = [1, "two", true, null]\n)
    end

    test "converts empty array" do
      assert {:ok, toml} = Converter.json_to_toml(%{"empty" => []})
      assert toml == "empty = []\n"
    end
  end

  describe "json_to_toml/1 with nested maps (TOML tables)" do
    test "converts simple nested map" do
      input = %{
        "database" => %{
          "host" => "localhost",
          "port" => 5432
        }
      }

      assert {:ok, toml} = Converter.json_to_toml(input)
      assert toml =~ "[database]"
      assert toml =~ ~s(host = "localhost")
      assert toml =~ "port = 5432"
    end

    test "converts multiple nested sections" do
      input = %{
        "database" => %{
          "host" => "localhost",
          "port" => 5432
        },
        "cache" => %{
          "ttl" => 3600,
          "enabled" => true
        }
      }

      assert {:ok, toml} = Converter.json_to_toml(input)
      assert toml =~ "[database]"
      assert toml =~ ~s(host = "localhost")
      assert toml =~ "[cache]"
      assert toml =~ "ttl = 3600"
      assert toml =~ "enabled = true"
    end

    test "converts mixed top-level and nested values" do
      input = %{
        "title" => "Application Config",
        "version" => 1,
        "server" => %{
          "host" => "0.0.0.0",
          "port" => 4000
        }
      }

      assert {:ok, toml} = Converter.json_to_toml(input)
      assert toml =~ ~s(title = "Application Config")
      assert toml =~ "version = 1"
      assert toml =~ "[server]"
      assert toml =~ ~s(host = "0.0.0.0")
      assert toml =~ "port = 4000"
    end
  end

  describe "json_to_toml/1 edge cases" do
    test "converts empty map" do
      assert {:ok, toml} = Converter.json_to_toml(%{})
      assert toml == "\n"
    end

    test "handles strings with special characters" do
      assert {:ok, toml} = Converter.json_to_toml(%{"message" => "Hello, World!"})
      assert toml == ~s(message = "Hello, World!"\n)
    end

    test "handles keys with underscores" do
      assert {:ok, toml} = Converter.json_to_toml(%{"user_name" => "alice"})
      assert toml == ~s(user_name = "alice"\n)
    end

    test "handles numeric keys as strings" do
      assert {:ok, toml} = Converter.json_to_toml(%{"123" => "numeric key"})
      assert toml == ~s(123 = "numeric key"\n)
    end
  end

  describe "json_to_toml/1 error handling" do
    test "returns error for non-map input (string)" do
      assert {:error, "Input must be a map"} = Converter.json_to_toml("not a map")
    end

    test "returns error for non-map input (list)" do
      assert {:error, "Input must be a map"} = Converter.json_to_toml([1, 2, 3])
    end

    test "returns error for non-map input (integer)" do
      assert {:error, "Input must be a map"} = Converter.json_to_toml(123)
    end

    test "returns error for non-map input (nil)" do
      assert {:error, "Input must be a map"} = Converter.json_to_toml(nil)
    end
  end

  describe "json_to_toml/1 complex scenarios" do
    test "converts realistic configuration example" do
      input = %{
        "app_name" => "MyApp",
        "version" => "1.0.0",
        "debug" => false,
        "features" => ["auth", "api", "admin"],
        "database" => %{
          "adapter" => "postgresql",
          "host" => "localhost",
          "port" => 5432,
          "pool_size" => 10
        },
        "redis" => %{
          "host" => "localhost",
          "port" => 6379
        }
      }

      assert {:ok, toml} = Converter.json_to_toml(input)

      # Check top-level values
      assert toml =~ ~s(app_name = "MyApp")
      assert toml =~ ~s(version = "1.0.0")
      assert toml =~ "debug = false"
      assert toml =~ ~s(features = ["auth", "api", "admin"])

      # Check database section
      assert toml =~ "[database]"
      assert toml =~ ~s(adapter = "postgresql")
      assert toml =~ "pool_size = 10"

      # Check redis section
      assert toml =~ "[redis]"
      assert toml =~ "port = 6379"
    end
  end
end
