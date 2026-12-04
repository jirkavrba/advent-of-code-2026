defmodule AdventOfCode.Day03Test do
  use ExUnit.Case

  alias AdventOfCode.Day03

  @day 3

  test "day 3, part 1, sample input 1" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_1")
      |> Day03.part_1()

    assert result == 1
  end

  test "day 3, part 1, sample input 2" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_2")
      |> Day03.part_1()

    assert result == 1
  end

  test "day 3, part 1, sample input 3" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_3")
      |> Day03.part_1()

    assert result == 2
  end

  test "day 3, part 1, sample input 4" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_4")
      |> Day03.part_1()

    assert result == 5
  end

  test "day 3, part 1, sample input 5" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_5")
      |> Day03.part_1()

    assert result == 30
  end

  test "day 3, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day03.part_1()

    assert result == 331
  end

  test "day 3, part 2, sample input 6" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_6")
      |> Day03.part_2()

    assert result == 6
  end

  test "day 3, part 2, sample input 7" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_7")
      |> Day03.part_2()

    assert result == 5
  end

  test "day 3, part 2, sample input 8" do
    result =
      @day
      |> AdventOfCode.load_input("_sample_8")
      |> Day03.part_2()

    assert result == 196
  end

  test "day 3, part 2, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day03.part_2()

    assert result == 1369
  end
end
