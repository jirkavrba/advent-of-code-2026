defmodule AdventOfCode.Day02 do
  @waypoints ~c"roygbv"

  def part_1(input) when is_binary(input) do
    compute_distance(input)
  end

  def part_2(input) when is_binary(input) do
    max_distance = ~c"oygbvr"

    rearranged_input =
      input
      |> String.to_charlist()
      |> Enum.sort_by(&position(&1, max_distance), :desc)
      |> List.to_string()

    compute_distance(rearranged_input)
  end

  defp compute_distance(program) when is_binary(program) do
    start = "r"
    instructions = String.to_charlist(start <> program)

    instructions
    |> Enum.zip(tl(instructions))
    |> Enum.sum_by(fn {current, next} ->
      origin = position(current)
      destination = position(next)

      rem(destination - origin + length(@waypoints) - 1, length(@waypoints)) + 1
    end)
  end

  defp position(instruction, waypoints \\ @waypoints) do
    Enum.find_index(waypoints, &(&1 == instruction))
  end
end
