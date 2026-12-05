# typed: strict
# frozen_string_literal: true

require 'minitest/test'
require 'sorbet-runtime'

module SlowTestsBypass
  extend T::Sig
  extend T::Helpers

  abstract!

  sig { void }
  def slow_test!
    return unless ENV.key?('CI')

    skip('Skipping slow test')
  end

  sig { abstract.params(message: String).void }
  def skip(message); end
end

Minitest::Test.include(SlowTestsBypass)
