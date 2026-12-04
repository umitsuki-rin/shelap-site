import { Controller } from "@hotwired/stimulus"

// 入力中のマークダウンをサーバーで変換し、プレビュー欄に表示する。
// 変換は公開側と同じヘルパーで行うので、見た目のずれが出ない。
export default class extends Controller {
  static targets = ["input", "output"]
  static values = { url: String }

  disconnect() {
    clearTimeout(this.timer)
    this.abortController?.abort()
  }

  update() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.render(), 300)
  }

  async render() {
    this.abortController?.abort()
    this.abortController = new AbortController()

    const body = new FormData()
    body.append("body", this.inputTarget.value)

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        body,
        headers: { "X-CSRF-Token": document.querySelector("meta[name='csrf-token']")?.content },
        signal: this.abortController.signal
      })
      if (response.ok) this.outputTarget.innerHTML = await response.text()
    } catch (error) {
      if (error.name !== "AbortError") throw error
    }
  }
}
