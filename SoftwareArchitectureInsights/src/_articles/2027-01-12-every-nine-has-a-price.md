---
title: "Every Nine Has a Price"
subtitle: "Each extra nine of availability costs more than the last. Somebody should see the bill before they ask for one."
author: "Lee Atchison"
status: published
created: 2026-10-30
date: 2027-01-12
published_on:

series: "Every Nine Has a Price"
series_position: 1

sai_url:
email_sent:
linkedin_url:

hero_image: every-nine-has-a-price.png

meta_description: "Each extra nine of availability costs more than the last, and the person asking for it rarely sees the price. How to put a number on the next nine before you build it."
slug: every-nine-has-a-price
description: >
  Every reliability target is a spending decision. Each extra nine
  shrinks your downtime budget tenfold and changes what you have to build,
  run and staff. How to price the next nine before you commit to it, and
  who should see that price.
categories:
  - "Availability & Resilience"
  - "Cloud Strategy & Economics"

---

# Every Nine Has a Price

*Each extra nine of availability costs more than the last. Somebody should see the bill before they ask for one.*

---

"How many nines should we target?"

It's one of the most common questions from architecture teams, and the person asking usually expects a number back. Three nines, maybe four if the service matters.

The better answer is another question. How much are you willing to pay for each one?

Most teams can't answer that, because nobody ever priced a nine. Somebody wrote "99.99% availability" into a requirements doc, engineering built toward it, and the bill showed up months later with no line on it that says "the fourth nine."

This series puts a price on availability. It starts here, with the nines themselves.

## Each Nine Shrinks the Budget Tenfold

Three nines, 99.9%, gives you about 43 minutes of downtime a month. Four nines gives you about four minutes. Five nines gives you about 26 seconds.

Each nine cuts your downtime budget by a factor of ten. What it takes to stay inside that budget changes completely at each step.

At three nines, a person can fix things. Someone gets paged, logs in, finds the bad deploy and rolls it back. Forty minutes is tight, but a good on-call engineer can work inside it.

At four nines, a person can't. Four minutes isn't long enough to wake up, read the alert and open a laptop.

Recovery has to be automatic. That means health checks that fail over on their own, deploys that roll back on their own, and capacity sitting ready to absorb a failed zone.

At five nines, you need all of that and more. Add redundancy across regions, deploys that can never take you down, and a team that has rehearsed every failure it can think of. Twenty-six seconds a month leaves no room for a single surprise.

Each step up means building a different system, and paying a different bill.

## Where the Money Goes

Start with standby capacity. Automatic failover only works if there's somewhere to fail over to. That spare capacity runs all month, every month, waiting for an incident that might never come.

Your data gets copied, too. Surviving the loss of a zone or a region means your data already lives in another one, so you pay to store it twice and keep it in sync.

Engineering time is the cost nobody sees on the bill. Automated recovery, chaos testing and zero-downtime deploys take months to build, and someone maintains them after that.

Then there are your dependencies. Your service can't be more available than the things it depends on, without additional architectural work. If your service is completely dependent on three services that each run at 99.9%, the best you can realistically promise is about 99.7%.

To promise four nines, every dependency on the critical path needs four nines too, or a way around it when it fails. That cost often lands on other teams' budgets.

The first nine you add is usually cheap. The last one you add is usually the most expensive thing in the system.

## Who Agreed to Pay

The person who asks for the extra nine almost never sees its price.

A product manager writes the target into a spec, or a sales contract promises it, or an executive hears a competitor advertise it. Then the architect builds it, the cloud provider bills for it, and finance reports a number nobody can trace back to that one line in a requirements doc.

The decision and the cost happen months apart, in different meetings, owned by different people. So the decision never gets questioned.

That's how a team ends up running active-active across two regions for an internal expense-approval tool. Nobody chose to spend that money on that tool. They chose a nine, and the money followed.

## Price It Before You Build It

The fix is to put the price next to the target, at the moment someone picks the target.

When someone asks for four nines, answer with two numbers. What three nines costs to run per month, and what four nines costs to run per month. Include the standby capacity, the second copy of the data, the engineering time, and what it asks of your dependencies.

The numbers don't need to be exact. A rough range that's in the right ballpark is enough to change the conversation.

Sometimes the answer is to pay it. A payment system that loses money every minute it's down may be cheap at four nines. So may anything a customer's own uptime depends on.

For a lot of services, though, three nines is plenty. The fourth one costs real money, and nobody would notice if you didn't buy it. Either answer can be right, as long as someone looked at the price first.

## Try It on One Service

Pick one service you own that has an availability target. Write down the target, and who set it.

Then write down what it would take to drop it by one nine, and what that would save each month. Do the same for adding a nine.

Take both numbers to whoever set the target. Ask them which one they'd pick now that they can see the price. You'll learn more about what your business actually needs from that conversation than from any SLA document.

This is the idea at the center of my course *Architecting for Cost*.

The lesson "The Fourth Axis" shows how to treat cost the way you already treat availability, latency and scalability. You design for it on purpose, and you make the trade-offs out loud.

For this series, the course is $495 through February 21. That's $200 off the regular price. [Take a look at it here.](https://atchisonacademy.com/courses/architecting-for-cost/every-nine/?utm_source=sai-email&utm_medium=email&utm_campaign=every-nine-has-a-price&utm_content=cta)

*Next in the series: the other half of the math, what an hour of downtime actually costs you.*

P.S. An availability target nobody priced is a decision nobody made. If yours still needs a price, [here's how I work with teams](https://leeatchison.com/consulting/?utm_source=sai-email&utm_medium=email&utm_campaign=every-nine-has-a-price&utm_content=cta).

---

*Lee Atchison is a software architect and author who helps companies architect and operate AI-powered SaaS at scale. He is the author of [The Software Conductor](https://thesoftwareconductor.com/?utm_source=sai-email&utm_medium=email&utm_campaign=every-nine-has-a-price&utm_content=bio) and the O'Reilly book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-email&utm_medium=email&utm_campaign=every-nine-has-a-price&utm_content=bio), and was the founder and CTO of Product Genius, an AI startup. He teaches [software architecture and cloud courses](https://leeatchison.com/courses?utm_source=sai-email&utm_medium=email&utm_campaign=every-nine-has-a-price&utm_content=bio) through Coursera, LinkedIn Learning, and O'Reilly. He writes about software architecture, cloud systems, and AI at [Software Architecture Insights](https://softwarearchitectureinsights.com/?utm_source=sai-email&utm_medium=email&utm_campaign=every-nine-has-a-price&utm_content=bio), and [works with organizations](https://leeatchison.com/contact?utm_source=sai-email&utm_medium=email&utm_campaign=every-nine-has-a-price&utm_content=bio) on cloud modernization, AI enablement, and architecture strategy.*
