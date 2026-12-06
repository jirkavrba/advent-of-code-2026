defmodule AdventOfCode.Day06 do
  def part_1(input) when is_list(input) do
    input
    |> build_graph()
    |> find_center()
  end

  def part_2(input, target, anchors) when is_list(input) and is_integer(target) and is_map(anchors) do
    input
    |> build_graph()
    |> build_graph_layout(anchors)
    |> Map.get(target)
  end

  defp build_graph(input) when is_list(input) do
    input
    |> Enum.flat_map(fn line ->
      [from, targets] = String.split(line, "-")
      from = String.to_integer(from)

      targets
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
      |> Enum.flat_map(fn to -> [{from, to}, {to, from}] end)
    end)
    |> Enum.group_by(fn {from, _to} -> from end, fn {_from, to} -> to end)
    |> Enum.map(fn {key, values} -> {key, MapSet.new(values)} end)
    |> Map.new()
  end

  defp find_center(graph) when is_map(graph) do
    # Remove the outer layer - nodes that do not have 4 connections
    nodes_to_be_removed =
      graph
      |> Enum.filter(fn {_key, value} -> MapSet.size(value) < 4 end)
      |> Enum.map(fn {key, _values} -> key end)
      |> MapSet.new()

    filtered_graph =
      graph
      |> Enum.map(fn {key, values} ->
        if MapSet.member?(nodes_to_be_removed, key),
          do: nil,
          else: {key, MapSet.difference(values, nodes_to_be_removed)}
      end)
      |> Enum.reject(&is_nil/1)
      |> Map.new()

    if map_size(filtered_graph) == 1 do
      filtered_graph
      |> Map.keys()
      |> List.first()
    else
      find_center(filtered_graph)
    end
  end

  defp build_graph_layout(graph, anchors) when is_map(graph) and is_map(anchors) do
    origin_point = 1
    origin_neighbours = MapSet.to_list(graph[origin_point])

    left_fixation_point = hd(origin_neighbours)

    down_fixation_point =
      origin_neighbours
      |> Enum.drop(1)
      |> Enum.find(fn candidate ->
        graph[candidate]
        |> MapSet.intersection(graph[left_fixation_point])
        |> MapSet.size() >= 2
      end)

    graph_layout_seed = %{
      origin_point => {0, 0},
      left_fixation_point => {0, 1},
      down_fixation_point => {1, 0}
    }

    graph
    |> grow_graph_layout(graph_layout_seed)
    |> orient_graph(anchors)
  end

  defp orient_graph(unoriented_graph_layout, anchors) when is_map(unoriented_graph_layout) and is_map(anchors) do
    rotations = [
      fn {x, y} -> {x, y} end,
      fn {x, y} -> {-x, y} end,
      fn {x, y} -> {x, -y} end,
      fn {x, y} -> {-x, -y} end,
      fn {x, y} -> {y, x} end,
      fn {x, y} -> {-y, x} end,
      fn {x, y} -> {y, -x} end,
      fn {x, y} -> {-y, -x} end
    ]

    rotations
    |> Enum.map(fn rotation -> apply_rotation(unoriented_graph_layout, rotation) end)
    |> Enum.find(fn rotated_graph_layout ->
      rotated_graph_layout
      |> find_anchor_offsets(anchors)
      |> Enum.uniq()
      |> Enum.count() == 1
    end)
    |> then(fn rotated_graph_layout ->
      {offset_x, offset_y} =
        rotated_graph_layout
        |> find_anchor_offsets(anchors)
        |> List.first()

      rotated_graph_layout
      |> Enum.map(fn {point, {position_x, position_y}} -> {point, {position_x + offset_x, position_y + offset_y}} end)
      |> Map.new()
    end)
  end

  defp apply_rotation(unoriented_graph_layout, rotation) when is_map(unoriented_graph_layout) and is_function(rotation) do
    unoriented_graph_layout
    |> Enum.map(fn {point, position} -> {point, rotation.(position)} end)
    |> Map.new()
  end

  defp find_anchor_offsets(graph_layout, anchors) when is_map(graph_layout) and is_map(anchors) do
    anchors
    |> Enum.map(fn {anchor, {anchor_x, anchor_y}} ->
      {layout_x, layout_y} = graph_layout[anchor]
      {anchor_x - layout_x, anchor_y - layout_y}
    end)
  end

  defp grow_graph_layout(graph, graph_layout) when is_map(graph) and is_map(graph_layout) do
    processed_points =
      graph_layout
      |> Map.keys()
      |> MapSet.new()

    new_points =
      graph_layout
      |> Enum.flat_map(fn {origin, origin_position} ->
        graph[origin]
        |> Enum.reject(fn point -> MapSet.member?(processed_points, point) end)
        |> Enum.flat_map(fn point ->
          case candidates(point, origin, origin_position, graph, graph_layout) do
            [candidate] -> [{point, candidate}]
            _ -> []
          end
        end)
      end)
      |> Map.new()

    merged_layout = Map.merge(graph_layout, new_points)

    cond do
      map_size(new_points) == 0 and map_size(merged_layout) == map_size(graph) -> merged_layout
      map_size(new_points) == 0 -> {:error, "MAP GROWTH HALTED"}
      true -> grow_graph_layout(graph, merged_layout)
    end
  end

  defp candidates(candidate_point, origin_point, origin_position, graph, graph_layout)
       when is_integer(candidate_point) and
              is_integer(origin_point) and
              is_tuple(origin_position) and
              is_map(graph) and
              is_map(graph_layout) do
    origin_position
    |> adjacent_positions()
    |> Enum.filter(fn candidate_position ->
      can_be_placed?(origin_point, candidate_point, candidate_position, graph, graph_layout)
    end)
  end

  defp adjacent_positions({x, y}) do
    [
      {x + 1, y},
      {x - 1, y},
      {x, y + 1},
      {x, y - 1}
    ]
  end

  defp can_be_placed?(origin_point, candidate_point, candidate_position, graph, graph_layout)
       when is_integer(origin_point) and
              is_integer(candidate_point) and
              is_tuple(candidate_position) and
              is_map(graph) and
              is_map(graph_layout) do
    wiring_matches? =
      Enum.all?(graph_layout, fn {placed_point, placed_position} ->
        wired? = MapSet.member?(graph[candidate_point], placed_point)
        adjacent? = distance(candidate_position, placed_position) == 1

        wired? == adjacent?
      end)

    orientation_matches? =
      validate_square_orientateion(
        origin_point,
        candidate_point,
        candidate_position,
        graph,
        graph_layout
      )

    wiring_matches? and orientation_matches?
  end

  defp validate_square_orientateion(origin_point, candidate_point, candidate_position, graph, graph_layout)
       when is_integer(origin_point) and
              is_integer(candidate_point) and
              is_tuple(candidate_position) and
              is_map(graph) and
              is_map(graph_layout) do
    {origin_x, origin_y} = graph_layout[origin_point]

    graph[origin_point]
    |> Enum.filter(fn point -> point != candidate_point and Map.has_key?(graph_layout, point) end)
    |> Enum.all?(fn neighbour_point ->
      {neighbour_x, neighbour_y} = graph_layout[neighbour_point]

      shares_square? =
        graph[candidate_point]
        |> MapSet.intersection(graph[neighbour_point])
        |> MapSet.size() >= 2

      opposite_side? =
        candidate_position == {2 * origin_x - neighbour_x, 2 * origin_y - neighbour_y}

      shares_square? == not opposite_side?
    end)
  end

  defp distance({from_x, from_y}, {to_x, to_y}) do
    abs(from_x - to_x) + abs(from_y - to_y)
  end
end
