# frozen_string_literal: true

require_relative "spin_sanitize/version"
require_relative "spin_sanitize/policy"

# Makes HTML that someone else wrote safe to show, on CRuby and Spinel.
module SpinSanitize
  # What Rails' sanitize helper allows.
  TAGS = %w[a abbr acronym address b big blockquote br cite code dd del dfn div dl dt em h1 h2 h3 h4 h5 h6 hr i img ins
            kbd li mark ol p pre samp small span strong sub sup time tt ul var].freeze
  ATTRIBUTES = %w[abbr alt cite class datetime height href lang name src title width xml:lang].freeze

  DEFAULT = Policy.new(tags: TAGS, attributes: ATTRIBUTES)

  # html with only the default policy's tags and attributes.
  def self.sanitize(html) = DEFAULT.sanitize(html)
end
