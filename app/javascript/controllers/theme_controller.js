import { Controller } from "@hotwired/stimulus"

// The theme is saved without a visit, because a visit would empty a form that somebody is filling in.
export default class extends Controller {
  static targets = ["choice"]

  // A page from Turbo's cache still shows the theme of that time.
  connect() {
    this.choiceTarget.value = document.documentElement.dataset.theme
  }

  // A refresh brings the theme that was chosen in another tab, but only as the value of the field. One that was on its
  // way while a choice is being saved still brings the old theme.
  follow() {
    if (this.saving) return this.connect()

    document.documentElement.dataset.theme = this.choiceTarget.value
  }

  // One choice is sent at a time, so that the last one is also the last to arrive.
  async apply() {
    const chosen = document.documentElement.dataset.theme = this.choiceTarget.value
    if (this.saving) return

    this.saving = true
    await fetch(this.element.action, { method: "POST", body: new FormData(this.element), redirect: "manual" }).catch(() => {})
    this.saving = false
    if (this.choiceTarget.value !== chosen) this.apply()
  }
}
