# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'

class MonkeyMap
  extend T::Sig

  sig { params(input: String).void }
  def initialize(input)
    @input = input
    map, path = input.split("\n\n")
    map = T.must(map).split("\n")
    @height = T.let(map.size, Integer)
    @width = T.let(map.map(&:size).max.to_i, Integer)
    @map = T.let(map.map { _1.ljust(@width, ' ').chars }, T::Array[T::Array[String]])
    @path = T.let(T.must(path).strip.scan(/\d+|\D+/).map(&:to_s), T::Array[String])
    @direction = T.let('R', String)
    @position = T.let(start_pos, Coords)
  end

  Coords = T.type_alias { [Integer, Integer] }

  sig { params(i: Integer, j: Integer).returns(T.nilable(String)) }
  def at(i, j)
    @map.fetch(i).fetch(j)
  end

  sig { void }
  def move!
    di, dj = case @direction
             when 'R' then [0, 1]
             when 'L' then [0, -1]
             when 'D' then [1, 0]
             when 'U' then [-1, 0]
             else raise
             end

    i, j = @position
    loop do
      i = (i + di) % @height
      j = (j + dj) % @width
      break if at(i, j) != ' '
    end
    @position = [i, j] if at(i, j) == '.'
  end

  sig { returns(Coords) }
  def start_pos
    j = @map.fetch(0).each_with_index.find { |c, _j| c != ' ' }
    [0, T.must(j)[1]]
  end

  sig { params(turn: String).void }
  def next_dir!(turn)
    case turn
    when 'R' then @direction = @direction.tr('RDLU', 'DLUR')
    when 'L' then @direction = @direction.tr('RDLU', 'URDL')
    else raise
    end
  end

  sig { returns(Integer) }
  def result
    res = case @direction
          when 'R' then 0
          when 'D' then 1
          when 'L' then 2
          when 'U' then 3
          else raise
          end
    res + ((@position[0] + 1) * 1000) + ((@position[1] + 1) * 4)
  end

  sig { returns(Integer) }
  def part1
    @path.each do |instruction|
      case instruction
      when /\d+/
        instruction.to_i.times do
          move!
        end
      else
        next_dir!(instruction)
      end
    end

    result
  end

  sig { returns(Integer) }
  def part2
    0
  end
end
