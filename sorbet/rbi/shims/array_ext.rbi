# typed: strong
# frozen_string_literal: true


class Array
  sig { params(blk: T.proc.params(a: Elem, b: Elem).returns(BasicObject)).returns(T.self_type) }
  def pairs(&blk); end
end
