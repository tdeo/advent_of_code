# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'test/test_helper'
require_relative('../lib/07_lava_flows')

class LavaFlowsTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(LavaFlows)) }
  def described_class = LavaFlows

  sig { returns(String) }
  def input = <<~INPUT
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
  INPUT

  sig { void }
  def test_part1
    assert_equal '10185,13797', described_class.new(input).part1
  end

  sig { void }
  def test_part2
    assert_equal '-5,-5', described_class.new(<<~INPUT).part2
      A is at 0,0
      A is between SHOVEL and X
      SHOVEL is 10,10 from X
    INPUT
  end
end
