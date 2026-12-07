defmodule AdventOfCode.Day07 do
  def part_1(inputs) when is_list(inputs) do
    inputs
    |> parse_instructions()
    |> resolve("SHOVEL")
  end

  defp resolve(instructions, target)
       when is_map(instructions) and
              is_binary(target) and
              is_map_key(instructions, target) do
    do_resolve(instructions, instructions[target])
  end

  defp do_resolve(_instructions, {:at, x, y}), do: {x, y}

  defp do_resolve(instructions, {:between, a, b}) do
    {a_x, a_y} = do_resolve(instructions, instructions[a])
    {b_x, b_y} = do_resolve(instructions, instructions[b])

    x = max(a_x, b_x) - div(max(a_x, b_x) - min(a_x, b_x), 2)
    y = max(a_y, b_y) - div(max(a_y, b_y) - min(a_y, b_y), 2)

    {x, y}
  end

  defp do_resolve(instructions, {:offset, from, x, y}) do
    {from_x, from_y} = do_resolve(instructions, instructions[from])
    {from_x + x, from_y + y}
  end

  defp parse_instructions(inputs) when is_list(inputs) do
    inputs
    |> Enum.map(&parse_instruction/1)
    |> Map.new()
  end

  defp parse_instruction(input) when is_binary(input) do
    [key, text] = String.split(input, " is ")
    instruction = do_parse_instruction(text)

    {key, instruction}
  end

  defp do_parse_instruction("at " <> text) do
    {x, y} =
      text
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
      |> List.to_tuple()

    {:at, x, y}
  end

  defp do_parse_instruction("between " <> text) do
    [a, b] =
      text
      |> String.split(" and ")
      |> Enum.map(&String.trim/1)

    {:between, a, b}
  end

  defp do_parse_instruction(text) when is_binary(text) do
    [offset, from] = String.split(text, " from ")

    {x, y} =
      offset
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
      |> List.to_tuple()

    {:offset, from, x, y}
  end
end
