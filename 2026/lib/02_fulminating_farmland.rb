# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'

class FulminatingFarmland
  extend T::Sig

  SEQUENCE = 'roygbv'

  sig { params(input: String).void }
  def initialize(input)
    @input = input
  end

  sig { params(from: String, to: String).returns(Integer) }
  def distance(from, to)
    res = T.must(SEQUENCE.index(to)) - T.must(SEQUENCE.index(from))
    res += SEQUENCE.length if res <= 0
    res
  end

  sig { returns(Integer) }
  def part1
    "r#{@input.strip}".chars.each_cons(2).sum { |from, to| distance(T.must(from), T.must(to)) }
  end

  sig { returns(Integer) }
  def part2
    count = @input.strip.chars.tally
    order = T.must(SEQUENCE[0]) + T.must(SEQUENCE[1..]).reverse
    @input = order.chars.map { |c| c * count.fetch(c, 0) }.join
    part1
  end
end
