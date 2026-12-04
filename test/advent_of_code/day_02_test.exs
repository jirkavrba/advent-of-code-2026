defmodule AdventOfCode.Day02Test do
  use ExUnit.Case

  alias AdventOfCode.Day02

  @day 2

  test "day 2, part 1, sample inputs" do
    assert Day02.part_1("roygbv") == 11
    assert Day02.part_1("vbgyor") == 30
    assert Day02.part_1("vvvvvv") == 35
  end

  test "day 2, part 1, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> List.first()
      |> Day02.part_1()

    assert result == 3883
  end

  test "day 2, part 2, sample inputs" do
    assert Day02.part_2("vrvbvg") == 33
    assert Day02.part_2("groovyyoyo") == 55
    assert Day02.part_2("roygbvroygbvroygbv") == 103
  end

  test "day 2, part 2, actual input" do
    result =
      @day
      |> AdventOfCode.load_input()
      |> List.first()
      |> Day02.part_2()

    assert result == 6367
  end
end
