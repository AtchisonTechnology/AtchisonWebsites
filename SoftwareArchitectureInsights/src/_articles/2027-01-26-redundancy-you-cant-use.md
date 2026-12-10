---
title: "You're Paying for Redundancy You Can't Use"
subtitle: "A standby that shares a failure mode with the primary costs the same every month. It just never saves you."
author: "Lee Atchison"
status: published
created: 2026-10-30
date: 2027-01-26
published_on:

series: "Every Nine Has a Price"
series_position: 3

sai_url:
email_sent:
linkedin_url:

hero_image: redundancy-you-cant-use.png

meta_description: "Redundancy only protects you when the copies fail independently. When they share a failure mode, you pay for every copy and get the protection of one."
slug: redundancy-you-cant-use
description: >
  Redundancy math assumes the copies fail independently. When a standby
  shares a failure mode with the primary, through one maintenance procedure,
  one config push or one control plane, you pay for every copy and get the
  protection of one. How to find the redundancy you can't use, and what it
  costs you.
categories:
  - "Availability & Resilience"
  - "Cloud Strategy & Economics"

---

# You're Paying for Redundancy You Can't Use

*A standby that shares a failure mode with the primary costs the same every month. It just never saves you.*

---

Redundancy is the easiest availability spend to approve. Two of everything sounds safe, and the bill for the second copy shows up looking like insurance.

Some of that insurance will never pay out.

Last November, on the [*Software Architecture Insights* podcast](https://softwarearchitectureinsights.com/podcast/teardown-redundancy-assumes-independence/?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=body), I took apart Google Cloud's us-central1-b outage. Google had real redundancy in that zone, with multiple routers, separate fiber paths and independent power.

Then one maintenance procedure unplugged every fiber path, one after another, in thirteen minutes. The zone was down for over four hours. Every redundant path was in place the whole time.

The episode tells that story. This article is about the bill.

## The Math Only Works When Failures Are Independent

Two components that are each up 99% of the time give you about four nines together, because both have to fail at once to take you down. That multiplication assumes they fail independently. Remove that assumption and the math collapses.

If one thing can take out both copies, your two components are one component that costs twice as much. The diagram still says four nines, even though the real number is now whatever that one shared piece gives you.

You're still paying for both copies, every month.

## Where Copies Stop Being Independent

In us-central1-b, it was a maintenance procedure that tied the copies together, and there are plenty of other ways it happens. A config push that goes to every region at once. A certificate rotation that touches every node in the fleet before anyone checks the first one.

A rolling deploy that sweeps every zone without pausing. Any runbook with "repeat for each" in it.

Shared dependencies do the same thing. Your primary and standby databases sit in different zones, but both rely on the same DNS provider, the same identity service, or the same control plane to fail over. When that shared piece breaks, the standby is unreachable at exactly the moment you need it.

Then there's the boring stuff. Two "redundant" servers in the same rack, on the same power circuit, behind the same switch.

None of these show up in a design review. The diagram has two boxes, so everyone assumes two chances.

## What It Costs You

Every redundant copy has a monthly price. Compute, storage, licenses, replication traffic, and the engineering time to keep it in sync and test it.

When the copy shares a failure mode with the primary, you pay that whole price and get no protection against that failure. You still get value for the failures the copies don't share.

The shared failure is often the most likely one. Hardware rarely fails in two zones at once, while people, procedures and config pushes reach everywhere all the time.

So the real accounting for any redundant setup has two columns. What you pay for the copy, and which failures it actually protects you from.

## When Two Copies Are Still Right

Redundancy still matters. Independent copies are the best tool we have for surviving hardware failures, zone outages and plain bad luck.

The usual fix is to break the link between the copies you already have, without buying another one.

Put a wait between steps in any procedure that touches every copy. Make deploys and config pushes stop and check health before moving to the next zone. Give the standby its own path to fail over that doesn't depend on the thing that just broke.

Try this with the team that owns the standby. Ask how they'd fail over if the identity service were down. If the answer starts with "log in to the console," you've found a shared dependency.

Every one of those changes costs less than a third copy, and adding a sequencing rule in a work order is even cheaper.

## Find One Shared Failure

Pick one system you pay to run redundantly, and list the copies with what each one costs per month. Then list everything that can touch all of them at once. Procedures, deploys, config pushes, shared services, shared hardware.

For each item on that list, ask what happens if it does exactly what it's designed to do, all the way to the last copy. If nothing stops it, you've found redundancy you're paying for and can't use.

Fix the cheapest one first.

My course *Architecting for Cost* covers this in "Designing for Peak, Paying for Trough." That lesson treats your standby and headroom as design decisions with a monthly invoice attached. Then you can decide which ones are worth paying for.

The course is $495 through February 21, $200 off the regular price. [Take a look at it here.](https://atchisonacademy.com/courses/architecting-for-cost/every-nine/?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=cta)

*Next in the series: the retry policy that multiplies your bill during the incidents it's meant to handle.*

P.S. Shared failure modes are much easier to spot from outside the team that built the system. If you'd like help finding yours, [here's how I work with teams](https://leeatchison.com/consulting/?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=cta).

---

*Lee Atchison is a software architect and author who helps companies architect and operate AI-powered SaaS at scale. He is the author of [The Software Conductor](https://thesoftwareconductor.com/?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=bio) and the O'Reilly book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=bio), and was the founder and CTO of Product Genius, an AI startup. He teaches [software architecture and cloud courses](https://leeatchison.com/courses?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=bio) through Coursera, LinkedIn Learning, and O'Reilly. He writes about software architecture, cloud systems, and AI at [Software Architecture Insights](https://softwarearchitectureinsights.com/?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=bio), and [works with organizations](https://leeatchison.com/contact?utm_source=sai-email&utm_medium=email&utm_campaign=redundancy-you-cant-use&utm_content=bio) on cloud modernization, AI enablement, and architecture strategy.*
