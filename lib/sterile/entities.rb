# encoding: UTF-8

module Sterile

  class << self

    # Turn Unicode characters into their HTML equivalents.
    # If a valid HTML entity is not possible, it will create a numeric entity.
    #
    #   %q{“Economy Hits Bottom,” ran the headline}.encode_entities # => &ldquo;Economy Hits Bottom,&rdquo; ran the headline
    #
    def encode_entities(string)
      transmogrify(string) do |mapping, codepoint|
        if (32..126).include?(codepoint) || (9..13).include?(codepoint)
          codepoint.chr
        else
          "&" + (mapping[2] || "#" + codepoint.to_s) + ";"
        end
      end
    end


    # The reverse of +encode_entities+. Turns HTML or numeric entities into
    # their Unicode counterparts. Anything that isn't a valid entity is left alone.
    #
    def decode_entities(string)
      string.gsub(/&(?:#[xX]([0-9a-fA-F]{1,7})|#(\d{1,7})|([a-zA-Z0-9]+));/) do |entity|
        codepoint = $1 ? $1.to_i(16) : $2 ? $2.to_i : html_entities_data[$3]
        valid = codepoint && codepoint.between?(1, 0x10FFFF) && !codepoint.between?(0xD800, 0xDFFF)
        valid ? [codepoint].pack("U") : entity
      end
    end


    private

    # Encode entities in serialized HTML, except where they would not be decoded
    # again: in comments, scripts and styles.
    #
    def encode_entities_in_html(html)
      result = +""
      position = 0
      html.scan(/<!--.*?-->|<(script|style)\b.*?<\/\1\s*>/mi) do
        match = Regexp.last_match
        result << encode_entities(html[position...match.begin(0)]) << match[0]
        position = match.end(0)
      end
      result << encode_entities(html[position..-1])
    end


    # Lazy load html entities
    #
    def html_entities_data
      @html_entities_data ||= begin
        require "sterile/data/html_entities_data"
        Data.html_entities_data
      end
    end

  end # class << self

end # module Sterile

