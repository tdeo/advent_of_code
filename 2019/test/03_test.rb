# typed: false
# frozen_string_literal: true

require 'test/test_helper'
require_relative('../lib/03_crossed_wires')

class CrossedWires2019Test < Minitest::Test
  def described_class = CrossedWires2019

  def test_part1
    assert_equal 6, described_class.new("R8,U5,L5,D3
U7,R6,D4,L4").part1
    assert_equal 159, described_class.new("R75,D30,R83,U83,L12,D49,R71,U7,L72
U62,R66,U55,R34,D71,R55,D58,R83").part1
    assert_equal 135, described_class.new("R98,U47,R26,D63,R33,U87,L62,D20,R33,U53,R51
U98,R91,D20,R16,D67,R40,U7,R15,U6,R7").part1
  end

  def test_part2
    assert_equal 30, described_class.new("R8,U5,L5,D3
U7,R6,D4,L4").part2
    assert_equal 610, described_class.new("R75,D30,R83,U83,L12,D49,R71,U7,L72
U62,R66,U55,R34,D71,R55,D58,R83").part2
    assert_equal 410, described_class.new("R98,U47,R26,D63,R33,U87,L62,D20,R33,U53,R51
U98,R91,D20,R16,D67,R40,U7,R15,U6,R7").part2
  end
end
