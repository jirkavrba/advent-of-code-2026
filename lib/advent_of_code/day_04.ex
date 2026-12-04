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
    max_length = byte_size(barcode)

    Enum.find(1..max_length//1, max_length, fn count ->
      can_be_printed?(barcode, max_length, count)
    end)
  end

  defp can_be_printed?(barcode, barcode_length, instructions_count) do
    offsets = 0..(instructions_count - 1)

    Enum.all?(offsets, fn start ->
      different_symbols =
        start..(barcode_length - 1)//instructions_count
        |> Enum.map(fn index -> :binary.at(barcode, index) end)
        |> Enum.reject(fn symbol -> symbol == ?? end)
        |> MapSet.new()

      MapSet.size(different_symbols) <= 1
    end)
  end
end
