---
title: "How Do I Get Architecture Decisions to Stick Across Teams?"
order: 11
description: >-
  Decisions drift when any architect can answer any question and the reasons
  stay in the meeting. Give each decision one owner, and write down why.
---
Architecture decisions stick when every kind of decision has one owner, and each decision and its reason go into one log that every team can find. Then teach the reasoning, so teams can handle the cases a decision didn't cover.

The architects agreed that services should talk to each other through events. Six months later, one team publishes events and another calls a service directly. Each team can name an architect who said its way was fine.

## Who Decides What

In [When Your Architects Give Different Answers](/posts/scaling-architectural-decisions/), I described how this drift happens. When any architect can answer any question, teams learn which one tends to say yes, and they ask that one.

Give each architect one area of the system, drawn along the service boundaries you already have.

Then sort decisions by how far they reach. A decision inside one service belongs to the team that owns the service. A decision that affects several services in one area belongs to that area's architect.

A decision that crosses areas goes to the architects as a group. The group names one person to make the call, and sets a date for it.

Once a call is made, every architect defends it, including the ones who argued against it.

## Write Down the Why

Keep one log for all the architects. Each entry says what was decided, who decided it, and why. Link each entry from the services it touches, so teams find it where they already work. [The Decision Record Nobody Reads](/posts/decision-records-nobody-reads/) explains how to do that.

Write down the reason with each decision. "Prefer asynchronous events between areas" is a decision. Add "because a failure in one area shouldn't take down another," and a team can handle a case the decision never covered.

## Teach the Reasoning

The way architects lead shapes the systems that get built. I made that case in [Your Architectural Style Is Part of Your Architecture](/posts/your-architectural-style-is-part-of-your-architecture/). When architects only hand down answers, teams wait for the next one. Where no answer comes, each team fills the gap its own way.

Your job is to give teams the reasons they need to make their own calls. I wrote more about that in [The Art of Influence: How Software Architects Shape Product Development](/posts/the-art-of-influence-how-software-architects-shape-product-development/).

Some exceptions are healthy. If a team has a good reason to do something different, it takes the case to the decision's owner, and the owner updates the log if they agree. A decision nobody can change gets worked around.

If you have only one or two architects, skip the areas and the group step. You still need the log and the reasons.
