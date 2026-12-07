defmodule AdventOfCode.Day07Test do
  use ExUnit.Case

  alias AdventOfCode.Day07

  @day 7

  test "Day 7, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day07.part_1()

    assert result == {10185, 13797}
  end

  test "Day 7, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day07.part_1()

    assert result == {17193, 13857}
  end

  test "Day 7, part 2, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day07.part_2()

    assert result == {10066, 19624}
  end
end
