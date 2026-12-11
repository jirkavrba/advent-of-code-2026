defmodule AdventOfCode.Day11 do
  # Number.MIN_SAFE_INTEGER
  @min_int -9_007_199_254_740_991

  # Number.MAX_SAFE_INTEGER
  @max_int 9_007_199_254_740_991

  def part_1(input, start \\ 2026) when is_list(input) do
    input
    |> parse_lines()
    |> evaluate_from(start)
  end

  def part_2(input, target \\ 2026) when is_list(input) do
    input
    |> parse_lines()
    |> reverse_instructions()
    |> find_numbers_that_evaluate_to(target)
  end

  defp reverse_instructions(instructions) when is_list(instructions) do
    instructions
    |> Enum.map(fn instruction -> reverse_instruction(instruction) end)
    |> Enum.reverse()
  end

  defp reverse_instruction({{:+, :acc, value}, condition}), do: {{:-, :acc, value}, condition}
  defp reverse_instruction({{:+, value, :acc}, condition}), do: {{:-, :acc, value}, condition}
  defp reverse_instruction({{:-, :acc, value}, condition}), do: {{:+, :acc, value}, condition}
  defp reverse_instruction({reflection, condition}), do: {reflection, condition}

  defp find_numbers_that_evaluate_to(reversed_instructions, target) when is_list(reversed_instructions) and is_integer(target) do
    reversed_instructions
    |> Enum.reduce([target..target], fn instruction, ranges ->
      ranges
      |> Enum.flat_map(fn range -> find_valid_candidates(range, instruction) end)
      |> merge_ranges()
    end)
    |> Enum.map(fn range -> Range.size(range) end)
    |> Enum.sum()
  end

  defp find_valid_candidates(range, {expression, :unconditional}), do: [evaluate_range(range, expression)]

  defp find_valid_candidates(range, {expression, condition}) do
    evaluated_candidate = evaluate_range(range, expression)
    skipped_candidate = range

    {taken_range, skipped_range} =
      case condition do
        {:gt, threshold} -> {(threshold + 1)..@max_int, @min_int..threshold}
        {:lt, threshold} -> {@min_int..(threshold - 1), threshold..@max_int}
      end

    clamp_interval(evaluated_candidate, taken_range) ++ clamp_interval(skipped_candidate, skipped_range)
  end

  defp evaluate_range(%Range{first: first, last: last}, expression) do
    a = evaluate_instruction(first, expression)
    b = evaluate_instruction(last, expression)

    min(a, b)..max(a, b)
  end

  defp clamp_interval(%Range{first: first, last: last}, %Range{first: limit_min, last: limit_max}) do
    new_first = max(first, limit_min)
    new_last = min(last, limit_max)

    if new_first <= new_last,
      do: [new_first..new_last],
      else: []
  end

  defp merge_ranges(ranges) do
    ranges
    |> Enum.sort_by(fn range -> range.first end)
    |> Enum.reduce([], fn
      range, [current | rest] when range.first <= current.last + 1 -> [current.first..max(current.last, range.last) | rest]
      range, current -> [range | current]
    end)
  end

  defp evaluate_from(instructions, initial_value) when is_list(instructions) and is_integer(initial_value) do
    Enum.reduce(instructions, initial_value, fn {instruction, condition}, acc ->
      evaluate_instruction(acc, instruction, condition)
    end)
  end

  defp evaluate_instruction(acc, expression, condition \\ :unconditional)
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

  defp parse_expression(expression, condition \\ "") when is_binary(expression) and is_binary(condition) do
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
