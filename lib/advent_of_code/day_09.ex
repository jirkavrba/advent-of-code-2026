defmodule AdventOfCode.Day09 do
  def part_1(input) when is_list(input) do
    input
    |> parse_grid()
    |> restore_damaged_traces()
    |> count_printing_time()
  end

  def part_2(input, pretty? \\ false) when is_list(input) do
    input
    |> parse_grid()
    |> restore_damaged_traces()
    |> find_a_single_closed_loop()
    |> then(fn grid ->
      if pretty?,
        do: print_grid(grid),
        else: grid
    end)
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

  defp possible_trace_restorations(grid, position) when is_map(grid) do
    case neighbours(grid, position) do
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

  defp neighbour_positions({x, y}) do
    vectors = [{-1, 0}, {0, -1}, {0, 1}, {1, 0}]

    vectors
    |> Enum.map(fn {dx, dy} -> {x + dx, y + dy} end)
  end

  defp neighbours(grid, position) do
    position
    |> neighbour_positions()
    |> Enum.map(fn position -> Map.get(grid, position) end)
    |> List.to_tuple()
  end

  defp find_a_single_closed_loop(grid) when is_map(grid) do
    grid
    |> find_possible_restorations()
    |> Enum.find(&is_single_loop?/1)
  end

  defp find_possible_restorations(grid) when is_map(grid) do
    damaged_traces =
      grid
      |> Enum.filter(fn {_position, type} -> type == :damaged end)
      |> Enum.map(fn {position, _type} -> position end)
      |> Enum.sort_by(fn {x, y} -> {x, y} end)

    restore_grid(grid, damaged_traces)
  end

  @possible_types [:vertical, :horizontal, :left_down, :left_up, :right_down, :right_up]

  defp restore_grid(grid, []) when is_map(grid), do: [grid]

  defp restore_grid(grid, [position | rest]) when is_map(grid) do
    total_non_obstructions = Enum.count(grid, fn {_position, type} -> type != :obstruction end)

    @possible_types
    |> Stream.filter(fn type -> can_be_placed?(grid, position, type) end)
    |> Stream.map(fn type -> Map.put(grid, position, type) end)
    |> Stream.reject(fn grid -> closes_smaller_loop?(grid, position, total_non_obstructions) end)
    |> Stream.filter(fn grid -> is_possible_to_restore?(grid, position) end)
    |> Stream.flat_map(fn grid -> restore_grid(grid, rest) end)
  end

  defp can_be_placed?(grid, position, type) do
    {l, u, d, r} = neighbours(grid, position)

    blocked? =
      case type do
        :horizontal -> unavailable_left?(l) or unavailable_right?(r) or forced_up?(u) or forced_down?(d)
        :vertical -> unavailable_up?(u) or unavailable_down?(d) or forced_left?(l) or forced_right?(r)
        :left_down -> unavailable_left?(l) or unavailable_down?(d) or forced_right?(r) or forced_up?(u)
        :left_up -> unavailable_left?(l) or unavailable_up?(u) or forced_right?(r) or forced_down?(d)
        :right_down -> unavailable_right?(r) or unavailable_down?(d) or forced_left?(l) or forced_up?(u)
        :right_up -> unavailable_right?(r) or unavailable_up?(u) or forced_left?(l) or forced_down?(d)
      end

    not blocked?
  end

  defp is_possible_to_restore?(grid, position) when is_map(grid) do
    position
    |> neighbour_positions()
    |> Enum.filter(fn position -> Map.get(grid, position) == :damaged end)
    |> Enum.all?(fn position -> Enum.any?(@possible_types, fn type -> can_be_placed?(grid, position, type) end) end)
  end

  defp is_single_loop?(grid) when is_map(grid) do
    positions =
      grid
      |> Enum.filter(fn {_position, type} -> type != :obstruction end)
      |> Enum.map(fn {position, _type} -> position end)

    [start | _rest] = positions
    [current | _rest] = next_position(grid, start, start)

    loop_length(grid, start, current, start, 1) == length(positions)
  end

  defp closes_smaller_loop?(grid, start, total_non_obstructions) when is_map(grid) do
    case next_position(grid, start, start) do
      :reached_damaged ->
        false

      [current | _rest] ->
        case loop_length(grid, start, current, start, 1) do
          :open -> false
          length -> length < total_non_obstructions
        end
    end
  end

  defp loop_length(_grid, start, start, _previous, length), do: length

  defp loop_length(grid, start, current, previous, length) when is_map(grid) do
    case next_position(grid, current, previous) do
      :reached_damaged -> :open
      [next] -> loop_length(grid, start, next, current, length + 1)
    end
  end

  defp next_position(grid, {x, y} = position, previous) do
    connections =
      case Map.get(grid, position) do
        :vertical -> [{x, y - 1}, {x, y + 1}]
        :horizontal -> [{x - 1, y}, {x + 1, y}]
        :left_down -> [{x - 1, y}, {x, y + 1}]
        :left_up -> [{x - 1, y}, {x, y - 1}]
        :right_down -> [{x + 1, y}, {x, y + 1}]
        :right_up -> [{x + 1, y}, {x, y - 1}]
        :damaged -> :reached_damaged
      end

    case connections do
      :reached_damaged -> :reached_damaged
      connections -> connections -- [previous]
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

  defp print_grid(grid) when is_map(grid) do
    size =
      grid
      |> map_size()
      |> :math.sqrt()
      |> floor()

    image =
      Enum.map_join(0..(size - 1), "\n", fn y ->
        Enum.map_join(0..(size - 1), "", fn x ->
          case Map.get(grid, {x, y}) do
            :left_up -> "╯"
            :left_down -> "╮"
            :right_down -> "╭"
            :right_up -> "╰"
            :horizontal -> "─"
            :vertical -> "│"
            :obstruction -> "#"
            :damaged -> "✦"
          end
        end)
      end)

    IO.puts("\n" <> image)

    grid
  end
end
