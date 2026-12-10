defmodule AdventOfCode.Day10Test do
  use ExUnit.Case

  alias AdventOfCode.Day10

  @day 10

  test "Day 10, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day10.part_1()

    assert result == 48384
  end

  test "Day 10, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day10.part_1()

    assert result == 38_849_740_800
  end
end
