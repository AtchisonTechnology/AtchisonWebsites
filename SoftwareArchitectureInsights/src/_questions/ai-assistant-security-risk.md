---
title: "Is Our AI Assistant a Security Risk?"
order: 8
description: >-
  Anyone who can put text in front of your assistant can try to give it
  orders. You can't patch that away, so limit what it can reach.
---
Yes. Anyone who can put text in front of your AI assistant can try to give it orders. This is called prompt injection, and no current model reliably refuses those orders. So assume your assistant will follow a hidden instruction one day. Give it only the tools and data its job needs, and have a person approve any action you can't undo.

Your team connected an assistant to internal tools. It reads tickets and searches the wiki. Maybe it sends email too. Now security is asking what it can reach, and nobody has a short answer.

A model reads your instructions and everything else it's given as one stream of text. It has no reliable way to tell your instructions apart from a sentence someone hid in a support ticket.

Suppose a ticket includes a line asking the assistant to send a customer's history to an outside address. To the model, that's just more text, and it may do what the line asks.

SQL injection, the classic web attack, had a fix. Parameterized queries keep commands and data in separate channels. Language models have no such separation yet, and guardrails and filters only lower the odds. I wrote about this in [Prompt Injection Isn't a Bug. It's a Property](/posts/prompt-injection-isn-t-a-bug-it-s-a-property/).

## Shrink the Blast Radius

When an injection works, the damage stops at what the assistant can reach. That's its blast radius, and you already know how to shrink it.

The [principle of least privilege](/posts/less-is-more-the-principle-of-least-privilege/) says each component gets only the access its job needs. An assistant that summarizes tickets needs to read tickets. It has no reason to send email, so it shouldn't be able to.

Any action you can't undo, like sending a message outside the company or deleting a record, should wait for a person to approve it.

Treat the assistant's output as untrusted input. Any system that acts on that output should check it like anything a user typed.

Log what the assistant does, in enough detail to piece an incident back together.

An assistant with no tools, answering from public docs, has a small blast radius. The worst an injection does there is a wrong answer.

## Check the Account It Uses

If the assistant signs in as a person, it can reach everything that person can. One account that opens many doors is a single point of failure, the same problem I described in [The Hidden Risks of "Sign In with Google"](/posts/your-google-account-is-a-single-point-of-failure-and-what-to-do-about-it/). Give the assistant its own account with its own narrow permissions.

## Watch What It Tells Customers

Assistants also state invented answers with confidence. A Canadian tribunal made Air Canada pay a customer after its chatbot made up a refund policy. Expect your company to be held to what its assistant tells a customer. I wrote more about this in [When Your AI Can't Say No](/posts/when-your-ai-can-t-say-no/).

Pick one assistant your team runs. List every tool and system it can reach, and mark the ones its job needs. Everything on that list is your blast radius. The unmarked items are risk with no payoff. This week, take away one thing it doesn't need.
