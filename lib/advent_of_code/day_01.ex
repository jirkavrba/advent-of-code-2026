defmodule AdventOfCode.Day01 do
  def part_1(input) when is_list(input) do
    solve(input, :desc)
  end

  def part_2(input) when is_list(input) do
    solve(input, :asc)
  end

  defp solve(input, sorter) when is_list(input) and sorter in [:asc, :desc] do
    input
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_number, occurences} -> occurences end, sorter)
    |> Enum.map(fn {number, _} -> String.to_integer(number) end)
    |> Enum.take(3)
    |> Enum.product()
  end
end
