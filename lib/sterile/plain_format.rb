# encoding: UTF-8

module Sterile

  class << self

    # The reverse of +smart_format+, more or less. Turns "curly" quotes, dashes,
    # ellipses, copyright, trademark, etc. into plain ASCII. Works on characters
    # and HTML entities alike, and any other character that isn't ASCII comes
    # back as an HTML entity.
    #
    #   "“Wait—”".plain_format # => "\"Wait--\""
    #
    def plain_format(string)
      string = encode_entities(string)
      plain_format_rules.each do |rule|
        string.gsub! rule[0], rule[1]
      end
      string
    end


    # Like +plain_format+, but works with HTML/XML (somewhat).
    #
    def plain_format_tags(string)
      html = gsub_tags(string) do |text|
        # Escape ampersands so text that spells out an entity stays as it is.
        decode_entities(plain_format(text.gsub("&", "&amp;")))
      end
      encode_entities_in_html(html)
    end


    private

    # Lazy load plain formatting rules
    #
    def plain_format_rules
      @plain_format_rules ||= begin
        require "sterile/data/plain_format_rules"
        Data.plain_format_rules
      end
    end

  end # class << self

end # module Sterile

