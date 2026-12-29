import "$styles/index.css"
import "$styles/syntax-highlighting.css"

// Import all JavaScript & CSS files from src/_components
import components from "$components/**/*.{js,jsx,js.rb,css}"

console.info("Bridgetown is loaded!")

// Mobile nav menu
document.addEventListener("DOMContentLoaded", () => {
  const header = document.querySelector(".site-header")
  const toggle = header?.querySelector(".nav-toggle")
  const nav    = header?.querySelector(".site-nav")
  if (!header || !toggle || !nav) return

  header.setAttribute("data-nav-enhanced", "")

  const setOpen = (open) => {
    nav.classList.toggle("is-open", open)
    toggle.setAttribute("aria-expanded", String(open))
    toggle.setAttribute("aria-label", open ? "Close menu" : "Open menu")
  }

  const isOpen = () => toggle.getAttribute("aria-expanded") === "true"

  toggle.addEventListener("click", () => setOpen(!isOpen()))

  nav.addEventListener("click", (e) => {
    if (e.target.closest("a")) setOpen(false)
  })

  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && isOpen()) {
      setOpen(false)
      toggle.focus()
    }
  })

  document.addEventListener("click", (e) => {
    if (isOpen() && !header.contains(e.target)) setOpen(false)
  })

  const wide = window.matchMedia("(min-width: 641px)")
  const syncToViewport = () => {
    if (wide.matches && isOpen()) setOpen(false)
  }
  wide.addEventListener("change", syncToViewport)
  window.addEventListener("resize", syncToViewport)
})

// Free-resource signup forms (WEB-15, WEB-21): src/_partials/_free_signup_form.erb.
// Each posts to a Kit-hosted form's own subscribe endpoint. Submit it in the
// background so the reader stays on this site, fire the form's Fathom event
// once Kit says it worked, then go to the thank-you page or show the
// success message in place. If the background submit can't reach Kit at
// all, or Kit answers with anything but a clear success, fall back to the
// plain form post so the signup still goes through and Kit shows its own
// page (AGENT-1059 follow-up to WEB-34: the Cascadras form here got HTTP
// 200 with no subscriber and showed an error, so the signup was lost).
// Which Kit form and Fathom events a Blast Radius / SAI sign-up uses
// (src/_partials/_newsletter_signup.erb). /blastradius/ always wants Blast
// Radius; its one box adds SAI. /subscribe/ has a box per newsletter.
function pickNewsletterForm(form) {
  const ids = {
    brOnly: form.dataset.formBrOnly,
    brSai: form.dataset.formBrSai,
    saiOnly: form.dataset.formSaiOnly,
  }
  const ticked = (key) => !!form.querySelector(`input[data-pick=${key}]`)?.checked
  const onBlastRadiusPage = form.dataset.newsletterSignup === "blastradius"
  const sai = ticked("sai")
  const br = onBlastRadiusPage || ticked("br")

  if (!br && !sai) return { error: "Pick at least one newsletter." }
  const unavailable = { error: "Sign-up isn't available right now. Please try again later." }

  if (br && sai) {
    if (!ids.brSai) return unavailable
    const events = [onBlastRadiusPage ? "br-signup-blastradius-page" : "br-signup-subscribe-page", "sai-signup-with-br"]
    return { id: ids.brSai, events }
  }
  if (br) {
    if (!ids.brOnly) return unavailable
    return { id: ids.brOnly, events: [onBlastRadiusPage ? "br-signup-blastradius-page" : "br-signup-subscribe-page"] }
  }
  if (!ids.saiOnly) return unavailable
  return { id: ids.saiOnly, events: [] }
}

document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll("[data-free-signup]").forEach((form) => {
    const status = form.querySelector(".free-signup-status")
    const button = form.querySelector("button[type=submit]")
    let sending = false

    const say = (text, kind) => {
      if (!status) return
      status.textContent = text
      status.dataset.kind = kind || ""
    }

    form.addEventListener("submit", async (e) => {
      e.preventDefault()
      if (sending) return

      // Blast Radius / SAI sign-up (WEB-51): the ticked boxes pick which Kit
      // form gets the post, and which Fathom events a success fires.
      if (form.dataset.newsletterSignup) {
        const pick = pickNewsletterForm(form)
        if (!pick.id) {
          say(pick.error, "error")
          return
        }
        form.action = `https://app.kit.com/forms/${pick.id}/subscriptions`
        form.dataset.fathomEvent = pick.events.join(",")
      }
      sending = true
      // Measure the form before "Sending…" adds a line to it, so the
      // thank-you swap holds the form's own height (WEB-34).
      const formHeight = form.offsetHeight
      if (button) button.disabled = true
      say("Sending…")

      let result
      try {
        const response = await fetch(form.action, {
          method: "POST",
          body: new FormData(form),
          headers: { Accept: "application/json" },
        })
        result = await response.json().catch(() => ({}))
        if (!response.ok && !result.status) result.status = "failed"
      } catch (_networkError) {
        // Couldn't reach Kit from here: let the browser post it instead.
        form.submit()
        return
      }

      if (result.status === "success") {
        // One name, or several separated by commas. No personal data.
        const names = (form.dataset.fathomEvent || "").split(",").filter(Boolean)
        if (window.fathom?.trackEvent) names.forEach((n) => window.fathom.trackEvent(n))

        const next = form.dataset.successUrl
        if (next) {
          // Give Fathom a moment to send the event before leaving the page.
          setTimeout(() => { window.location.href = next }, 300)
          return
        }
        // A form with its own thank-you panel (the Cascadras form, WEB-32)
        // swaps it in for its fields. The rest show the success line.
        const panel = form.querySelector("[data-success-panel]")
        // Hold the panel form at its height so nothing below it moves
        // (WEB-34).
        if (panel) form.style.minHeight = `${formHeight}px`
        form.classList.add("is-done")
        if (panel) {
          say("")
          panel.hidden = false
          panel.focus()
          return
        }
        say(form.dataset.successMessage || "Thanks. Check your inbox.", "success")
        return
      }

      // Not a clear success: Kit may answer 200 with a failure body or a
      // page we can't read. Post the form the plain way and let Kit handle
      // it, rather than drop the signup behind an error line.
      console.warn("Kit did not confirm the signup; posting the form directly.", result)
      form.submit()
    })
  })
})
