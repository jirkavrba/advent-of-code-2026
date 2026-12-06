defmodule AdventOfCode.Day06Test do
  use ExUnit.Case

  alias AdventOfCode.Day06

  @day 6

  test "Day 6, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day06.part_1()

    assert result == 6
  end

  test "Day 6, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day06.part_1()

    assert result == 1591
  end
end
