# CLAUDE.md

ボカロP「しぇらぴぃ（ShelaP）」の公式ホームページ。
このファイルには**公開側のホームページ**と**CMS（管理画面）**の仕様をまとめる。
CMS の構成・デザインは、別案件「DIORAMA」の CMS と共通にする。

---

## 技術スタック

| 項目 | 内容 |
|---|---|
| フレームワーク | Rails 8 |
| テンプレート | Slim（`slim-rails`） |
| CSS | Tailwind CSS v4（`tailwindcss-rails`） |
| JS | importmap + Hotwire（Turbo / Stimulus） |
| アセット | Propshaft |
| DB | MySQL（`mysql2`） |
| ファイル | Active Storage（画像はすべてこれで扱う） |
| 開発環境 | Docker Compose |

### 実装ルール

- ビューはすべて Slim で書く。
- スタイルは Tailwind のユーティリティを基本とし、フォントや色など繰り返し使う値は `app/assets/tailwind/application.css` の `@theme` に定義する。
- JS は Stimulus コントローラ単位で書く。npm ビルドは導入しない。
- 公開側のデータ（トップ画像、プロフィール、楽曲、お知らせ）は**すべて CMS で登録したもの**を表示する。ビューにハードコードしない。
- コマンドはコンテナ経由で実行する（例：`docker compose exec web bin/rails ...`）。

---

## 公開側：全体

**縦スクロールの1ページ構成**。上から順に次のセクションが並ぶ。

1. ヘッダー
2. トップ画像（ヒーロー）
3. DISCOGRAPHY
4. PROFILE
5. NEWS
6. PRICE（料金表。公開中のときだけ表示）
7. CONTACT
8. フッター

### フォント

| 用途 | フォント |
|---|---|
| 英字（見出し、ナビ、ボタン、日付） | Jost |
| 日本語（本文、ラベルなど） | Noto Sans JP |
| 名前「しぇらぴぃ」の表示のみ | Tsukimi Rounded |

- いずれも Google Fonts から読み込む。
- `font-family` は英字を先に指定し、日本語は Noto Sans JP にフォールバックさせる（例：`"Jost", "Noto Sans JP", sans-serif`）。
- 見出し（`NEWS`、`CONTACT` など）は Jost の太字で、字間を広くとる（`tracking-[0.2em]` 程度）。
- Tsukimi Rounded はプロフィールカードの名前にだけ使う。ほかの場所には使わない。

### 色

| 用途 | 色（デザインカンプから実測。`@theme` 名） |
|---|---|
| ナビ文字 | 濃い青 `#086a9c`（`navy`） |
| DISCOGRAPHY 見出し、View More の丸ボタンの枠 | 水色 `#7bebef`（`aqua`） |
| 送信ボタンの紙飛行機 | 水色 `#50dbe0`（`aqua-deep`） |
| 見出し文字（NEWS / CONTACT / More View）、View More の文字の縁取り | グレー `#677373`（`ink`） |
| DISCOGRAPHY 見出しの影、日付、区切り線 | グレー `#8a8a8a`（`mute`） |
| 本文 | ダークグレー `#3b3b3b`（`body`） |
| プロフィールカード背景 | ブルーグレー `#688391`（`card`） |
| PROFILE / フッターの背景 | 淡い水色 `#cdf8f9`（`mist`） |
| CONTACT の背景 | ごく淡い水色 `#ebfcfe`（`foam`） |
| プライバシーポリシーのリンク | 青 `#527fb7`（`link`） |

### 画像

- デザイン用の固定画像（ロゴ、SNS アイコン、配信サービスのアイコンなど）は `app/assets/images/` に置く。ファイル名は実ファイルに合わせる。
- アイコンは FontAwesome を基本とし、ニコニコなど FontAwesome にないものは画像を使う。

---

## 公開側：セクション別仕様

### ヘッダー

- 左にロゴ「ShelaP」、右にナビゲーション。
- ナビ：`DISCOGRAPHY`、`PROFILE`、`NEWS`、`PRICE`（料金表が公開中のときだけ）、紙飛行機アイコン（CONTACT へのリンク）。
- スマホ版（`md` 未満）は、右のナビをハンバーガーボタンにする。押すとヘッダーの下にナビを縦に並べたメニューを開き、リンクを押すか Esc で閉じる（Stimulus `menu`）。ヘッダー以外のセクションはスマホ版のレイアウトを当面作らない（DISCOGRAPHY・PROFILE・NEWS・PRICE・CONTACT を除く）。
- 各リンクはページ内の該当セクションへスムーズスクロールする。
- **画面上部に常に固定する**（`fixed top-0`）。
- トップ画像の上にいる間は白の半透明（`bg-white/70`）、トップ画像を過ぎたら白の半透明＋ぼかし（`bg-white/90 backdrop-blur`）の背景を付ける。切り替えは Stimulus（IntersectionObserver）で行う。
- 固定ヘッダーにセクションの見出しが隠れないよう、各セクションに `scroll-margin-top` をヘッダーの高さ分付ける。

### トップ画像（ヒーロー）

- 画面幅いっぱいにトップ画像を表示する。画像は CMS で登録したもの（`SiteSetting#top_image`）。
- 未登録のときは assets の既定画像を表示する（ファイル名は**要確認**）。
- 画像は `object-cover` でトリミングし、横長の比率を保つ。

### DISCOGRAPHY

**レイアウト**

- 左端に縦書き（90度回転）の見出し「DISCOGRAPHY」。水色の文字に、ダークグレーの同じ文字が少しずれて重なる。
- 右上に「More View」と `>>` アイコン。
- 楽曲カードを横に3枚並べる。右に行くほど少しずつ下にずらして、階段状に配置する。
- スマホ版（`md` 未満）では、見出しを横書きで中央寄せにし、PC と同じ3枚（水色・白抜きの縁取り・グレー）を下へ少しずつずらして重ねる。More View はカードの下の右端に置く。カードは幅 55%・角丸 `2rem` で縦に1枚ずつ、左・右・左と互い違いに並べる。楽曲一覧ページはスマホでは2列。

**楽曲カード**

- 白背景、角丸、薄いグレーの枠線。
- 上から順に
  1. ジャケット画像（カード上部いっぱい）
  2. タイトル
  3. 配信サービスのアイコン（ニコニコ、YouTube、Spotify）。URL が登録されているものだけ表示する。

**挙動**

- 表示するのは公開中の楽曲の新しい順（リリース日の降順）で3件。
- カードを押すと楽曲の詳細ページを開く。詳細ページでは、タイトル、リリース日、ジャケット画像、詳細文を表示する。
- 「More View」で全楽曲の一覧ページを開く。

### PROFILE

**レイアウト**

- 淡い水色の背景。左上を大きく丸めた形で、画面の右端まで広がる。
- 左にプロフィール画像（キャラクターイラスト）。背景から少しはみ出して重なる。
- 右にブルーグレーの角丸カード。中身は
  1. 名前「しぇらぴぃ」（白、大きめ）
  2. プロフィール文（白、改行を反映）
  3. 「実績」ラベルと実績の一覧
  4. 右下に SNS アイコン（X、YouTube、ニコニコ）。URL が登録されているものだけ表示する。

**データ**：`Profile`（「CMS」の章を参照）

### NEWS

**レイアウト**

- 左に見出し「NEWS」と、その下に「View More」と丸い `>>` ボタン。「View More」は淡い水色（`mist`）の文字にグレー（`ink`）の縁取り。ボタンは白地に水色（`aqua`）の枠線で、左にグレー（`ink`）の三日月形の影を付ける。
- 右にお知らせの一覧（デザインでは3件）。各行に
- スマホ版（`md` 未満）では、見出し「NEWS」（中央寄せ）→ お知らせの一覧 →「View More」（右端）の順に縦に並べる。
  - 日付（`2026.08.08` 形式）
  - タイトル
  - 右端に `▶`
- 各行は細い横線で区切る。

**挙動**

- 表示するのは公開中のお知らせの新しい順（公開日の降順）で3件。
- トップの一覧には画像を出さない（日付とタイトルのみ）。
- 行を押すとお知らせの詳細ページを開く。詳細ページでは、日付、タイトル、画像（登録されている場合のみ）、本文を表示する。
- 「View More」で全お知らせの一覧ページを開く。

### PRICE（料金表）

楽曲制作・歌唱MIX の料金表。項目や金額を本人が随時変えられるよう、画像ではなく**マークダウンのテキスト**で CMS から入力する（表、見出し、箇条書き、リンクを本人が自由に書ける）。MIX の見本は、本人が作った YouTube の再生リストなどへのリンクを料金表の中に書いてもらう。

**レイアウト**

- NEWS と同じく、左に見出し「PRICE」、右に本文（マークダウンを変換したもの）。
- スマホ版（`md` 未満）では、NEWS と同じく見出し（中央寄せ）→ 本文の順に縦に並べる。
- デザインカンプには無いセクションのため、配色は既存の `@theme` の色に合わせる（表の見出し行は `foam`、罫線は `mute`）。

**挙動**

- `PriceList` が公開中で本文が入力されているときだけ、セクションとヘッダーの `PRICE` リンクを表示する。

### CONTACT

**レイアウト**

- 淡い水色の四角いボックス（角丸なし）を中央に置く。
- スマホ版（`md` 未満）では、ボックスを画面の左右 16px を残して横いっぱいに広げ、ラベルを入力欄の上に置く。入力欄の文字は 16px 以上にする（iOS の自動ズーム対策）。
- 見出し「CONTACT」。
- フォーム項目（ラベルは左、入力欄は右）
  1. お名前（下線だけの入力欄）
  2. メールアドレス（下線だけの入力欄）
  3. お問い合わせ内容（枠線ありの複数行の入力欄）
- 「送信」ボタン（白背景、角丸のピル型、右に水色の紙飛行機アイコン）。
- ボタンの下に「個人情報の取扱いについては、プライバシーポリシーをご確認ください。」とリンク。

**挙動**

- 送信内容は DB に保存し、CMS で確認できるようにする。
- 送信は Turbo で行い、ページ全体を再読み込みしない。
- 必須項目はお名前、メールアドレス、お問い合わせ内容。
- 送信後の表示（完了メッセージ、メール通知の有無）は**要確認**。

### プライバシーポリシー

- 固定ページ `/privacy` として作る（CMS では管理しない）。ビューに直接書く。
- 個人の活動サイトとして一般的な内容にする。項目の目安は次のとおり。
  1. 取得する情報（お問い合わせフォームで入力されたお名前、メールアドレス、お問い合わせ内容）
  2. 利用目的（お問い合わせへの返信・対応のため）
  3. 第三者への提供（法令に基づく場合を除き、本人の同意なく提供しない）
  4. 安全管理（適切に管理し、不要になった情報は削除する）
  5. 開示・訂正・削除の請求（お問い合わせフォームから受け付ける）
  6. ポリシーの変更（変更した場合はこのページで告知する）
  7. 制定日
- アクセス解析ツールや Cookie を使う機能を追加した場合は、その項目も追記する。

### フッター

- 淡い水色の背景で、上側の角を丸める。
- 中央に「@Shelap」。

---

## 文章の表示ルール

CMS から登録する文章は、料金表を除いてすべて**プレーンテキスト**として扱う。HTML は入力させない。料金表だけはマークダウンで入力する（下の「マークダウン」を参照）。

| 項目 | 改行 | URL のリンク化 |
|---|---|---|
| プロフィール文（`Profile#body`） | 反映する | しない |
| 実績（`Profile#achievements`） | 1行1件で表示 | しない |
| 楽曲の詳細（`Song#description`） | 反映する | **する** |
| お知らせの本文（`News#body`） | 反映する | **する** |

### URL のリンク化

- `http://` と `https://` で始まる URL だけをリンクにする。それ以外の HTML やタグは一切有効にしない。
- 変換はヘルパー（例：`text_with_links(text)`）にまとめる。処理の順番は次のとおり。
  1. テキスト全体を HTML エスケープする
  2. エスケープ後の文字列から URL を正規表現で探し、`<a>` タグに置き換える
  3. `simple_format` で改行を反映する
- リンクは外部サイトとして開く（`target="_blank" rel="noopener noreferrer"`）。
- `javascript:` などのスキームはリンクにしない。必ずテストを書いて確認する。

### マークダウン（料金表 `PriceList#body`）

- 変換は `redcarpet` を使い、ヘルパー `markdown_to_html(text)` にまとめる。公開側・CMS の表示・CMS のプレビューはすべてこれを通す。
- 使えるもの：見出し、太字、打ち消し線、箇条書き、番号付きリスト、引用、表（列揃えあり）、リンク、URL の自動リンク。改行はそのまま反映する。
- 使えないもの：画像、入力中の HTML（エスケープして文字として表示する）。
- 変換後の HTML は許可したタグ・属性だけを残すよう sanitize する。リンクは `http(s)://` のものだけを残し（それ以外は文字だけ残す）、外部サイトとして開く。
- XSS につながる入力（`javascript:` のリンク、HTML タグ、属性の抜け出し）はテストで確認する。

---

## CMS（管理画面）

### 基本方針（DIORAMA の CMS と共通）

- パスは `/admin` 配下。コントローラは `Admin::` 名前空間にまとめ、`Admin::BaseController` で認証を必須にする。
- 認証は Rails 8 の認証ジェネレータ（`bin/rails generate authentication`）を使う。
- 管理者アカウントは seeds で作成する。公開側にサインアップ画面は作らない。
- 管理画面用のレイアウト `layouts/admin.html.slim` を用意する（左サイドバーにメニュー）。公開側のフォントや装飾は持ち込まない。

### デザイン（DIORAMA の CMS と共通）

| 要素 | クラスの目安 |
|---|---|
| ページ背景 | `bg-gray-50` |
| ページ見出し | `h1.text-2xl.font-bold.text-gray-800.mb-6` |
| カード / テーブルの外枠 | `.bg-white.rounded-xl.shadow-sm.border.border-gray-200` |
| テーブル見出し行 | `tr.bg-gray-50` / `th.px-5.py-3.text-left.text-xs.font-medium.text-gray-500.uppercase` |
| テーブル行 | `tr.border-t.border-gray-100.hover:bg-gray-50`（行クリックで編集画面へ） |
| 入力欄 | `w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 outline-none` |
| ラベル | `label.block.text-sm.font-medium.text-gray-700.mb-1`（必須は末尾に ` *`） |
| ファイル選択 | `file:` 系ユーティリティで `file:bg-indigo-50 file:text-indigo-700` |
| 主ボタン | `px-6 py-2.5 bg-indigo-600 text-white rounded-lg text-sm font-medium hover:bg-indigo-700` |
| 副ボタン（キャンセル） | `px-6 py-2.5 bg-gray-100 text-gray-700 rounded-lg text-sm font-medium hover:bg-gray-200` |
| ステータスバッジ | `span.px-2.py-0.5.rounded.text-xs` ＋ 公開 `bg-green-100 text-green-700` / 下書き `bg-gray-100 text-gray-600` / 未対応 `bg-amber-100 text-amber-700` |
| エラー表示 | `.bg-red-50.border.border-red-200.rounded-lg.p-4` に `full_messages` を箇条書き |
| 操作アイコン | 編集 `fa-pen`、削除 `fa-trash`（`turbo_confirm: "本当に削除しますか？"`） |

- フォームは `form_with model: [:admin, record]` で、`_form.html.slim` を new / edit で共有する。
- 画像を登録済みなら、ファイル選択の下にプレビュー（`image_tag`）を出す。
- URL のリンク化に対応した項目は、入力欄に「URL は自動でリンクになります」と注記する（`span.text-xs.text-gray-400`）。

### 画面構成

| メニュー | パス | 内容 |
|---|---|---|
| ダッシュボード | `/admin` | 件数カード（公開中の楽曲、公開中のお知らせ、下書き合計、未対応のお問い合わせ） |
| サイト設定 | `/admin/site_setting` | トップ画像（単一レコード） |
| プロフィール | `/admin/profile` | 単一レコード |
| 楽曲 | `/admin/songs` | 一覧、新規、編集、削除 |
| お知らせ | `/admin/news` | 一覧、新規、編集、削除 |
| 料金表 | `/admin/price_list` | 単一レコード。編集画面は入力欄とプレビューを左右に並べ、書き方の例を出す |
| お問い合わせ | `/admin/contacts` | 一覧、詳細、対応済みの切り替え、削除 |

- 単一レコード（`SiteSetting`、`Profile`、`PriceList`）は `resource`（単数形）でルーティングし、show / edit / update のみ用意する。

### モデル

#### SiteSetting（単一レコード）

| 項目 | 型 | 備考 |
|---|---|---|
| top_image | Active Storage（画像） | トップ画像。未登録なら assets の既定画像 |

#### Profile（単一レコード）

| 項目 | 型 | 備考 |
|---|---|---|
| image | Active Storage（画像） | プロフィール画像 |
| body | text | プロフィール文（プレーンテキスト、改行反映） |
| achievements | text | 実績。1行1件で入力 |
| x_url | string | 任意。未登録なら非表示 |
| youtube_url | string | 同上 |
| niconico_url | string | 同上 |

#### PriceList（料金表・単一レコード）

| 項目 | 型 | 備考 |
|---|---|---|
| body | text | 本文（マークダウン）。2万文字まで |
| status | integer（enum） | `draft` / `published`。初期値 `draft` |

- 公開日は持たない。フォームの送信ボタンは `Song` / `News` と同じく「下書き保存」と「公開する」。
- 編集画面のプレビューは `POST /admin/price_list/preview` に本文を送り、`markdown_to_html` の結果を返す（Stimulus `markdown-preview`）。

#### Song（楽曲）

| 項目 | 型 | 備考 |
|---|---|---|
| title | string | 必須 |
| released_on | date | リリース日。必須 |
| jacket | Active Storage（画像） | ジャケット画像 |
| description | text | 詳細（プレーンテキスト、改行反映、URL はリンク化） |
| niconico_url | string | 任意。未登録なら非表示 |
| youtube_url | string | 同上 |
| spotify_url | string | 同上 |
| status | integer（enum） | `draft`（下書き）/ `published`（公開）。初期値 `draft` |

- 配信先は定数（例：`Song::STREAMING_SERVICES`）にまとめ、フォームと公開側のアイコン表示の両方でこれを回す。

#### News（お知らせ）

| 項目 | 型 | 備考 |
|---|---|---|
| title | string | 必須 |
| body | text | 本文（プレーンテキスト、改行反映、URL はリンク化） |
| image | Active Storage（画像） | 任意。詳細ページでのみ表示（トップの一覧には出さない） |
| published_on | date | 公開日。必須 |
| status | integer（enum） | `draft` / `published`。初期値 `draft` |

- モデル名は `News`。ルーティングは `resources :news` で `admin_news_index_path` / `admin_news_path` を使う。

#### Contact（お問い合わせ）

| 項目 | 型 | 備考 |
|---|---|---|
| name | string | お名前。必須 |
| email | string | メールアドレス。必須、形式チェック |
| body | text | お問い合わせ内容。必須 |
| responded | boolean | 対応済みフラグ。初期値 `false` |

- 公開側の CONTACT フォームから作成する。管理画面からは作成・編集しない。

### 共通ルール

- URL の項目はすべて `http(s)://` 形式のみ許可する。
- `Song` と `News` は下書き保存できる。フォームの送信ボタンは「下書き保存」と「公開する」の2つにする。
- 公開側では `published` スコープを必ず通す。公開日（リリース日）が未来のものも公開側に出さない。

---

## 未確定事項

- トップ画像が未登録のときの既定画像
- お問い合わせ送信後の挙動（完了メッセージ、メール通知の有無）
- スクロール時のアニメーションの有無
- スマホ版のレイアウト（トップページ以外の一覧・詳細ページは当面対応しない）
