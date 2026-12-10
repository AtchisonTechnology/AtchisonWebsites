---
title: "The Cheapest Outage Is the One You Planned"
subtitle: "For a lot of the systems you run, accepting a little downtime beats paying to avoid all of it."
author: "Lee Atchison"
status: published
created: 2026-10-30
date: 2027-02-16
published_on:

series: "Every Nine Has a Price"
series_position: 6

sai_url:
email_sent:
linkedin_url:

hero_image: the-cheapest-outage.png

meta_description: "Zero-downtime machinery is expensive to build and run. For systems that aren't business-critical, a planned outage is often the cheaper choice."
slug: the-cheapest-outage
description: >
  Zero-downtime deploys and migrations are the right standard for
  business-critical systems. For everything else, they can cost far more
  than the downtime they prevent. When a planned outage is the better
  availability decision, and how to plan one well.
categories:
  - "Availability & Resilience"
  - "Cloud Strategy & Economics"

---

# The Cheapest Outage Is the One You Planned

*For a lot of the systems you run, accepting a little downtime beats paying to avoid all of it.*

---

Some of your systems should go down on purpose.

That sounds strange coming from me. Three years ago I wrote that [planned outages are still outages](https://softwarearchitectureinsights.com/posts/planned-outages-are-still-outages/?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=body), and that the fix is maintenance your customers never notice. I still believe that, for the systems I was writing about.

Those were business-critical systems. Think large-scale SaaS, checkout, payments, and anything else where every minute of downtime costs money you can count. For them, zero downtime is the standard, and the price is worth paying.

Most companies also run a lot of systems that aren't like that. This article is about those.

## Zero Downtime Has a Price

Keeping a system up while you change it takes real machinery.

Blue-green or rolling deploys need spare capacity and careful routing. Schema changes have to run online, often in several steps, with the old and new versions of the code living side by side. Some data migrations need dual writes and a backfill that runs for days.

All of that is worth it when downtime is expensive. All of it costs engineering time to build, more time to maintain, and extra infrastructure while it runs.

For an internal reporting tool, a back-office admin app, or a batch system that runs overnight, that machinery can cost more every year than the downtime it prevents. Nobody would notice that tool being down for thirty minutes on a Sunday. The team building the zero-downtime migration would notice the three extra weeks of work.

## Planned Downtime Is Cheaper Downtime

A planned outage isn't the same as an unplanned one, even when it lasts just as long.

Another weird statement, especially since I usually push the opposite. But remember, we are not talking about our mission-critical services here. We're talking about the next tier down in availability needs.

For these lower-tier services, a planned outage is much easier than an unplanned outage.

You choose when it happens. Earlier in this series, I showed in [An Hour of Downtime Has a Price Too](https://softwarearchitectureinsights.com/posts/an-hour-of-downtime/?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=body) that the price of an hour of downtime depends on when it lands. A planned outage lands at the cheapest hour you have.

People hear about it first. The users who depend on the system know when and for how long, so nobody files a ticket or escalates.

And the team is ready. The right people are awake and watching, the rollback plan is written, and nobody is debugging blind at an hour they didn't expect.

Compare that with an unplanned outage of the same length. It hits at a random time, surprises everyone, and pulls the team off whatever they were doing. The minutes are the same, and almost everything else is worse.

## Where This Advice Stops

This is not permission to skip zero downtime everywhere. If a system makes money every minute it's up, or a customer's own uptime depends on yours, the 2024 standard still applies. Pay for it.

The line runs through your service tiers. Tier 1 and customer-facing Tier 2 services get zero downtime. For Tier 3 and below, a planned window is usually the better deal.

The mistake is applying one standard to every system because nobody stopped to price the difference.

## Spend the Savings Where It Matters

Every dollar you don't spend on zero-downtime machinery for a back-office tool is a dollar you can spend on a system that needs it. Three weeks of migration work on the admin tool is three weeks nobody spent hardening the checkout path.

Each nine, each standby, each retry and each second region has a price. Paying it everywhere means paying too much in places where it buys you nothing.

A planned outage is the cheapest availability decision you can make, as long as you make it on purpose.

## Plan One Outage This Quarter

Go through the systems your team owns and mark each one. Does it need zero downtime, or does it just have it because that's how everything gets built?

For one system in the second group, add up what its zero-downtime deploys and migrations cost each year in engineering time and infrastructure. Compare that with a monthly maintenance window, announced in advance, at your quietest hour.

If the window wins, take that comparison to the people who use the system. Most of them will happily trade an hour a month for features they've been waiting on.

My course *Architecting for Cost* builds this habit in "Trade-off, Not Reduction." It treats every cost decision as a question about what the money buys. That way you spend it where it matters, and stop spending it where it doesn't.

The course is $495 through February 21, $200 off the regular price. [Start the course here.](https://atchisonacademy.com/courses/architecting-for-cost/every-nine/?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=cta)

*This is the last entry in Every Nine Has a Price. Thanks for reading the series.*

P.S. Paying the same uptime price for every system means overpaying for some of them. Want help sorting which systems need zero downtime and which just inherited the requirement? [Here's how I work with teams](https://leeatchison.com/consulting/?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=cta).

---

*Lee Atchison is a software architect and author who helps companies architect and operate AI-powered SaaS at scale. He is the author of [The Software Conductor](https://thesoftwareconductor.com/?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=bio) and the O'Reilly book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=bio), and was the founder and CTO of Product Genius, an AI startup. He teaches [software architecture and cloud courses](https://leeatchison.com/courses?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=bio) through Coursera, LinkedIn Learning, and O'Reilly. He writes about software architecture, cloud systems, and AI at [Software Architecture Insights](https://softwarearchitectureinsights.com/?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=bio), and [works with organizations](https://leeatchison.com/contact?utm_source=sai-email&utm_medium=email&utm_campaign=the-cheapest-outage&utm_content=bio) on cloud modernization, AI enablement, and architecture strategy.*
