# frozen_string_literal: true

require 'optparse'
require_relative 'file_entry'
require_relative 'short_formatter'
require_relative 'long_formatter'

class LsCommand
  def self.run(argv = ARGV)
    new(argv).execute
  end

  def initialize(argv)
    @options = parse_options(argv)
  end

  def execute
    entries = fetch_entries
    formatter = @options[:l] ? LongFormatter.new(entries) : ShortFormatter.new(entries)
    puts formatter.format
  end

  private

  def parse_options(argv)
    options = {}
    opt = OptionParser.new
    opt.on('-a') { |_v| options[:a] = true }
    opt.on('-r') { |_v| options[:r] = true }
    opt.on('-l') { |_v| options[:l] = true }
    opt.parse!(ARGV)
    options
  end

  def fetch_entries
    flags = @options[:a] ? File::FNM_DOTMATCH : 0
    filenames = Dir.glob('*', flags)
    filenames.reverse! if @options[:r]
    filenames.map { |name| FileEntry.new(name) }
  end
end
