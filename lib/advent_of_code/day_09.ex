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

  defguardp forced_left?(left) when left in [:horizontal, :right_down, :right_up]
  defguardp forced_right?(right) when right in [:horizontal, :left_down, :left_up]
  defguardp forced_up?(up) when up in [:vertical, :left_down, :right_down]
  defguardp forced_down?(down) when down in [:vertical, :left_up, :right_up]

  defguardp unavailable_left?(left) when left in [nil, :obstruction, :vertical, :left_down, :left_up]
  defguardp unavailable_right?(right) when right in [nil, :obstruction, :vertical, :right_down, :right_up]
  defguardp unavailable_up?(up) when up in [nil, :obstruction, :horizontal, :left_up, :right_up]
  defguardp unavailable_down?(down) when down in [nil, :obstruction, :horizontal, :left_down, :right_down]

  defp possible_trace_restorations(grid, {x, y}) when is_map(grid) do
    left = Map.get(grid, {x - 1, y})
    up = Map.get(grid, {x, y - 1})
    down = Map.get(grid, {x, y + 1})
    right = Map.get(grid, {x + 1, y})

    case {left, up, down, right} do
      {l, _, _, r} when forced_left?(l) and forced_right?(r) -> :horizontal
      {_, u, d, _} when forced_up?(u) and forced_down?(d) -> :vertical
      {_, _, d, r} when forced_down?(d) and forced_right?(r) -> :right_down
      {l, _, d, _} when forced_left?(l) and forced_down?(d) -> :left_down
      {_, u, _, r} when forced_up?(u) and forced_right?(r) -> :right_up
      {l, u, _, _} when forced_left?(l) and forced_up?(u) -> :left_up
      {l, u, _, _} when unavailable_left?(l) and unavailable_up?(u) -> :right_down
      {l, _, d, _} when unavailable_left?(l) and unavailable_down?(d) -> :right_up
      {l, _, _, r} when unavailable_left?(l) and unavailable_right?(r) -> :vertical
      {_, u, d, _} when unavailable_up?(u) and unavailable_down?(d) -> :horizontal
      {_, u, _, r} when unavailable_up?(u) and unavailable_right?(r) -> :left_down
      {_, _, d, r} when unavailable_down?(d) and unavailable_right?(r) -> :left_up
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
