# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'test/test_helper'
require_relative('../lib/03_foggy_forest')

class FoggyForestTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(FoggyForest)) }
  def described_class = FoggyForest

  sig { returns(String) }
  def input = <<~INPUT

  INPUT

  sig { void }
  def test_part1
    assert_equal 2, described_class.new(<<~INPUT).part1
      #...#..
      .......
      ..#...#
      .......
      #...#..
      .......
      ..#...#
    INPUT
    assert_equal 5, described_class.new(<<~INPUT).part1
      #.#.#
      .....
      #.#.#
      .....
      #.#.#
    INPUT
    assert_equal 30, described_class.new(<<~INPUT).part1
      #####
      #####
      #####
      #####
      #####
    INPUT
  end

  sig { void }
  def test_part2
    assert_equal 6, described_class.new(<<~INPUT).part2
      ..#....
      ....#..
      .#....#
      ...#...
      #....#.
      ..#....
      ....#..
    INPUT
    assert_equal 5, described_class.new(<<~INPUT).part2
      #.###
      .##.#
      ##.##
      .#.#.
      .##.#
    INPUT
    assert_equal 196, described_class.new(<<~INPUT).part2
      #######
      #######
      #######
      #######
      #######
      #######
      #######
    INPUT
  end
end
