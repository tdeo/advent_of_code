# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'test/test_helper'
require_relative('../lib/06_obscured_airfield')

class ObscuredAirfieldTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(ObscuredAirfield)) }
  def described_class = ObscuredAirfield

  sig { returns(String) }
  def input = <<~INPUT
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
  INPUT

  sig { void }
  def test_part1
    assert_equal 6, described_class.new(input).part1
  end

  sig { void }
  def test_part2
    # skip

    assert_equal '12,22', described_class.new(input).part2(target: 7, pos1: [11, 20], pos2: [10, 22], pos3: [12, 20])
  end
end
