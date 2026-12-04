defmodule AdventOfCode do
  defguardp is_day(day) when day in 1..12

  def load_input(day, sample? \\ false) when is_day(day) and is_boolean(sample?) do
    day_index = Integer.to_string(day) |> String.pad_leading(2, "0")
    sample_suffix = if sample?, do: "_sample", else: ""

    filename = "input_#{day_index}#{sample_suffix}.txt"
    path = Path.join(:code.priv_dir(:advent_of_code), filename)

    path
    |> File.read!()
    |> String.trim()
    |> String.split("\n")
  end
end
