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
end
