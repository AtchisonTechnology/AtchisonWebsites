// @ts-ignore
import type { Config } from "@netlify/functions"
import { timingSafeEqual } from "node:crypto"
import data from "../../src/_data/newsletters.json" with { type: "json" }

// The newsletter subscription page's server half (PNW Ferry #1002).
// /newsletters/ (src/newsletters.erb) calls this; it turns a reader's Kit tags
// on and off. The Kit key lives only in the KIT_API_KEY environment variable
// on Netlify (Functions scope) and never reaches the browser or the repo.
//
//   GET  /api/newsletters?id=<kit subscriber id>&e=<email>
//        -> { newsletters: [{ key, name, line, on, on_message, off_message }] }
//   POST /api/newsletters  { id, e, key, on: true|false }
//        -> the same list, after the change, plus { changed: key }
//
// Who the reader is: the email-footer link carries Kit's own subscriber id and
// email ({{ subscriber.id }}, {{ subscriber.email_address }}). Both must match
// Kit's record, so an id alone does nothing. Kit's Liquid cannot sign a link,
// so this is the strongest check available from inside an email. All checking
// is in verifyReader(), so a stronger token can replace it in one place.
//
// Sign-up (PNW Ferry #1035), for the forms on /blastradius/ and /subscribe/:
//
//   POST /api/newsletters  { action: "subscribe", email, sai: bool, sbr: bool, website: "" }
//        -> { ok: true }
//
// Creates the Kit subscriber (upsert), adds the tag of each newsletter ticked,
// adds no-auto-sai when SAI is not ticked (Kit's New Subscriber automation
// would otherwise add SAI after 5 minutes), then adds the subscriber to the
// site's Kit form so Kit sends its confirmation email. "website" is a hidden
// honeypot field: bots fill it, people do not. The answer never says whether
// the address was already known.
//
// Only tags listed in src/_data/newsletters.json can be changed. Nobody is
// ever unsubscribed here; that is Kit's own link.

const KIT = "https://api.kit.com/v4"
const list = data.newsletters as Array<{
  key: string
  name: string
  line: string
  tag_id: number
  on_message: string
  off_message: string
  on_remove_tag_names?: string[]
}>

const subscribeCfg = (data as any).subscribe as { form_uid: string; no_auto_sai_tag_id: number }

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json", "cache-control": "no-store" },
  })

// @ts-ignore
const apiKey = () => Netlify.env.get("KIT_API_KEY") as string | undefined

async function kit(method: string, path: string, body?: unknown) {
  return fetch(`${KIT}${path}`, {
    method,
    headers: {
      "X-Kit-Api-Key": apiKey() as string,
      Accept: "application/json",
      ...(body === undefined ? {} : { "Content-Type": "application/json" }),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  })
}

async function formIdByUid(uid: string): Promise<number | null> {
  let after = ""
  for (let i = 0; i < 20; i++) {
    const res = await kit("GET", `/forms${after ? `?after=${after}` : ""}`)
    if (!res.ok) return null
    const body = await res.json()
    const hit = (body.forms ?? []).find((f: any) => f.uid === uid)
    if (hit) return hit.id
    if (!body.pagination?.has_next_page) return null
    after = body.pagination.end_cursor
  }
  return null
}

// The subscribe action. Returns an error Response, or null on success.
async function subscribe(b: any): Promise<Response | null> {
  if (typeof b.website === "string" && b.website !== "") return null // honeypot: look done, do nothing
  const email = typeof b.email === "string" ? b.email.trim() : ""
  if (email.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return json({ error: "bad_email" }, 400)
  const wantSai = b.sai === true
  const wantSbr = b.sbr === true
  if (!wantSai && !wantSbr) return json({ error: "pick_one" }, 400)

  const res = await kit("POST", "/subscribers", { email_address: email })
  if (!res.ok) throw new Error(`kit create subscriber ${res.status}`)
  const sid = String((await res.json()).subscriber?.id ?? "")
  if (!/^\d{1,15}$/.test(sid)) throw new Error("kit create subscriber: no id")

  const tagIds: number[] = []
  for (const n of list) if ((n.key === "sai" && wantSai) || (n.key === "sbr" && wantSbr)) tagIds.push(n.tag_id)
  if (!wantSai) tagIds.push(subscribeCfg.no_auto_sai_tag_id)
  for (const id of tagIds) {
    const r = await kit("POST", `/tags/${id}/subscribers/${sid}`)
    if (!r.ok) throw new Error(`kit add tag ${id} ${r.status}`)
  }
  if (wantSbr) {
    for (const name of list.find((n) => n.key === "sbr")?.on_remove_tag_names ?? []) {
      const tid = await tagIdByName(name)
      if (tid) await kit("DELETE", `/tags/${tid}/subscribers/${sid}`)
    }
  }
  // Tags first, then the form: the New Subscriber automation reads the tags
  // five minutes after the form sign-up.
  const formId = await formIdByUid(subscribeCfg.form_uid)
  if (!formId) throw new Error("kit form not found")
  const f = await kit("POST", `/forms/${formId}/subscribers/${sid}`)
  if (!f.ok) throw new Error(`kit add to form ${f.status}`)
  return null
}

function sameEmail(a: string, b: string) {
  const x = Buffer.from(a.trim().toLowerCase())
  const y = Buffer.from(b.trim().toLowerCase())
  return x.length === y.length && timingSafeEqual(x, y)
}

// Returns the subscriber id (as a string) if id and email match Kit's record.
async function verifyReader(id: unknown, email: unknown): Promise<string | null> {
  const sid = String(id ?? "")
  if (!/^\d{1,15}$/.test(sid) || typeof email !== "string" || !email) return null
  const res = await kit("GET", `/subscribers/${sid}`)
  if (!res.ok) return null
  const sub = (await res.json()).subscriber
  if (!sub || !sub.email_address || !sameEmail(sub.email_address, email)) return null
  return sid
}

async function readerTagIds(sid: string): Promise<Set<number>> {
  const ids = new Set<number>()
  let after = ""
  for (let i = 0; i < 20; i++) {
    const res = await kit("GET", `/subscribers/${sid}/tags${after ? `?after=${after}` : ""}`)
    if (!res.ok) throw new Error(`kit tags ${res.status}`)
    const body = await res.json()
    for (const t of body.tags ?? []) ids.add(t.id)
    if (!body.pagination?.has_next_page) break
    after = body.pagination.end_cursor
  }
  return ids
}

async function tagIdByName(name: string): Promise<number | null> {
  let after = ""
  for (let i = 0; i < 20; i++) {
    const res = await kit("GET", `/tags${after ? `?after=${after}` : ""}`)
    if (!res.ok) return null
    const body = await res.json()
    const hit = (body.tags ?? []).find((t: any) => t.name === name)
    if (hit) return hit.id
    if (!body.pagination?.has_next_page) return null
    after = body.pagination.end_cursor
  }
  return null
}

async function view(sid: string, extra: Record<string, unknown> = {}) {
  const have = await readerTagIds(sid)
  return json({
    newsletters: list.map((n) => ({
      key: n.key,
      name: n.name,
      line: n.line,
      on: have.has(n.tag_id),
      on_message: n.on_message,
      off_message: n.off_message,
    })),
    ...extra,
  })
}

export default async (req: Request) => {
  if (!apiKey()) {
    console.error("newsletters: KIT_API_KEY is not set (Netlify env var, Functions scope).")
    return json({ error: "unavailable" }, 503)
  }
  try {
    if (req.method === "GET") {
      const q = new URL(req.url).searchParams
      const sid = await verifyReader(q.get("id"), q.get("e"))
      return sid ? await view(sid) : json({ error: "unknown_reader" }, 403)
    }
    if (req.method === "POST") {
      const b = await req.json().catch(() => ({}))
      if (b.action === "subscribe") return (await subscribe(b)) ?? json({ ok: true })
      const sid = await verifyReader(b.id, b.e)
      if (!sid) return json({ error: "unknown_reader" }, 403)
      const n = list.find((x) => x.key === b.key)
      if (!n || typeof b.on !== "boolean") return json({ error: "bad_request" }, 400)

      const res = await kit(b.on ? "POST" : "DELETE", `/tags/${n.tag_id}/subscribers/${sid}`)
      if (!res.ok) throw new Error(`kit tag change ${res.status}`)
      if (b.on) {
        for (const name of n.on_remove_tag_names ?? []) {
          const tid = await tagIdByName(name)
          if (tid) await kit("DELETE", `/tags/${tid}/subscribers/${sid}`)
        }
      }
      return await view(sid, { changed: n.key })
    }
    return json({ error: "method_not_allowed" }, 405)
  } catch (err) {
    console.error("newsletters:", (err as Error).message)
    return json({ error: "failed" }, 502)
  }
}

export const config: Config = { path: "/api/newsletters" }
