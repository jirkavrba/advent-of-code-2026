defmodule AdventOfCode.Day05 do
  def part_1([input]) when is_binary(input) do
    input
    |> parse_buttons()
    |> permutations(3)
    |> Enum.map(fn buttons -> evaluate(buttons) end)
    |> Enum.uniq()
    |> Enum.sum()
  end

  defp permutations(_buttons, 0), do: [[]]

  defp permutations(buttons, remaining) do
    for button <- buttons, rest <- permutations(buttons, remaining - 1), do: [button | rest]
  end

  defp evaluate(buttons) do
    Enum.reduce(buttons, 0, fn button, state -> apply_button(state, button) end)
  end

  def part_2([input]) when is_binary(input) do
    input
    |> parse_buttons()
    |> explore_all_numbers()
    |> Enum.sum()
  end

  defp explore_all_numbers(buttons, previously_seen \\ MapSet.new([0])) do
    explored =
      Enum.reduce(
        previously_seen,
        MapSet.new(),
        fn number, result -> MapSet.union(result, apply_all_buttons(number, buttons)) end
      )

    fully_explored = MapSet.size(explored) == MapSet.size(previously_seen)

    if fully_explored,
      do: previously_seen,
      else: explore_all_numbers(buttons, explored)
  end

  defp apply_all_buttons(state, buttons) do
    buttons
    |> Enum.map(fn button -> apply_button(state, button) end)
    |> Enum.filter(fn result -> result <= 9999 end)
    |> MapSet.new()
  end

  defguardp is_digit(input) when input in ?0..?9

  defp parse_buttons(input) when is_binary(input) do
    input
    |> String.trim()
    |> String.split(" ")
    |> Enum.map(&parse_button/1)
  end

  defp parse_button("[oct]"), do: :octal
  defp parse_button("[bksp]"), do: :backspace
  defp parse_button(<<"[", number, "]">>) when is_digit(number), do: {:append, number - ?0}
  defp parse_button(<<"[*", number, "]">>) when is_digit(number), do: {:multiply, number - ?0}
  defp parse_button(<<"[/", number, "]">>) when is_digit(number), do: {:divide, number - ?0}
  defp parse_button(<<"[", from, "->", to, "]">>) when is_digit(from) and is_digit(to), do: {:change, from - ?0, to - ?0}
  defp parse_button(input), do: {:error, input}

  defp apply_button(0, :backspace), do: 0
  defp apply_button(number, :backspace), do: div(number, 10)

  defp apply_button(0, {:append, number}), do: number
  defp apply_button(previous, {:append, number}), do: previous * 10 + number

  defp apply_button(previous, {:multiply, number}), do: previous * number
  defp apply_button(previous, {:divide, number}), do: div(previous, number)

  defp apply_button(number, :octal) do
    number
    |> Integer.to_string(8)
    |> String.to_integer()
  end

  defp apply_button(number, {:change, from, to}) do
    number
    |> Integer.to_string()
    |> String.replace("#{from}", "#{to}")
    |> String.to_integer()
  end
end
