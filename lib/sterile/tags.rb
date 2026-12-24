# encoding: UTF-8
require "nokogiri"


module Sterile

  class << self

    # Remove HTML/XML tags from text. Also strips out comments, PHP and ERB style tags.
    # CDATA is considered text unless :keep_cdata => false is specified.
    # Text in separate blocks, or on either side of a <br>, stays separated by a
    # space if there is no whitespace there already.
    # Redundant whitespace will be removed unless :keep_whitespace => true is specified.
    #
    # This is not an HTML sanitizer: malformed markup can survive, so escape the
    # result before inserting it into HTML.
    #
    def strip_tags(string, options = {})
      options = {
        :keep_whitespace => false,
        :keep_cdata      => true
      }.merge!(options)

      string = to_utf8(string)

      # Stripping one thing can put another together, as in <<b>i>. The limit
      # keeps hostile input from taking quadratic time.
      5.times do
        stripped = strip_tags_once(string, options[:keep_cdata])
        break if stripped == string
        string = stripped
      end

      options[:keep_whitespace] ? string : trim_whitespace(string)
    end


    # Similar to +gsub+, except it works in between HTML/XML tags and
    # yields text to a block. Text will be replaced by what the block
    # returns.
    # Warning: does not work in some degenerate cases.
    #
    def gsub_tags(string, &block)
      raise "No block given" unless block_given?

      fragment = Nokogiri::HTML::DocumentFragment.parse to_utf8(string)
      fragment.traverse do |node|
        node.content = yield(node.content) if node.text?
      end
      fragment_to_html(fragment)
    end


    # Iterates over all text in between HTML/XML tags and yields
    # it to a block.
    # Warning: does not work in some degenerate cases.
    #
    def scan_tags(string, &block)
      raise "No block given" unless block_given?

      fragment = Nokogiri::HTML::DocumentFragment.parse to_utf8(string)
      fragment.traverse do |node|
        yield(node.content) if node.text?
      end
      nil
    end


    private

    HTML_NAME = /[\w:-]+/
    HTML_DATA = /(?:[A-Za-z0-9]+|'[^']*?'|"[^"]*?")/
    HTML_ATTR = /#{HTML_NAME}(?:\s*=\s*#{HTML_DATA})?/
    HTML_TAG  = /<\/?#{HTML_NAME}(?:\s+#{HTML_ATTR}(?:\s+#{HTML_ATTR})*)?\s*\/?>/i
    HTML_BLOCK_TAG = /\A<\/?(?:#{HTML_BLOCK_TAGS.join('|')})(?![\w:-])/i
    BLOCK_BOUNDARY = "\x1D" # Marks where a block tag was. It's a control character no text should have.
    private_constant :HTML_NAME, :HTML_DATA, :HTML_ATTR, :HTML_TAG, :HTML_BLOCK_TAG, :BLOCK_BOUNDARY

    # Every pattern here that looks for a terminator also matches through to the
    # end without one, and then the text is kept. Otherwise it would be scanned
    # again from every opening, which would be quadratic.
    #
    def strip_tags_once(string, keep_cdata)
      # ERB
      string = string.gsub(/<%(?>(?:[^%]+|%(?!>))*)(?:%>|\z)/) do |match|
        match.end_with?('%>') ? '' : match
      end

      # PHP and XML declarations
      string = string.gsub(/<\?(?>(?:[^?]+|\?(?!>))*)(?:\?>|\z)/) do |match|
        match.end_with?('?>') ? '' : strip_each_closed(match, /<\?[^>]*>/)
      end

      # Comments
      string = string.gsub(/<!--(?:-?>|(?>(?:[^-]+|-(?!->))*)(?:(-->)|\z))/) do |match|
        $1 || match.length < 7 && match.end_with?('>') ? '' : match
      end

      string = string.gsub(/<!\[CDATA\[(?>((?:[^\]]+|\](?!\]>))*))(\]\]>|\z)/i) do |match|
        next match if $2.empty?
        keep_cdata ? $1 : ''
      end

      # DOCTYPE and the like, and <![if ...]> outside of a comment
      string = string.gsub(/<!(?:[a-z]|\[(?:end)?if\b)[^>]*(?:>|\z)/i) do |match|
        match.end_with?('>') ? '' : match
      end

      string = string.gsub(HTML_TAG) { |tag| tag_replacement(tag) }

      # Any remaining tags, whatever their attributes look like. A quoted value
      # may contain ">". If that means the tag never closes, disregard quotes.
      string = string.gsub(/<\/?[a-z](?>(?:=\s*"[^"]*"|=\s*'[^']*'|[^>])*)(?:>|\z)/i) do |match|
        next tag_replacement(match) if match.end_with?('>')
        strip_each_closed(match, /<\/?[a-z][^>]*>/i) { |tag| tag_replacement(tag) }
      end

      separate_blocks(string)
    end


    def tag_replacement(tag)
      tag =~ HTML_BLOCK_TAG ? BLOCK_BOUNDARY : ''
    end


    # Turn block boundaries into a space, unless there's whitespace already or
    # no text on one side.
    #
    def separate_blocks(string)
      return string unless string.include?(BLOCK_BOUNDARY)
      string.gsub(/(\A)?[\s#{BLOCK_BOUNDARY}]+(\z)?/) do |match|
        next match unless match.include?(BLOCK_BOUNDARY)
        whitespace = match.delete(BLOCK_BOUNDARY)
        whitespace.empty? && !$1 && !$2 ? ' ' : whitespace
      end
    end


    # Remove every match of a pattern that ends in ">", or replace it with what
    # the block returns, looking no further than the last ">" there is.
    #
    def strip_each_closed(string, pattern)
      string.sub(/\A.*>/m) do |closed|
        closed.gsub(pattern) { |match| block_given? ? yield(match) : '' }
      end
    end


    # Serialize without adding any line breaks.
    #
    def fragment_to_html(fragment)
      options = Nokogiri::XML::Node::SaveOptions
      fragment.to_html(:save_with => options::DEFAULT_HTML & ~options::FORMAT)
    end

  end # class << self

end # module Sterile

