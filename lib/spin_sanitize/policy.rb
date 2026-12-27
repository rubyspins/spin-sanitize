# frozen_string_literal: true

require "nokogiri"

module SpinSanitize
  # Which tags and attributes stay. Make one per kind of text and keep it in a constant.
  class Policy
    # Removed with everything in them. The text of any other tag that isn't allowed stays.
    DROP = %w[script style iframe object embed svg math template].freeze

    # Browsers read what is in these as something other than HTML, so a cleaned tree could come back as another one.
    RAW = %w[noembed noframes noscript plaintext textarea title xmp].freeze

    # Kept only with a safe address.
    LINKS = %w[action background cite data formaction href longdesc poster src].freeze
    SAFE_LINK = %r{\A(?:https?://|mailto:|/(?![/\\])|#)}i

    # Hold code, styles or several addresses, which this doesn't check. So do all that start with "on".
    UNSAFE = %w[ping srcdoc srcset style].freeze

    # tags:: the tags to keep.
    # attributes:: the attributes to keep on any of them.
    # only:: {tag => attributes} for tags with a list of their own, used instead of attributes.
    # rel:: set as every link's rel, such as "nofollow noopener noreferrer".
    def initialize(tags:, attributes:, only: {}, rel: "")
      @tags = tags.map { |tag| tag.to_s.downcase }
      @attributes = Policy.checked(attributes)
      @only = {}
      only.each { |tag, names| @only[tag.to_s.downcase] = Policy.checked(names) }
      @rel = rel.to_s
      refused = @tags.find { |tag| DROP.include?(tag) || RAW.include?(tag) }
      raise ArgumentError, "<#{refused}> can't be made safe" if refused
    end

    def self.checked(names)
      list = names.map { |name| name.to_s.downcase }
      refused = list.find { |name| name.start_with?("on") || UNSAFE.include?(name) }
      raise ArgumentError, "The attribute #{refused} can't be made safe" if refused

      list
    end

    # html as a safe string. Bytes that aren't UTF-8 become "\uFFFD".
    def sanitize(html)
      text = html.to_s.dup.force_encoding(Encoding::UTF_8)
      text = text.scrub("\uFFFD") unless text.valid_encoding?
      return "" if text.empty?

      clean(Nokogiri::HTML5.fragment(text)).to_html
    end

    # Cleans a Nokogiri::HTML5 fragment in place, for an app that goes on to read or change it.
    def clean(fragment)
      nodes = []
      fragment.children.each { |child| child.traverse { |node| nodes << node unless node.text? } }
      nodes.each { |node| node.element? ? clean_element(node) : node.remove }
      fragment
    end

    private

    def clean_element(node)
      tag = node.name
      return node.remove if DROP.include?(tag)
      return node.replace(node.children) unless @tags.include?(tag)

      allowed = @only.fetch(tag, @attributes)
      node.attribute_nodes.each { |attribute| node.remove_attribute(attribute.name) unless keep?(allowed, attribute) }
      node["rel"] = @rel if tag == "a" && !@rel.empty?
    end

    def keep?(allowed, attribute)
      name = attribute.name
      allowed.include?(name) && (!LINKS.include?(name) || attribute.value.to_s.strip.match?(SAFE_LINK))
    end
  end
end
