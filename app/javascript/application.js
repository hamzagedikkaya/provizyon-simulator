import "@hotwired/turbo-rails"
import "controllers"

// A disabled button loses the keyboard focus, and the next Tab would start at the top of the page.
window.Turbo.config.forms.submitter = "aria-disabled"

// With #content in the address, Turbo would treat the answer to a form as another page and drop the focus.
addEventListener("click", (event) => {
  if (!event.target.closest("[data-skip-link]")) return

  event.preventDefault()
  document.getElementById("content").focus()
})

// Turbo leaves the focus on the button when it shows a form again, although the first wrong field asks for it.
addEventListener("turbo:submit-end", ({ detail }) => {
  if (!detail.success) addEventListener("turbo:render", () => document.querySelector("[autofocus]")?.focus(), { once: true })
})
