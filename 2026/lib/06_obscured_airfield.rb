# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'

class ObscuredAirfield
  extend T::Sig

  sig { params(input: String).void }
  def initialize(input)
    @input = input
    @neighbors = T.let({}, T::Hash[Integer, T::Array[Integer]])
    @input.lines(chomp: true).each do |line|
      a, b = line.split('-')
      a = a.to_i
      T.must(b).split(',').map(&:to_i).each do |c|
        (@neighbors[a] ||= []) << c
        (@neighbors[c] ||= []) << a
      end
    end
    @grid = T.let({}, T::Hash[Integer, T::Hash[Integer, Integer]])
    @coords = T.let({}, T::Hash[Integer, Coords])
  end

  sig { returns(Integer) }
  def part1
    loop do
      to_delete = @neighbors.select { _2.size < 4 }.map(&:first)
      to_delete.each do |k|
        @neighbors[k]&.each { @neighbors[_1]&.delete(k) }
        @neighbors.delete(k)
      end

      break if @neighbors.size == 1
    end
    @neighbors.keys.first.to_i
  end

  Coords = T.type_alias { [Integer, Integer] }

  sig { params(a: Coords, b: Coords).returns(Integer) }
  def dist(a, b)
    (a.first - b.first).abs + (a.last - b.last).abs
  end

  sig { params(value: Integer, pos: Coords).void }
  def assign(value, pos)
    (@grid[pos.first] ||= {})[pos.last] = value
    @coords[value] = pos
  end

  sig { params(distance: Integer, coord: Coords).returns(T::Array[Coords]) }
  def at_distance(distance, coord)
    res = T.let([], T::Array[Coords])
    ((coord.first - distance)..(coord.first + distance)).each do |i|
      r = distance - (coord.first - i).abs
      res << [i, coord.last + r]
      res << [i, coord.last - r] if r != 0
    end
    res
  end

  sig { params(value: Integer).void }
  def try_position(value)
    distances = T.let({ value => 0 }, T::Hash[Integer, Integer])
    q = [value]
    until q.empty?
      h = T.must(q.shift)
      @neighbors[h]&.each do |n|
        next if distances.key?(n)

        distances[n] = T.must(distances[h]) + 1
        q << n
      end
    end

    first = T.must(@coords.each_key.first)
    options = at_distance(distances.fetch(first), @coords.fetch(first))
    @coords.each do |k, v|
      options.select! { |coord| dist(v, coord) == distances[k] }
    end
    return unless options.size == 1

    assign(value, T.must(options.first))
  end

  sig do
    params(
      target: Integer, pos1: Coords,
      pos2: Coords, pos3: Coords,
    ).returns(String)
  end
  def part2(target: 2026, pos1: [47, 30], pos2: [29, 59], pos3: [56, 35])
    assign(1, pos1)
    assign(2, pos2)
    assign(3, pos3)

    loop do
      break if @coords.key?(target)

      @neighbors.each_key do |k|
        next if @coords.key?(k)

        try_position(k)
      end
    end

    T.must(@coords[target]).join(',')
  end
end
