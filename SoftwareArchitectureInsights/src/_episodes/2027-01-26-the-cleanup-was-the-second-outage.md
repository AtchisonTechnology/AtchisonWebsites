---
title: "The Outage Scheduled Three Days Out"
slug: the-cleanup-was-the-second-outage
date: 2027-01-26
episode_number: 27
category: Teardown
tags: []
description: "CircleCI's second October outage started when a routine job deleted the history from the day of the first one. That deletion was set on a timer, three days out."
captivate_episode_id: "8f52be0d-b4ab-4851-879f-9b43da3e41bf"
source_articles: []
duration: "18:44"
---

On October 6, 2026, the transaction log on CircleCI's orchestration database nearly filled its volume, and the outage that followed ran about five hours. The team fixed the cause they could see. Three days later, the log filled the same volume, and this outage ran more than twelve hours.

The second outage came from a routine retention job. CircleCI deleted completed workflow history three days after the work finished, and in Postgres a delete is a write. So the history written on October 6 came back as deletes on October 9, through the same log.

**In this episode:**

- One fixed-size log volume under the database that ran CircleCI's orchestration
- The first outage: autovacuum wrote to the log faster than it could be archived
- The retention timer that put the second outage on the calendar
- Tens of millions of deleted rows, a retry storm, and why pausing all new work finally worked
- Why cleanup belongs in your capacity model
- The postmortem question to add: what will this incident cause later?

**Links:**

- [CircleCI post-incident report, October 6, 2026](https://discuss.circleci.com/t/post-incident-report-oct-6-2026-delays-in-pipelines-workflows-ui-data-and-notifications/54908)
- [CircleCI post-incident report, October 9, 2026](https://discuss.circleci.com/t/post-incident-report-oct-9-2026-delay-in-data-appearing-in-ui-and-api/54919)

## Transcript

Hello and welcome to Software Architecture Insights, your go-to resource for empowering software architects and aspiring professionals with the knowledge and tools they require to navigate the complex landscape of modern software design. The fix for an outage is usually the end of the story. You find the cause, you patch it, you write it up, and everyone goes back to work. This is the story of a company whose second outage was waiting inside the first one, already scheduled, three days out on a timer that nobody was paying any attention to.

The company is CircleCI, the continuous integration service company. In October, they had two outages three days apart. The first ran about five hours. The second ran over 12 hours, and the second one came straight out of the first day's history, not from anything the team ran, from routine retention doing exactly what it was supposed to do.

I want to walk through both of them today. CircleCI published two unusually detailed post-incident reports, and everything I tell you about what happened comes from those two reports. When I'm instead giving you my own read on something, I'll tell you that.

First, let's go over a little background on how this part of CircleCI works. Every pipeline, workflow, and job on CircleCI is coordinated by an orchestration layer. That layer runs on Temporal, a workflow engine, and Temporal keeps its state in Postgres.

Now, at the time, a lot of CircleCI ran on one single Temporal setup: build, workflow orchestration, notifications, and charging. All of it was backed up by one Postgres database running in Amazon RDS. Now, Postgres writes every change to a transaction log before it does anything else. That log has to be archived before its space can be reused.

If writes come in faster than archiving can keep up, the log fills up. And when the log is full and has nowhere left to go, the database stops accepting writes. Now, CircleCI kept that log on a dedicated storage volume.

According to the October 9th report, that kind of volume on RDS is limited to one terabyte and 3,000 IOPS, and AWS says those limits are hard-coded. You can't raise them. So there's a fixed size bucket and the whole orchestration system depends on that bucket never filling. Keep that bucket in mind.

Now for the first outage. On October 6, around 12:40 in the afternoon UTC, autovacuum on several of the largest tables began writing transaction log entries faster than it could be archived. Autovacuum is Postgres cleaning up after itself. Rows you update or delete, uh, they don't vanish right away. They leave dead versions lying around, and the vacuum comes along later and reclaims that space.

This particular autovacuum run was the anti-wraparound kind, which on very large tables reads every page and generates a lot of transaction logs. The bucket that we were talking about earlier started filling. Now, by the middle of the afternoon, things began slowing down. The incident was declared a little bit before 3:00. And by a quarter to 4:00, the log volume was close to full.

The team had a choice they had to make. If the volume filled, the database would go read-only and their application would fail. So they moved the transaction log off its dedicated volume and onto the main storage volume instead. That move took the database completely offline.

For 50 minutes from about 10 to 4 until 20 to 5, nothing on CircleCI started. No workflows, no jobs. About 3,500 jobs failed to start. When the database came back, it ran at about half speed because logs and data were now fighting over that same storage. A setting changed around 20 past 6:00 eventually brought it back up. Then they added capacity to catch up, and job start times were normal by about 8:30 that evening.

Five hours, give or take, a bad day. Here's what they did afterward, according to the second report. They changed the cleanup settings on Temporal's largest tables. They moved the transaction log back to its dedicated volume, and they planned bigger work, like splitting that one database into several databases for different applications.

CircleCI says those changes eliminated the major source of transaction log writes. As far as autovacuum goes, they did. Notice one thing, though. The log went back into the same one terabyte bucket. The ceiling the first outage hit was still there. The plan was to keep the water level down so it would never fill up again.

Now, we need one more piece of background, and it's really the most important piece in this whole story. Temporal keeps a history of completed workflows and activities. CircleCI configured it to delete that history three days after the work completes. Three days later. Now, that's a sensible retention policy.

You don't want completed history piling up forever. But think about what that means. Every day's work comes back three days later as a second wave of writes. In this case, deletes. And a delete in Postgres is a write. It goes through the same transaction log as everything else. So on October sixth, when the team was fighting the first outage, the retention policy was also writing a check for October ninth.

The report says it quite clearly. The October sixth history was scheduled to be deleted on October ninth. At 8:00 in the morning UTC on October 9th, three days later, Temporal started processing those scheduled deletions.

The log volume started filling again. Free space started falling. It went from about .8 terabytes free to .1 terabytes free in a little over two hours. The monitoring alerted, and the incident was declared at 10:31. At a quarter past 11, the volume completely ran out.

Postgres went read-only, and all Temporal processing stopped. Pipelines were created and not processed. Webhooks didn't go out. Slack and email notifications didn't go out either. The team did the same move as they did three days previously. They restarted Postgres to put the log on the data volume. The database was back just before 1:00 in the afternoon, and by twenty to 3:00, the backlog was cleared and jobs were starting on time again.

Now, if the story stopped there, it would just have simply been a rerun of October 6th, three days later. But it didn't stop there. At a quarter past 3:00, the delays came back. You see, while the database was down, Temporal's own cleanup of its queue tracking tables had fallen far behind.

Those tables normally carry tens of thousands of deleted rows. Now they carried tens of millions of deleted rows. Every operation had to scan past all of them, and the database CPU started to climb. So now the problem was the opposite of what they had in the morning. In the morning, cleanup was running too hard. In the afternoon, cleanup just couldn't keep up at all.

The team tried a lot of different things. They moved notifications to their own Temporal instance. They trimmed the size of pipeline state. They ran manual vacuum jobs to clean out those dead rows and then canceled them at a quarter to 6:00, because the vacuum was competing with real queries on the CPU. Even the cleanup of the cleanup was load that they couldn't handle.

Meanwhile, upstream systems kept sending new work. New work plus retries of work that had failed earlier. At about 10 to 9 that night, the team found the database was CPU thrashing. Using their words, "Recognizing that we were in a classic retry storm."

So they did the thing that finally worked. They paused all incoming work and all retries. They let the database finish what it had. Then a little after 10 at night UTC, they throttled work back up slowly.

The report says none of those earlier steps fully fixed it. The pause is what turned it around. By a quarter to midnight, all of the queued work had started. About 12 and a half hours after the volume filled.

The October 9th report, the second report, doesn't dodge the connection. It says both incidents had the same cause. Writes to Temporal's Postgres came in faster than the transaction log could archive them.

And about the October 6th fix, CircleCI says it did not consider the additional log writes from scheduled deletions. Now, I give CircleCI a lot of credit for writing that sentence. Here's my read of why it got missed. And this is my interpretation, not theirs.

The fix for October 6 was built around the load the team could see. Autovacuum was the thing writing the log, so they fixed autovacuum. The deletions weren't happening yet. They were sitting on a schedule three days out, and nothing that the team was looking at in front of them was pointing at those future deletions.

And there's one more inference I'd make. CircleCI never says October 6th generated more history than a normal day. But they do say this in their follow-up items: "A busy day returns as database load later in the week." Now, that's a general line about any busy day. My read is that October 6 was one of those days.

The lesson here is bigger than one log volume. Count the cleanup in this story. Autovacuum filled the log on October 6. Retention deletes filled it on October 9th. Dead rows that cleanup couldn't keep up with drove the CPU, and manual vacuum made the CPU worse.

Almost every phase of both outages was cleanup, running too hard or falling behind. Cleanup is real workload. But most of us don't plan for it that way. When we size a database, we size it for traffic. Requests per second, writes per second, peak hour.

Things like vacuum, compaction, retention deletes, log rotation, index rebuilds, purge jobs, all of that lives in a different mental column called maintenance. We assume it just fills in the gaps. It fits in the gaps right up until the gaps don't exist anymore. Now, on a normal day, those gaps are there. But on a day after a bad day or three days after a bad day, they may not be there.

The second lesson is the one I'd most like you to carry out of this episode. An incident doesn't end when the graphs go green. It leaves things behind, backlogs, retried work, duplicate records, extra history, and your system has policies that will act on all of that later on their own schedule without asking anyone.

Retention deletes, compaction, roll-ups, expiring caches, billing reconciliation, replication catching up. Every one of those is a timer, and an incident can load all of them at once.

So the postmortem question I'd add is simple: What will this incident cause later on? You'll answer what caused it anyway. This is the other question. What's now scheduled to happen in an hour, in a day, three days, 30 days because of what just happened? And will that hit the same resource that just failed? If CircleCI had asked that on October 7th, the answer might have been sitting in their own retention config.

So what do you do with this when you get to work on Monday? Write down every background job that touches your most important database. Vacuum, retention, compaction, cleanup, purges, backfills. For each of them, find out how much write load it actually creates and when it happens. Then put that load in the capacity model right next to your real traffic. If a retention delete runs at eight every morning, eight every morning is part of your peak.

After every incident, add a line to your postmortem template. What deferred work did this incident create, and when is it going to come due? Put that date in the calendar. Somebody should be watching the graphs when it lands.

Give your cleanup a throttle and an off switch. A cleanup job you can't slow down during an incident is a liability. CircleCI's own follow-up is to change when and how quickly those deletions run, and I'd start in the same place.

And know your hard ceilings. CircleCI had a one terabyte volume that couldn't grow, and after October 6th, they put the log right back on it again. Since then, their Temporal database has moved off that fixed size volume. If you have a ceiling you can't raise, you need an alert well before it and a plan for the day the water rises anyway.

One caution. If your database is small and your cleanup finishes in seconds, don't build an elaborate model for it. A cleanup job on a quiet system is just a cleanup job, nothing else. But this matters when the cleanup and the real work share something scarce. You know, one log, one volume, one CPU, one database for four different services. That was CircleCI's situation, and their first follow-up, finished in the early hours of October 10, was to split that work across several Temporal instances, each with its own database.

Both of CircleCI's post-incident reports are linked in the show notes. Read them in order. The October 6th report is very good. The October 9th report is even better because it's the one where they connect the two and own the miss. Then go look at your own retention settings and ask what your last incident has scheduled for you.

Thank you for joining us on Software Architecture Insights. If you found this episode interesting, please tell your friends and colleagues. You can listen to Software Architecture Insights on all of the major podcast platforms.

And if you want more from me, take a look at some of my many articles at softwarearchitectureinsights.com. And while you're there, join the 2000 people who have subscribed to my newsletter, so you always get my latest content as soon as it's available. Thank you for listening to Software Architecture Insights.
