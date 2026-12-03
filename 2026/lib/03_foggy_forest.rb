# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'
require 'array_ext'

class FoggyForest
  extend T::Sig

  TREE = '#'

  Coords = T.type_alias { [Integer, Integer] }

  sig { params(input: String).void }
  def initialize(input)
    @input = input
    @lines = T.let(@input.lines(chomp: true), T::Array[String])
    @trees = T.let([], T::Array[Coords])
    @lines.each_with_index do |row, i|
      row.chars.each_with_index do |cell, j|
        @trees << [i, j] if cell == TREE
      end
    end
    @distances = T.let({}, T::Hash[Coords, T::Hash[Numeric, T::Array[Coords]]])
    @trees.pairs do |a, b|
      d = distance(a, b)

      ((@distances[a] ||= {})[d] ||= []) << b
      ((@distances[b] ||= {})[d] ||= []) << a
    end
  end

  sig { returns(Integer) }
  def part1
    count = 0
    @trees.group_by(&:first).each_value do |trees|
      trees.combination(2).each do |a, b|
        a = T.must(a)
        b = T.must(b)
        d = (a[1] - b[1]).abs
        count += 1 if @lines[a[0] + d]&.[](a[1]) == TREE && @lines[b[0] + d]&.[](b[1]) == TREE
      end
    end

    count
  end

  sig { params(a: Coords, b: Coords).returns(Numeric) }
  def distance(a, b)
    ((a[0] - b[0])**2) + ((a[1] - b[1])**2)
  end

  sig { returns(Integer) }
  def part2
    count = 0
    @distances.each_value do |distances|
      distances.each do |dist, neighbors|
        neighbors.pairs do |b, c|
          distances[2 * dist]&.each do |d|
            count += 1 if distance(d, c) == dist && distance(d, b) == dist
          end
        end
      end
    end
    count / 4
  end
end
