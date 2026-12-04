require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "http と https の URL をリンクにする" do
    html = text_with_links("見てね http://example.com と https://example.com/a?b=1&c=2")

    assert_includes html, %(<a href="http://example.com" target="_blank" rel="noopener noreferrer")
    assert_includes html, %(<a href="https://example.com/a?b=1&amp;c=2" target="_blank" rel="noopener noreferrer")
  end

  test "HTML タグはエスケープして有効にしない" do
    html = text_with_links(%(<script>alert(1)</script><b>太字</b>))

    assert_not_includes html, "<script>"
    assert_not_includes html, "<b>"
    assert_includes html, "&lt;script&gt;"
  end

  test "javascript: スキームはリンクにしない" do
    html = text_with_links("javascript:alert(1)")

    assert_not_includes html, "<a"
    assert_includes html, "javascript:alert(1)"
  end

  test "ほかのスキームや a タグの入力もリンクにしない" do
    html = text_with_links(%(<a href="javascript:alert(1)">x</a> data:text/html,abc ftp://example.com))

    assert_not_includes html, "<a href=\"javascript"
    assert_not_includes html, "<a href=\"data"
    assert_not_includes html, "<a href=\"ftp"
    assert_equal 0, html.scan("<a ").size
  end

  test "URL 内の引用符で属性を抜け出せない" do
    html = text_with_links(%(https://example.com/"onmouseover="alert(1)))

    assert_includes html, %(<a href="https://example.com/")
    assert_not_includes html, %(onmouseover="alert)
  end

  test "改行を反映する" do
    html = text_with_links("1行目\n2行目\n\n次の段落")

    assert_includes html, "1行目\n<br />2行目"
    assert_equal 2, html.scan("<p>").size
  end

  test "nil でもエラーにならない" do
    assert_equal "<p></p>", text_with_links(nil)
  end

  test "text_with_line_breaks は URL をリンクにしない" do
    html = text_with_line_breaks("https://example.com\n<b>x</b>")

    assert_not_includes html, "<a"
    assert_not_includes html, "<b>"
    assert_includes html, "<br />"
  end
end
