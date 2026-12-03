# frozen_string_literal: true

class ShortFormatter
  COL_NUM = 3
  SPACE_LENGTH = 5

  def initialize(entries)
    @entries = entries
  end

  def format
    return '' if @entries.empty?

    col_width = @entries.map { |e| e.display_name.size }.max + SPACE_LENGTH
    rows = transpose_names(@entries.map(&:name))

    rows.map do |row|
      row.map { |name| name.ljust(col_width) }.join
    end.join("\n")
  end

  private

  def transpose_names(names)
    row_count = names.size.ceildiv(COL_NUM)
    slices = names.each_slice(row_count).to_a
    max_size = slices.map(&:size).max
    slices.map { |slice| slice.values_at(0...max_size) }.transpose.map(&:compact)
  end
end
