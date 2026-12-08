defmodule AdventOfCode.Day08Test do
  use ExUnit.Case

  alias AdventOfCode.Day08

  @day 8

  test "Day 8, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day08.part_1()

    assert result == "dceacbed"
  end

  test "Day 8, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day08.part_1()

    assert result == "wdkcfnrkwdfnrjcr"
  end
end
