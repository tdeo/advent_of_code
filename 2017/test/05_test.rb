# typed: false
# frozen_string_literal: true

require 'test/test_helper'
require_relative '../lib/05_maze_trampolines'

class MazeTrampolinesTest < Minitest::Test
  def test_part1_1
    assert_equal 5, MazeTrampolines.new('0
3
0
1
-3').part1
  end

  def test_part2_1
    assert_equal 10, MazeTrampolines.new('0
3
0
1
-3').part2
  end
end
