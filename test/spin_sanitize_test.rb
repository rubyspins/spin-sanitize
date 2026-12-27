# frozen_string_literal: true

require "spin_sanitize"

puts "version=#{SpinSanitize::VERSION}"
puts "init_count=#{SpinSanitize.init_count}"
puts "ascii=#{SpinSanitize.label("ruby")}"
puts "trimmed=#{SpinSanitize.label("  spinel  ")}"
puts "unicode=#{SpinSanitize.label("ルビー ruby")}"
puts "tags=#{SpinSanitize.join_tags(["ruby", "", "  ", "ルビー", nil, "native"])}"
puts "empty_tags=#{SpinSanitize.join_tags([])}"

begin
  SpinSanitize.label("   ")
  puts "blank_error=missed"
rescue ArgumentError => e
  puts "blank_error=#{e.message}"
end

begin
  SpinSanitize.label(nil)
  puts "nil_error=missed"
rescue ArgumentError => e
  puts "nil_error=#{e.message}"
end
