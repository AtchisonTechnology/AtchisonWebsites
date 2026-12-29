---
title: "How Do We Know Our System Will Scale?"
order: 14
description: >-
  Load test your system well past the traffic you expect, and fix the part that
  runs out of room first. Then make sure your team can keep changing it safely.
---
You know your system will scale once you've pushed it well past the load you expect and watched which part gives out first. That part is often a database or a vendor's API. Fix it and test again. Then make sure your team can keep changing the system safely as it grows.

## Know What Kind of Load Is Coming

[Get Rid of Your Users](/posts/get-rid-of-your-users-the-role-of-transactional-vs-experiential-applications/) sorts applications into two kinds. Transactional applications want users to finish a task and leave, the way you place an order on Amazon.com and go. Experiential applications want users to stay, like a social media feed.

The two kinds need different things as traffic grows. A transactional system has to answer each user quickly, even when the work behind the scenes takes longer. An experiential system has to stay fast and keep fresh content coming while someone scrolls for an hour.

## Find What Breaks First

One part of your system will run out of room before the rest, and that part sets your real limit.

To find it, run a load test. A load test sends simulated traffic at a copy of your system. Push that traffic well past what you expect, and watch which part slows down first.

You can only see a part slowing down if you're measuring it. Before the test, set up the signals that show a part is near its limit, like response times and how full each database is.

A load test only covers the traffic you sent it. Say a new customer sends large batch uploads instead of many small requests. Your test of small requests says nothing about that customer, so add a test for big batches.

## Smaller Pieces Grow More Easily

A single large codebase gets harder to grow as more developers work in it, because a change in one corner of the code can break something nobody was touching. One answer is to split it into services. A service is a small program that handles one job.

[Why Increasing Complexity Actually Can Decrease Complexity](/posts/why-increasing-complexity-actually-can-decrease-complexity/) compares that split to breaking a tangled ball of yarn into small bundles. The whole system has more parts, but each part is simpler to understand and to grow.

Size the services with care. Services that are too small create a mess of connections between them. Services that are too large bring back the problems you split them up to fix.

If one small team owns the whole system, a single codebase is usually fine. Split it once several teams share it.

## Scale Now Includes How Fast You Change the System

I argued in [Scalability Thinking Has a New Dimension](/posts/scalability-thinking-has-a-new-dimension/) that scale has a second meaning. Your team has to keep changing the system safely while AI tools make those changes much faster. A system built for changes at human speed can break at that pace, the way a road built for 60 mph isn't safe at 120.

That article says clear boundaries between services are probably the most important thing to get right. With clear boundaries, a change in one service doesn't quietly break another. The article also calls for automated checks on every commit, which catch a broken design rule while the fix is still small.

My book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-web&utm_medium=referral&utm_campaign=evergreen&utm_content=cta) goes deeper on keeping a growing system available.

Estimate the traffic you expect on your busiest day next year. Ask your team which part of the system would give out first at that load, and how they know. If the answer is a guess, test that part first.
