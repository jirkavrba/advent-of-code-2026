defmodule AdventOfCode.Day08 do
  def part_1([
        "Seed: " <> seed,
        "Password start: " <> start_input,
        "Password length: " <> length_input
      ]) do
    start = String.to_integer(start_input)
    length = String.to_integer(length_input)

    seed
    |> expand_password(start + length)
    |> String.slice(start - 1, length)
  end

  # I have a feeling, that this won't be enough for part_2 :)
  defp expand_password(password, length, block_start \\ 0, block_length \\ 1)
       when is_binary(password) and
              is_integer(length) and
              is_integer(block_start) and
              is_integer(block_length) do
    expansion =
      password
      |> String.slice(block_start, block_length)
      |> String.reverse()

    expanded_password = password <> expansion

    if String.length(expanded_password) >= length,
      do: expanded_password,
      else: expand_password(expanded_password, length, block_start + 1, block_length + 1)
  end
end
