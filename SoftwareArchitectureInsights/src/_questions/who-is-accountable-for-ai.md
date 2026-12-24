---
title: "Who Is Accountable When Our AI Makes a Bad Decision?"
order: 12
description: >-
  Your organization and the people who chose what your AI could decide are
  accountable. Give each AI decision one owner who can explain and correct it.
---
Your organization is accountable, and so are the people in it who chose what the AI could decide. Give each AI decision one owner, and build the system so that owner can explain the decision and correct it if it's wrong.

Your AI system turned down a customer's claim, and the customer wants to know why. Support says the model decided. Engineering says the business set the rules. The business says it bought the tool from a vendor. Nobody can say whose call it was.

## Somebody Chose What the AI Could Decide

Saying "the algorithm decided" moves the blame from a person to a system, and a system can't be sued or held liable. I made the full case in [Why "The Algorithm Decided" Is Never an Acceptable Answer](/posts/why-the-algorithm-decided-is-never-an-acceptable-answer/). A team chose the training data and set the score that turns a claim down. A team also chose to treat the model's output as the final word.

So start with a list of every decision your AI makes or shapes, and put one person's name next to each.

## Build the Answer Into the System

The owner can only answer for a decision that the system can explain. For each decision, log what the model saw and what it returned, so your team can rebuild the decision later. A log that holds only the final answer won't help.

A person who reviews the model's output needs the authority to overrule it. If they can't see the reasoning, or don't have time to disagree, the review is a rubber stamp.

Then give the person affected a way to appeal, with someone named to hear it and a deadline for the answer.

## Put the Most Care Where Mistakes Can't Be Undone

A wrong summary that someone catches is easy to fix. A refund issued against the wrong order can't be taken back. Put the strongest review in front of the decisions you can't undo. [AI Didn't Break Your Risk Matrix. It Broke Your Scores.](/posts/ai-didnt-break-your-risk-matrix/) shows how to score which decisions those are.

A low-stakes feature needs lighter controls. If someone edits an AI-suggested reply before sending it, they own it, and you don't need an appeal process.

## The Law Is Moving the Same Way

If your system helps decide who gets hired or who gets credit, and people in the EU rely on its output, the EU AI Act treats it as high risk. For those systems, the Act requires human oversight built into the design, and logs that let you audit a decision afterward. I covered the details in [What the EU AI Act Actually Requires (And What It Doesn't)](/posts/what-the-eu-ai-act-actually-requires-and-what-it-doesn-t/).

Naming owners and keeping records is governance. It's what lets you check that the controls exist. [The Difference Between AI Safety, AI Ethics, and AI Governance](/posts/the-difference-between-ai-safety-ai-ethics-and-ai-governance/) explains how governance fits with safety and ethics.

Find the kind of AI decision that would hurt a customer most if it were wrong. Ask who owns it, and whether that person could explain last week's decisions from your logs. If nobody owns it, or the owner can't explain those decisions, close that gap first.
