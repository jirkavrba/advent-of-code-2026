defmodule AdventOfCode.Day05 do
  def part_1([input]) when is_binary(input) do
    buttons =
      input
      |> String.trim()
      |> String.split(" ")
      |> Enum.map(&parse_button/1)

    buttons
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

  defguardp is_digit(input) when input in ?0..?9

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
