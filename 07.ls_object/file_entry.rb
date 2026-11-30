# frozen_string_literal: true

require 'etc'

class FileEntry
  STICKY_BIT_INDEX = 2

  FILE_TYPE = {
    '01' => 'p',
    '02' => 'c',
    '04' => 'd',
    '06' => 'b',
    '10' => '-',
    '12' => 'l',
    '14' => 's'
  }.freeze

  PERMISSION_PATTERN = {
    '0' => '---',
    '1' => '--x',
    '2' => '-w-',
    '3' => '-wx',
    '4' => 'r--',
    '5' => 'r-x',
    '6' => 'rw-',
    '7' => 'rwx'
  }.freeze

  attr_reader :name

  def initialize(name)
    @name = name
    @stat = File.lstat(name)
  end

  def display_name
    FileTest.symlink?(@name) ? "#{@name} -> #{File.readlink(@name)}" : @name
  end

  def user_name
    Etc.getpwuid(@stat.uid).name
  end

  def group_name
    Etc.getgrgid(@stat.gid).name
  end

  def link_num
    @stat.nlink.to_s
  end

  def file_size
    @stat.size.to_s
  end

  def block
    @stat.blocks
  end

  def month
    @stat.mtime.strftime('%b')
  end

  def day
    @stat.mtime.day.to_s.rjust(2)
  end

  def time
    @stat.mtime.strftime('%H:%M')
  end

  def permission
    permission_num = @stat.mode.to_s(8).rjust(6, '0')
    file_type = FILE_TYPE[permission_num[0..1]]
    perms = build_permissions(permission_num)
    "#{file_type}#{perms}"
  end

  private

  def build_permissions(permission_num)
    sticky_bit = format('%03b', permission_num[2].to_i)
    perm_chars = permission_num[3..5].chars
    patterns = perm_chars.map { |c| PERMISSION_PATTERN[c].dup }

    sticky_bit.each_char.with_index do |bit_num, index|
      next if bit_num == '0'

      perm_formatted = format('%03b', perm_chars[index].to_i)
      patterns[index][2] = special_bit_char(bit_num == perm_formatted[2], index)
    end

    patterns.join
  end

  def special_bit_char(executable, index)
    if executable
      index == STICKY_BIT_INDEX ? 't' : 's'
    else
      index == STICKY_BIT_INDEX ? 'T' : 'S'
    end
  end
end
