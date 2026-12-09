---
title: "Multi-Region Is a Business Decision"
subtitle: "Running in a second region is the most expensive availability choice most teams make. Engineers usually make it alone."
author: "Lee Atchison"
status: published
created: 2026-10-30
date: 2027-02-09
published_on:

series: "Every Nine Has a Price"
series_position: 5

sai_url:
email_sent:
linkedin_url:

hero_image: multi-region-is-a-business-decision.png

meta_description: "A second region can nearly double what a system costs, and engineers usually decide alone. Who should sign off, and when it's worth it."
slug: multi-region-is-a-business-decision
description: >
  A second region means duplicate infrastructure, duplicate data, a
  data-transfer bill on every write that crosses the boundary, and a lot
  more operational work. Engineers usually make the call alone. What
  multi-region really costs, who should sign off on it, and the cheaper
  options that cover most of the risk.
categories:
  - "Availability & Resilience"
  - "Cloud Strategy & Economics"

---

# Multi-Region Is a Business Decision

*Running in a second region is the most expensive availability choice most teams make. Engineers usually make it alone.*

---

Every few years a major cloud region has a bad day, and the next morning a lot of teams start drawing a second region on the whiteboard.

It feels like the responsible thing to do. Usually nobody outside engineering is asked whether it's worth the money.

Multi-region is the biggest availability bill most companies will ever sign up for. It deserves a signature from someone who owns the business risk, and an architect who can tell them what it costs.

## What a Second Region Costs

Start with the infrastructure. In an active-active setup, both regions run enough capacity to carry the full load alone, because either one might have to. That can come close to doubling your compute bill for that system.

Active-passive is cheaper, since the standby can run smaller and scale up when it's needed. Cheaper isn't free. You still pay for the standby every month, and you still need it to actually work when you call on it.

Then there's the data. Every database, bucket and queue that matters has to exist in both regions, kept in sync. You pay to store it twice.

You also pay to move it. Most cloud providers charge for data that crosses a region boundary, and replication crosses it on every write. For a write-heavy system, that data-transfer line can grow into one of the larger numbers on the bill, and it grows every time your traffic does.

The last cost doesn't show up on the cloud bill at all. Two regions mean deploy pipelines that handle both, failover you have to test, and consistency problems your team didn't have before. Every new feature now has a second-region question attached, and that slows the team down.

## Who Should Decide

In most companies, an engineer or an architect makes this call. Sometimes it's in a design doc. Sometimes it's a line in a planning meeting after an outage.

An engineer is the wrong person to make that call, even a good one.

The decision is a trade between two business numbers. On one side is what a regional outage would cost you, which you can work out the way I described in [An Hour of Downtime Has a Price Too](https://softwarearchitectureinsights.com/posts/an-hour-of-downtime/?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=body). On the other is what a second region costs to build and run, every month, for years.

Engineers can calculate both numbers. Choosing which one matters more is a different job. That belongs to whoever owns the risk, usually a product or business leader, with finance in the room.

So bring them both numbers, and ask them to pick.

## When It's Worth It

Sometimes the answer is yes.

Add up what a regional outage would cost you, and multiply by how often you expect one. If that expected loss over a few years is more than the second region costs over the same years, buy it. The same goes when a regulator or a contract requires you to keep running through the loss of a region. Then the decision is already made, and the job is to do it well.

Latency is another good reason. If you have customers on three continents, serving them from nearby can be worth the cost on its own. Notice that's a different decision, with different numbers, and different technical ramifications, and it should be argued on its own terms.

## The Cheaper Options

For a lot of systems, the answer is somewhere in the middle. Running across several zones inside one region handles the failures you'll see most often, at a fraction of the cost of a second region. Pair that with backups stored in another region and a recovery plan you've rehearsed.

You won't survive a regional outage without downtime. You will survive it, and you'll know roughly how long it takes to come back, because you practiced.

For many businesses, a few hours of downtime once every few years is a price they'd gladly pay instead of a second region every month. They just need someone to put both numbers on the table.

## Take It to the Decision-Maker This Week

If you already run in two regions, find the decision that put you there. Who made it, and what did they know about the cost?

If you're considering it, write a one-page summary. Put the monthly cost of the second region on one side, including data transfer and team time. Put the cost of a regional outage on the other, along with how often you expect one, over the same number of years.

Then take that page to whoever owns the business risk, and let them choose.

My course *Architecting for Cost* covers this in "Translating a Design Trade-off Into a Finance Argument." It shows how to put an engineering choice in terms your finance team can weigh. Then the conversation with the decision-maker gets a lot shorter.

The course is $495 through February 21, $200 off the regular price. [You can find it here.](https://atchisonacademy.com/courses/architecting-for-cost/every-nine/?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=cta)

*Next week, the last entry in the series: when the cheapest availability decision is to plan the outage.*

P.S. A second region is the biggest availability bill most companies ever sign up for. If one is on your roadmap, [here's how I work with teams](https://leeatchison.com/consulting/?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=cta).

---

*Lee Atchison is a software architect and author who helps companies architect and operate AI-powered SaaS at scale. He is the author of [The Software Conductor](https://thesoftwareconductor.com/?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=bio) and the O'Reilly book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=bio), and was the founder and CTO of Product Genius, an AI startup. He teaches [software architecture and cloud courses](https://leeatchison.com/courses?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=bio) through Coursera, LinkedIn Learning, and O'Reilly. He writes about software architecture, cloud systems, and AI at [Software Architecture Insights](https://softwarearchitectureinsights.com/?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=bio), and [works with organizations](https://leeatchison.com/contact?utm_source=sai-email&utm_medium=email&utm_campaign=multi-region-is-a-business-decision&utm_content=bio) on cloud modernization, AI enablement, and architecture strategy.*
