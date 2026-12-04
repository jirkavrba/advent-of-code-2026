defmodule AdventOfCode.Day04 do
  def part_1(inputs) when is_list(inputs) do
    inputs |> Enum.sum_by(&count_min_instructions/1)
  end

  def part_2(inputs) when is_list(inputs) do
    inputs
    |> Enum.join("")
    |> count_min_instructions()
  end

  defp count_min_instructions(barcode) when is_binary(barcode) do
    max_length = String.length(barcode)
    barcode_symbols = String.graphemes(barcode)

    Enum.find(1..max_length, max_length, fn count -> can_be_printed(barcode_symbols, count) end)
  end

  defp can_be_printed(barcode_symbols, instructions_count) when is_list(barcode_symbols) and is_integer(instructions_count) do
    barcode_length = Enum.count(barcode_symbols)

    can_be_printed =
      Enum.all?(0..(instructions_count - 1), fn start ->
        different_symbols =
          start..(barcode_length - 1)//instructions_count
          |> Enum.map(fn index -> Enum.at(barcode_symbols, index) end)
          |> Enum.reject(fn
            "?" -> true
            nil -> true
            _ -> false
          end)
          |> MapSet.new()

        MapSet.size(different_symbols) <= 1
      end)

    can_be_printed
  end
end
