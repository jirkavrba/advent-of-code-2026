defmodule AdventOfCode.Day05Test do
  use ExUnit.Case

  alias AdventOfCode.Day05

  @day 5

  test "Day 5, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day05.part_1()

    assert result == 4268
  end

  test "Day 5, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day05.part_1()

    assert result == 26904
  end
end
