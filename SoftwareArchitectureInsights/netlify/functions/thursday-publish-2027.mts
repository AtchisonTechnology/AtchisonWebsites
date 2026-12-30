// @ts-ignore
import type { Config } from "@netlify/functions"

// One-off builds for the two Thursday sends in 2027 (Thu Feb 4 and Thu Mar 25,
// 15:00Z). The Tuesday function (weekly-publish.mts) does not run on a
// Thursday, and the article's page must be live before the send.
//
// Uses the same BUILD_HOOK_URL env var as weekly-publish.mts, so there is
// nothing new to set up in Netlify.
//
// Cron cannot name two exact dates, so the schedule below fires on the 4th
// and 25th of February and March, every year. The check in the handler lets
// only the two real dates through (2027-02-04 and 2027-03-25, UTC) and does
// nothing otherwise. 10:00Z is 2:00 am PST on Feb 4 and 3:00 am PDT on
// Mar 25, so the Pacific date is the same as the UTC date and the article
// dated that day passes the future-date filter.
//
// REMOVE after Mar 25, 2027: delete this file.
const RUN_DATES = ["2027-02-04", "2027-03-25"]

export default async (_req: Request) => {
  const today = new Date().toISOString().slice(0, 10)
  if (!RUN_DATES.includes(today)) {
    console.log(`thursday-publish-2027: ${today} is not a run date, doing nothing.`)
    return
  }

  // @ts-ignore
  const hookUrl = Netlify.env.get("BUILD_HOOK_URL")
  if (!hookUrl) {
    console.error("thursday-publish-2027: BUILD_HOOK_URL is not set — see weekly-publish.mts for setup.")
    return
  }

  const res = await fetch(hookUrl, { method: "POST" })
  console.log(`thursday-publish-2027: triggered build hook for ${today} (status ${res.status}).`)
}

export const config: Config = {
  schedule: "0 10 4,25 2,3 *",
}
