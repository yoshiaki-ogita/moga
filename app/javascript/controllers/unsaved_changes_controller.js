import { Controller } from "@hotwired/stimulus"

// 保存していない文字があるまま画面を離れようとしたら、いったん止めて知らせる係
// （2026-12-21 作者の決定：轍の下書きが「保存する」の前の再読み込みで消えた件の再発防止）
//   - 何か書いたり選んだりした時点で「まだ保存していません」の帯を出す
//   - 再読み込み・タブを閉じる・別の画面へ移る時は、確かめの窓を出す
//   - 「保存する」を押した時は止めない
export default class extends Controller {
  static targets = ["notice"]
  static values = { dirty: Boolean, message: String }

  connect() {
    this.beforeUnload = (event) => {
      if (!this.dirtyValue) return
      event.preventDefault()
      event.returnValue = "" // 古いブラウザ向け。窓の文はブラウザが決める
    }
    this.beforeVisit = (event) => {
      if (this.dirtyValue && !window.confirm(this.messageValue)) event.preventDefault()
    }
    window.addEventListener("beforeunload", this.beforeUnload)
    document.addEventListener("turbo:before-visit", this.beforeVisit)
    this.dirtyValueChanged()
  }

  disconnect() {
    window.removeEventListener("beforeunload", this.beforeUnload)
    document.removeEventListener("turbo:before-visit", this.beforeVisit)
  }

  // 何か書いた・選んだ
  markDirty() {
    this.dirtyValue = true
  }

  // 「保存する」を押した（保存の後は、新しい画面が来る）
  submit() {
    this.dirtyValue = false
  }

  dirtyValueChanged() {
    if (this.hasNoticeTarget) this.noticeTarget.hidden = !this.dirtyValue
  }
}
