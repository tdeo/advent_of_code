# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'
require 'open3'
require 'array_ext'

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

    sig { params(_p1: String, _p2: String).void }
    def merge_points(_p1, _p2)
      nil
    end

    sig { returns(T::Boolean) }
    def solved?
      points.all? { @map.coords?(_1) }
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

    sig { params(p1: String, p2: String).void }
    def merge_points(p1, p2)
      @from = p1 if @from == p2
      @point = p1 if @point == p2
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

    sig { params(p1: String, p2: String).void }
    def merge_points(p1, p2)
      @point = p1 if @point == p2
      @a = p1 if @a == p2
      @b = p1 if @b == p2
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

  sig { params(point: String).returns(T::Array[Instruction]) }
  def for_point(point)
    q = [point]
    v = Set.new([point])
    remaining = @instructions.reject(&:solved?)
    result = T.let([], T::Array[Instruction])
    until q.empty?
      a = T.must(q.pop)
      foo = remaining.select { _1.points.include?(a) }
      result |= foo
      foo.each do |ins|
        ins.points.each do |p|
          next if v.include?(p)

          q << p
          v << p
        end
      end
    end
    result
  end

  sig { void }
  def expand_instructions!
    @instructions.pairs do |i1, i2|
      next unless i1.is_a?(MiddleInstruction) && i2.is_a?(MiddleInstruction)

      @instructions << RelativeInstruction.new(self, i1.point, 0, 0, i2.point) if [i1.a, i1.b].sort == [i2.a, i2.b].sort

      if i1.point == i2.point
        if i1.a == i2.a
          @instructions << RelativeInstruction.new(self, i1.b, 0, 0, i2.b)
        elsif i1.b == i2.b
          @instructions << RelativeInstruction.new(self, i1.a, 0, 0, i2.a)
        elsif i1.a == i2.b
          @instructions << RelativeInstruction.new(self, i1.b, 0, 0, i2.a)
        elsif i1.b == i2.a
          @instructions << RelativeInstruction.new(self, i1.a, 0, 0, i2.b)
        end
      end
    end

    @instructions.pairs do |i1, i2|
      next unless i1.is_a?(RelativeInstruction) && i2.is_a?(RelativeInstruction)

      if i1.from == i2.from
        @instructions << RelativeInstruction.new(self, i1.point, i1.dx - i2.dx, i1.dy - i2.dy, i2.point)
      elsif i1.point == i2.point
        @instructions << RelativeInstruction.new(self, i1.from, i2.dx - i1.dx, i2.dy - i1.dy, i2.point)
      elsif i1.from == i2.point
        @instructions << RelativeInstruction.new(self, i1.point, i1.dx + i2.dx, i1.dy + i2.dy, i2.from)
      elsif i1.point == i2.from
        @instructions << RelativeInstruction.new(self, i1.point, i2.dx + i1.dx, i2.dy + i1.dy, i1.from)
      end
    end

    @instructions.pairs do |i1, i2|
      next unless i1.is_a?(MiddleInstruction) && i2.is_a?(RelativeInstruction)
      next unless [i1.a, i1.b].sort == [i2.point, i2.from].sort

      @instructions << RelativeInstruction.new(self, i1.point, i2.dx / 2, i2.dy / 2, i2.from)
    end
  end

  sig { void }
  def debug_clusters
    viewed = T.let(Set.new, T::Set[String])
    @points.each do |point|
      next if viewed.include?(point)
      next if coords?(point)

      cluster = for_point(point)
      next if cluster.empty?

      p2 = T.let(cluster.map(&:points).reduce([]) { |acc, pts| acc | pts }, T::Array[String])
      puts "#{point} - #{cluster.size} - #{p2.size}"
      cluster.each { p _1 }
      viewed |= p2

      p(@coords.select { |k, _| p2.include?(k) }) # rubocop:disable Style/HashSlice -- Sorbet rejects slice(*p2)
      puts ''
    end
  end

  sig { params(p1: String, p2: String).void }
  def merge_points(p1, p2)
    return if p1 == p2

    @coords[p1] ||= T.must(@coords[p2]) if @coords.key?(p2)
    @coords.delete(p2)
    @instructions.each do |ins|
      ins.merge_points(p1, p2)
    end
  end

  sig { void }
  def dedupe_instructions!
    loop do
      changed = T.let(false, T::Boolean)
      @instructions.pairs do |i1, i2|
        if i1.is_a?(RelativeInstruction) && i2.is_a?(RelativeInstruction)
          if i1.point == i2.point && i1.dx == i2.dx && i1.dy == i2.dy
            @instructions.delete(i2)
            merge_points(i1.from, i2.from)
            changed = true
          elsif i1.point == i2.from && i1.dx == -i2.dx && i1.dy == -i2.dy
            @instructions.delete(i2)
            merge_points(i1.from, i2.point)
            changed = true
          elsif i1.from == i2.from && i1.dx == i2.dx && i1.dy == i2.dy
            @instructions.delete(i2)
            merge_points(i1.point, i2.point)
            changed = true
          end
        elsif i1.is_a?(MiddleInstruction) && i2.is_a?(MiddleInstruction)
          if i1.point == i2.point && i1.a == i2.a
            @instructions.delete(i2)
            merge_points(i1.b, i2.b)
            changed = true
          elsif i1.point == i2.point && i1.a == i2.b
            @instructions.delete(i2)
            merge_points(i1.b, i2.a)
            changed = true
          elsif i1.point == i2.point && i1.b == i2.a
            @instructions.delete(i2)
            merge_points(i1.a, i2.b)
            changed = true
          elsif i1.point == i2.point && i1.b == i2.b
            @instructions.delete(i2)
            merge_points(i1.a, i2.a)
            changed = true
          elsif [i1.a, i1.b].sort == [i2.a, i2.b].sort
            @instructions.delete(i2)
            merge_points(i1.point, i2.point)
            changed = true
          end
        end
      end

      break unless changed
    end
  end

  sig { void }
  def delete_useless!
    loop do
      changed = T.let(false, T::Boolean)
      count = T.let({}, T::Hash[String, Integer])
      @instructions.each do |ins|
        ins.points.each { count[_1] = (count[_1] || 0) + 1 }
      end
      @instructions.dup.each do |ins|
        next if ins.points.include?('X')
        next unless ins.points.count { count[_1] == 1 } > 1

        @instructions.delete(ins)
        changed = true
      end

      break unless changed
    end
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

  # A linear equation: sum(coeffs[point] * point) = rhs, solved for x and y at
  # once since both coordinates share the same coefficients.
  Equation = T.type_alias { [T::Hash[String, Rational], [Rational, Rational]] }

  sig { params(ins: Instruction).returns(Equation) }
  def equation(ins)
    eq = T.let([{}, [0r, 0r]], Equation)
    case ins
    when AbsoluteInstruction
      add!(eq, [[ins.point, 1r]], [ins.x.to_r, ins.y.to_r])
    when RelativeInstruction
      add!(eq, [[ins.point, 1r], [ins.from, -1r]], [ins.dx.to_r, ins.dy.to_r])
    when MiddleInstruction
      add!(eq, [[ins.point, 2r], [ins.a, -1r], [ins.b, -1r]], [0r, 0r])
    else
      raise "Unknown instruction: #{ins.inspect}"
    end
    eq
  end

  # Adds the given terms and right-hand side to `eq`, in place, dropping zeros.
  sig { params(eq: Equation, terms: T::Enumerable[[String, Rational]], rhs: [Rational, Rational]).void }
  def add!(eq, terms, rhs)
    coeffs = eq[0]
    terms.each do |point, c|
      value = (coeffs[point] || 0r) + c
      value == 0 ? coeffs.delete(point) : coeffs[point] = value
    end
    eq[1] = [eq[1][0] + rhs[0], eq[1][1] + rhs[1]]
  end

  # Eliminates every pivot variable from `eq`, in place.
  sig { params(eq: Equation, pivots: T::Array[[String, Equation]]).returns(Equation) }
  def reduce!(eq, pivots)
    pivots.each do |point, (coeffs, rhs)|
      c = eq[0][point]
      next unless c

      factor = -c / coeffs.fetch(point)
      add!(eq, coeffs.transform_values { factor * _1 }, [factor * rhs[0], factor * rhs[1]])
    end
    eq
  end

  # Forward Gaussian elimination over sparse rows with exact rationals. The
  # system is underdetermined (more points than instructions), so it cannot be
  # inverted: instead we check that the target point lies in the row space,
  # i.e. that its coordinates are fully determined by the instructions.
  sig { params(target: String).returns(String) }
  def matrix_resolution(target)
    pivots = T.let([], T::Array[[String, Equation]])

    @instructions.each do |ins|
      eq = reduce!(equation(ins), pivots)
      pivot = eq[0].keys.first
      if pivot
        pivots << [pivot, eq]
      elsif eq[1].any? { _1 != 0 }
        raise "Inconsistent instruction: #{ins.inspect}"
      end
    end

    # Reducing `target = 0` leaves `0 = -target` iff target is determined.
    coeffs, rhs = reduce!([{ target => 1r }, [0r, 0r]], pivots)
    raise "#{target} is not determined, depends on #{coeffs.keys}" unless coeffs.empty?

    rhs.map { (-_1).to_i }.join(',')
  end
end
