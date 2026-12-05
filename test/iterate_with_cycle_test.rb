# typed: strict
# frozen_string_literal: true

require 'test/test_helper'
require_relative '../lib/iterate_with_cycle'

class IterateWithCycleTest < Minitest::Test
  extend T::Sig

  sig { returns(T.class_of(IterateWithCycle)) }
  def described_class = IterateWithCycle

  sig { void }
  def test_with_no_cycle
    i = described_class.new(0) { |x| x + 1 }

    assert_equal 12, i.iterate(12)
  end

  sig { void }
  def test_with_cycle
    i = described_class.new(0) { |x| (x + 1) % 10 }

    assert_equal 2, i.iterate((10**30) + 2)
  end
end
