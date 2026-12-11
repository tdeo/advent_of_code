# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'
require 'open3'

class LavaFlows
  extend T::Sig

  Coord = T.type_alias { [Integer, Integer] }

  class Instruction
    extend T::Sig

    sig { returns(String) }
    attr_reader :point

    sig { params(map: LavaFlows, point: String).void }
    def initialize(map, point)
      @map = map
      @point = point
    end

    sig { returns(String) }
    def inspect
      raise NotImplementedError
    end

    sig { returns(T::Array[String]) }
    def points
      raise NotImplementedError
    end

    sig { returns(T::Boolean) }
    def resolvable?
      points.count { @map.coords?(_1) } == points.size - 1
    end

    sig { void }
    def try_resolve
      raise NotImplementedError
    end

    sig { params(line: String, map: LavaFlows).returns(Instruction) }
    def self.parse(line, map)
      point = line.split.first.to_s
      case line
      when /is at (.*)/
        x, y = Regexp.last_match(1).to_s.split(',')
        AbsoluteInstruction.new(map, point, x.to_i, y.to_i)
      when /is (.*) from (.*)/
        dx, dy = Regexp.last_match(1).to_s.split(',')
        from = Regexp.last_match(2).to_s
        RelativeInstruction.new(map, point, dx.to_i, dy.to_i, from)
      when /is between (.*) and (.*)/
        a = Regexp.last_match(1).to_s
        b = Regexp.last_match(2).to_s
        MiddleInstruction.new(map, point, a, b)
      else
        raise "Unknown instruction: #{line}"
      end
    end
  end

  class AbsoluteInstruction < Instruction
    sig { returns(Integer) }
    attr_reader :x, :y

    sig { params(map: LavaFlows, point: String, x: Integer, y: Integer).void }
    def initialize(map, point, x, y)
      super(map, point)
      @x = x
      @y = y
    end

    sig { returns(String) }
    def inspect
      "#{@point} = [#{@x}, #{@y}]"
    end

    sig { returns(T::Array[String]) }
    def points
      [@point]
    end

    sig { void }
    def try_resolve
      @map.set(@point, [@x, @y])
    end
  end

  class RelativeInstruction < Instruction
    sig { returns(Integer) }
    attr_reader :dx, :dy

    sig { returns(String) }
    attr_reader :from

    sig { params(map: LavaFlows, point: String, dx: Integer, dy: Integer, from: String).void }
    def initialize(map, point, dx, dy, from)
      super(map, point)
      @dx = dx
      @dy = dy
      @from = from
    end

    sig { returns(T::Array[String]) }
    def points
      [@point, @from]
    end

    sig { returns(String) }
    def inspect
      "#{@point} = #{@from} + [#{@dx}, #{@dy}]"
    end

    sig { void }
    def try_resolve
      if @map.coords?(@from)
        @map.set(@point, [@map.coords(@from).first + @dx, @map.coords(@from).last + @dy])
      elsif @map.coords?(@point)
        @map.set(@from, [
          @map.coords(@point).first - @dx,
          @map.coords(@point).last - @dy,
        ],)
      end
    end
  end

  class MiddleInstruction < Instruction
    sig { returns(String) }
    attr_reader :a, :b

    sig { params(map: LavaFlows, point: String, a: String, b: String).void }
    def initialize(map, point, a, b)
      super(map, point)
      @a = a
      @b = b
    end

    sig { returns(String) }
    def inspect
      "#{@point} = (#{a} + #{b}) / 2"
    end

    sig { returns(T::Array[String]) }
    def points
      [@point, @a, @b]
    end

    sig { void }
    def try_resolve
      if @map.coords?(@a) && @map.coords?(@b)
        @map.set(@point, [
          (@map.coords(@a).first + @map.coords(@b).first) / 2,
          (@map.coords(@a).last + @map.coords(@b).last) / 2,
        ],)
      elsif @map.coords?(@a) && @map.coords?(@point)
        @map.set(@b, [
          (2 * @map.coords(@point).first) - @map.coords(@a).first,
          (2 * @map.coords(@point).last) - @map.coords(@a).last,
        ],)
      elsif @map.coords?(@b) && @map.coords?(@point)
        @map.set(@a, [
          (2 * @map.coords(@point).first) - @map.coords(@b).first,
          (2 * @map.coords(@point).last) - @map.coords(@b).last,
        ],)
      end
    end
  end

  sig { params(input: String).void }
  def initialize(input)
    @input = input
    @coords = T.let({}, T::Hash[String, Coord])
    @instructions = T.let([], T::Array[Instruction])
    @points = T.let(Set.new, T::Set[String])
    @input.lines(chomp: true).each do |line|
      ins = Instruction.parse(line, self)
      @instructions << ins
      @points |= ins.points
    end
  end

  sig { params(point: String, coord: Coord).void }
  def set(point, coord)
    @coords[point] = coord
  end

  sig { params(from: String).returns(Coord) }
  def coords(from)
    @coords.fetch(from)
  end

  sig { params(from: String).returns(T::Boolean) }
  def coords?(from)
    @coords.key?(from)
  end

  sig { void }
  def resolve_all
    loop do
      resolvable = @instructions.select(&:resolvable?)
      break if resolvable.empty?

      resolvable.each(&:try_resolve)
    end
  end

  sig { returns(String) }
  def part1
    resolve_all
    coords('SHOVEL').join(',')
  end

  AXES = %w[x y].freeze

  sig { params(n: Integer).returns(String) }
  def smt_int(n)
    n < 0 ? "(- #{-n})" : n.to_s
  end

  # SMT-LIB script for the instructions. Coordinates are Real because some
  # determined points sit at half-integer midpoints; the target is tied to Int
  # constants so that z3 fails loudly if its position is not integral.
  sig { params(target: String).returns(String) }
  def z3_script(target)
    lines = @points.flat_map do |point|
      ["(declare-const #{point}x Real)", "(declare-const #{point}y Real)"]
    end
    lines << "(declare-const #{target}xi Int)" << "(declare-const #{target}yi Int)"
    lines << "(assert (= #{target}x (to_real #{target}xi)))" << "(assert (= #{target}y (to_real #{target}yi)))"

    @instructions.each do |ins|
      AXES.each_with_index do |axis, i|
        lines << case ins
                 when AbsoluteInstruction
                   "(assert (= #{ins.point}#{axis} #{smt_int([ins.x, ins.y].fetch(i))}))"
                 when RelativeInstruction
                   "(assert (= #{ins.point}#{axis} (+ #{ins.from}#{axis} #{smt_int([ins.dx, ins.dy].fetch(i))})))"
                 when MiddleInstruction
                   "(assert (= (* 2 #{ins.point}#{axis}) (+ #{ins.a}#{axis} #{ins.b}#{axis})))"
                 else
                   raise "Unknown instruction: #{ins.inspect}"
                 end
      end
    end
    lines.join("\n")
  end

  sig { params(script: String).returns(String) }
  def run_z3(script)
    # z3 exits non-zero on unsat + get-value, so callers inspect the output.
    Open3.capture2('z3', '-in', stdin_data: script).first
  end

  # Asks z3 for a model, then checks that no other position for `target` is
  # possible, since z3 would happily pick an arbitrary value for a free point.
  sig { params(target: String).returns(String) }
  def z3_resolution(target)
    script = z3_script(target)
    out = run_z3("#{script}\n(check-sat)\n(get-value (#{target}xi #{target}yi))")
    raise "Unsatisfiable: #{out}" unless out.start_with?("sat\n")

    x, y = %w[xi yi].map do |axis|
      match = T.must(out.match(/\(#{target}#{axis} (?:\(- (\d+)\)|(\d+))\)/))
      match[1] ? -match[1].to_i : match[2].to_i
    end
    x = T.must(x)
    y = T.must(y)

    other = run_z3(
      "#{script}\n(assert (not (and (= #{target}xi #{smt_int(x)}) (= #{target}yi #{smt_int(y)}))))\n(check-sat)",
    )
    raise "#{target} is not determined" unless other.strip == 'unsat'

    "#{x},#{y}"
  end

  sig { returns(String) }
  def part2
    z3_resolution('X')
  end
end
