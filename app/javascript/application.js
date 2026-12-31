import "@hotwired/turbo-rails"
import "controllers"

// With #content in the address, Turbo would treat the answer to a form as another page and drop the focus.
addEventListener("click", (event) => {
  if (!event.target.closest("[data-skip-link]")) return

  event.preventDefault()
  document.getElementById("content").focus()
})
