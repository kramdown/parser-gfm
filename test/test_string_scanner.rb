# -*- coding: utf-8 -*-
#
#--
# Copyright (C) 2019 Thomas Leitner <t_leitner@gmx.at>
#
# This file is part of kramdown-parser-gfm which is licensed under the MIT.
#++
#

require 'minitest/autorun'
require 'rbconfig'

class TestStringScanner < Minitest::Test

  LIB_DIR = File.expand_path('../lib', __dir__)

  # Parses one text with the kramdown parser and then with the GFM parser, in a fresh process, and
  # prints whether strscan is loaded after each of the two steps.
  SCRIPT = <<~'RUBY'
    strscan_loaded = lambda do
      Object.const_defined?(:StringScanner) ||
        $LOADED_FEATURES.any? { |feature| File.basename(feature, '.*') == 'strscan' }
    end

    require 'kramdown'
    text = "# Header\n\nSome ~~deleted~~ text :smile: with \\~ and a\nline break.\n\n" \
      "* [ ] open\n* [x] done\n\n```\ncode\n```\n"
    options = {auto_ids: true, gfm_emojis: true, syntax_highlighter: nil}

    Kramdown::Document.new(text, options.merge(input: 'kramdown')).to_html
    after_kramdown = strscan_loaded.call

    require 'kramdown/parser/gfm'
    Kramdown::Document.new(text, options.merge(input: 'GFM')).to_html
    Kramdown::Document.new(text, options.merge(input: 'GFM', gfm_quirks: [])).to_html
    print "#{after_kramdown} #{strscan_loaded.call}"
  RUBY

  # The GFM parser reads its source only through the scanner of the kramdown parser, so it must
  # not load strscan when the kramdown parser does not.
  def test_gfm_parser_loads_strscan_only_when_kramdown_parser_does
    output = IO.popen([RbConfig.ruby, '-I', LIB_DIR, '-e', SCRIPT], &:read)
    assert($?.success?, "the parse script failed: #{output}")

    after_kramdown, after_gfm = output.split
    assert_equal(after_kramdown, after_gfm, 'the GFM parser loads strscan, the kramdown parser does not')
  end

end
