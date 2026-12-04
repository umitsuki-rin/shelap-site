import { Controller } from "@hotwired/stimulus"

// ヘッダーのパネル（panel ターゲット。無ければヘッダー全体）の背景を、
// トップ画像の上では半透明の白、過ぎたら白の半透明＋ぼかしにする。
// トップ画像のないページでは常に後者にする。
export default class extends Controller {
  static targets = ["panel"]
  static values = { hero: String }
  static classes = ["top", "scrolled"]

  connect() {
    const hero = this.heroValue && document.querySelector(this.heroValue)
    if (!hero) {
      this.toggle(true)
      return
    }

    this.observer = new IntersectionObserver(([entry]) => {
      this.toggle(!entry.isIntersecting)
    }, { rootMargin: `-${this.element.offsetHeight}px 0px 0px 0px` })
    this.observer.observe(hero)
  }

  disconnect() {
    this.observer?.disconnect()
  }

  toggle(scrolled) {
    const elements = this.hasPanelTarget ? this.panelTargets : [this.element]
    elements.forEach((element) => {
      this.topClasses.forEach((klass) => element.classList.toggle(klass, !scrolled))
      this.scrolledClasses.forEach((klass) => element.classList.toggle(klass, scrolled))
    })
  }
}
