defmodule AdventOfCode.Day08 do
  def part_1(input) when is_list(input), do: solve(input)
  def part_2(input) when is_list(input), do: solve(input, 100_000_000_000_000)

  defp solve(
         [
           "Seed: " <> seed,
           "Password start: " <> start_input,
           "Password length: " <> length_input
         ],
         start_offset \\ 0
       )
       when is_integer(start_offset) do
    start = String.to_integer(start_input) + start_offset
    length = String.to_integer(length_input)
    indexes = start..(start + length - 1)//1

    indexes
    |> Enum.map(fn index -> find_char_at(seed, index) end)
    |> Enum.join("")
  end

  defp find_char_at(seed, index) when is_binary(seed) and is_integer(index) do
    mapped_index = map_seed_index(index, String.length(seed))
    String.at(seed, mapped_index)
  end

  defp map_seed_index(index, seed_length) when is_integer(index) and is_integer(seed_length) do
    if index <= seed_length,
      do: index - 1,
      else: map_seed_index(reduce_offset(index - seed_length, 1), seed_length)
  end

  defp reduce_offset(offset, block_size) when is_integer(offset) and is_integer(block_size) do
    if offset <= block_size,
      do: 2 * block_size - offset,
      else: reduce_offset(offset - block_size, block_size + 1)
  end
end
