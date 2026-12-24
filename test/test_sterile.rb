require "test_helper"

class TestSterile < Minitest::Test

  def test_decode_entities
    assert_equal "“Hey” you", Sterile.decode_entities("&ldquo;Hey&rdquo; you")

    # try all variants
    assert_equal "°", Sterile.decode_entities("&deg;")
    assert_equal "°", Sterile.decode_entities("&#176;")
    assert_equal "°", Sterile.decode_entities("&#000176;")
    assert_equal "°", Sterile.decode_entities("&#x000b0;")
    assert_equal "°", Sterile.decode_entities("&#x000B0;")
  end

  def test_encode_entities
    assert_equal "&ldquo;Hey&rdquo; you", Sterile.encode_entities("“Hey” you")
  end

  def test_gsub_tags
    assert_equal "A<i>B</i>C", Sterile.gsub_tags("a<i>b</i>c", &:upcase)
  end

  def test_plain_format
    s = "&#169; &copy; &#8482; &trade;"
    assert_equal "(c) (c) (tm) (tm)", Sterile.plain_format(s)
  end

  def test_plain_format_tags
    s = '<i x="&copy;">&copy;</i>'
    assert_equal '<i x="&copy;">(c)</i>', Sterile.plain_format_tags(s)
  end

  def test_scan_tags
    text = []
    Sterile.scan_tags("a<i>b</i>c") { |i| text << i }
    assert_equal %w[a b c], text
  end

  def test_sluggerize
    assert_equal "hello-world", Sterile.sluggerize("Hello world!")
  end

  def test_smart_format
    s = "\"He said, 'Away, Drake!'\""
    assert_equal "“He said, ‘Away, Drake!’”", Sterile.smart_format(s)
  end

  def test_smart_format_times
    assert_equal "1×1", Sterile.smart_format("1x1")
    assert_equal "0×1", Sterile.smart_format("0x1")
    assert_equal "1×0", Sterile.smart_format("1x0")
    assert_equal "12×21", Sterile.smart_format("12x21")
    assert_equal "01x1", Sterile.smart_format("01x1")
    assert_equal "1x01", Sterile.smart_format("1x01")
  end

  def test_smart_format_quote_after_dash
    assert_equal "then—“go” and then—‘go’", Sterile.smart_format(%q{then—"go" and then—'go'})
    assert_equal "word—“go” and word—‘go’", Sterile.smart_format(%q{word--"go" and word--'go'})
    assert_equal "1914–“go”", Sterile.smart_format(%q{1914–"go"})
    assert_equal "composition—“… Because", Sterile.smart_format(%q{composition--"... Because})
    assert_equal "composition—“. . . Because", Sterile.smart_format(%q{composition--". . . Because})
    assert_equal "rock—’90s style", Sterile.smart_format(%q{rock--'90s style})
  end

  def test_smart_format_closing_quote_after_dash
    assert_equal "“Hello—” he said", Sterile.smart_format(%q{"Hello--" he said})
    assert_equal "“Wait—”, he said. “No—”.", Sterile.smart_format(%q{"Wait--", he said. "No--".})
    assert_equal "“I can’t—”", Sterile.smart_format(%q{"I can't--"})
    assert_equal "‘Why—’ he said", Sterile.smart_format(%q{'Why--' he said})
    assert_equal "“Soda—” and “Movie—”—or", Sterile.smart_format(%q{"Soda--" and "Movie--"--or})
  end

  def test_smart_format_capitalized_elisions
    assert_equal "’Tis so. ’Twas so. ’Twill be. ’Twere so. ’Tain’t so.", Sterile.smart_format("'Tis so. 'Twas so. 'Twill be. 'Twere so. 'Tain't so.")
    assert_equal "“’Tis the season,” ’tis said", Sterile.smart_format(%q{"'Tis the season," 'tis said})
    assert_equal "‘Tissue’ and ‘Twist’", Sterile.smart_format("'Tissue' and 'Twist'")
  end

  def test_smart_format_quotes_after_non_breaking_space
    assert_equal "word “quote” and ‘quote’", Sterile.smart_format("word \"quote\" and 'quote'")
    assert_equal "word&nbsp;“quote” and&nbsp;‘quote’", Sterile.smart_format(%q{word&nbsp;"quote" and&nbsp;'quote'})
    assert_equal "“quote” word and ‘quote’ word", Sterile.smart_format("\"quote\" word and 'quote' word")
    assert_equal "“quote”&nbsp;word and ‘quote’&nbsp;word", Sterile.smart_format(%q{"quote"&nbsp;word and 'quote'&nbsp;word})
    assert_equal "said ” and", Sterile.smart_format("said \" and")
  end

  def test_smart_format_tags_quotes_after_non_breaking_space
    assert_equal "word&nbsp;&ldquo;quote&rdquo;&nbsp;and&nbsp;&lsquo;quote&rsquo;", Sterile.smart_format_tags(%q{word&nbsp;"quote"&nbsp;and&nbsp;'quote'})
    assert_equal "<em>word&nbsp;</em>&ldquo;quote&rdquo;", Sterile.smart_format_tags(%q{<em>word&nbsp;</em>"quote"})
  end

  def test_smart_format_afrikaans_article
    assert_equal "Dit was ’n besef—’n waarheid. ’n Man", Sterile.smart_format("Dit was 'n besef--'n waarheid. 'n Man")
    assert_equal "the letter ‘n’ and ‘no’", Sterile.smart_format("the letter 'n' and 'no'")
  end

  def test_smart_format_leaves_three_hyphens
    assert_equal "Go to h---, he said", Sterile.smart_format("Go to h---, he said")
    assert_equal "one—two", Sterile.smart_format("one--two")
    assert_equal "——", Sterile.smart_format("----")
    assert_equal "——-", Sterile.smart_format("-----")
    assert_equal "———", Sterile.smart_format("------")
  end

  def test_smart_format_tags_quotes_around_tags
    assert_equal "&ldquo;<em>Word</em>&rdquo; and &lsquo;<em>Word</em>&rsquo;", Sterile.smart_format_tags(%q{"<em>Word</em>" and '<em>Word</em>'})
    assert_equal "<em>&ldquo;Word&rdquo;</em> and <em>&lsquo;Word&rsquo;</em>", Sterile.smart_format_tags(%q{<em>"Word"</em> and <em>'Word'</em>})
    assert_equal "He said, &ldquo;<em>Go</em>.&rdquo; Then &ldquo;<em>stop</em>,&rdquo; he said.", Sterile.smart_format_tags(%q{He said, "<em>Go</em>." Then "<em>stop</em>," he said.})
    assert_equal "&ldquo;<em>A</em>&rdquo; &ldquo;<b><em>B</em></b>&rdquo; (&ldquo;<em>C</em>&rdquo;)", Sterile.smart_format_tags(%q{"<em>A</em>" "<b><em>B</em></b>" ("<em>C</em>")})
    assert_equal "<em>Dan.</em> &lsquo;And then&rsquo;", Sterile.smart_format_tags(%q{<em>Dan. </em>'And then'})
  end

  def test_smart_format_tags_apostrophe_across_tags
    assert_equal "<em>Bible</em>&rsquo;s and <em>Bibles</em>&rsquo; covers", Sterile.smart_format_tags(%q{<em>Bible</em>'s and <em>Bibles</em>' covers})
    assert_equal "Armstrong<span>&rsquo;s footsteps</span>", Sterile.smart_format_tags(%q{Armstrong<span>'s footsteps</span>})
    assert_equal "<span>GM</span><em>&rsquo;s</em> top", Sterile.smart_format_tags(%q{<span>GM</span><em>'s</em> top})
    assert_equal "don<em>&rsquo;t</em>", Sterile.smart_format_tags(%q{don<em>'t</em>})
    assert_equal "described as &lsquo;<em>standing</em>&rsquo; there", Sterile.smart_format_tags(%q{described as '<em>standing</em>' there})
    assert_equal "<em>Youth &rsquo;81</em> magazine", Sterile.smart_format_tags(%q{<em>Youth '81</em> magazine})
  end

  def test_smart_format_tags_quote_after_dash_across_tags
    assert_equal "word&mdash;&ldquo;<em>Quote</em>&rdquo;&mdash;word", Sterile.smart_format_tags(%q{word--"<em>Quote</em>"--word})
    assert_equal "<em>Doe v. Bolton&mdash;</em>&ldquo;viability&rdquo; was", Sterile.smart_format_tags(%q{<em>Doe v. Bolton--</em>"viability" was})
    assert_equal "<em>word</em>&mdash;&ldquo;quote&rdquo;", Sterile.smart_format_tags(%q{<em>word</em>—"quote"})
    assert_equal "&ldquo;<em>Wait&mdash;</em>&rdquo; he said", Sterile.smart_format_tags(%q{"<em>Wait--</em>" he said})
  end

  def test_smart_format_tags_starts_over_in_each_block
    assert_equal "<p>one</p><p>&lsquo;two&rsquo;</p>", Sterile.smart_format_tags(%q{<p>one</p><p>'two'</p>})
    assert_equal "<p>one</p>&ldquo;two&rdquo;", Sterile.smart_format_tags(%q{<p>one</p>"two"})
    assert_equal "<p>one<br>&ldquo;two&rdquo;</p>", Sterile.smart_format_tags(%q{<p>one<br>"two"</p>})
    assert_equal "<figure>one</figure>&ldquo;two&rdquo;", Sterile.smart_format_tags(%q{<figure>one</figure>"two"})
  end

  def test_smart_format_tags_reads_on_through_unknown_tags
    assert_equal "&ldquo;one<uppercase>!</uppercase>&rdquo;", Sterile.smart_format_tags(%q{"one<uppercase>!</uppercase>"})
  end

  def test_smart_format_tags_lists
    assert_equal "<ul><li>one</li><li>&ldquo;two&rdquo;</li></ul>", Sterile.smart_format_tags(%q{<ul><li>one</li><li>"two"</li></ul>})
  end

  def test_smart_format_tags_leaves_markup_alone
    assert_equal %q{<a href="a--b?x=1&amp;y=2" title="it's">it&rsquo;s &ldquo;x&rdquo;&mdash;y</a>}, Sterile.smart_format_tags(%q{<a href="a--b?x=1&amp;y=2" title="it's">it's "x"--y</a>})
    assert_equal "AT&amp;T &lt;b&gt; 2&times;4 <em>x</em>", Sterile.smart_format_tags("AT&amp;T &lt;b&gt; 2x4 <em>x</em>")
    assert_equal "wait&hellip; <em>(c) 2020</em> (<em>tm</em>)", Sterile.smart_format_tags("wait... <em>(c) 2020</em> (<em>tm</em>)").sub("&copy;", "(c)")
  end

  def test_sterilize
    assert_equal "nasty", Sterile.sterilize("<b>nåsty</b>")
  end

  def test_sterilize_keeps_text_in_guillemets
    assert_each :sterilize,
      "La prophetie de Habacuc «Au temps de la fin, elle parlera»" => "La prophetie de Habacuc <<Au temps de la fin, elle parlera>>",
      "« <b>é</b> »" => "<< e >>",
      "‹mot›"        => "<mot>",
      "《书》"         => "<<Shu >>"
    assert_equal "la-prophetie-au-temps", Sterile.sluggerize("La prophétie «Au temps»")
  end

  def test_sterilize_trims_transliterated_whitespace
    assert_equal "a b", Sterile.sterilize("\u00A0a \u00A0 b\u2003")
  end

  def test_strip_tags
    s = 'Visit <a href="http://example.com">site!</a>'
    assert_equal "Visit site!", Sterile.strip_tags(s)
  end

  def test_strip_tags_with_unquoted_attribute_values
    assert_equal "link", Sterile.strip_tags(+"<a href=http://example.com/a?b=c>link</a>")
    assert_equal "x", Sterile.strip_tags(+"<b>x</b><img src=x onerror=alert(1)>")
    assert_equal "", Sterile.strip_tags(+"<svg/onload=alert(1)>")
  end

  def test_strip_tags_with_quotes_in_attributes
    assert_equal "", Sterile.strip_tags(+'<img src="x" onerror="alert(1)">')
    assert_equal "a b", Sterile.strip_tags(+'a <img alt=">" src=x onerror=alert(1)>b')
    assert_equal "a b", Sterile.strip_tags(+"a <img alt = '>' src=x onerror=alert(1)>b")
    # A quote that doesn't open a value is just another character.
    assert_equal "a b", Sterile.strip_tags(+"a <img src=x' onerror=alert(1)>b")
    assert_equal "a b", Sterile.strip_tags(+'a <img src="x onerror=alert(1)>b')
  end

  def test_strip_tags_with_unclosed_tag
    assert_equal "a <b", Sterile.strip_tags(+"a <b")
    # The quoted value hides every ">", so the first tag never closes.
    assert_equal 'a b"', Sterile.strip_tags(+'a <i x="><img src=x onerror=alert(1)>b"')
  end

  def test_strip_tags_leaves_text_alone
    assert_equal "1 < 2 and 3 > 2", Sterile.strip_tags(+"1 < 2 and 3 > 2")
    assert_equal "I <3 you, really :>", Sterile.strip_tags(+"I <3 you, really :>")
    assert_equal "a & b", Sterile.strip_tags(+"<!-- note --><![CDATA[a & b]]>")
    assert_equal "a  b", Sterile.strip_tags(+"<i>a</i>  <a href=/b>b</a>", :keep_whitespace => true)
  end

  def test_titlecase
    s = "Q&A: 'That's what happens'"
    assert_equal "Q&A: 'That's What Happens'", Sterile.titlecase(s)
  end

  def test_transliterate
    assert_equal "yucky", Sterile.transliterate("ýůçký")
  end

  def test_trim_whitespace
    assert_equal "Hello world!", Sterile.trim_whitespace(" Hello  world! ")
  end

  def test_smart_format_nested_closing_quotes
    s = %q{"'I have loved you,' says the Lord. 'Yet you say, "In what way have You loved us?"'"}
    expected = "“‘I have loved you,’ says the Lord. ‘Yet you say, “In what way have You loved us?”’”"
    assert_equal expected, Sterile.smart_format(s.dup)
    assert_equal "<p>#{expected}</p>", Sterile.decode_entities(Sterile.smart_format_tags("<p>#{s}</p>"))
    assert_equal "“‘He said <em>“Why?”</em>’”", Sterile.decode_entities(Sterile.smart_format_tags(%q{"'He said <em>"Why?"</em>'"}))
    assert_equal "‘You say, “Why?”’", Sterile.smart_format(%q{'You say, "Why?"'})
    assert_equal "‘You say, “Why?”’ he said", Sterile.smart_format(%q{'You say, "Why?"' he said})
    assert_equal "‘You say, “Why”’, he said", Sterile.smart_format(%q{'You say, "Why"', he said})
    assert_equal "‘You say, “Why—”’", Sterile.smart_format(%q{'You say, "Why--"'})
  end

  def test_smart_format_nested_opening_quotes
    assert_equal "He said, “‘Yes’ is fine”", Sterile.smart_format(%q{He said, "'Yes' is fine"})
    assert_equal "(“‘Yes’”)", Sterile.smart_format(%q{("'Yes'")})
    assert_equal "He said “<em>‘Yes’</em>”", Sterile.decode_entities(Sterile.smart_format_tags(%q{He said "<em>'Yes'</em>"}))
  end

  def test_smart_format_double_quote_inside_opening_single_quote
    assert_equal "‘“Hi”’", Sterile.smart_format(%q{'"Hi"'})
    assert_equal "He said, ‘“Hi” is fine’", Sterile.smart_format(%q{He said, '"Hi" is fine'})
    assert_equal "“‘“Hi,” he said,’ she said”", Sterile.smart_format(%q{"'"Hi," he said,' she said"})
    assert_equal "word—‘“Hi”’", Sterile.smart_format(%q{word--'"Hi"'})
  end

  def test_smart_format_nested_opening_quotes_after_dash
    assert_equal "word—“‘Yes’”", Sterile.smart_format(%q{word--"'Yes'"})
    assert_equal "word—“’Tis” and word—“’24 was”", Sterile.smart_format(%q{word--"'Tis" and word--"'24 was"})
  end

  def test_smart_format_mixed_quotes_around_slash
    assert_equal "“one”/‘two’", Sterile.smart_format(%q{"one"/'two'})
    assert_equal "‘one’/“two”", Sterile.smart_format(%q{'one'/"two"})
    assert_equal "“War”/’24", Sterile.smart_format(%q{"War"/'24})
  end

  def test_smart_format_tags_nested_quotes_across_tags
    format = ->(s) { Sterile.decode_entities(Sterile.smart_format_tags(s)) }
    assert_equal "‘<em>“Hi”</em>’", format.(%q{'<em>"Hi"</em>'})
    assert_equal "“<b>‘<em>“Hi”</em>’</b>”", format.(%q{"<b>'<em>"Hi"</em>'</b>"})
    assert_equal "“‘<em>Hi</em>’<b>”</b>", format.(%q{"'<em>Hi</em>'<b>"</b>})
    assert_equal "‘<em>“Why?</em>”<b>’</b>", format.(%q{'<em>"Why?</em>"<b>'</b>})
  end

  def test_quote_slash_quote
    assert_equal "“one”/“two”", Sterile.smart_format('"one"/"two"')
    assert_equal "‘one’/‘two’", Sterile.smart_format("'one'/'two'")
  end

  def test_number_single_quote
    assert_equal "War in ’24", Sterile.smart_format("War in '24")
  end

  def test_number_single_quote_in_double_quotes
    assert_equal "“War in ’24”", Sterile.smart_format("\"War in '24\"")
  end

  def test_copyright_symbol
    assert_equal "© 2016 PCG", Sterile.smart_format("(c) 2016 PCG")
    assert_equal "©2016", Sterile.smart_format("(c)2016")
    assert_equal "© 2016", Sterile.smart_format("(C) 2016")
    assert_equal "Copyright © PCG", Sterile.smart_format("Copyright (c) PCG")
    assert_equal "copyright © PCG", Sterile.smart_format("copyright (C) PCG")
  end

  def test_enumerated_c_is_not_copyright
    s = "(a) a king, (b) people, within (c) a territory, with (d) laws"
    assert_equal s, Sterile.smart_format(s)
    assert_equal "(c) the third point", Sterile.smart_format("(c) the third point")
  end

  def test_registered_symbol
    assert_equal "Acme® widgets", Sterile.smart_format("Acme(r) widgets")
    assert_equal "Acme®", Sterile.smart_format("Acme(R)")
  end

  def test_enumerated_r_is_not_registered
    s = "(q) one, (r) two"
    assert_equal s, Sterile.smart_format(s)
  end

  # Pairs of input and expected output, for one method.
  def assert_each(method, cases, *args)
    cases.each { |input, expected| assert_equal expected, Sterile.send(method, input, *args), "#{method}(#{input.inspect})" }
  end

  def assert_smart_format_tags(cases)
    cases.each { |input, expected| assert_equal expected, Sterile.decode_entities(Sterile.smart_format_tags(input)), input }
  end

  def assert_fast(limit = 2)
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    yield
    assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - start, :<, limit
  end

  def test_encode_entities_keeps_every_character
    assert_each :encode_entities,
      "x ⩽ 😀 㐀 𝒳 end" => "x &#10877; &#128512; &#13312; &#119987; end",
      "한글 ∑ ← ✓"       => "&#54620;&#44544; &sum; &larr; &#10003;",
      "\u00a0\u200b"     => "&nbsp;&#8203;",
      "a\tb\r\nc"        => "a\tb\r\nc"
    assert_equal "<p>Hi &#128512; &ldquo;there&rdquo;</p>", Sterile.smart_format_tags(%q{<p>Hi 😀 "there"</p>})
  end

  def test_decode_entities_leaves_invalid_references_alone
    s = "&#xD800; &#xDFFF; &#x110000; &#9999999; &#0; &#xzz; &#xg1; &bogus; &; &#; &#x; &#65 &amp &#12345678;"
    assert_equal s, Sterile.decode_entities(s)
  end

  def test_decode_entities_decodes_once
    assert_each :decode_entities,
      "&amp;lt; &#38;lt; &#x26;#60;" => "&lt; &lt; &#60;",
      "&#X41; &#x1F600; &#128512;"   => "A 😀 😀"
  end

  def test_transliterate_edge_cases
    assert_each :transliterate,
      "a\tb\nc\r\nd"                       => "a\tb\nc\r\nd",
      "Æther Œuvre ß þ Ð ø Ł"              => "AEther OEuvre ss th D o L",
      "“quotes” ‘single’ — – … × © ® € £ ½" => %q{"quotes" 'single' -- - ... x (c) (r) EU PS 1/2},
      "e\u0301 a\u0308"                    => "e a",
      "a😀b"                               => "ab"
    assert_equal "AE B O", Sterile.transliterate("Æ ß Ø", :optical => true)
  end

  def test_methods_do_not_change_their_argument
    {
      :strip_tags => "<b>a</b> <!-- c -->", :decode_entities => "&#65;&#x42;&amp;", :titlecase => " the  end ", :smart_format => %q{"a"--b},
      :smart_format_tags => "<b>'a'</b>", :plain_format => "“a”", :plain_format_tags => "<b>“a”</b>", :encode_entities => "é",
      :transliterate => "é", :sterilize => "<b>é</b>", :sluggerize => " A b ", :trim_whitespace => " a "
    }.each do |method, input|
      copy = input.dup
      expected = Sterile.send(method, copy)
      assert_equal input, copy, method.to_s
      assert_equal expected, Sterile.send(method, input.dup.freeze), method.to_s
      bang = input.dup
      bang.send("#{method}!")
      assert_equal expected, bang, "#{method}!"
      assert_equal "", Sterile.send(method, "".freeze), method.to_s
    end
  end

  def test_string_has_no_scan_tags_bang
    refute_respond_to "a", :scan_tags!
    assert_respond_to "a", :gsub_tags!
  end

  def test_sluggerize_edge_cases
    assert_each :sluggerize,
      "a\tb\nc"                    => "a-b-c",
      "  --a b-- "                 => "a-b",
      "---"                        => "",
      "<p>a</p>\n<p>b</p>"         => "a-b",
      "Ünïcödé & Sons™ — 50% off!" => "unicode-sons-50-off",
      "it’s a dog’s life"          => "its-a-dogs-life",
      "a\u00a0b"                   => "a-b"
    assert_equal "a_b_c", Sterile.sluggerize("a b--c", :delimiter => "_")
    assert_equal "a\\0b", Sterile.sluggerize("a b", :delimiter => "\\0")
  end

  def test_sluggerize_decodes_entities
    assert_each :sluggerize,
      "It&#8217;s Time"             => "its-time",
      "Faith &amp; Works"           => "faith-works",
      "Faith&nbsp;Works"            => "faith-works",
      "<i>Caf&eacute;</i> &mdash; &ldquo;Hope&rdquo;" => "cafe-hope",
      "1 &lt; 2 &lt;b&gt;"          => "1-2-b",
      "Q&A &bogus; R&amp;D"         => "qa-bogus-rd"
  end

  def test_strip_tags_comments
    assert_each :strip_tags,
      "a <!-- one - two --> b"              => "a b",
      "a <!-- x-ray --> b <!-- y --> c"     => "a b c",
      "a <!-- <b>bold</b> -- > --> b"       => "a b",
      "a<!---->b<!--->c<!-->d"              => "abcd",
      "a <!--[if lt IE 9]><b>x</b><![endif]--> b"          => "a b",
      "a <!--[if !IE]><!--> x <!--<![endif]--> b"          => "a x b",
      "a <![if !IE]> x <![endif]> b"        => "a x b",
      "a <!-- unclosed - b"                 => "a <!-- unclosed - b"
  end

  def test_strip_tags_cdata
    cases = { "<![CDATA[a]b]]>" => "a]b", "<![CDATA[x[0] = y[1]]]>" => "x[0] = y[1]", '<![CDATA[\1 \0 \\\\]]>' => '\1 \0 \\\\', "<![cdata[x]]>" => "x" }
    assert_each :strip_tags, cases
    cases.each_key { |s| assert_equal "a b", Sterile.strip_tags("a #{s} b", :keep_cdata => false) }
    assert_equal "a <![CDATA[ b", Sterile.strip_tags("a <![CDATA[ b", :keep_cdata => false)
  end

  def test_strip_tags_php_erb_and_declarations
    assert_each :strip_tags,
      "a <?php echo $a > $b ? 'x' : 'y'; ?> b"          => "a b",
      "a <%= x > 1 ? 'y' : 'z' %> b"                    => "a b",
      "a <?= 1 ?> b <?foo> c"                           => "a b c",
      "5 <% of 10 and 7 > 3"                            => "5 <% of 10 and 7 > 3",
      %q{<?xml version="1.0"?><!DOCTYPE html><html>x</html>} => "x",
      "wow <!"                                          => "wow <!"
  end

  def test_strip_tags_reassembled_by_stripping
    assert_each :strip_tags,
      "<<<a>b>c>x"                             => "x",
      "<scr<scr<a>ipt>ipt>alert(1)"            => "ipt>alert(1)",
      "<<x@y>img src=x onerror=alert(1)>"      => "",
      "<<!-- -->?php x ?>y"                    => "y",
      "<!<![CDATA[]]>-- x -->y"                => "y"
  end

  def test_strip_tags_more_text_and_tags
    assert_each :strip_tags,
      "a <b\nclass='x'\n> c </b\n> d"          => "a c d",
      '<img alt="<b>" src=x>y'                 => "y",
      "<é> <日本> <> </> << >> <3"             => "<é> <日本> <> </> << >> <3",
      "a&lt;b&gt;c &amp; &nbsp;"               => "a&lt;b&gt;c &amp; &nbsp;",
      "<b>日本語</b> <i>émoji 😀</i>"           => "日本語 émoji 😀"
    s = "  a \n\n b\t\tc  "
    assert_equal s, Sterile.strip_tags(s, :keep_whitespace => true)
  end

  def test_hostile_input_is_fast
    ["<a ", '<a b="', "<a b='", "<a =", "<!--", "<!a", "<?php ", "<%", "<![CDATA[", "<<b>", "<"].each do |s|
      assert_fast { Sterile.strip_tags(s * 10_000) }
    end
    ["a-", "a+", "Aa-", "a--", "_", "a_", "a.", "a'", "&a"].each { |s| assert_fast { Sterile.titlecase(s * 10_000) } }
    ['"', "'", %q{"'}, "-", " '", "4x", '"a"', "&", "'a'-"].each { |s| assert_fast { Sterile.smart_format(s * 10_000) } }
    assert_fast { Sterile.smart_format_tags("#{" " * 40_000}</a>x") }
    assert_fast { Sterile.sluggerize("- " * 20_000) }
  end

  def test_smart_format_deep_nesting
    assert_each :smart_format,
      %q{"She said, 'He told me, "Go."'"}      => "“She said, ‘He told me, “Go.”’”",
      %q{"A 'B "C 'D "E" D' C" B' A"}          => "“A ‘B “C ‘D “E” D’ C” B’ A”",
      %q{"'"'deep'"'"}                         => "“‘“‘deep’”’”",
      %q{'"'"deep"'"'}                         => "‘“‘“deep”’”’",
      %q{He said, '"'Hi" x}                    => "He said, ‘“‘Hi” x",
      %q{“A 'B "C"' D”}                        => "“A ‘B “C”’ D”",
      %q{I heard 'She said "Never!"'," he said} => "I heard ‘She said “Never!”’,” he said"
  end

  def test_smart_format_nested_closing_quotes_before_anything
    %w<... … * _ / ] } ) , ; : ! ?>.each do |follower|
      assert_equal "‘A “B”’#{follower.sub("...", "…")}", Sterile.smart_format(%q{'A "B"'} + follower)
    end
    assert_each :smart_format,
      %q{"A 'B "C"'... D"}   => "“A ‘B “C”’… D”",
      %q{'A "B"'[1]}         => "‘A “B”’[1]",
      %q{'A "B"'”}           => "‘A “B”’”",
      %q{'A "B"'&nbsp;x}     => "‘A “B”’&nbsp;x",
      %q{word--"'...and so'"} => "word—“‘…and so’”"
  end

  def test_smart_format_leaves_no_straight_quotes
    assert_each :smart_format,
      %q{"one""two"}        => "“one””two”",
      %q{"""triple"""}      => "“““triple”””",
      %q{''quoted''}        => "‘‘quoted’’",
      %q{R'n'B}             => "R’n’B",
      %q{'a','b','c'}       => "‘a’,‘b’,‘c’",
      %q{('a';'b')}         => "(‘a’;‘b’)",
      %q{'one'-'two'}       => "‘one’-‘two’",
      %q{"one","two"}       => "“one”,“two”",
      %q{"Yes"-"No"}        => "“Yes”-“No”"
    ['"', "'", "a", " ", "."].repeated_permutation(5) do |chars|
      formatted = Sterile.smart_format(chars.join)
      refute_match(/["']/, formatted, chars.join)
      assert_equal formatted, Sterile.smart_format(formatted), chars.join
    end
  end

  def test_smart_format_years
    assert_each :smart_format,
      "from '14 to '18"            => "from ’14 to ’18",
      "class of '99"               => "class of ’99",
      "'99"                        => "’99",
      "the '14-'18 war"            => "the ’14-’18 war",
      %q{"The '90s", '90s, 1990's} => "“The ’90s”, ’90s, 1990’s",
      "('99) mid-'90s"             => "(’99) mid-’90s",
      "say '99' twice"             => "say ‘99’ twice",
      "'99'"                       => "‘99’"
  end

  def test_smart_format_elisions
    assert_each :smart_format,
      "'cost' and 'tissue' and 'tilde' and 'rounds'" => "‘cost’ and ‘tissue’ and ‘tilde’ and ‘rounds’",
      "'cause' is a word, 'round' too"               => "‘cause’ is a word, ‘round’ too",
      "'til 'bout 'nuff 'round 'cause 'cos 'tain't"  => "’til ’bout ’nuff ’round ’cause ’cos ’tain’t",
      "Go get 'em, then 'embrace' it"                => "Go get ’em, then ‘embrace’ it"
  end

  def test_smart_format_apostrophes
    assert_each :smart_format,
      "James' book, the boss's, the dogs' bowls"        => "James’ book, the boss’s, the dogs’ bowls",
      "'Don't,' she said, 'it's the dogs' bowl.'"       => "‘Don’t,’ she said, ‘it’s the dogs’ bowl.’",
      "O'Brien d'Artagnan L'Enfant Hawai'i"             => "O’Brien d’Artagnan L’Enfant Hawai’i",
      %q{"l'été" 'été' "日本" '日本'}                    => "“l’été” ‘été’ “日本” ‘日本’",
      %q{the "expert"'s opinion}                        => "the “expert”’s opinion"
  end

  def test_smart_format_around_punctuation_and_lines
    assert_each :smart_format,
      %q{"Wait..." he said. "...and then"}    => "“Wait…” he said. “…and then”",
      %q{"Stop"--he said--"now"}              => "“Stop”—he said—“now”",
      %q{("quoted") ['single'] {"b"} {'c'}}   => "(“quoted”) [‘single’] {“b”} {‘c’}",
      %Q{"One\ntwo"\n"Next"\r\n'single'\n}    => "“One\ntwo”\n“Next”\r\n‘single’\n",
      %q{"one"/"two"/"three"}                 => "“one”/“two”/“three”",
      %q{'\0' and "\1"}                       => %q{‘\0’ and “\1”}
  end

  def test_smart_format_symbols_and_numbers
    assert_each :smart_format,
      "4x4x4 and 10x20x30"                 => "4×4×4 and 10×20×30",
      "0x1F 0xFF 0x1a box2x4 a2x4x5 10x faster" => "0x1F 0xFF 0x1a box2x4 a2x4x5 10x faster",
      "17 U.S.C. 107(c) 2 and f(c) 2"      => "17 U.S.C. 107(c) 2 and f(c) 2",
      "PCG(c) 2016 and PCG(c)2016"         => "PCG© 2016 and PCG©2016"
  end

  def test_smart_format_tags_quote_opening_after_closing_quote
    assert_smart_format_tags(
      %q{<b>"one"</b>'two'}                => "<b>“one”</b>‘two’",
      %q{"one"<b>'two'</b>}                => "“one”<b>‘two’</b>",
      %q{<b>"one"</b>"two"}                => "<b>“one”</b>“two”",
      %q{<p>12345678"<em>'Yes'</em>"</p>}  => "<p>12345678”<em>‘Yes’</em>”</p>",
      %q{the "expert"<b>'s</b> view}       => "the “expert”<b>’s</b> view"
    )
  end

  def test_smart_format_tags_nesting
    assert_smart_format_tags(
      %q{<p>"She asked, <i>'Did he say <b>"go"</b>?'</i>"</p>} => "<p>“She asked, <i>‘Did he say <b>“go”</b>?’</i>”</p>",
      %q{<p>"A 'B "C<b>"'</b> D"</p>}        => "<p>“A ‘B “C<b>”’</b> D”</p>",
      %q{<p>"A 'B "C"<b>'</b> D"</p>}        => "<p>“A ‘B “C”<b>’</b> D”</p>",
      %q{<p>'A "B"'<sup>1</sup></p>}         => "<p>‘A “B”’<sup>1</sup></p>",
      %q{<p>word--<em>"'Yes'"</em></p>}      => "<p>word—<em>“‘Yes’”</em></p>",
      %q{<b>"</b>word<b>"</b> don<b>'</b>t}  => "<b>“</b>word<b>”</b> don<b>’</b>t",
      %q{2<b>x</b>4}                         => "2<b>×</b>4",
      %q{<p>"one</p><p>two"</p>}             => "<p>“one</p><p>two”</p>"
    )
  end

  def test_tags_methods_leave_scripts_styles_and_comments_alone
    ["<script>var s = \"café – ‘x’\"; b--; // it's</script>", "<style>a:after{content:\"→\"}</style>", "<!-- \"é\" -- 'x' -->"].each do |s|
      assert_equal "#{s}<b>&eacute;</b>", Sterile.smart_format_tags("#{s}<b>é</b>")
      assert_equal "#{s}<b>&eacute;</b>", Sterile.plain_format_tags("#{s}<b>é</b>")
    end
  end

  def test_tags_methods_leave_line_breaks_alone
    s = "<ul><li>one</li><li>two</li></ul>\n<p>three\nfour<br></p>\n"
    assert_equal s, Sterile.smart_format_tags(s)
    assert_equal s, Sterile.plain_format_tags(s)
    assert_equal s, Sterile.gsub_tags(s) { |text| text }
  end

  def test_plain_format_tags_keeps_escaped_entities
    assert_equal "<p>Type &amp;copy; to get (c)</p>", Sterile.plain_format_tags("<p>Type &amp;copy; to get ©</p>")
    assert_equal "<p>&amp;lt;b&amp;gt; &lt;i&gt; \"x\"</p>", Sterile.plain_format_tags("<p>&amp;lt;b&amp;gt; &lt;i&gt; “x”</p>")
  end

  def test_gsub_and_scan_tags_edge_cases
    assert_equal "<p>&lt;script&gt;</p>", Sterile.gsub_tags("<p>a</p>") { "<script>" }
    text = []
    Sterile.scan_tags("<p>a &amp; b</p> <i>c</i><script>d</script><!-- e -->") { |i| text << i }
    assert_equal ["a & b", " ", "c"], text
    assert_raises(RuntimeError) { Sterile.gsub_tags("a") }
    assert_raises(RuntimeError) { Sterile.scan_tags("a") }
  end

  def test_titlecase_edge_cases
    assert_each :titlecase,
      "&amp; and &copy; the entities &or;"   => "&amp; and &copy; the Entities &or;",
      "the faq&answers page"                 => "The Faq&Answers Page",
      "the q&a and other q&as"               => "The Q&A and Other Q&As",
      "the iPhone and the eBay of NASA"      => "The iPhone and the eBay of NASA",
      "visit example.com or email bob@example.com today" => "Visit example.com or Email bob@example.com Today",
      "mother-in-law's tongue and up-to-date" => "Mother-in-Law's Tongue and Up-to-Date",
      "“a quoted” start and ‘an end to’"     => "“A Quoted” Start and ‘An End To’",
      "über alles and école"                 => "Über Alles and École",
      "this vs. that v. other"               => "This vs. That v. Other",
      "THE QUICK BROWN FOX"                  => "The Quick Brown Fox"
  end

  def test_smart_format_tags_leaves_code_alone
    ["<pre>x = \"y\" -- 'z'...\n</pre>", "<code>a[\"b\"] 2x4 (c) 2020</code>", "<pre><code><span>x = \n  </span>\"y\"</code></pre>", "<CODE>'a'</CODE>".downcase].each do |s|
      assert_equal s, Sterile.smart_format_tags(s)
    end
    assert_smart_format_tags(
      %q{Use "<code>'x'</code>" and '<code>"y"</code>'.} => "Use “<code>'x'</code>” and ‘<code>\"y\"</code>’.",
      %q{<code>nil</code>'s "value"}                      => "<code>nil</code>’s “value”",
      %q{<code>a </code>"b" <em>c </em>"d"}               => "<code>a </code>“b” <em>c</em> “d”",
      %q{<p>"a"</p><pre>"b"</pre><p>"c"</p>}              => %q{<p>“a”</p><pre>"b"</pre><p>“c”</p>}
    )
  end

  def test_strip_tags_separates_blocks
    cases = {
      "<p>one</p><p>two</p>"                       => "one two",
      "one<br>two<br/>three<hr />four"             => "one two three four",
      "<ul><li>a</li><li class=x/y>b</li></ul>c"   => "a b c",
      "<TABLE><tr><td>1</td><td>2</td></tr></TABLE>" => "1 2",
      "<h1>Title</h1>text"                         => "Title text",
      "<p>one</p>\n\n<p>two</p>"                   => nil,
      "a<b>b</b>c <pre-x>d</pre-x>e<param>f"       => "abc def"
    }
    cases.each do |input, expected|
      assert_equal expected || "one two", Sterile.strip_tags(input), input
      assert_equal expected || "one\n\ntwo", Sterile.strip_tags(input, :keep_whitespace => true), input
    end
    assert_equal "hello-world", Sterile.sluggerize("<p>Hello</p><p>World</p>")
  end

  def test_tags_methods_are_fast_with_many_nodes
    assert_fast { Sterile.smart_format_tags("é<!-- é --><b>'a' </b>" * 5_000) }
    assert_fast { Sterile.strip_tags("é<p>é</p> " * 20_000) }
  end

  def test_invalid_utf8_is_replaced
    bad = "<b>a\xFFb</b> \"c\""
    {
      :strip_tags => "a\uFFFDb \"c\"", :smart_format => "<b>a\uFFFDb</b> “c”", :smart_format_tags => "<b>a&#65533;b</b> &ldquo;c&rdquo;",
      :encode_entities => "<b>a&#65533;b</b> \"c\"", :decode_entities => "<b>a\uFFFDb</b> \"c\"", :plain_format => "<b>a&#65533;b</b> \"c\"",
      :plain_format_tags => "<b>a&#65533;b</b> \"c\"", :transliterate => "<b>ab</b> \"c\"", :sterilize => "ab \"c\"", :sluggerize => "ab-c",
      :trim_whitespace => "<b>a\uFFFDb</b> \"c\"", :titlecase => "<B>a\uFFFDB</B> \"C\""
    }.each do |method, expected|
      [bad, bad.b].each do |input|
        copy = input.dup
        assert_equal expected, Sterile.send(method, copy), "#{method} #{input.encoding}"
        assert_equal [input, input.encoding], [copy, copy.encoding], method.to_s
      end
    end
    assert_equal "<b>A\uFFFDB</b> \"C\"", Sterile.gsub_tags(bad, &:upcase)
    text = []
    Sterile.scan_tags(bad) { |i| text << i }
    assert_equal ["a\uFFFDb", " \"c\""], text
  end

  def test_other_encodings_become_utf8
    [Encoding::ISO_8859_1, Encoding::UTF_16LE, Encoding::Windows_1252].each do |encoding|
      s = "<b>é</b> \"a\"".encode(encoding)
      assert_equal "é \"a\"", Sterile.strip_tags(s), encoding.to_s
      assert_equal "<b>é</b> “a”", Sterile.smart_format(s), encoding.to_s
      assert_equal "<b>&eacute;</b> &ldquo;a&rdquo;", Sterile.smart_format_tags(s), encoding.to_s
      assert_equal "e-a", Sterile.sluggerize(s), encoding.to_s
      assert_equal "<b>&eacute;</b> \"a\"", Sterile.encode_entities(s), encoding.to_s
    end
    assert_equal "&ldquo;a&rdquo;", Sterile.smart_format_tags("\"a\"".encode("US-ASCII"))
    assert_equal "é", Sterile.decode_entities("&eacute;".encode("US-ASCII"))
  end

end

