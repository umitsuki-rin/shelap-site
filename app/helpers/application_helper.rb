module ApplicationHelper
  # エスケープ後の文字列に適用するため、&quot; などのエンティティの手前で URL を区切る
  URL_PATTERN = %r{https?://(?:(?!&(?:quot|lt|gt|#39);)[^\s<>"'])+}

  # プレーンテキストを HTML に変換する。
  # 1. 全体を HTML エスケープ 2. http(s) の URL だけを <a> に置換 3. simple_format で改行を反映
  def text_with_links(text)
    escaped = ERB::Util.html_escape(text.to_s)
    linked = escaped.gsub(URL_PATTERN) do |url|
      # url はエスケープ済みの文字列なので、そのまま属性値・本文に使える
      %(<a href="#{url}" target="_blank" rel="noopener noreferrer" class="underline break-all">#{url}</a>)
    end
    simple_format(linked, {}, sanitize: false)
  end

  # 改行だけを反映する（URL のリンク化はしない）
  def text_with_line_breaks(text)
    simple_format(ERB::Util.html_escape(text.to_s), {}, sanitize: false)
  end

  # マークダウンで出力してよいタグと属性（style は表の列揃え text-align 用。CSS は Rails の sanitizer が絞り込む）
  MARKDOWN_TAGS = %w[p br strong em del h1 h2 h3 h4 h5 h6 ul ol li blockquote hr a table thead tbody tr th td code pre].freeze
  MARKDOWN_ATTRIBUTES = %w[href style].freeze

  # http(s) 以外のリンクは文字だけ残し、http(s) のリンクは外部サイトとして開く
  MARKDOWN_LINK_SCRUBBER = Loofah::Scrubber.new do |node|
    next unless node.name == "a"

    if node["href"].to_s.match?(%r{\Ahttps?://}i)
      node["target"] = "_blank"
      node["rel"] = "noopener noreferrer"
    else
      node.replace(node.children)
    end
  end

  # マークダウンを HTML に変換する（料金表で使用）。
  # 1. 入力中の HTML はエスケープ（タグとして有効にしない） 2. 改行はそのまま反映 3. 画像は無効
  # 4. 変換後の HTML を許可リストで sanitize し、リンクは http(s) のみ残す
  def markdown_to_html(text)
    return "".html_safe if text.blank?

    html = markdown_renderer.render(text.to_s)
    html = sanitize(html, tags: MARKDOWN_TAGS, attributes: MARKDOWN_ATTRIBUTES)
    Loofah.html5_fragment(html).scrub!(MARKDOWN_LINK_SCRUBBER).to_s.html_safe
  end

  def format_date(date)
    date&.strftime("%Y.%m.%d")
  end

  # 配信サービス・SNS のアイコン。大きさは親要素の font-size（1em）に合わせる。
  # 画像は app/assets/images のものを使い、画像の無い X は FontAwesome で表示する
  BRAND_ICON_IMAGES = {
    niconico: { file: "niconico.png", class: "h-[1em] w-auto" },
    spotify: { file: "spotify.png", class: "h-[1em] w-auto" },
    # youtube.png は周りに透明な余白があるため、ほかのアイコンと見た目の大きさをそろえて大きめに表示する
    youtube: { file: "youtube.png", class: "w-[1.2em] max-w-none h-auto -my-[0.1em]" }
  }.freeze

  def brand_icon(key, label: nil)
    image = BRAND_ICON_IMAGES[key.to_sym]
    icon =
      if image
        image_tag(image[:file], alt: "", class: image[:class], aria: { hidden: true })
      elsif key.to_sym == :x
        tag.span(class: "inline-flex size-[1em] items-center justify-center rounded-full bg-[#333]", aria: { hidden: true }) do
          tag.i(class: "fa-brands fa-x-twitter text-[0.5em] text-white")
        end
      end
    safe_join([ icon, (tag.span(label, class: "sr-only") if label) ].compact)
  end

  private
    def markdown_renderer
      @markdown_renderer ||= Redcarpet::Markdown.new(
        Redcarpet::Render::HTML.new(escape_html: true, safe_links_only: true, no_images: true, hard_wrap: true),
        tables: true, autolink: true, strikethrough: true, no_intra_emphasis: true, lax_spacing: true
      )
    end
end
