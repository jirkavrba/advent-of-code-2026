defmodule AdventOfCode.Day11Test do
  alias AdventOfCode.Day11
  use ExUnit.Case

  @day 11

  test "Day 11, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day11.part_1()

    assert result == 3545
  end

  test "Day 11, part 2, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day11.part_1()

    assert result == 314_247_458
  end
end
