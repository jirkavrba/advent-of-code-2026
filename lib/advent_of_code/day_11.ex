defmodule AdventOfCode.Day11 do
  def part_1(input) when is_list(input) do
    input
    |> parse_lines()
    |> evaluate(2026)
  end

  defp evaluate(instructions, initial_value) when is_list(instructions) and is_integer(initial_value) do
    Enum.reduce(instructions, initial_value, fn {instruction, condition}, acc -> evaluate_instruction(acc, instruction, condition) end)
  end

  defp evaluate_instruction(acc, {:+, value, :acc}, :unconditional), do: acc + value
  defp evaluate_instruction(acc, {:+, :acc, value}, :unconditional), do: acc + value
  defp evaluate_instruction(acc, {:-, :acc, value}, :unconditional), do: acc - value
  defp evaluate_instruction(acc, {:-, value, :acc}, :unconditional), do: value - acc
  defp evaluate_instruction(acc, expresssion, {:gt, guard}) when acc > guard, do: evaluate_instruction(acc, expresssion, :unconditional)
  defp evaluate_instruction(acc, expresssion, {:lt, guard}) when acc < guard, do: evaluate_instruction(acc, expresssion, :unconditional)
  defp evaluate_instruction(acc, _expression, _unsatisfied_condition), do: acc

  defp parse_lines(lines) when is_list(lines) do
    lines
    |> Enum.map(fn line -> String.trim(line) end)
    |> Enum.filter(fn line -> String.length(line) > 0 end)
    |> Enum.map(fn line -> parse_line(line) end)
  end

  defp parse_line("acc = " <> assignment) do
    parts = String.split(assignment, " if acc ")

    case parts do
      [expression] -> parse_expression(expression)
      [expression, condition] -> parse_expression(expression, condition)
    end
  end

  defp parse_expression(expression, condition \\ "") when is_binary(expression) when is_binary(condition) do
    expression_parts = String.split(expression, " ")

    evaluation =
      case expression_parts do
        ["acc", "+", second] ->
          {:+, :acc, String.to_integer(second)}

        ["acc", "-", second] ->
          {:-, :acc, String.to_integer(second)}

        [first, "+", "acc"] ->
          {:+, String.to_integer(first), :acc}

        [first, "-", "acc"] ->
          {:-, String.to_integer(first), :acc}
      end

    guard =
      case condition do
        "" -> :unconditional
        "> " <> value -> {:gt, String.to_integer(value)}
        "< " <> value -> {:lt, String.to_integer(value)}
      end

    {evaluation, guard}
  end
end
