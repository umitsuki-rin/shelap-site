import { Controller } from "@hotwired/stimulus"

// テーブル行をクリックしたら指定の URL へ移動する（行内のリンク・ボタンは除く）
export default class extends Controller {
  static values = { url: String }

  visit(event) {
    if (event.target.closest("a, button, form, input")) return

    Turbo.visit(this.urlValue)
  }
}
