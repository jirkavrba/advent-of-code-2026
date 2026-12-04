defmodule AdventOfCode.Day03 do
  defmodule ParsedGrid do
    @enforce_keys [:points, :size]
    defstruct [:points, :size]
  end

  def part_1(input) when is_list(input) do
    input
    |> parse_grid()
    |> count_squares()
  end

  def part_2(input) when is_list(input) do
    input
    |> parse_grid()
    |> count_rotated_squares()
  end

  defp count_squares(%ParsedGrid{points: points, size: grid_size}) when is_integer(grid_size) do
    for {x, y} <- points, size <- 1..grid_size do
      corners = [
        {x + size, y},
        {x + size, y + size},
        {x, y + size}
      ]

      Enum.all?(corners, fn corner -> MapSet.member?(points, corner) end)
    end
    |> Enum.count(& &1)
  end

  defp count_rotated_squares(%ParsedGrid{points: points, size: grid_size}) when is_integer(grid_size) do
    max = grid_size - 1

    for {x, y} <- points,
        dx <- 1..max//1,
        x + dx <= max,
        dy <- 0..min(x, max - y - dx)//1,
        MapSet.member?(points, {x + dx, y + dy}) and
          MapSet.member?(points, {x + dx - dy, y + dy + dx}) and
          MapSet.member?(points, {x - dy, y + dx}),
        reduce: 0 do
      acc -> acc + 1
    end
  end

  defp parse_grid(input) when is_list(input) do
    points =
      input
      |> Enum.with_index()
      |> Enum.flat_map(fn {row, y} ->
        row
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.map(fn
          {"#", x} -> {x, y}
          _ -> nil
        end)
        |> Enum.reject(&is_nil/1)
      end)
      |> MapSet.new()

    %ParsedGrid{
      points: points,
      size: length(input)
    }
  end
end
