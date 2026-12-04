# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'

class PerilousPier
  extend T::Sig

  sig { params(input: String).void }
  def initialize(input)
    @input = input
    @barcodes = T.let(@input.lines(chomp: true), T::Array[String])
  end

  sig { params(barcode: String).returns(Integer) }
  def minimal_size(barcode)
    (1..).find do |size|
      groups = T.let({}, T::Hash[Integer, String])

      barcode.each_char.with_index.all? do |char, index|
        next true if char == '?'

        k = index % size
        next groups[k] == char if groups[k]

        groups[k] = char
      end
    end.to_i
  end

  sig { returns(Integer) }
  def part1
    @barcodes.sum { minimal_size(_1) }
  end

  sig { returns(Integer) }
  def part2
    minimal_size(@barcodes.join)
  end
end
