import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "label", "status"]
  static values = { copy: String, copied: String, failed: String }

  connect() {
    this.show("")
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  async copy() {
    clearTimeout(this.timer)
    this.show(await this.write() ? this.copiedValue : this.failedValue)
    this.timer = setTimeout(() => this.show(""), 1500)
  }

  // Browsers offer a clipboard only on localhost and over HTTPS.
  async write() {
    try {
      await navigator.clipboard.writeText(this.sourceTarget.textContent.trim())
      return true
    } catch {
      return false
    }
  }

  show(result) {
    this.labelTarget.textContent = result || this.copyValue
    this.statusTarget.textContent = result
  }
}
