defmodule Tomlify.Converter do
  @moduledoc """
  Converts data between JSON and TOML formats.
  Implements a simple TOML encoder since existing libraries don't support encoding.
  """

  @doc """
  Converts a map (decoded JSON) to TOML string.

  ## Examples

      iex> Tomlify.Converter.json_to_toml(%{"key" => "value"})
      {:ok, "key = \\"value\\"\\n"}

      iex> Tomlify.Converter.json_to_toml(%{})
      {:ok, ""}

  """
  @spec json_to_toml(map()) :: {:ok, String.t()} | {:error, String.t()}
  def json_to_toml(data) when is_map(data) do
    toml_string = encode_toml(data)
    {:ok, toml_string}
  rescue
    e -> {:error, "Failed to encode TOML: #{inspect(e)}"}
  end

  def json_to_toml(_), do: {:error, "Input must be a map"}

  defp encode_toml(map) when is_map(map) do
    {tables, values} = Enum.split_with(map, fn {_k, v} -> is_map(v) end)

    simple_values = Enum.map_join(values, "\n", fn {k, v} -> "#{k} = #{encode_value(v)}" end)

    table_strings =
      Enum.map_join(tables, "\n\n", fn {section, section_map} ->
        values_str =
          Enum.map_join(section_map, "\n", fn {k, v} -> "#{k} = #{encode_value(v)}" end)

        "[#{section}]\n#{values_str}"
      end)

    [simple_values, table_strings]
    |> Enum.reject(&(&1 == ""))
    |> Enum.join("\n\n")
    |> then(&"#{&1}\n")
  end

  defp encode_value(value) when is_binary(value), do: ~s("#{value}")
  defp encode_value(value) when is_integer(value), do: Integer.to_string(value)
  defp encode_value(value) when is_float(value), do: Float.to_string(value)
  defp encode_value(true), do: "true"
  defp encode_value(false), do: "false"
  defp encode_value(nil), do: "null"

  defp encode_value(list) when is_list(list) do
    items = Enum.map(list, &encode_value/1)
    "[#{Enum.join(items, ", ")}]"
  end

  defp encode_value(value), do: inspect(value)
end
