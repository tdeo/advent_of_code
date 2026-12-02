# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'test/test_helper'
require_relative('../lib/02_fulminating_farmland')

class FulminatingFarmlandTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(FulminatingFarmland)) }
  def described_class = FulminatingFarmland

  sig { returns(String) }
  def input = <<~INPUT

  INPUT

  sig { void }
  def test_part1
    assert_equal 16, described_class.new('obbvb').part1
    assert_equal 11, described_class.new('roygbv').part1
    assert_equal 30, described_class.new('vbgyor').part1
    assert_equal 35, described_class.new('vvvvvv').part1
  end

  sig { void }
  def test_part2
    assert_equal 32, described_class.new('rybryb').part2
    assert_equal 33, described_class.new('vrvbvg').part2
    assert_equal 55, described_class.new('groovyyoyo').part2
    assert_equal 103, described_class.new('roygbvroygbvroygbv').part2
  end
end
