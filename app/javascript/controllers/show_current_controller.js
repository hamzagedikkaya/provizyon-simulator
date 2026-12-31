import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const current = this.element.querySelector("[aria-current]")
    if (current) this.show(current)
  }

  // The browser does not move a link that is partly visible. A link that is being clicked has to stay where it is.
  follow({ target }) {
    if (target.matches(":focus-visible")) this.show(target)
  }

  show(link) {
    this.element.scrollLeft = link.offsetLeft - (this.element.clientWidth - link.offsetWidth) / 2
  }
}
