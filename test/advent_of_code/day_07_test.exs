defmodule AdventOfCode.Day07Test do
  use ExUnit.Case

  alias AdventOfCode.Day07

  @day 7

  test "Day 7, part 1, sample input 1" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_1")
      |> Day07.part_1()

    assert result == {10185, 13797}
  end

  test "Day 7, part 1, sample input 2" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_2")
      |> Day07.part_1()

    assert result == {16535, 17531}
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
