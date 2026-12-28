# frozen_string_literal: true

# Compared byte for byte between CRuby and the native program, and with spin_sanitize_test.rb.expected.
require_relative "../lib/spin_sanitize"

puts "version=#{SpinSanitize::VERSION}"

CHAT = SpinSanitize::Policy.new(tags: %w[a b p mention], attributes: %w[class title], only: { "a" => %w[href], "mention" => %w[sgid] },
  rel: "nofollow noopener noreferrer")

SAMPLES = [
  "plain & simple, 1 < 2",
  "<p class=\"x\" id=\"y\">Hi <strong>ルビー</strong><br>bye</p>",
  "<script>alert(1)</script>after",
  "<ScRiPt src=//evil.example>x</sCrIpT >after",
  "<style>p{}</style><iframe src=\"https://a.example\">in</iframe><object><p>in</p></object>after",
  "<svg><a xlink:href=\"javascript:alert(1)\"><text>x</text></a></svg><math><mtext>x</mtext></math>after",
  "<svg></p><style><a id=\"</style><img src=1 onerror=alert(1)>\">",
  "<math><mtext><table><mglyph><style><!--</style><img title=\"--&gt;&lt;img src=1 onerror=alert(1)&gt;\">",
  "<form><math><mtext></form><form><mglyph><style></math><img src onerror=alert(1)>",
  "<textarea><img src=x onerror=alert(1)></textarea><title><b>t</b></title><xmp><script>x</script></xmp>",
  "<noembed><img src=x onerror=alert(1)></noembed><noframes><script>x</script></noframes>",
  "<template><script>alert(1)</script></template>after",
  "a<!-- <img src=x onerror=alert(1)> -->b<?php echo 1 ?>c<![CDATA[<script>]]>d<!doctype html>",
  "<img src=\"x.png\" onerror=\"alert(1)\" alt=\"A &quot;b&quot;\"><img src=\"/a.png\" style=\"position:fixed\" width=\"3\">",
  "<custom onclick=\"x\">kept <b onmouseover=x>bold</b></custom>",
  "<a><custom><custom><script>x</script><i>deep</i></custom></custom></a>",
  "<b><p>crossed</b> tags</p>",
  "<plaintext><b>x</b>",
  ""
].freeze

LINKS = [
  "https://a.example/?a=1&b=2", "HTTP://a.example", " https://a.example", "mailto:a@example.com", "/path", "#part",
  "//evil.example", "/\\evil.example", "javascript:alert(1)", "JaVaScRiPt:alert(1)", "java\nscript:alert(1)", "\u0001javascript:alert(1)",
  "&#106;avascript:alert(1)", "javascript&colon;alert(1)", "data:text/html,x", "vbscript:x", "file:///etc/passwd", "page.html", ""
].freeze

# A cleaned text must read back as itself, with nothing left to clean.
def show(name, policy, html)
  safe = policy.sanitize(html)
  puts "#{name} #{safe.inspect}#{" CHANGED WHEN CLEANED AGAIN" unless policy.sanitize(safe) == safe}"
end

SAMPLES.each_with_index do |html, index|
  show("default #{index}", SpinSanitize::DEFAULT, html)
  show("chat    #{index}", CHAT, html)
end
LINKS.each { |link| show("link", CHAT, "<a href=\"#{link}\">x</a>") }
show("mention", CHAT, "<mention sgid=\"1\" class=\"x\" href=\"/x\">Ada</mention><b sgid=\"1\" title=\"t\">x</b><a rel=\"opener\" title=\"t\">y</a>")

# Writers differ on "<" inside a quoted attribute, which browsers read the same: compare what they read.
def tree(html)
  names = []
  Nokogiri::HTML5.fragment(html).children.each { |child| child.traverse { |node| names << "#{node.name} #{node["title"].inspect}" } }
  names.join(", ")
end
puts "attribute=#{tree(CHAT.sanitize("<noscript><p title=\"</noscript><img src=x onerror=alert(1)>\"></noscript>"))}"

puts "nil=#{SpinSanitize.sanitize(nil).inspect}"
puts "bytes=#{SpinSanitize.sanitize("a\xFFb<script>".b).inspect}"
original = "<i>same</i>"
SpinSanitize.sanitize(original)
puts "original=#{original.inspect} #{original.encoding}"

fragment = Nokogiri::HTML5.fragment("<p>Hi <script>x</script><b>you</b></p>")
puts "text=#{CHAT.clean(fragment).text.inspect}"

def refusal
  yield
  "missed"
rescue ArgumentError => e
  e.message
end

puts "script=#{refusal { SpinSanitize::Policy.new(tags: %w[p SCRIPT], attributes: []) }}"
puts "noscript=#{refusal { SpinSanitize::Policy.new(tags: %w[noscript], attributes: []) }}"
puts "onclick=#{refusal { SpinSanitize::Policy.new(tags: %w[p], attributes: %w[class onClick]) }}"
puts "style=#{refusal { SpinSanitize::Policy.new(tags: %w[p], attributes: [], only: { "p" => %w[style] }) }}"
puts "deep=#{refusal { SpinSanitize.sanitize("<div>" * 5000) }}"
