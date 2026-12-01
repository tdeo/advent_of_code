# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'test/test_helper'
require_relative('../lib/01_dusty_shed')

class DustyShedTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(DustyShed)) }
  def described_class = DustyShed

  sig { returns(String) }
  def input = <<~INPUT
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
  INPUT

  sig { void }
  def test_part1
    assert_equal 186_276, described_class.new(input).part1
  end

  sig { void }
  def test_part2
    assert_equal 193_050, described_class.new(input).part2
  end
end
