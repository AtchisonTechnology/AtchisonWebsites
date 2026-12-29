---
title: "Our AI Feature Passed Testing. Why Is It Failing in Production?"
order: 7
description: >-
  A passing test proves a model got one answer right, once. Production adds
  real users, changing data, and vendor updates. What to measure instead.
---
Your AI feature passed testing because your tests checked one answer, one time, and a model's answer changes from run to run. In production it also meets questions nobody imagined, stale data, and vendor model updates. Replace pass/fail tests with an evaluation set built from real user questions, and give it an owner who runs it on a schedule.

Every testing practice you have rests on one assumption: same input, same output. Unit tests, regression suites, and the first step of every incident, reproducing the bug, all depend on it. Put a model in the call path and the assumption is gone, which is why your bug reports don't reproduce.

Run the same case ten times and you might get nine good answers and one invented refund policy. Your suite ran it once, drew one of the nine, and went green. I wrote about this in [It Passed the Test. That Doesn't Mean It Works.](/posts/it-passed-the-test-that-doesn-t-mean-it-works/)

The test cases are part of the problem too. The team picked inputs it already understood. Real users don't ask those questions.

The data the model reads is the next suspect. If the feature pulls in documents, policies, or customer records, a wrong answer can come from a correct model reading stale content. Someone updates a help article, nobody tells the AI system, and it keeps quoting the old policy fluently and confidently.

Every component works to spec, and the customer still gets the wrong answer. More in [The Model Isn't Wrong. Your Context Is.](/posts/the-model-isnt-wrong/)

Then there's the model itself. Providers ship improvements on their own schedule. A model that got better at hedging can break a product built around short, direct answers, with no deploy on your side at all. Details in [You Didn't Change Anything. It Changed Anyway.](/posts/you-didnt-change-anything/)

## Measure a Rate Instead

A test asserts and returns pass or fail. An evaluation samples real cases, scores each against a definition of acceptable, and reports a rate, like 94 of 100 acceptable against a threshold of 90.

Build the evaluation set from what users actually ask.

Have someone outside engineering agree to the threshold. Ninety percent is fine for suggested tags and a lawsuit for dosage instructions.

Run the set on a schedule and before every model change, so a vendor update becomes something you measure instead of something your customers report.

And name an owner. An evaluation set built during the prototype decays the moment its builder moves on. [Someone has to own evaluation](/posts/someone-has-to-own-evaluation/), and it should be the team that owns the feature.

Pull fifty real interactions from last week and read them. Mark each one acceptable or not. Compare that rate with what the team believes the feature does. The gap between the two is the size of your problem, and those fifty cases are the start of your evaluation set.
