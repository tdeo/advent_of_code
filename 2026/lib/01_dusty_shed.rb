# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'

class DustyShed
  extend T::Sig

  sig { params(input: String).void }
  def initialize(input)
    @input = input
    @ids = T.let(input.lines.map(&:to_i), T::Array[Integer])
  end

  sig { returns(Integer) }
  def part1
    most_frequent = @ids.tally.sort_by(&:last).last(3).map(&:first)
    most_frequent.reduce(1) { |product, n| product * n }
  end

  sig { returns(Integer) }
  def part2
    least_frequent = @ids.tally.sort_by(&:last).first(3).map(&:first)
    least_frequent.reduce(1) { |product, n| product * n }
  end
end
