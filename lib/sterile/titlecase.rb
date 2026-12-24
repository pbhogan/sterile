# encoding: UTF-8

module Sterile

  class << self

    # Format text appropriately for titles. This method is much smarter
    # than ActiveSupport's +titlecase+. The algorithm is based on work done
    # by John Gruber et al (http://daringfireball.net/2008/08/title_case_update)
    #
    def titlecase(string)

      lsquo = [8216].pack("U")
      rsquo = [8217].pack("U")
      ldquo = [8220].pack("U")
      rdquo = [8221].pack("U")
      ndash = [8211].pack("U")

      string = trim_whitespace(string)
      string.downcase! unless string =~ /[[:lower:]]/

      small_words = %w{ a an and as at(?!&t) but by en for if in nor of on or the to v[.]? via vs[.]? }.join("|")
      entity = /&(?:\#\w+|[[:alpha:]][[:alnum:]]+);/
      apos = / (?: ['#{rsquo}] [[:lower:]]* )? /xu

      string.gsub!(
        /
          (?<entity> #{entity} )
          |
          \b
          (?<open> [_\*]*+ )
          (?:
            # The length limit keeps long chains of dashes from taking quadratic time.
            (?<url> [-\+\w]{1,255} [@.\:\/] [-\w@.\:\/]+ #{apos} )      # URL, domain, or email
            |
            (?<small> (?i: #{small_words} ) #{apos} )               # or small word, case-insensitive
            |
            (?<word> [[:alpha:]] [[:lower:]'#{rsquo}()\[\]{}]* #{apos} )  # or word without internal caps
            |
            (?<other> [[:alpha:]] [[:alpha:]'#{rsquo}()\[\]{}]* #{apos} )  # or some other word
          )
          (?<close> [_\*]*)
          \b
        /xu
      ) do |match|
        m = Regexp.last_match
        next match if m[:entity]
        text = m[:url] || (m[:small] && m[:small].downcase) || (m[:word] && m[:word].capitalize) || m[:other]
        "#{m[:open]}#{text}#{m[:close]}"
      end

      string.gsub!(
        /
          #{entity}
          |
          (
            \A [[:punct:]]*     # start of title
            | [:.;?!][ ]+       # or of subsentence
            | [ ]['"#{ldquo}#{lsquo}(\[][ ]*  # or of inserted subphrase
          )
          ( #{small_words} )    # followed by a small-word
          \b
        /xiu
      ) do |match|
        next match unless $2
        $1 + $2.downcase.capitalize
      end

      string.gsub!(
        /
          \b (?<!&)
          ( #{small_words} )    # small-word
          (?=
            [[:punct:]]* \Z     # at the end of the title
            |
            ['"#{rsquo}#{rdquo})\]] [ ]       # or of an inserted subphrase
          )
        /xu
      ) do
        $1.downcase.capitalize
      end

      string.gsub!(
        /
          (
            \b
            [[:alpha:]]         # single first letter
            [\-#{ndash}]               # followed by a dash
          )
          ( [[:alpha:]] )       # followed by a letter
        /xu
      ) do
        $1 + $2.downcase
      end

      string.gsub!(/\bq&a(?=s?\b)/i, 'Q&A')

      string
    end
    alias_method :titleize, :titlecase

  end # class << self

end # module Sterile

