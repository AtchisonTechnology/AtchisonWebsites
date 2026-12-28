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

  // Only collapse the nav once we know the script is running, so a failed
  // script leaves a plain visible nav rather than an unreachable one.
  header.setAttribute("data-nav-enhanced", "")

  const setOpen = (open) => {
    nav.classList.toggle("is-open", open)
    toggle.setAttribute("aria-expanded", String(open))
    toggle.setAttribute("aria-label", open ? "Close menu" : "Open menu")
  }

  const isOpen = () => toggle.getAttribute("aria-expanded") === "true"

  toggle.addEventListener("click", () => setOpen(!isOpen()))

  // Close on link tap, Escape, or a click outside the header.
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

  // Widening past the breakpoint reveals the desktop nav; drop the open state
  // so the toggle is not left reading "expanded". Listen on resize as well as
  // the media query, since a change event is not guaranteed for every path
  // that alters the viewport.
  const wide = window.matchMedia("(min-width: 821px)")
  const syncToViewport = () => {
    if (wide.matches && isOpen()) setOpen(false)
  }
  wide.addEventListener("change", syncToViewport)
  window.addEventListener("resize", syncToViewport)
})

// AI-Native self-assessment checklist: live count + score band highlight
document.addEventListener("DOMContentLoaded", () => {
  const checklist = document.querySelector("[data-ain-checklist]")
  if (!checklist) return

  const boxes     = checklist.querySelectorAll('input[type="checkbox"]')
  const countEl   = checklist.querySelector("[data-ain-count]")
  const labelEl   = checklist.querySelector("[data-ain-band]")
  const bandEls   = document.querySelectorAll("[data-ain-band-range]")

  const bandFor = (n) => (n >= 13 ? "13-16" : n >= 7 ? "7-12" : "0-6")
  const messageFor = (n) => {
    if (n === 0) return "Check the boxes you can honestly answer yes to."
    if (n >= 13) return "Your architecture accounts for what AI is."
    if (n >= 7)  return "Uneven. Find the weakest property and start there."
    return "You have bolt-on AI. Start with the eval set."
  }

  const update = () => {
    const checked = Array.from(boxes).filter((b) => b.checked).length
    countEl.textContent = checked
    labelEl.textContent = messageFor(checked)

    const active = checked === 0 ? null : bandFor(checked)
    bandEls.forEach((el) => {
      el.classList.toggle("is-active", el.dataset.ainBandRange === active)
    })
  }

  boxes.forEach((b) => b.addEventListener("change", update))
  update()
})

// ============================================================
// Selling pages (Spec0031): sales, offer and supporting pages
// ============================================================

// An ended offer sends the visitor to its sales page (§A7, in-page layer).
// Runs as soon as this deferred script executes, before DOMContentLoaded
// listeners, so an expired offer never gets a chance to sell. The forced 302
// in _redirects takes over from the next deploy after redirect_at.
//
// An offer that hasn't opened yet (data-offer-opens-at, WEB-45) does the same
// until its start. On a deploy preview, ?preview in the URL skips that, so the
// page can be checked early.
;(() => {
  const marker = document.querySelector("[data-offer-redirect-to]")
  if (!marker) return

  const now = Date.now()
  const endsAt = Date.parse(marker.dataset.offerRedirectAt ?? "")
  const opensAt = Date.parse(marker.dataset.offerOpensAt ?? "")
  const previewing = marker.hasAttribute("data-offer-preview-allowed") &&
    new URLSearchParams(window.location.search).has("preview")

  const ended = !Number.isNaN(endsAt) && now >= endsAt
  const notYetOpen = !Number.isNaN(opensAt) && now < opensAt && !previewing
  if (ended || notYetOpen) {
    window.location.replace(marker.dataset.offerRedirectTo)
  }
})()

// A sales page built before its price change (data-price-switch-at, WEB-55)
// carries the new text alongside the old. From that moment, swap it in:
// data-after-text (plain text), data-after-html (HTML), data-after-hide
// (remove) and data-copy-text-after (the Copy button's text). On a deploy
// preview, ?preview=after or ?preview=before forces either side. Runs before
// DOMContentLoaded listeners, so the Buy links and Copy button see the result.
;(() => {
  const marker = document.querySelector("[data-price-switch-at]")
  if (!marker) return

  const switchAt = Date.parse(marker.dataset.priceSwitchAt ?? "")
  const forced = marker.hasAttribute("data-switch-preview-allowed")
    ? new URLSearchParams(window.location.search).get("preview")
    : null
  const switched = forced === "after" || (forced !== "before" && !Number.isNaN(switchAt) && Date.now() >= switchAt)
  if (!switched) return

  document.querySelectorAll("[data-after-text]").forEach((el) => { el.textContent = el.dataset.afterText })
  document.querySelectorAll("[data-after-html]").forEach((el) => { el.innerHTML = el.dataset.afterHtml })
  // The launch sale's Buy links go back to the plain product link (task 2338).
  document.querySelectorAll("[data-after-href]").forEach((el) => { el.setAttribute("href", el.dataset.afterHref) })
  document.querySelectorAll("[data-copy-text-after]").forEach((el) => { el.dataset.copyText = el.dataset.copyTextAfter })
  document.querySelectorAll("[data-after-hide]").forEach((el) => el.remove())
})()

// Buy links (§A8). Each [data-buy] link already carries this page's own
// utm_ tags. Copy any utm_* parameters the visitor arrived with onto it, so
// the newsletter or LinkedIn source survives to checkout. Arrival
// parameters win over the page's defaults. Each click also fires the page's
// Fathom event, so traffic and Buy clicks can be compared per page.
document.addEventListener("DOMContentLoaded", () => {
  const links = document.querySelectorAll("a[data-buy]")
  if (links.length === 0) return

  const arrival = [...new URLSearchParams(window.location.search)]
    .filter(([key]) => key.startsWith("utm_"))

  links.forEach((link) => {
    if (arrival.length > 0) {
      const url = new URL(link.href)
      arrival.forEach(([key, value]) => url.searchParams.set(key, value))
      link.href = url.toString()
    }

    link.addEventListener("click", () => {
      const name = link.dataset.fathomEvent
      if (name && window.fathom?.trackEvent) window.fathom.trackEvent(name)
    })
  })
})

// Kit checkout on first interaction (WEB-41). commerce.js preloads a hidden
// checkout frame for every [data-commerce] link as soon as it runs, and those
// frames pull in Stripe and hCaptcha: over 10 s of blocking time on a phone
// when it loaded at page open. So _page.erb only names the script, in
// [data-kit-commerce-src], and it is added here on the first scroll, touch or
// key, or when a Buy link gets hover or focus. commerce.js scans the page for
// [data-commerce] links when it runs, so links already on the page are wired
// up then. A Buy click before that is a plain link to the Kit product page,
// coupon (?promo=) and tracking tags included. Registered after the Buy link
// handler above, so arrival utm_ tags are on the hrefs before Kit reads them.
document.addEventListener("DOMContentLoaded", () => {
  const marker = document.querySelector("[data-kit-commerce-src]")
  if (!marker) return

  const windowEvents = ["scroll", "touchstart", "keydown"]
  const linkEvents = ["pointerover", "focusin"]
  const links = document.querySelectorAll("[data-commerce]")

  const load = () => {
    windowEvents.forEach((type) => window.removeEventListener(type, load))
    links.forEach((link) => linkEvents.forEach((type) => link.removeEventListener(type, load)))
    if (document.querySelector("script[data-kit-commerce]")) return
    const script = document.createElement("script")
    script.src = marker.dataset.kitCommerceSrc
    script.async = true
    script.setAttribute("data-kit-commerce", "")
    document.body.appendChild(script)
  }

  windowEvents.forEach((type) => window.addEventListener(type, load, { passive: true }))
  links.forEach((link) => linkEvents.forEach((type) => link.addEventListener(type, load)))
})

// Fire a Fathom event. Fathom's script is deferred and loads from its CDN,
// so if it isn't ready yet, try again on window load rather than dropping
// the event.
const trackFathomEvent = (name) => {
  if (!name) return
  if (window.fathom?.trackEvent) {
    window.fathom.trackEvent(name)
  } else if (document.readyState !== "complete") {
    window.addEventListener("load", () => window.fathom?.trackEvent?.(name), { once: true })
  }
}

// Kit signup forms (WEB-17, WEB-19). Kit draws each form into
// [data-kit-form] and, on a good submit, fills its success alert in place
// (no redirect). When that message appears, once:
// - if the box sets data-success-message, show that text instead of the
//   message set on the form in Kit (WEB-19: Kit's default "confirm your
//   subscription" text is wrong for a form with no double opt-in). The
//   observer runs before the browser paints, so Kit's text never shows;
// - fire the form's Fathom event (data-fathom-event).
document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll("[data-kit-form]").forEach((box) => {
    const name = box.dataset.fathomEvent
    const message = box.dataset.successMessage
    let fired = false

    const successAlerts = () =>
      [...box.querySelectorAll('.formkit-alert-success, [data-element="success"]')]
        .filter((el) => el.textContent.trim() !== "")

    const observer = new MutationObserver(() => {
      const alerts = successAlerts()
      if (fired || alerts.length === 0) return
      fired = true
      observer.disconnect()
      if (message) alerts.forEach((el) => { el.textContent = message })
      trackFathomEvent(name)
      box.dispatchEvent(new CustomEvent("kit-form-success", { bubbles: true }))
    })
    observer.observe(box, { childList: true, subtree: true, characterData: true, attributes: true })
  })
})

// Webinar replay email gate (WEB-23). Only on a page that set kit_form_uid:
// a good submit on the form inside [data-webinar-gate] hides the gate and
// reveals every [data-webinar-unlock] (the replay and slides buttons, and
// Resources) in place. Focus moves to the first revealed link so keyboard
// and screen reader users land on what they just unlocked.
document.addEventListener("kit-form-success", (event) => {
  const gate = event.target.closest("[data-webinar-gate]")
  if (!gate) return

  const unlocked = document.querySelectorAll("[data-webinar-unlock]")
  unlocked.forEach((el) => { el.hidden = false })
  gate.hidden = true
  unlocked[0]?.querySelector("a")?.focus()
})

// Webinar registration (WEB-22). A good submit on the form inside
// [data-webinar-register] reveals its Add to calendar link in place. The
// success text itself is set by the generic Kit handler above.
document.addEventListener("kit-form-success", (event) => {
  const register = event.target.closest("[data-webinar-register]")
  if (!register) return

  register.querySelector("[data-webinar-calendar]")?.removeAttribute("hidden")
})

// Trailer (§A9). Captions on via texttrack in every case.
//
// [data-trailer-autoplay] (sales and offer page heroes): the player starts
// muted on the visitor's first sign of life (a mouse move, touch, scroll or
// key), not at page open. Vimeo's player script is heavy: loading it at page
// open gave /courses/architecting-for-cost/ 10 s of blocking time on a
// phone (WEB-41 §6). The poster and play button show until then, and a click
// on the play button still starts it at once, with sound. Vimeo's player
// shows its own Unmute button for the muted start.
//
// Otherwise, or when the visitor prefers reduced motion: click to play. The
// iframe is created only on click, so no Vimeo request happens before then.
document.addEventListener("DOMContentLoaded", () => {
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches

  const loadPlayer = (trailer, { muted }) => {
    const params = new URLSearchParams({ autoplay: "1" })
    if (muted) params.set("muted", "1")
    params.set("texttrack", "en")

    const iframe = document.createElement("iframe")
    iframe.src = `https://player.vimeo.com/video/${trailer.dataset.vimeoId}?${params}`
    iframe.title = "Course trailer"
    iframe.allow = "autoplay; fullscreen; picture-in-picture"
    iframe.allowFullscreen = true
    trailer.replaceChildren(iframe)
    trailer.classList.add("is-playing")
  }

  const firstSignOfLife = ["pointermove", "pointerdown", "touchstart", "scroll", "keydown"]

  document.querySelectorAll("[data-trailer]").forEach((trailer) => {
    trailer.querySelector("button")?.addEventListener("click", () => loadPlayer(trailer, { muted: false }))
    if (!trailer.hasAttribute("data-trailer-autoplay") || reducedMotion) return

    const start = (event) => {
      // A press on the play button is the visitor asking for sound: leave it
      // to the click handler above. Starting muted on pointerdown or
      // touchstart would replace the button before its click ever fires.
      if (event?.target?.closest?.("[data-trailer] button")) return
      firstSignOfLife.forEach((type) => window.removeEventListener(type, start))
      if (!trailer.classList.contains("is-playing")) loadPlayer(trailer, { muted: true })
    }
    firstSignOfLife.forEach((type) => window.addEventListener(type, start, { passive: true }))
  })
})

// Netlify form success events (WEB-25 §8). A form with
// [data-fathom-success] notes its event name in sessionStorage on submit.
// Netlify redirects to the form's thank-you page only once it has accepted
// the submission, and that page carries [data-fathom-success-page]: if the
// note is there, fire the Fathom event once and clear it. A direct visit to
// the thank-you page fires nothing. Fathom's script is deferred, so wait for
// window load before calling it.
;(() => {
  const KEY = "fathom-form-success"

  document.addEventListener("submit", (e) => {
    const name = e.target?.dataset?.fathomSuccess
    if (!name) return
    try { sessionStorage.setItem(KEY, name) } catch (_) { /* storage blocked */ }
  })

  const fire = () => {
    const marker = document.querySelector("[data-fathom-success-page]")
    if (!marker) return
    const name = marker.dataset.fathomSuccessPage
    let pending = null
    try {
      pending = sessionStorage.getItem(KEY)
      sessionStorage.removeItem(KEY)
    } catch (_) { /* storage blocked */ }
    if (pending === name && window.fathom?.trackEvent) window.fathom.trackEvent(name)
  }

  if (document.readyState === "complete") fire()
  else window.addEventListener("load", fire)
})()

// "Need your manager's yes?" Copy button (WEB-36). Copies the message's
// plain text (paragraphs joined by blank lines) from [data-copy-text]. The
// button ships hidden and is shown only when the clipboard API exists;
// without it, the text is still there to select.
document.addEventListener("DOMContentLoaded", () => {
  if (!navigator.clipboard?.writeText) return
  document.querySelectorAll("[data-copy-box]").forEach((box) => {
    const button = box.querySelector("[data-copy-button]")
    const source = box.querySelector("[data-copy-text]")
    if (!button || !source) return
    button.hidden = false
    button.addEventListener("click", () => {
      navigator.clipboard.writeText(source.dataset.copyText).then(() => {
        button.textContent = "Copied"
        button.classList.add("is-copied")
        setTimeout(() => {
          button.textContent = "Copy"
          button.classList.remove("is-copied")
        }, 2000)
      }).catch(() => {})
    })
  })
})
