# encoding: UTF-8

module Sterile

  class << self

    # Trim whitespace from start and end of string and remove any redundant
    # whitespace in between.
    #
    #   " Hello  world! ".trim_whitespace # => "Hello world!"
    #
    def trim_whitespace(string)
      to_utf8(string).gsub(/\s+/, " ").strip
    end


    # Strip out any HTML/XML tags and transliterate to ASCII.
    #
    # Tags are stripped first, since characters such as « and ‹ transliterate to
    # "<<" and "<", and the text after them would be taken for a tag. This does
    # mean the result can contain what looks like a tag, so escape it before
    # inserting it into HTML.
    #
    #   "<b>nåsty</b>".sterilize # => "nasty"
    #
    def sterilize(string)
      trim_whitespace(transliterate(strip_tags(string)))
    end


    # Transliterate to ASCII, downcase and format for URL permalink/slug
    # by stripping out all non-alphanumeric characters and replacing spaces
    # with a delimiter (defaults to '-'). HTML tags are stripped and entities
    # are decoded first.
    #
    #   "Hello World!".sluggerize # => "hello-world"
    #
    def sluggerize(string, options = {})
      options = {
        :delimiter => "-"
      }.merge!(options)

      text = transliterate(decode_entities(sterilize(string)))
      slug = text.gsub(/\s+/, "-").gsub(/[^a-zA-Z0-9\-]/, "").squeeze("-")
      slug.gsub(/\A-|-\z/, "").gsub("-") { options[:delimiter] }.downcase
    end
    alias_method :to_slug, :sluggerize


    private

    # A UTF-8 copy of a string, with anything invalid replaced by U+FFFD. Bytes
    # with no particular encoding are taken to be UTF-8.
    #
    def to_utf8(string)
      return string unless string.is_a?(String)
      string = string.dup.force_encoding(Encoding::UTF_8) if string.encoding == Encoding::BINARY
      string.encode(Encoding::UTF_8, :invalid => :replace, :undef => :replace).scrub
    end

  end # class << self

end # module Sterile
