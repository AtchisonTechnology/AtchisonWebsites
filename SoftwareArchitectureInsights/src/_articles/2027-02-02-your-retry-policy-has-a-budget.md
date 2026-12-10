---
title: "Your Retry Policy Has a Budget"
subtitle: "Retries, timeouts and failover traffic are resilience features. They're also line items, and they spend the most during the incidents they're meant to handle."
author: "Lee Atchison"
status: published
created: 2026-10-30
date: 2027-02-02
published_on:

series: "Every Nine Has a Price"
series_position: 4

sai_url:
email_sent:
linkedin_url:

hero_image: your-retry-policy-has-a-budget.png

meta_description: "Retries, timeouts and failover traffic multiply load and spend, mostly during incidents. How to give your retry policy a budget before an outage spends it for you."
slug: your-retry-policy-has-a-budget
description: >
  Retries and timeouts are there to make a system more available. Stacked
  across layers, they multiply load during the incidents they're meant to
  handle, and your autoscaler bills you for every extra attempt. How retry
  storms turn into cost, and how to give your retry policy a budget.
categories:
  - "Availability & Resilience"
  - "Cloud Strategy & Economics"

---

# Your Retry Policy Has a Budget

*Retries, timeouts and failover traffic are resilience features. They're also line items, and they spend the most during the incidents they're meant to handle.*

---

The database slows down for a few minutes. Nothing breaks, but queries that usually take 20 milliseconds start taking two full seconds.

The services calling it time out and retry. So do the services calling those services, one layer up, and the layer above that. The autoscaler sees CPU climbing and adds instances, which send even more retries.

By the time the database recovers, it can't. It's buried under traffic that the slowdown created. A five-minute blip becomes an hour-long outage, and next month's bill has a spike nobody can explain.

Every one of those retries was added to make the system more available.

## Retries Multiply

One retry policy looks harmless. Try the call, and if it fails, try twice more. That's three attempts, worst case.

The trouble starts when every layer does the same thing.

Say a request passes through three services before it reaches the database, and each one makes up to three attempts. In the worst case, one user request turns into 27 calls at the bottom of the stack. Add a fourth layer with the same policy and it's 81.

Nobody designed that number. Each team picked a sensible default for its own service, and the defaults multiplied.

The multiplier sits idle most of the time, because most calls succeed on the first try. It only shows up when something is already struggling. So the system sends the most traffic to the component that can least afford it, at the worst possible moment.

## Where the Money Goes

Retry storms are an availability problem first. They're also a cost problem, and that part rarely gets noticed.

Autoscaling is the big one. Your autoscaler can't tell a real customer from a retry, so it sees load, adds capacity, and bills you for it.

During a retry storm you can pay to scale up a fleet whose only job is to hammer a struggling database harder.

Long timeouts cost money too. A caller that waits 30 seconds for an answer holds a connection, a thread and some memory the whole time. Multiply that by every request in flight and you're paying for compute that is doing nothing but waiting.

Failover traffic is the third. When a zone fails over to another, the traffic that used to stay local now crosses a zone or region boundary. Many cloud providers charge for that crossing, so an incident can show up on your data-transfer bill long after it's over.

You won't find any of this on the architecture diagram. You'll find it in the incident, and again a few weeks later on the invoice.

## Give Retries a Budget

Treat retries like any other spend. Decide how much you're willing to pay, and enforce it.

A retry budget caps retries as a share of normal traffic. If a service is allowed to add, say, 10% extra calls in retries, it stops retrying and fails fast once it hits that limit.

A healthy system never notices the cap. A struggling one stops making its own problem worse.

Retry in one place. Pick the layer closest to the user, or the one that knows whether the call is safe to repeat, and turn retries off everywhere else.

Back off, with jitter. Wait longer between each attempt, and add a random offset so every client doesn't retry at the same instant.

Set timeouts from the outside in. Each caller's timeout should be shorter than its own caller's, so nobody keeps working on a request the user already gave up on.

Add a circuit breaker. After enough failures, stop calling the broken service for a while and return an error or a cached answer instead.

## When Retrying Hard Is Right

Some work should retry hard. A background job that processes payments or sends invoices can wait, back off and keep trying for hours. Nobody is watching a spinner, and dropping the work costs far more than a few extra attempts.

The difference is who's waiting. If a person is on the other end, a fast, clear failure usually beats a slow retry they've already given up on. If a queue is on the other end, patience is cheap.

Make that choice on purpose, per call path, instead of copying the same default into every client library.

## Trace One Request

Pick one user request that matters, and trace it through every service it touches.

At each hop, write down how many times it retries and how long it waits. Multiply the attempts together to get the number of calls one user request can become at the bottom of your stack.

If the number surprises you, it will surprise your database during the next incident too. Pick the layer that should own retries, and turn them off at the others.

My course *Architecting for Cost* covers this in "Synchronous, Asynchronous, and the Price of Waiting." It shows how coupling choices turn into idle compute and retry storms. Often the cheapest architecture is the one that stops waiting.

The course is $495 through February 21, $200 off the regular price. [Here's where to find it.](https://atchisonacademy.com/courses/architecting-for-cost/every-nine/?utm_source=sai-email&utm_medium=email&utm_campaign=your-retry-policy-has-a-budget&utm_content=cta)

*Next in the series: multi-region, the most expensive availability decision most teams make, and who should be making it.*

P.S. A retry storm is a lot cheaper to find on a whiteboard than in an incident. For help tracing your retry paths, [here's how I work with teams](https://leeatchison.com/consulting/?utm_source=sai-email&utm_medium=email&utm_campaign=your-retry-policy-has-a-budget&utm_content=cta).

---

*Lee Atchison is a software architect and author who helps companies architect and operate AI-powered SaaS at scale. He is the author of [The Software Conductor](https://thesoftwareconductor.com/?utm_source=sai-email&utm_medium=email&utm_campaign=your-retry-policy-has-a-budget&utm_content=bio) and the O'Reilly book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-email&utm_medium=email&utm_campaign=your-retry-policy-has-a-budget&utm_content=bio), and was the founder and CTO of Product Genius, an AI startup. He teaches [software architecture and cloud courses](https://leeatchison.com/courses?utm_source=sai-email&utm_medium=email&utm_campaign=your-retry-policy-has-a-budget&utm_content=bio) through Coursera, LinkedIn Learning, and O'Reilly. He writes about software architecture, cloud systems, and AI at [Software Architecture Insights](https://softwarearchitectureinsights.com/?utm_source=sai-email&utm_medium=email&utm_campaign=your-retry-policy-has-a-budget&utm_content=bio), and [works with organizations](https://leeatchison.com/contact?utm_source=sai-email&utm_medium=email&utm_campaign=your-retry-policy-has-a-budget&utm_content=bio) on cloud modernization, AI enablement, and architecture strategy.*
