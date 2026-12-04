defmodule AdventOfCode.Day01Test do
  use ExUnit.Case

  alias AdventOfCode.Day01

  @day 1

  test "day 1, part 1, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day01.part_1()

    assert result == 186_276
  end

  test "day 1, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day01.part_1()

    assert result == 281_965_740
  end

  test "day 1, part 2, sample input" do
    result =
      @day
      |> AdventOfCode.load_input("_sample")
      |> Day01.part_2()

    assert result == 193_050
  end

  test "day 1, part 2, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> Day01.part_2()

    assert result == 143_638_748
  end
end
