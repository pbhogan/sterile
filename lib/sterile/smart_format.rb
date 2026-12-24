# encoding: UTF-8

module Sterile

  class << self

    # Format text with proper "curly" quotes, m-dashes, copyright, trademark, etc.
    #
    #   %q{"He said, 'Away with you, Drake!'"}.smart_format # => “He said, ‘Away with you, Drake!’”
    #
    def smart_format(string)
      string = to_utf8(string.to_s)
      smart_format_rules.each do |rule|
        string.gsub! rule[0], rule[1]
      end
      string
    end


    # Like +smart_format+, but works with HTML/XML (somewhat). Quotes and
    # apostrophes are formatted by the text on either side of them, across
    # inline tags ("<em>Bible</em>'s"), starting over in each block and
    # after a line break. Text in <pre> and <code> is left alone.
    #
    def smart_format_tags(string)
      fragment = Nokogiri::HTML::DocumentFragment.parse to_utf8(string)
      smart_format_text_runs(fragment).each do |run|
        move_space_before_quotes run
        texts = run.map { |node, _| node.content }
        before = nil
        run.each_with_index do |(node, code), index|
          after = texts[(index + 1)..-1].find { |text| !text.empty? }
          node.content = smart_format_in_context(texts[index], before, after) unless code
          before = "#{before}#{texts[index]}"[/.{1,8}\z/m] # Enough to tell which way a quote faces.
        end
      end
      encode_entities_in_html(fragment_to_html(fragment))
    end


    private

    # Elements that start a new stretch of text. Text in any other element,
    # known or not, reads on from the text before it.
    HTML_BLOCK_TAGS = %w[
      address article aside blockquote body br caption center dd details dialog dir div dl dt fieldset
      figcaption figure footer form h1 h2 h3 h4 h5 h6 header hgroup hr html li main menu nav ol p pre
      section summary table tbody td tfoot th thead title tr ul
    ].freeze

    # Elements with text that isn't prose. It's left alone, but the text around it
    # still reads on from it.
    HTML_CODE_TAGS = %w[code pre].freeze

    # Stands in for neighboring text no rule should treat as a space, a letter
    # or punctuation (a word joiner).
    SMART_FORMAT_NEUTRAL = "\u2060".freeze


    # Text nodes in document order, grouped into runs that read as continuous
    # text: a run ends at a block element or a line break. Each node comes with
    # whether it's in a code element.
    #
    def smart_format_text_runs(node, runs = [[]], code = false)
      code ||= HTML_CODE_TAGS.include?(node.name)
      node.children.each do |child|
        if child.text?
          runs.last << [child, code]
        elsif child.element? && HTML_BLOCK_TAGS.include?(child.name)
          runs << []
          smart_format_text_runs child, runs, code
          runs << []
        elsif child.element?
          smart_format_text_runs child, runs, code
        end
      end
      runs
    end


    # Move a space at the end of an element to after it if a quote comes next, as
    # in "<em>Dan. </em>'And then'".
    #
    def move_space_before_quotes(run)
      run.each_cons(2) do |(node, node_code), (following, following_code)|
        next if node_code || following_code
        next unless node.content =~ /\s\z/ && following.content =~ /\A["'][a-zA-Z]/
        next unless node.next_sibling.nil? && node.parent.next_sibling == following
        node.content = node.content.rstrip
        following.content = " #{following.content}"
      end
    end


    # Smart format text that sits between two other pieces of text. One
    # character stands in for each neighbor while the rules run.
    #
    def smart_format_in_context(text, before, after)
      head = smart_format_stand_in_before(before, text)
      tail = smart_format_stand_in_after(after, text)
      formatted = smart_format("#{head}#{text}#{tail}")
      if formatted.start_with?(head) && formatted.end_with?(tail) && formatted.length >= head.length + tail.length
        formatted[head.length, formatted.length - head.length - tail.length]
      else
        smart_format(text)
      end
    end


    # What +before+ looks like to the quotes at the start of +text+.
    #
    def smart_format_stand_in_before(before, text)
      case before
      when nil then ""
      when /(?:--|[—–])\z/ then "—"
      when /[\p{Z}\s]\z/ then " "
      when /(?:\A|[\p{Z}\s(\[{—–-])["'“‘]+\z/ then "[" # Opening quotes.
      when /"\z/ # A closing quote. Another may open right after it, but not in "expert"'s.
        text =~ /\A["']\p{L}/ && text !~ /\A'(?:s|t|d|ll|re|ve)\b/i ? "[" : SMART_FORMAT_NEUTRAL
      when /[(\[{“]\z/ then "["
      when /[\p{L}\p{N}]\z/ then before[-1]
      else SMART_FORMAT_NEUTRAL
      end
    end


    # What +after+ looks like to the quotes at the end of +text+.
    #
    def smart_format_stand_in_after(after, text)
      # A digit after a closing quote is a footnote or the like, not a year.
      return SMART_FORMAT_NEUTRAL if after =~ /\A\p{N}/ && text =~ /[\p{L}\p{N}.,!?…]["'”’]+\z/

      case after
      when nil then ""
      when /\A[\p{Z}\s]/ then " "
      when /\A\p{L}/ then "a" # Any letter will do, but "s" would end the "'s" rule.
      when /\A[\p{N}:;]/ then after[0]
      when /\A(?:[,!?)\]}]|\.(?![\p{Z}\s]?\.))/ then ","
      else SMART_FORMAT_NEUTRAL
      end
    end


    # Lazy load smart formatting rules
    #
    def smart_format_rules
      @smart_format_rules ||= begin
        require "sterile/data/smart_format_rules"
        Data.smart_format_rules
      end
    end

  end # class << self

end # module Sterile

