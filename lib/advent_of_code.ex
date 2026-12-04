defmodule AdventOfCode do
  defguardp is_day(day) when day in 1..12

  def load_input(day, suffix \\ "") when is_day(day) and is_binary(suffix) do
    day_index = Integer.to_string(day) |> String.pad_leading(2, "0")
    filename = "day_#{day_index}#{suffix}.txt"
    path = Path.join(:code.priv_dir(:advent_of_code), filename)

    path
    |> File.read!()
    |> String.trim()
    |> String.split("\n")
  end
end
