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

  defp count_squares(%ParsedGrid{points: points, size: grid_size}) when is_integer(grid_size) do
    Enum.sum_by(points, fn {x, y} ->
      Enum.count(1..grid_size, fn size ->
        corners = [
          {x + size, y},
          {x + size, y + size},
          {x, y + size}
        ]

        Enum.all?(corners, fn corner -> MapSet.member?(points, corner) end)
      end)
    end)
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
