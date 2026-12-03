# typed: strong
# frozen_string_literal: true

class Array
  # The signature lives in sorbet/rbi/shims/array_ext.rbi: it references the
  # `Elem` type member, which only exists for the static checker, so a runtime
  # `sig` here would raise `NameError: uninitialized constant Array::Elem`.
  def pairs(&blk)
    combination(2) do |a, b|
      yield T.must(a), T.must(b)
    end
  end
end
