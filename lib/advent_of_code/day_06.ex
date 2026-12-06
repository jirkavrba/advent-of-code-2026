defmodule AdventOfCode.Day06 do
  def part_1(input) when is_list(input) do
    input
    |> build_graph()
    |> find_center()
  end

  def part_2(input, target, anchors) when is_list(input) and is_integer(target) and is_map(anchors) do
    input
    |> build_graph()
    |> find_tile_position(target, anchors)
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

  defp find_tile_position(graph, target, anchors) when is_map(graph) and is_integer(target) and is_map(anchors) do
  end
end
