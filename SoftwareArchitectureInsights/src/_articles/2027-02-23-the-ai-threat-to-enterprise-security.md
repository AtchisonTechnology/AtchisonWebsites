---
title: "Your AI Feature Passed the Security Review"
subtitle: ""
author: "Lee Atchison"
status: published
created: 2026-07-24
drafted: 2026-12-28
date: 2027-02-23
published_on:

sai_url:
email_sent:
linkedin_url:

hero_image: the-ai-threat-to-enterprise-security.png

meta_description: "A standard security review misses the five weak spots that AI adds. Here is the map, and where the principles you already know apply."
slug: the-ai-threat-to-enterprise-security
description: >
  Your AI feature passed the security review, and it's still exposed. AI adds five weak spots that the standard checklist never looks at. Here is the map, and where the principles you already own need to go.
categories:
  - "Security & Risk"
  - "AI Strategy & Adoption"
---

# Your AI Feature Passed the Security Review

Your team just shipped its first big AI feature. Before launch, it went through the standard security review. Login, access controls, encryption, the dependency scan and the penetration test all came back clean. Everyone felt good about it.

Your security team didn't miss anything. That review tested what it was built to test. AI adds places to attack that didn't exist when the checklist was written.

I count five of these new weak spots, and together they make a map. Two of them I've covered in previous articles, but all five are important. So, here they are.

## The model is a dependency you can't inspect

You already treat third-party libraries as a supply-chain risk. You scan them, pin their versions, and track their known flaws. Most companies have no matching practice for the model at the center of their AI feature.

A model arrives either as an API or as a huge file of numbers called weights. You can't read a change to a model's weights the way you read a change to a library.

A fine-tuned model is a base model that someone trained further on more data. If any stage of that training used poisoned data, your model inherits it. You usually can't see that data, and you can't test for every bad habit that it might have taught the model.

A vendor can also swap the model behind its API. Your change process won't catch that unless you pin a version and test against it.

In 2023, researchers at Stanford and UC Berkeley [compared](https://arxiv.org/abs/2307.09009) the March and June versions of GPT-4 on the same tasks. On several of those tasks, the model's behavior changed a great deal.

OpenAI also announced that the plain "gpt-4" name would point at the June version starting June 27, 2023. Any app that used that name would get the new behavior without a code change.

Treat each model like any other part from a supplier. Know where it came from, and test it against your own cases before you adopt it. Pin the exact version when your vendor lets you. Then rerun your tests whenever anything upstream changes, because you won't always hear about it.

## The prompt boundary, briefly

Prompt injection works because a language model can't reliably tell instructions from data. Anything it reads can steer what it does, including a document that a hostile stranger planted for it to find.

Prepared statements fixed SQL injection by keeping the query and the data apart. Nothing does that for a model yet, so your design has to assume that injection will happen. I made the full case in [Prompt Injection Isn't a Bug. It's a Property](https://softwarearchitectureinsights.com/posts/prompt-injection-isn-t-a-bug-it-s-a-property?utm_source=sai-email&utm_medium=email&utm_campaign=the-ai-threat-to-enterprise-security&utm_content=body).

## The context

An AI feature can reach more of your company's data than any one employee can. Each connection to a document store, an inbox or a wiki came with a good reason. Nobody ever reviewed the total.

Your data-loss prevention tools watch for files that leave the building. They don't see an answer that the model built from twelve internal sources and gave to the wrong person. That answer can contain your private data as well. In [The Model Isn't Wrong. Your Context Is.](https://softwarearchitectureinsights.com/posts/the-model-isnt-wrong?utm_source=sai-email&utm_medium=email&utm_campaign=the-ai-threat-to-enterprise-security&utm_content=body), I argued that the layer that fetches this data is a security boundary, and that you should guard it like one.

## The agent can act

The prompt and context weak spots involve AI that reads and answers. An agent goes further. It takes actions, such as calling tools or sending messages, often across several steps.

If someone manipulates an agent, it can do real things with whatever permissions you gave it.

Blast radius is how far the damage from one failure can spread. Ask the blast-radius questions that you'd ask of any service. Start with what your agent can change.

Then work out the worst chain of actions it could take if a poisoned instruction got into its input. Put an approval step in front of anything that can't be undone, so a person says yes first.

Leave the other actions alone, though. If every action needs a yes, people stop reading and just click yes.

With agents, you need to assume something that you never had to assume about a service. The part of your system that makes decisions can now be talked into things. Treat the agent as an insider that a stranger can persuade, and give it only the power that you'd trust to an insider like that.

## The AI nobody reviewed

The fifth weak spot is AI that nobody knows is running. Teams across the company are setting up their own chatbots and automations, and many of those tools never go near an architecture or security review.

Years ago we called this shadow IT, meaning technology that teams adopted on their own, outside of IT. This version moves faster, and it holds any company data that an employee pasted in.

The playbook that brought shadow IT under control during cloud adoption still works. You just have less time to run it.

Start by finding out what's already running. Ask each team what it uses, and look through expense reports for AI subscriptions that nobody approved. Then offer an approved option that does the job, and make it the easiest path to take, so teams choose it on their own.

## Walk your own systems

You already know the principles that cover these five places. Least privilege, trust boundaries, blast radius, audit trails and your supply-chain habits for libraries all still apply. They just have to reach the places that your review never looked at.

Take the map and walk your own systems with it. Mark where each weak spot shows up, and who owns that part of the system. Start with the feature that passed its review last month.

---

*Lee Atchison is a software architect and author who helps companies architect and operate AI-powered SaaS at scale. He is the author of [The Software Conductor](https://thesoftwareconductor.com/?utm_source=sai-email&utm_medium=email&utm_campaign=the-ai-threat-to-enterprise-security&utm_content=bio) and the O'Reilly book [Architecting for Scale](https://architectingforscale.com/?utm_source=sai-email&utm_medium=email&utm_campaign=the-ai-threat-to-enterprise-security&utm_content=bio), and was the founder and CTO of Product Genius, an AI startup. He teaches [software architecture and cloud courses](https://leeatchison.com/courses?utm_source=sai-email&utm_medium=email&utm_campaign=the-ai-threat-to-enterprise-security&utm_content=bio) through Coursera, LinkedIn Learning, and O'Reilly. He writes about software architecture, cloud systems, and AI at [Software Architecture Insights](https://softwarearchitectureinsights.com/?utm_source=sai-email&utm_medium=email&utm_campaign=the-ai-threat-to-enterprise-security&utm_content=bio), and [works with organizations](https://leeatchison.com/contact?utm_source=sai-email&utm_medium=email&utm_campaign=the-ai-threat-to-enterprise-security&utm_content=bio) on cloud modernization, AI enablement, and architecture strategy.*
