---
title: "Is AI Going to Replace Our Developers?"
order: 13
description: >-
  AI is taking over more of the work of building what's already decided. You
  still need people who decide what to build and keep the code healthy.
---
For most teams, AI changes what developers do more than how many you need. AI is taking over execution, the work of turning a clear spec into code. It's weak at origination, deciding what to build and how the pieces fit. Cut your experienced engineers to save money, and you lose the people who catch AI's mistakes.

Leadership is asking whether AI means you can run with a smaller team next year. Your engineers have read the headlines too, and they want to know if their jobs are safe.

## Execution and Origination

In [The Line AI Is Drawing in Your Architecture Team](/posts/the-line-ai-is-drawing-in-your-architecture-team/), I split engineering work into two kinds. Execution produces a known output from a known spec, like building a service someone already designed. Origination decides what to build and why, like deciding where to split a system so that the team you have can run it.

Execution fills much of a typical developer's day, so the job will change. [The Move From Execution To Origination](/posts/the-move-from-execution-to-origination/) covers what that means for a developer's career.

## Someone Has to Keep the Code Healthy

AI writes code fast, and someone has to maintain it. GitClear's 2025 research found that copy/pasted lines outnumbered moved lines for the first time on record. GitClear treats moved lines as a sign of refactoring, so duplicated code was growing faster than refactored code. I wrote about what that means for developers in [Beyond the Tab Key: The True Value of Human Developers in an AI World](/posts/beyond-the-tab-key-the-true-value-of-human-developers-in-an-ai-world/).

A separate GitClear study found that the biggest gains from AI went to developers who were already the top performers. They have the judgment to check what the tool produces. For GitClear's newer numbers, see [Is AI Making Our Code Worse?](/questions/is-ai-making-our-code-worse/).

## What Cutting Too Deep Costs

[When the Bill Comes Due: Amazon's AI Bet and the Engineers It Let Go](/posts/when-the-bill-comes-due-amazon-s-ai-bet-and-the-engineers-it-let-go/) covers what happened at Amazon. The company cut about 30,000 corporate jobs in two rounds, and tied the cuts partly to the efficiency gains it expects from AI. Many of those cut were skilled engineers and technical staff.

Around the same time, the company had several serious outages. Amazon says one was related to AI, though none involved code that AI wrote. One of its fixes was requiring senior engineers to sign off on AI-assisted changes. That fix depends on experienced engineers, the kind Amazon had been cutting.

## Plan for the Team You'll Need

Before you change headcount, track duplicated code and churn (code that gets rewritten soon after it's written) next to output, so you can see what AI is doing to your codebase. Ask who reviews AI-assisted changes today, and who would review them after a cut. Then move your experienced engineers toward design and review, the work that needs their judgment.

If your team mostly builds short-lived prototypes, AI may cover more of the work. Once that code ships and someone has to maintain it, you need experienced engineers again.

This week, go through last month's work. Mark the tasks where someone decided what to build, and the tasks where someone built what was already decided. Look at who did the deciding, and who reviewed the AI-assisted changes. Make sure your headcount plan keeps those people, and gives everyone else a path toward that work.
