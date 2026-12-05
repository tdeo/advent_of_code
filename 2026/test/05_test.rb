# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'test/test_helper'
require_relative('../lib/05_rhythmic_factory')

class RhythmicFactoryTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(RhythmicFactory)) }
  def described_class = RhythmicFactory

  sig { returns(String) }
  def input = <<~INPUT
    [9] [*9] [/2] [1->9] [oct] [bksp]
  INPUT

  sig { void }
  def test_part1
    assert_equal 4268, described_class.new(input).part1
  end

  sig { void }
  def test_part2
    assert_equal 35_332_647, described_class.new(input).part2
  end
end
