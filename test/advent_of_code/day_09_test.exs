defmodule AdventOfCode.Day09Test do
  use ExUnit.Case

  alias AdventOfCode.Day09

  @day 9

  test "Day 9, part 1, sample input 1" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_1")
      |> Day09.part_1()

    assert result == 290_521
  end

  test "Day 9, part 1, sample input 2" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_2")
      |> Day09.part_1()

    assert result == 50104
  end

  test "Day 9, part 1, sample input 3" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_3")
      |> Day09.part_1()

    assert result == 1_853_455
  end

  test "Day 9, part 1, sample input 4" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_4")
      |> Day09.part_1()

    assert result == 1_853_455
  end

  test "Day 9, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day09.part_1()

    assert result == 8_023_509_727
  end

  test "Day 9, part 2, sample input 1" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_1")
      |> Day09.part_2()

    assert result == 662_985
  end

  test "Day 9, part 2, sample input 3" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_3")
      |> Day09.part_2()

    assert result == 2_663_193
  end

  @tag timeout: :infinity, disabled: true
  test "Day 9, part 2, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day09.part_2()

    assert result == 8_776_825_166
  end
end
