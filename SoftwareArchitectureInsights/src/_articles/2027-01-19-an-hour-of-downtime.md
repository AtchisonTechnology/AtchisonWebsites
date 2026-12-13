---
title: "An Hour of Downtime Has a Price Too"
subtitle: "You can't decide whether a nine is worth buying until you know what an outage costs you. Most teams have never worked it out."
author: "Lee Atchison"
status: published
created: 2026-10-30
date: 2027-01-19
published_on:

series: "Every Nine Has a Price"
series_position: 2

sai_url:
email_sent:
linkedin_url:

hero_image: an-hour-of-downtime.png

meta_description: "Most teams have never priced an hour of downtime, or use a scary number nobody believes. How to work out your own, and why it's the other half of every availability decision."
slug: an-hour-of-downtime
description: >
  You can't tell whether an extra nine is worth its price until you know
  what an hour of downtime costs. Most teams have never worked it out.
  How to build a number your business will believe, why it changes by
  service and by hour, and how to use it in your next availability decision.
categories:
  - "Availability & Resilience"
  - "Cloud Strategy & Economics"

---

# An Hour of Downtime Has a Price Too

*You can't decide whether a nine is worth buying until you know what an outage costs you. Most teams have never worked it out.*

---

The architecture review is going well until someone from finance asks a simple question. If the checkout service goes down for an hour, what does that cost us?

The room goes quiet. Then somebody quotes an industry number they read in a vendor report, with a lot of zeros on it.

Nobody believes it. The meeting moves on, and the availability target stays wherever it was.

Last week I argued that [every nine has a price](https://softwarearchitectureinsights.com/posts/every-nine-has-a-price/?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=body), and that somebody should see it before they ask for one. The other half of the math is what you lose when you don't buy the nine.

## Why the Scary Number Fails

Big published downtime figures are averages across companies that look nothing like yours. They make a nice slide. They don't survive the first question from your CFO.

They also push teams the wrong way. If every minute is a catastrophe, every service deserves five nines, and nobody can afford that. So the number gets ignored.

A number you built yourself, from your own business, is smaller and far more useful. People believe it, because they can check it.

## Build Your Own Number

Start with one service and one hour, and add up what you'd lose.

Lost revenue comes first, and it's usually smaller than people think. Some customers come back an hour later, shrug, and finish the order they started before the site went down.

Some don't. Your own data on abandoned sessions after past incidents will tell you roughly how many walk away for good.

Then add what the outage costs to clean up. Count SLA credits you owe customers, support tickets and the time to answer them, and the engineers pulled off planned work to fix the problem and write the postmortem.

Next is the cost nobody wants to estimate, the customers who leave or don't renew because of the outage. Put a rough number on it anyway, even a range. A range you can defend beats a blank.

Finally, add the data. If the outage loses the last fifteen minutes of orders, that's a different cost than one where nothing was lost. Recovering lost data, or explaining to a customer why it's gone, can cost more than the downtime itself.

Write it all down with your assumptions next to each line. That page is your price.

## The Number Isn't One Number

The price changes with the hour, and with the service.

An hour down at 2 pm on a weekday is worth more than an hour down at 4 am on a Sunday, for most businesses. Five minutes down rarely costs a twelfth of an hour. Duration matters. Short blips get absorbed by retries and patient users, and long outages start costing you customers permanently.

Services differ even more, and this is where service tiers help. Checkout down for an hour is a Tier 1 problem with a real dollar figure. The employee directory down for an hour is a Tier 3 problem, and its price might be close to zero. Doing the math per service tells you which ones deserve your expensive nines, and which ones can live happily at three.

## Put the Two Halves Together

Say checkout runs at three nines today, and the team wants a fourth. Three nines allows about 43 minutes of downtime a month, and four nines allows about four.

The fourth nine buys you, at most, 39 fewer minutes down each month.

If your number says an hour of checkout downtime costs you $20,000, those 39 minutes are worth about $13,000 a month. If the fourth nine costs $8,000 a month to run, buy it. If it costs $40,000, you'd be paying three times what it saves.

Those figures are made up for the example. Yours will come from your own page, and your CFO can check them.

Some systems don't fit this math. Some services are just too important to fail. When an outage can hurt someone, as in a hospital system or an emergency dispatch service, the decision isn't about saved dollars.

Set the availability target the system needs, and treat the cost as the cost of doing it right.

## Price One Hour

Pick your most important service. Build the one-page price for an hour of downtime, with every assumption written out.

Then take it to the person who owns that service's budget, and ask whether it matches what they'd have guessed. The gap between their guess and your page is usually where the conversation gets useful.

The lesson in my course *Architecting for Cost* that goes deepest on this is "What Your RPO and RTO Cost." It puts a dollar figure on your recovery targets, including how much data you can afford to lose. Then finance can stop just reporting the number and start helping you choose it.

The course is $495 through February 21, $200 off the regular price. [See the course here.](https://atchisonacademy.com/courses/architecting-for-cost/every-nine/?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=cta)

*Next in the series: the redundancy you pay for every month, and can't use when you need it.*

P.S. If you'd like a second pair of eyes on your downtime number before it goes to finance, [here's how I work with teams](https://leeatchison.com/consulting/?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=cta).

---

*Lee Atchison is a software architect and author who helps companies architect and operate AI-powered SaaS at scale. He is the author of [The Software Conductor](https://thesoftwareconductor.com/?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=bio) and the O'Reilly book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=bio), and was the founder and CTO of Product Genius, an AI startup. He teaches [software architecture and cloud courses](https://leeatchison.com/courses?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=bio) through Coursera, LinkedIn Learning, and O'Reilly. He writes about software architecture, cloud systems, and AI at [Software Architecture Insights](https://softwarearchitectureinsights.com/?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=bio), and [works with organizations](https://leeatchison.com/contact?utm_source=sai-email&utm_medium=email&utm_campaign=an-hour-of-downtime&utm_content=bio) on cloud modernization, AI enablement, and architecture strategy.*
