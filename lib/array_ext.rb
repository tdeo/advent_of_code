# typed: strong
# frozen_string_literal: true

class Array
  def pairs(&blk)
    combination(2) do |a, b|
      yield T.must(a), T.must(b)
    end
  end
end
