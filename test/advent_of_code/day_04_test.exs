defmodule AdventOfCode.Day04Test do
  use ExUnit.Case

  alias AdventOfCode.Day04

  @day 4

  test "day 4, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day04.part_1()

    assert result == 16
  end

  test "day 4, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day04.part_1()

    assert result == 7920
  end
end
