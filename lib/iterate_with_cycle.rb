# typed: strict
# frozen_string_literal: true

class IterateWithCycle
  extend T::Sig

  sig { params(initial: Integer, succ: T.proc.params(arg0: Integer).returns(Integer)).void }
  def initialize(initial = 0, &succ)
    @initial = initial
    @current = initial
    @succ = succ
  end

  sig { params(times: Numeric).returns(Integer) }
  def iterate(times)
    v = {}
    v[@current] = 0
    i = T.let(0, Numeric)
    cycle_length = T.let(nil, T.nilable(Numeric))
    while i < times
      i += 1
      @current = @succ.call(@current)
      if v[@current] && !cycle_length
        cycle_length = i - v[@current]
        times = i + ((times - i) % cycle_length)
      end
      v[@current] ||= i
    end
    @current
  end
end
