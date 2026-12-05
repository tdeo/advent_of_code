# typed: strong
# frozen_string_literal: true

require 'sorbet-runtime'

class RhythmicFactory
  extend T::Sig

  class Button
    extend T::Sig

    sig { params(label: String).void }
    def initialize(label)
      @label = T.let(label.delete_prefix('[').delete_suffix(']'), String)
    end

    sig { params(value: String).returns(String) }
    def apply(value)
      case @label
      when /^\d+$/
        value == '0' ? @label : "#{value}#{@label}"
      when /^\*(\d+)$/
        (value.to_i * Regexp.last_match(1).to_i).to_s
      when %r{^/(\d+)$}
        (value.to_i / Regexp.last_match(1).to_i).to_s
      when /^(\d+)->(\d+)$/
        value.tr(T.must(Regexp.last_match(1)), T.must(Regexp.last_match(2)))
      when 'oct'
        value.to_i.to_s(8)
      when 'bksp'
        value.size > 1 ? value[0...-1].to_s : '0'
      else
        raise "Unsupported label: #{@label}"
      end
    end
  end

  sig { params(input: String).void }
  def initialize(input)
    @input = input
    @buttons = T.let(input.split.map { Button.new(_1) }, T::Array[Button])
  end

  sig { returns(Integer) }
  def part1
    reachable = T.let(Set.new(%w[0]), T::Set[String])

    3.times do
      reachable.dup.each do |value|
        @buttons.each do |button|
          reachable.add(button.apply(value))
        end
      end
    end

    reachable.sum(&:to_i)
  end

  sig { returns(Integer) }
  def part2
    reachable = T.let(Set.new(%w[0]), T::Set[String])

    loop do
      new_values = T.let(Set.new, T::Set[String])

      reachable.each do |value|
        @buttons.each do |button|
          new_value = button.apply(value)
          new_values << new_value if new_value.size <= 4 && !reachable.include?(new_value)
        end
      end
      break if new_values.empty?

      reachable.merge(new_values)
    end

    reachable.sum(&:to_i)
  end
end
