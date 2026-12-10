defmodule AdventOfCode.Day10 do
  def part_1(input) when is_list(input) do
    input
    |> parse_grids()
    |> Enum.map(fn grid -> solve_grid(grid) end)
    |> Enum.product()
  end

  defp solve_grid(grid) when is_map(grid) do
    starts =
      grid
      |> Map.filter(fn {_key, type} -> type == :start end)
      |> Map.keys()

    Enum.sum_by(starts, fn start -> find_shortest_path_length(grid, start) end)
  end

  defp find_shortest_path_length(grid, start) do
    initial_positions = [start]
    visited_positions = MapSet.new([start])

    solve_shortest_path_length(grid, initial_positions, visited_positions, 0)
  end

  defp solve_shortest_path_length(_grid, [], _visited, _steps), do: nil

  defp solve_shortest_path_length(grid, current_positions, %MapSet{} = visited, steps) when is_map(grid) and is_list(current_positions) and is_integer(steps) do
    reached_end? = Enum.any?(current_positions, fn position -> Map.get(grid, position) == :target end)

    if reached_end? do
      steps
    else
      next_positions =
        current_positions
        |> Enum.flat_map(fn position -> neighbours(grid, position) end)
        |> Enum.reject(fn {position, type} -> type == :occupied or MapSet.member?(visited, position) end)
        |> Map.new()
        |> Map.keys()

      updated_visited_positions = MapSet.union(visited, MapSet.new(next_positions))

      solve_shortest_path_length(grid, next_positions, updated_visited_positions, steps + 1)
    end
  end

  defp neighbours(grid, {x, y}) when is_map(grid) do
    vectors = [
      {-1, 0},
      {1, 0},
      {0, -1},
      {0, 1}
    ]

    vectors
    |> Enum.map(fn {dx, dy} -> {x + dx, y + dy} end)
    |> Enum.filter(fn position -> Map.has_key?(grid, position) end)
    |> Enum.map(fn position -> {position, Map.get(grid, position)} end)
  end

  defp parse_grids(lines, previously_parsed \\ [])
  defp parse_grids([], previously_parsed), do: previously_parsed

  defp parse_grids(lines, previously_parsed) when is_list(lines) do
    {next_grid, remaining_lines} = Enum.split_while(lines, fn line -> String.length(line) > 0 end)

    parsed_grid = parse_grid(next_grid)
    remaining_lines = Enum.drop_while(remaining_lines, fn line -> String.length(line) == 0 end)

    parse_grids(remaining_lines, previously_parsed ++ [parsed_grid])
  end

  defp parse_grid(lines) when is_list(lines) do
    lines
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, x} ->
      line
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.map(fn {char, y} ->
        position = {x, y}

        type =
          case char do
            "." -> :empty
            "#" -> :occupied
            "@" -> :start
            "S" -> :target
          end

        {position, type}
      end)
    end)
    |> Map.new()
  end
end
