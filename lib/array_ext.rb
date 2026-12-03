# typed: false
# frozen_string_literal: true

class Array
  def pairs(&blk)
    combination(2, &blk)
  end
end
