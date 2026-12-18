# frozen_string_literal: true

class LongFormatter
  WIDTHS_KEY = %i[link_num user_name group_name file_size].freeze

  def initialize(entries)
    @entries = entries
  end

  def format
    widths = calculate_widths
    total = "total #{@entries.sum(&:block)}"
    lines = @entries.map { |entry| format_line(entry, widths) }

    ([total] + lines).join("\n")
  end

  private

  def calculate_widths
    WIDTHS_KEY.each_with_object({}) do |key, widths|
      widths[key] = @entries.map { |e| e.public_send(key).size }.max
    end
  end

  def format_line(entry, widths)
    [
      "#{entry.permission} ",
      "#{entry.link_num.rjust(widths[:link_num])} ",
      "#{entry.user_name.ljust(widths[:user_name])}  ",
      "#{entry.group_name.ljust(widths[:group_name])}  ",
      "#{entry.file_size.rjust(widths[:file_size])} ",
      "#{entry.month} ",
      "#{entry.day} ",
      "#{entry.time} ",
      entry.display_name
    ].join
  end
end
