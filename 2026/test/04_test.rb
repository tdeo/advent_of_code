# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'test/test_helper'
require_relative('../lib/04_perilous_pier')

class PerilousPierTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(PerilousPier)) }
  def described_class = PerilousPier

  sig { returns(String) }
  def input = <<~INPUT
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
  INPUT

  sig { void }
  def test_part1
    assert_equal 16, described_class.new(input).part1
  end

  sig { void }
  def test_part2
    assert_equal 16, described_class.new(<<~INPUT).part2
      rro??
      ?g
      ?g???
      ??r?????
      ??g?
      ??
      yy?v?o
      ???v
      b?g??
      ?y??v?or
      ????r?o
      ??
      ?????
      ?r??v?r
    INPUT
  end
end
