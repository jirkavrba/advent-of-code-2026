defmodule AdventOfCode.Day09 do
  def part_1(input) when is_list(input) do
    input
    |> parse_grid()
    |> restore_damaged_traces()
    |> count_printing_time()
  end

  defp parse_grid(input) when is_list(input) do
    input
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      row
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.map(fn {char, x} ->
        type =
          case char do
            "#" -> :obstruction
            "." -> :damaged
            "|" -> :vertical
            "-" -> :horizontal
            "F" -> :right_down
            "7" -> :left_down
            "L" -> :right_up
            "J" -> :left_up
          end

        {{x, y}, type}
      end)
    end)
    |> Map.new()
  end

  defp restore_damaged_traces(grid) when is_map(grid) do
    restored_traces =
      grid
      |> Enum.filter(fn {_position, type} -> type == :damaged end)
      |> Enum.map(fn {position, _type} ->
        case possible_trace_restorations(grid, position) do
          nil -> nil
          type -> {position, type}
        end
      end)
      |> Enum.reject(&is_nil/1)
      |> Map.new()

    if map_size(restored_traces) > 0 do
      merged = Map.merge(grid, restored_traces)
      restore_damaged_traces(merged)
    else
      grid
    end
  end

  @neighbours %{
    up: {0, -1},
    left: {-1, 0},
    down: {0, 1},
    right: {1, 0}
  }

  @connections %{
    vertical: [:up, :down],
    horizontal: [:left, :right],
    right_down: [:right, :down],
    right_up: [:right, :up],
    left_down: [:left, :down],
    left_up: [:left, :up]
  }

  @opposite %{
    up: :down,
    down: :up,
    left: :right,
    right: :left
  }

  defp possible_trace_restorations(grid, {x, y}) when is_map(grid) do
    neighbours =
      @neighbours
      |> Enum.map(fn {direction, {dx, dy}} -> {direction, Map.get(grid, {x + dx, y + dy})} end)
      |> Enum.map(fn {direction, type} ->
        availability =
          case type do
            nil ->
              :unavailable

            :obstruction ->
              :unavailable

            :damaged ->
              :available

            other ->
              if @opposite[direction] in @connections[other],
                do: :forced,
                else: :unavailable
          end

        {direction, availability}
      end)

    candidates =
      @connections
      |> Enum.filter(fn {_shape, directions} ->
        not_blocked? = Enum.all?(directions, fn direction -> neighbours[direction] != :unavailable end)
        satisfies_forced_connections? = Enum.all?(neighbours, fn {direction, availability} -> availability != :forced or direction in directions end)

        not_blocked? and satisfies_forced_connections?
      end)
      |> Enum.map(fn {shape, _directions} -> shape end)

    case candidates do
      [candidate] -> candidate
      _ -> nil
    end
  end

  defp count_printing_time(grid) when is_map(grid) do
    Enum.sum_by(grid, fn
      {position, :vertical} -> 2 * position_factor(position)
      {position, :horizontal} -> 3 * position_factor(position)
      {position, :right_down} -> 5 * position_factor(position)
      {position, :left_down} -> 7 * position_factor(position)
      {position, :right_up} -> 11 * position_factor(position)
      {position, :left_up} -> 13 * position_factor(position)
      _ -> 0
    end)
  end

  defp position_factor({x, y}) do
    1 + y + x * 1000
  end
end
