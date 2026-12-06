#! /usr/bin/env ruby
# typed: strict
# frozen_string_literal: true

require 'sorbet-runtime'
require 'benchmark'
require 'fileutils'

class Runner
  extend T::Sig

  sig do
    params(year: String, day: String, part: T.nilable(String),
           skip_tests: T::Boolean,).void
  end
  def initialize(year, day, part, skip_tests:)
    @year = T.let(year.to_i, Integer)
    @day = T.let(day.to_i, Integer)
    @part = T.let(part&.to_i, T.nilable(Integer))
    @session_cookie = T.let(nil, T.nilable(String))
    @skip_tests = skip_tests
    init_year!
  end

  sig { returns(String) }
  def session_cookie
    @session_cookie ||= begin
      File.read('./session_cookie').strip
    rescue StandardError
      puts 'Please add your adventofcode.com session cookie into the `session_cookie` file'
      exit 1
    end
  end

  sig { void }
  def init_year!
    FileUtils.mkdir_p([
      Pathname.new(File.dirname(__FILE__)).join(@year.to_s, 'lib'),
      Pathname.new(File.dirname(__FILE__)).join(@year.to_s, 'test'),
      Pathname.new(File.dirname(__FILE__)).join(@year.to_s, 'inputs'),
    ])
  end

  sig { returns(String) }
  def input
    day = @day.to_s.rjust(2, '0')
    file = "#{@year}/inputs/#{day}.input"
    unless File.exist?(file)
      input = `curl -sS --cookie "session=#{session_cookie}" -XGET https://adventofcode.com/#{@year}/day/#{@day.to_i}/input`
      raise input if input.include?('Puzzle inputs differ by user')

      File.write(file, input)
    end
    File.read(file)
  end

  sig { params(quiet: T::Boolean).returns(T::Array[Numeric]) }
  def run(quiet: false)
    day = @day.to_s.rjust(2, '0')

    test_file = "#{@year}/test/#{day}_test.rb"
    if File.exist?(test_file) && !@skip_tests
      test_cmd = "bundle exec ruby #{test_file}"
      test_cmd += " -n /test_part#{@part}/" if @part
      puts test_cmd unless quiet
      test_output = `#{test_cmd}`

      unless quiet
        puts "\n******* Tests #{@year}-#{day} *******\n\n"
        puts test_output
      end

      test_success = true
      test_success = false unless test_output.include?(' 0 failures')
      test_success = false unless test_output.include?(' 0 errors')

      exit 1 unless test_success
    end

    unless quiet
      puts "\n******* Input #{@year}-#{day} *******\n\n"
      puts input.split("\n").first(6).join("\n")[0..500]
      puts "...\n"
    end

    file = Dir[Pathname.new(@year.to_s).join('lib', "#{day}_*")].first.to_s
    require_relative file
    klass = Module.const_get(file.gsub(%r{^#{@year}/lib/\d+_(.*)\.rb$}, '\1').split('_').map(&:capitalize).join) # rubocop:disable Sorbet/ConstantsFromStrings

    parts = @part ? [@part] : [1, 2]
    parts.map do |part|
      m = :"part#{part}"
      next 0 unless klass.method_defined?(m)

      puts "\n******* Running part #{part} *******\n\n" unless quiet
      res = T.let(0, Numeric)
      real = Benchmark.realtime { res = klass.new(input.dup).__send__(m) }
      puts res unless quiet
      # if @post_to_aoc
      #   resp = `curl -sSL --cookie \"session=#{session_cookie}\" -XPOST https://adventofcode.com/#{year}/day/#{day.to_i}/answer -d \"level=#{part}&answer=#{res}\"` # rubocop:disable Layout/LineLength
      #   puts resp[%r{<main>(.*)</main>}m]
      # end
      puts "\n\tRun in #{real.round(2)} seconds" unless quiet
      real
    end
  end

  sig { params(year: String).void }
  def self.benchmark(year)
    '01'.upto('25').each do |day|
      timings = Runner.new(ARGV[0], day, nil, skip_tests: true).run(quiet: true)
      warn <<~OUTPUT
        #{year} - #{day}: #{T.must(timings[0]).round(4).to_s.rjust(10)} #{T.must(timings[1]).round(4).to_s.rjust(10)}
      OUTPUT
    end
  end
end

@post_to_aoc = T.let(ARGV.delete('--post') == '--post', T::Boolean)
@skip_tests = T.let(ARGV.delete('--no-test') == '--no-test', T::Boolean)

unless ARGV.size > 1 && ARGV[0] =~ /\d+/ && (ARGV[1] =~ /\d+/ || ARGV[1] == 'benchmark')
  puts <<~HELP
    Usage: ./run.rb <year> <problem number>

    The script assumes the following:
      - You have your session cookie in a `session_cookie` file in the same directory.

      - Files are located the following way: ./<year>/lib/<num>_<name>.rb, where <num> is
        0-padded to have 2 digits.

      - The file in question defines a class named with camelcased <name>, which
        can be instantiated with a puzzle input and implements the 2 instance
        methods `part1` and `part2` which returns the result of part1 and
        part2 of the problem.
  HELP
  exit 1
end

if ARGV[1] == 'benchmark'
  Runner.benchmark(ARGV[0])
  exit 0
end

puts ''

Runner.new(ARGV[0], ARGV[1], ARGV[2], skip_tests: @skip_tests).run
