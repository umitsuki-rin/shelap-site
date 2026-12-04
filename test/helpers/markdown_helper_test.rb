require "test_helper"

class MarkdownHelperTest < ActionView::TestCase
  test "表・見出し・箇条書き・太字を変換する" do
    html = markdown_to_html(<<~MARKDOWN)
      ## 楽曲制作

      | プラン | 料金 |
      | --- | ---: |
      | フル | 30,000円 |

      - 納期
      - **修正2回**
    MARKDOWN

    assert_includes html, "<h2>楽曲制作</h2>"
    assert_includes html, "<table>"
    assert_includes html, "<th>プラン</th>"
    assert_match %r{<td style="text-align: ?right;?">30,000円</td>}, html
    assert_includes html, "<li>納期</li>"
    assert_includes html, "<strong>修正2回</strong>"
  end

  test "http(s) のリンクは外部サイトとして開く" do
    html = markdown_to_html("[MIX 実績](https://www.youtube.com/playlist?list=abc) と http://example.com")

    assert_includes html, %(href="https://www.youtube.com/playlist?list=abc")
    assert_includes html, %(href="http://example.com")
    assert_equal 2, html.scan(%(target="_blank")).size
    assert_equal 2, html.scan(%(rel="noopener noreferrer")).size
  end

  test "javascript: などのスキームはリンクにしない" do
    [ "[x](javascript:alert(1))", "[x](JavaScript:alert(1))", "[x](data:text/html,abc)",
      "[x](ftp://example.com)", "[x](/relative)", "<javascript:alert(1)>", "mail@example.com" ].each do |input|
      html = markdown_to_html(input)
      assert_not_includes html, "<a", input
    end
  end

  test "入力された HTML は有効にしない" do
    html = markdown_to_html(%(<script>alert(1)</script>\n\n<a href="https://example.com" onclick="alert(1)">x</a>\n\n<img src=x onerror=alert(1)>))

    assert_not_includes html, "<script"
    assert_not_includes html, "<img"
    assert_not_includes html, "onclick"
    assert_not_includes html, "<a"
    assert_includes html, "&lt;script&gt;"
  end

  test "画像記法は使えない" do
    assert_not_includes markdown_to_html("![x](https://example.com/a.png)"), "<img"
  end

  test "リンクの URL から属性を抜け出せない" do
    html = markdown_to_html(%([x](https://example.com/"onmouseover="alert(1))))

    assert_not_includes html, %(onmouseover="alert)
  end

  test "改行を反映する" do
    assert_includes markdown_to_html("1行目\n2行目"), "<br>"
  end

  test "空なら空文字を返す" do
    assert_equal "", markdown_to_html(nil)
    assert_equal "", markdown_to_html("  ")
  end
end
