---
title: "Our Cloud Migration Has Stalled. What Now?"
order: 6
description: >-
  A stalled migration is usually stuck halfway, paying for two worlds. Don't
  quit and don't push everything through. Sort what's left and finish on purpose.
---
Half your system is in the cloud, half isn't, and the bill and the complexity are both worse than before. You're in the middle of a migration. Finish the systems the cloud actually helps, leave the rest where they are on purpose, retire what nobody needs, and set a date to shut the old environment off.

Migrations don't pay off evenly. The costs come early and the benefits come late. In between is a stretch where you pay for the old environment and the new one at the same time. I call it the [valley of pain](/posts/don-t-stop-your-migration/), and nearly every migration I've worked on has gone through it.

The valley is where teams give up. The budget review shows money going out and little coming back. Someone says the team has "learned enough," and leadership declares victory.

That leaves you with the costs of both worlds and the benefits of neither.

Lift-and-shift makes the valley deeper. Moving an application as-is puts it on cloud servers sized for its busiest hour, so it often costs more than it did before and scales no better. I called this [the big cloud migration misstep](/posts/the-big-cloud-migration-misstep/). When the first systems move that way, the bill goes up, and the case for moving the rest gets harder to make.

Then there's ambition. The plan said every system would be modernized, and nobody was allowed to say "this one stays."

## Restart With a Sort

Don't restart the original plan. Sort what's left.

The cloud migration frameworks were useful mostly because they gave teams permission to leave things alone. Rehost was a real answer. So was retire. That permission is what gets a stalled migration moving again, because [you don't have to rewrite everything](/posts/you-dont-have-to-rewrite-everything/).

Put every remaining system in one of three columns: finish, stay, or retire.

Finish the systems where the cloud changes the cost or the reliability. Move them properly, so they scale down as well as up.

Leave the systems that run fine where they are. Write down that leaving them was a decision, so the next architect doesn't mistake it for neglect.

Retire the systems nobody would miss. Most migrations find a few.

Move the finish column one piece at a time. [Smaller steps carry smaller risk](/posts/managing-complexity-in-a-cloud-migration/). Before each move, remove what ties a component to the data center, like fixed network addresses or data on local disks.

After each move, watch performance and cost closely, because the cloud creates bottlenecks the data center never had.

Then cut the link. A migration ends the day the old environment shuts off. Put that date on the plan.

List every system still in the data center and give each one a column: finish, stay, or retire.

Next to the list, write down what running both environments costs you each month, including duplicate tooling, the network link, and the people keeping both alive. That number is what the stall is costing you, and it's the number that gets the migration funded again.
