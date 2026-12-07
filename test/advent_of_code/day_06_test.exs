defmodule AdventOfCode.Day06Test do
  use ExUnit.Case

  alias AdventOfCode.Day06

  @day 6

  test "Day 6, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_1")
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

  test "Day 6, part 2, sample input 1" do
    target = 7

    anchors = %{
      1 => {11, 20},
      2 => {10, 22},
      3 => {12, 20}
    }

    result =
      @day
      |> AdventOfCode.load_input("_sample_1")
      |> Day06.part_2(target, anchors)

    assert result == {12, 22}
  end

  test "Day 6, part 2, sample input 2" do
    target = 2026

    anchors = %{
      1 => {47, 30},
      2 => {29, 59},
      3 => {56, 35}
    }

    result =
      @day
      |> AdventOfCode.load_input("_sample_2")
      |> Day06.part_2(target, anchors)

    assert result == {36, 52}
  end

  test "Day 6, part 2, actual input" do
    target = 2026

    anchors = %{
      1 => {47, 30},
      2 => {29, 59},
      3 => {56, 35}
    }

    result =
      @day
      |> AdventOfCode.load_input()
      |> Day06.part_2(target, anchors)

    assert result == {43, 53}
  end
end
