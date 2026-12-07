defmodule AdventOfCode.Day07 do
  def part_1(inputs) when is_list(inputs) do
    inputs
    |> parse_instructions()
    |> resolve("SHOVEL")
  end

  def part_2(inputs) when is_list(inputs) do
    inputs
    |> parse_instruction_list()
    |> build_linear_equations()
    |> run_solver("X")
  end

  defp build_linear_equations(instructions) when is_list(instructions) do
    variables =
      instructions
      |> Enum.flat_map(&linear_variables/1)
      |> Enum.uniq()
      |> Enum.flat_map(fn key -> [key <> "_x", key <> "_y"] end)
      |> Enum.map(&to_z3_variable/1)

    assertions =
      instructions
      |> Enum.flat_map(&to_z3_assertion/1)

    Enum.concat(variables, assertions)
  end

  defp run_solver(statements, target) when is_list(statements) and is_binary(target) do
    with {:ok, file_path} <- write_to_statement_file(statements, target),
         {output, 0} <- System.cmd("z3", [file_path], stderr_to_stdout: true),
         [status | result] when status == "sat" <- String.split(output, "\n") do
      x = parse_variable(result, target <> "_x")
      y = parse_variable(result, target <> "_y")

      {x, y}
    end
  end

  defp parse_variable(lines, variable) when is_list(lines) and is_binary(variable) do
    pattern = ~r/\(#{variable}\s+(-?\d+)\)/

    lines
    |> Enum.find(fn line -> Regex.match?(pattern, line) end)
    |> then(fn line -> Regex.run(pattern, line) end)
    |> then(fn [_, value] -> String.to_integer(value) end)
  end

  defp write_to_statement_file(statements, target) when is_list(statements) and is_binary(target) do
    header = ["(set-option :produce-models true)"]

    footer = [
      "(set-option :opt.priority box)",
      "(minimize #{target}_x) (maximize #{target}_x)",
      "(minimize #{target}_y) (maximize #{target}_y)",
      "(check-sat)",
      "(get-value (#{target}_x #{target}_y))",
      "(get-objectives)"
    ]

    content =
      header
      |> Enum.concat(statements)
      |> Enum.concat(footer)
      |> Enum.join("\n")

    path = Path.join(:code.priv_dir(:advent_of_code), "day_07_solution.smt2")

    case File.write(path, content) do
      :ok -> {:ok, path}
      error -> error
    end
  end

  defp linear_variables({key, {:at, _x, _y}}), do: [key]
  defp linear_variables({key, {:between, a, b}}), do: [key, a, b]
  defp linear_variables({key, {:offset, from, _x, _y}}), do: [key, from]

  defp to_z3_variable(name), do: "(declare-const #{name} Real)"

  defp to_z3_assertion({key, {:at, x, y}}),
    do: [
      "(assert (= #{key}_x #{to_z3_number(x)}))",
      "(assert (= #{key}_y #{to_z3_number(y)}))"
    ]

  defp to_z3_assertion({key, {:between, a, b}}),
    do: [
      "(assert (= #{key}_x (/ (+ #{a}_x #{b}_x) 2)))",
      "(assert (= #{key}_y (/ (+ #{a}_y #{b}_y) 2)))"
    ]

  defp to_z3_assertion({key, {:offset, from, x, y}}),
    do: [
      "(assert (= #{key}_x (+ #{from}_x #{to_z3_number(x)})))",
      "(assert (= #{key}_y (+ #{from}_y #{to_z3_number(y)})))"
    ]

  defp to_z3_number(value) when value < 0, do: "(- #{-value})"
  defp to_z3_number(value), do: Integer.to_string(value)

  defp resolve(instructions, target) when is_map_key(instructions, target) do
    do_resolve(instructions, instructions[target])
  end

  defp do_resolve(_instructions, {:at, x, y}), do: {x, y}

  defp do_resolve(instructions, {:between, a, b}) when is_map_key(instructions, a) and is_map_key(instructions, b) do
    {a_x, a_y} = do_resolve(instructions, instructions[a])
    {b_x, b_y} = do_resolve(instructions, instructions[b])

    x = div(a_x + b_x, 2)
    y = div(a_y + b_y, 2)

    {x, y}
  end

  defp do_resolve(instructions, {:offset, from, x, y}) when is_map_key(instructions, from) do
    {from_x, from_y} = do_resolve(instructions, instructions[from])
    {from_x + x, from_y + y}
  end

  defp parse_instruction_list(inputs) when is_list(inputs) do
    Enum.map(inputs, &parse_instruction/1)
  end

  defp parse_instructions(inputs) when is_list(inputs) do
    inputs
    |> parse_instruction_list()
    |> Map.new()
  end

  defp parse_instruction(input) when is_binary(input) do
    [key, text] = String.split(input, " is ")
    instruction = do_parse_instruction(text)

    {key, instruction}
  end

  defp do_parse_instruction("at " <> text) do
    {x, y} =
      text
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
      |> List.to_tuple()

    {:at, x, y}
  end

  defp do_parse_instruction("between " <> text) do
    [a, b] =
      text
      |> String.split(" and ")
      |> Enum.map(&String.trim/1)

    {:between, a, b}
  end

  defp do_parse_instruction(text) when is_binary(text) do
    [offset, from] = String.split(text, " from ")

    {x, y} =
      offset
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
      |> List.to_tuple()

    {:offset, from, x, y}
  end
end
