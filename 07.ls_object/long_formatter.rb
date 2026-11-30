# frozen_string_literal: true

class LongFormatter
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
    {
      link_num: @entries.map { |e| e.link_num.size }.max,
      user_name: @entries.map { |e| e.user_name.size }.max,
      group_name: @entries.map { |e| e.group_name.size }.max,
      file_size: @entries.map { |e| e.file_size.size }.max
    }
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
