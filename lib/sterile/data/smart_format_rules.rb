# encoding: UTF-8

module Sterile
  # @private
  class Data
    def self.smart_format_rules
      [
        [/\'([tT]ain)\'t\b/, "’\\1’t"],
        # Whole words only, and not a word in quotes of its own ('cause').
        [/\'([tT]is|[tT]was|[tT]will|[tT]were|til|bout|nuff|round|cause|cos|em)\b(?![\'’](?!\p{L}))/, "’\\1"],
        ["i'm", "i’m"],
        # The Afrikaans article ("'n man"), and "rock 'n roll".
        [/\'n(?=[\p{Z}\s])/, "’n"],
        # Nested quotes closing together ('He said, "Why?"'): a double quote after
        # text, then a single quote before anything but a letter or a digit.
        [/(?<=[^\p{Z}\s(\[{—–-])(?<!&nbsp;)"\'(?![\p{L}\p{N}]|["\']{1,8}\p{L})/, "”’"],
        # After a dash it's only closing before a space, closing punctuation,
        # another quote, a dash or the end.
        [/(?<=[—–-])"\'(?=[\p{Z}\s,;:!?)\]"—–-]|&nbsp;|\.(?![\p{Z}\s]?\.)|\z)/, "”’"],
        # The "expert"'s opinion.
        [/(?<=[^\p{Z}\s(\[{—–-])(?<!&nbsp;)"\'(?=s\b)/, "”’"],
        # A run of quotes opening together, all but the last one.
        [/(?:\A|(?<=[\p{Z}\s(\[{])|\G)["\'](?=["\']{1,8}\p{L})/, { '"' => "“", "'" => "‘" }],
        # A quote opening straight after a quoted item ('a','b').
        [/(?<=[\p{L}\p{N}\p{P}]["\'][,;:-])["\'](?=\p{L})/, { '"' => "“", "'" => "‘" }],
        # Not three hyphens ("h---"); a longer run still pairs off.
        [/(?<!-)--(?!-(?!-))|(?<=--)--/, "—"],
        ["...", "…"],
        # A quote after a dash opens (word--"quote"), unless a space, closing
        # punctuation, another dash or the end follows ("Why--" he said).
        [/([—–])"(?![\p{Z}\s,;:!?)\]—–]|\.(?![\p{Z}\s]?\.)|\z)/, "\\1“"],
        [/([—–])\'(?![\p{Z}\s,;:!?)\]—–\d]|\.(?![\p{Z}\s]?\.)|\z)/, "\\1‘"],
        ["(tm)", "™"],
        ["(TM)", "™"],
        # Only where it's clearly a copyright notice, so list markers like
        # "(a) … (b) … (c) …" survive.
        [/(?<![\p{L}\p{N}])\([cC]\)(?=[\p{Z}\s]*\d)|\([cC]\)(?=[\p{Z}\s]*(?:19|20)\d\d\b)/, "©"],
        [/(copyright[\p{Z}\s]+)\([cC]\)/i, "\\1©"],
        # Only when attached to the preceding word (e.g. "Acme(R)").
        [/(?<=[^\p{Z}\s(])\([rR]\)/, "®"],
        ['"/"', "”/“"],
        ["'/'", "’/‘"],
        [/"\/\'(?=\S)(?!\d\d)/, "”/‘"],
        [/\'\/"(?=\S)/, "’/“"],
        [/([iI][nN]\s+)\'(\d\d\D)/, "\\1’\\2"],
        [/([iI][nN]\s+)\'(\d\d)$/, "\\1’\\2"],
        [/\'(\d\d)(?!’|\'|[^’\'\s]+[’\'](?:[\p{P}\p{Z}]|\z))(?=[\p{P}\p{Z}]|\z)/, "’\\1"],
        # [/<p>"/, "<p>\\1″"],
        [/s\'([^a-zA-Z0-9])/, "s’\\1"],
        [/"([:;])/, "”\\1"],
        [/\'s$/, "’s"],
        [/\'(\d\d(?:’|\')?s)/, "’\\1"],
        # A quote opens after a space, a non-breaking one included.
        [/([\p{Z}\s]|&nbsp;|\A|["“‘(\[{])\'/, "\\1‘"],
        # A double quote directly inside an opening single quote ('"Hi," he said').
        [/‘"(?![\p{Z}\s,;:!?)\]—–]|&nbsp;|\.(?![\p{Z}\s]?\.)|\z)/, "‘“"],
        # [/(\d+)"/, "\\1″"],
        # [/(\d+)\'/, "\\1′"],
        [/(?<=\S)\'(?=[^\'\s])/, "’"],
        [/([\p{Z}\s]|&nbsp;|\A|[“(\[{])"(?![\p{Z}\s]|&nbsp;)/, "\\1“"],
        ['"', "”"],
        ["'", "’"],
        # Not hexadecimal (0x1F).
        [/((?:\b|\G)[1-9]\d*|0(?!x\h*[a-fA-F]))x(?=[1-9]|0\b)/, "\\1×"],
        [/([a-z])'(t|d|s|ll|re|ve)(\b)/i, "\\1’\\2\\3"],
      ]
    end
  end
end
