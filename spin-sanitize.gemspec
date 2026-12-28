# frozen_string_literal: true

require_relative "lib/spin_sanitize/version"

Gem::Specification.new do |spec|
  spec.name = "spin-sanitize"
  spec.version = SpinSanitize::VERSION
  spec.authors = ["SpinSanitize contributors"]
  spec.summary = "Make HTML from users safe to show, on CRuby and Spinel native binaries"
  spec.description = "Keeps only the tags, attributes and links you allow, with Rails' lists as the default. " \
                     "Runs on CRuby and compiles natively with Spinel."
  spec.license = "MIT"
  spec.homepage = "https://github.com/rubyspins/spin-sanitize"
  spec.metadata = {
    "changelog_uri" => "https://github.com/rubyspins/spin-sanitize/blob/main/CHANGELOG.md",
    "source_code_uri" => "https://github.com/rubyspins/spin-sanitize",
"rubygems_mfa_required" => "true"
  }
  spec.required_ruby_version = ">= 3.3"

  spec.files = [
    "CHANGELOG.md",
    "LICENSE",
    "README.md",
    "spin.toml",
    "spin-sanitize.rb",
    "spin_sanitize.rb",
    *Dir.glob("lib/**/*.rb", base: __dir__).sort,
    *Dir.glob("sig/**/*.rbs", base: __dir__).sort
  ].uniq
  spec.require_paths = ["lib"]
  spec.add_dependency "nokogiri", "~> 1.19"
  # rbs -I sig validate checks the signatures in sig/ (bin/verify runs it).
  spec.add_development_dependency "rbs", ">= 3.4", "< 5"
end
