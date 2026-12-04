import { Controller } from "@hotwired/stimulus"

// スマホのハンバーガーメニュー。ボタンで開閉し、リンクを押すか Esc で閉じる
export default class extends Controller {
  static targets = ["menu", "button", "openIcon", "closeIcon"]

  toggle() {
    this.setOpen(this.menuTarget.classList.contains("hidden"))
  }

  close() {
    this.setOpen(false)
  }

  setOpen(open) {
    this.menuTarget.classList.toggle("hidden", !open)
    this.openIconTarget.classList.toggle("hidden", open)
    this.closeIconTarget.classList.toggle("hidden", !open)
    this.buttonTarget.setAttribute("aria-expanded", open)
    this.buttonTarget.setAttribute("aria-label", open ? "メニューを閉じる" : "メニューを開く")
  }
}
