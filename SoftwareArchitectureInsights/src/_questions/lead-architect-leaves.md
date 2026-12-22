---
title: "What Happens When Our Lead Architect Leaves?"
order: 10
description: >-
  When one person holds the reasoning behind your system, it leaves with them.
  Write down the decisions that still matter, and get others making the calls.
---
When your lead architect leaves, the reasoning behind your system goes too. Use the time you have to write down the decisions that still shape the system, next to the services they affect. Then get other people making architectural calls while the architect is still around to review them.

Maybe your lead architect just gave notice. Or maybe nobody is leaving yet, but every hard design question still ends up on one person's calendar.

## Find What Only the Architect Knows

In [The Single-Architect Availability Problem](/posts/the-single-architect-availability-problem/), I called a lone architect a single point of failure, like a database with no replica. The biggest loss is what the architect knows about past decisions. That includes why the service boundaries sit where they do, and what the design was built to prevent.

Try the six-week test from that article. Imagine the architect can't be reached for six weeks. List the decisions that would stall, or get made wrong, because the reasoning isn't anywhere the team can find it. The reasoning behind those decisions is your work list.

## What to Write Down First

Begin with the services your team changes most often. For each one, have the architect write down the decisions that shaped it and why.

Keep each record next to the service it explains. Records anywhere else go unread, as I wrote in [The Decision Record Nobody Reads](/posts/decision-records-nobody-reads/). When a decision is replaced, mark the old record, so there is always one current answer.

Some reasoning can live in the system itself. I covered how in [Designing Systems for Architects You Haven't Hired Yet](/posts/designing-systems-for-architects-you-havent-hired-yet/). A service contract can state what the service guarantees to its callers. An automated check in the build can fail when someone breaks a rule that the design depends on. A rule that's built into the system keeps working after the person who made it is gone.

If the architect has already gone, you can't ask them. Rebuild the reasoning from the code and old tickets, and ask whoever sat in the design meetings.

## Hand Over the Judgment

While the architect is still there, let other people make the architectural calls, with the architect reviewing each one. In each review, ask the architect to explain the reasoning behind the call, so the people making the calls learn to think the way the architect does.

Some knowledge won't transfer in a few weeks. Expect a slower stretch after the architect leaves. Hold off on big changes to your riskiest services until the team has made a few smaller changes there without surprises.

This week, start with the service your team is most nervous about changing. Ask your lead architect, or whoever knows the service best, why it's built the way it is, and what would break if someone changed it without knowing why. Write the answers down next to the service. If the answers surprise anyone on the team, more reasoning is missing than you thought. Then do the same for the next service.
