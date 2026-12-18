---
title: "How Do I Get Leadership to Pay Down Technical Debt?"
order: 9
description: >-
  Cleanup work loses to features when leaders can't see what the debt
  costs. Put it in business terms, on the roadmap, with an owner.
---
Show leadership what the debt costs the business. Describe each piece in terms they already track, like slower releases or outage risk, and say what fixing it buys. Then put the work on the roadmap with an owner, and ask for a steady share of each quarter's engineering time.

Your roadmap is full of features. The cleanup work comes up every planning cycle and loses. A feature has a customer and a date. "Refactor the order service" has neither.

## Say What the Debt Costs

Technical debt is the rework you sign up for when you choose the quick solution now. In [The Art of Influence: Navigating Technical Debt](/posts/the-art-of-influence-navigating-technical-debt-driving-innovation-and-shaping-success/), I called it a strategic lever that has to be managed. Leaders can manage it only if they can see it.

Say what the debt does to the business. Skip "the checkout code is tangled." Try something like "every change to checkout takes three weeks, and the last two changes caused outages." Pull your own numbers from tickets and incident reports.

Then say what the fix buys. "After this work, checkout changes take days" is a promise that a leader can weigh against a feature.

Translating technical choices into business terms is already part of an architect's job, as I described in [How Software Architects Shape Product Development](/posts/the-art-of-influence-how-software-architects-shape-product-development/).

## Put It on the Roadmap

Cleanup that lives only in a backlog rarely wins. Put debt work on the roadmap next to the features, with an owner and a date, so it competes for time in the open.

I made the same case for retiring old systems in [Nobody Gets Promoted for Turning Things Off](/posts/nobody-gets-promoted-for-turning-things-off/). An old service that nobody uses is debt too, and it keeps running until someone owns the job of removing it.

A big cleanup project tends to slip, then stall. A fixed share of each quarter's engineering time keeps the work moving while features still ship. Get leadership to agree to the share once, so you aren't arguing for it again every cycle.

When the work lands, report what it delivered in the same update that reports features. If checkout changes now take days, say so. Your next request gets easier once leaders have seen the last cleanup pay off.

Some debt costs the business nothing you can measure. Leave it alone, and spend your share on the debt that does.

Pick the piece of debt your team complains about most. Write two sentences about it for someone outside engineering: what it costs the business today, and what fixing it would change. Leave out every technical term. If you can't write those two sentences yet, find the numbers before your next planning meeting.
