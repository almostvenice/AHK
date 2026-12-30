# Caregiver roster and Todoist handoff

This document is the operating record for the Py Haus caregiver checklist in Todoist and the scheduled roster sync that reads the published Google Sheet. It covers what exists today, how a run works, why the design landed here, and what still has to be decided before the test mapping can be replaced with real caregiver accounts.

Snapshot date: Thursday, December 24, 2026, America/New_York.

The live automation does **not** live in this repository. It lives in one Cursor cloud-agent conversation, using Todoist MCP plus three timer subscriptions. This file is the handoff so a later person or agent can reconstruct that conversation’s rules.

Conversation: [Todoist MCP integration](https://cursor.com/agents/bc-38ba8f96-1426-4f37-9d24-db850bf062ae)

---

## 1. What the system is for

Caregivers already had a paper/Word chore list and a monthly Google Sheet roster. The goal was to put the chores on a shared Todoist board, then assign each shift’s chores to whoever is on that shift.

Two later needs came up and were kept separate from the daily roster:

- Weekly and monthly chores have dedicated caregivers, taken from initials on the updated chore list.
- Health notes and photos, currently sent in WhatsApp, needed a place in Todoist that is not mixed into the chore checklist.

The current test maps every caregiver name to one Todoist account: `ainotayev@gmail.com` (user id `61731213`). Until real caregiver accounts are mapped, a roster change cannot show up as a different Todoist assignee. The run result is the check that the right name was read.

---

## 2. Current state

### 2.1 Todoist workspace

Workspace id: `890583` (Py Haus / John Py team).

Todoist MCP in this conversation is connected as **John Py** (`61609111`, `assistantjohnpy@gmail.com`). That account created the live projects.

Early messages linked **Weekly Chores & Shift Handoff** as `6j6w9M2hV6vfM4QC`. The live board is **Weekly Chores / Shift Handoff**, id `6j6wJrmQMPJP9Hqr`. Use the live ids in this document. The old link is not the current board.

| Project | Id | View | Role |
|---|---|---|---|
| Weekly Chores / Shift Handoff | `6j6wJrmQMPJP9Hqr` | board | Daily, weekly, monthly, garbage, and party-reset checklists |
| Health | `6jF6p46Cx7vcR5q9` | board | Health notes, separate from chores |

Chore project collaborators as of this snapshot:

- John Py, `61609111`, `assistantjohnpy@gmail.com`
- David, `61729277`, `almostvenice@gmail.com`
- Anatoliy Inotayev, `61731213`, `ainotayev@gmail.com`

Health project collaborators as of this snapshot:

- The same three people
- Eisa Chaudhary, `61796098`, `eisarkc@gmail.com`

Health inherited team-default sharing. Eisa is on Health and not on the chore project. If Health should be narrower, restrict it.

### 2.2 Chore project sections

| Section | Id | Tasks | Assigned by |
|---|---|---|---|
| 1. Morning shift · 6:30 AM–1:00 PM ET | `6j6wJwHRjf79M4HJ` | 13 | Daily roster sync |
| 2. Afternoon shift · 1:00–7:00 PM ET | `6j6wJwMp64qPX6hr` | 11 | Daily roster sync |
| 3. Night shift · 7:00 PM–6:30 AM ET | `6j6wJwJJcCcWcwvr` | 13 | Daily roster sync |
| 4. Live-in weekly | `6j6wJwJF858qxQGJ` | 8 | Initials on the chore list; not the daily roster |
| 5. Monthly / as needed | `6j6wJwPW35Hh2q7r` | 10 | Initials on the chore list; not the daily roster |
| 6. Tuesday garbage | `6j6wJwMCrcf23V9J` | 2 | Unassigned |
| 7. After events / parties | `6j6wJwMJ8Xg5pJmJ` | 39 | Template; unassigned |

The chore project has 96 active tasks. Weekly tasks carry the `Weekly` label. Monthly / as-needed tasks carry the `Monthly` label.

House courtesy lives in the project description, not as extra daily checkboxes.

### 2.3 Health project sections

| Column | Id |
|---|---|
| BP | `6jF6p4H9hj8VW68h` |
| Bowl Movement | `6jF6p4HCcQhWvh69` |
| Other | `6jF6p4J55fXhpVjh` |

As of this snapshot the Health board has no tasks. The intended use is one task per entry, the reading or note on the task, and each photo as its own comment. Completing the task files the entry. Completed entries stay in project history.

### 2.4 Published roster

Original editable sheet:

`https://docs.google.com/spreadsheets/d/1TsFsPGxjnvrBQGAb89TVELXqcSBao0doqLzbmfHQDVA/edit`

Published workbook used by the sync:

`https://docs.google.com/spreadsheets/d/e/2PACX-1vRBHldk_XIDvBubMjpJa97PV1WqWuXLo7D3Gd3QdGfn0pmgsZqbZiJfpgEEHzgtBBSiMqUt-CaL700I/pubhtml`

CSV for one tab:

`https://docs.google.com/spreadsheets/d/e/2PACX-1vRBHldk_XIDvBubMjpJa97PV1WqWuXLo7D3Gd3QdGfn0pmgsZqbZiJfpgEEHzgtBBSiMqUt-CaL700I/pub?gid=GID&single=true&output=csv`

| Month tab | gid |
|---|---|
| December | `0` |
| January | `327913097` |
| February | `1783125323` |

The published page sends `noindex, nofollow, nosnippet`. The user accepted the link as long as it is not web-searchable. Anyone who has the link can still read names, hours, and notes. The original file should stay off “Public on the web,” because that setting can be indexed.

Keep **Automatically republish when changes are made** on. Otherwise the public copy stays frozen when the next week is filled in.

Sheet layout on each month tab:

- Row with the month name is the header: Day, Morning Caregiver, shift times, Afternoon Caregiver, shift times, Night Caregiver, shift times, NOTES, Training Hrs.
- Each following row’s first column is the day of month.
- The sync reads only the caregiver name for the shift that is about to start.
- Hours, training, weekly totals, and NOTES are not used for assignment.

As of December 24, 2026:

- December 14–27 have names.
- December 1–13 and December 28–31 are blank.
- January and February tabs exist, and their caregiver cells are still blank.

Blank cells mean “leave the current Todoist assignee alone.”

### 2.5 Timer subscriptions

These belong to the Cursor conversation above. They show under the Listening / Triggers pill. They are not Todoist Automations.

| Name | UTC cron | Eastern Standard Time | Shift section |
|---|---|---|---|
| `caregiver-morning` | `15 11 * * *` | 6:15 AM | Morning |
| `caregiver-afternoon` | `45 17 * * *` | 12:45 PM | Afternoon |
| `caregiver-night` | `45 23 * * *` | 6:45 PM | Night |

Each run is 15 minutes before the shift starts.

Current subscription ids as of this snapshot, all expiring around 6:45 PM ET on December 27, 2026:

- Morning: `sub_021ff115-814d-48ab-b8f1-fb55ebdeb324`
- Afternoon: `sub_81030a2d-9abb-496d-b90d-fa47e6d28347`
- Night: `sub_8279a3c3-3755-4ebb-96ed-9f64f4038ac0`

Subscriptions expire. Each run lists them and, if one is missing or expires within 48 hours, unsubscribes it and re-subscribes with the same name, prompt, and cron. They were last renewed on December 20, 2026. The next renewal window starts when a run sees expiry inside 48 hours, which is around the December 25 evening run.

After US daylight saving begins, move each cron one hour earlier:

- Morning: `15 10 * * *`
- Afternoon: `45 16 * * *`
- Night: `45 22 * * *`

If this conversation is archived, the timers are removed, or a renewal is missed past expiry, the roster sync stops. Todoist chores keep their last assignee.

### 2.6 Separate Todoist automation already in place

**Daily Activity Report** is a Todoist automation, not one of the Cursor timers. Every day at 11:55 PM it emails that day’s completions and comments for Weekly Chores / Shift Handoff to `assistantjohnpy@gmail.com` and `py.john@gmail.com`, from `ainotayev@gmail.com`. The roster sync was designed not to touch that report.

---

## 3. How a shift run works

A timer wakes the same Cursor conversation. The run does only this:

1. Determine today’s date in America/New_York.
2. Open the published tab named for the current month. If a later month tab exists, use that gid from the published page.
3. Find the row whose first column is today’s day of month.
4. Read only that shift’s caregiver cell. Ignore NOTES. Do not reassign because of a coverage note.
5. If the cell is blank, leave every assignee unchanged.
6. If the cell has a name, assign every task in that shift’s section to `61731213`. Skip tasks already assigned to that user. Do not assign any other user.
7. Do not create tasks, sections, projects, or Todoist automations. Do not change due dates, labels, descriptions, content, or any other section.
8. List the three timer subscriptions and renew any that are missing or expire within 48 hours.
9. Reply with the New York date, the name from the cell, and whether any assignee changed.

Weekly, monthly, garbage, and party tasks are outside this loop.

### 3.1 Name map for the test

Every sheet name currently maps to `ainotayev@gmail.com` / `61731213`:

- Pav / Pavel / P
- Michael / M
- Shelyn
- Sheena / SV
- Shameera / SH

The user confirmed **SV = Sheena** and **SH = Shameera**. **M = Michael** and **P = Pav** were inferred from the schedule and written into the task descriptions; the user did not separately confirm those two initials.

`SS` appears on Benny’s medicine. The chore list does not give a full name for SS. That task is assigned to the test account because it has initials, but SS has not been identified.

Unassigned on purpose, because the updated chore list has no initials:

- Fill the bird feeder
- Do John’s nails
- Shave John’s chocha
- Clean the back patio if it is messy
- Clean and organize the garage
- Both Tuesday garbage tasks
- The party-reset template

### 3.2 Dedicated weekly and monthly owners

These stay with the chore-list initials. A same-day shift swap does not move them. They were assigned once on December 15 from the updated PDF. There is no Monday or 1st timer that re-reads those initials. If the dedicated owner changes, someone has to update Todoist by hand.

Weekly, every Monday:

| Chore | Initials | Person |
|---|---|---|
| Clean the coffee machine if it was used often | M | Michael |
| Clean the air fryer or stove if it was used | M | Michael |
| Clean and organize the to-go cart | M | Michael |
| Fully clean John’s bathroom | SV | Sheena |
| Wipe the headboard and subwoofer area | SV | Sheena |
| Water the plants | P | Pav |
| Dust throughout the house | SH | Shameera |
| Fill the bird feeder | none | unassigned |

Monthly / as needed:

| Chore | Initials | Person | Due |
|---|---|---|---|
| Give Benny his medicine | SS | unidentified | 1st of the month, 6:30 AM ET |
| Clean and organize the refrigerator | SH | Shameera | 1st |
| Clean and organize cabinets and dry storage | SH | Shameera | 1st |
| Clean and maintain the laundry machines | M | Michael | 1st |
| Refill John’s bathroom plant vials | M | Michael | 1st |
| Shower Benny if needed | P | Pav | no date |
| John’s nails | none | unassigned | 1st |
| Shave John’s chocha | none | unassigned | 1st |
| Back patio | none | unassigned | no date |
| Garage | none | unassigned | no date |

When a weekly or monthly chore is finished, the caregiver adds a comment that says `Completed`. Todoist stamps that comment with the time. Checking the task off is what rolls a recurring chore to the next Monday or the next 1st.

### 3.3 Shift task order

The board was sorted so John’s care comes before ordinary housework. Benny’s after-shift or as-needed tasks sit after the shift sign-off, because they are not on the same clock as the house reset.

Morning, 6:30 AM ET, walk at 1:00 PM ET:

1. Sign off the night reset
2. John’s wheelchair, secretion canisters, feeding bag pole, frequently used surfaces
3. Kitchen dishes, counters, sink, trash, sweep
4. Benny food, water, then the after-shift walk

Afternoon, 1:00 PM ET, walk and yard at 7:00 PM ET:

1. Sign off the morning reset
2. Kitchen, floors, trash, supplies, tell Shelyn when supplies are low
3. Benny walk and yard pickup

Night, 7:00 PM ET:

1. Sign off afternoon house maintenance
2. Charge equipment, EyeGaze bar, VOCSN carriers, store equipment
3. John’s bedroom trash, sink, counters, restock
4. Dreame robot vacuum
5. Friday–Sunday only: quick vacuum and full-house wipe-down
6. Benny outside if needed

Night section title in Todoist ends at 6:30 AM. The sheet often ends the night shift at 7:00 AM, and some weekend rows end at 6:30 AM. The sync follows the name in the cell and leaves those times alone.

---

## 4. Thought process

This section is the design history. It is here so a later change does not undo a decision that was already made on purpose.

### 4.1 Start from the existing chore list, not a new process

The first Todoist work was a template, not a roster sync. The source was the household chore list. The layout followed that list: three shifts, live-in weekly, monthly / as needed, Tuesday garbage, after-event reset, and house courtesy in the project description.

John’s Google Calendar was considered as a roster. The user clarified that the calendar holds John’s activities and events, not caregiver shifts. Calendar stayed in the design only for gatherings: if an event title contains party, parties, gathering, potluck, or game night, and it is not clearly somewhere else, duplicate the Section 7 template and link back to the event. A holiday or an “in town” entry does not get a checklist by itself. That duplication is still manual.

### 4.2 Make the board usable during a shift

Several early corrections were about how caregivers actually use the board:

- Recurring check-offs have to reset on the real schedule. A Sunday date on a daily chore was treated as a bug.
- Date and initials in the description were replaced with a `Completed` comment, because Todoist already stamps the comment.
- After-shift Benny tasks were moved to the shift-end time. The afternoon walk and yard pickup share 7:00 PM.
- Benny tasks were moved below sign-off, because they are after the shift or only when needed.
- John’s care chores were raised in priority and sorted above housework.
- Weekly chores were moved to Monday, monthly chores to the 1st, so they reset with the week or month.
- 30-minute reminders were removed because they were assigned to the admin email and flooding that inbox. The account auto-reminder was also turned off so those reminders would not come back.

The user also asked whether activity reporting could replace sign-off comments. Reporting can show who completed a task and when. Comments are still the place for an exception or something left open. Sign-off automation was paused because caregivers already handle handoff themselves. Supervisor approval of completions was left on the table and not built.

### 4.3 The roster moved to a Google Sheet

The scheduling source became a Google Sheet with one tab per month. The useful fields are the three caregiver names. Weekly and monthly chores were then given dedicated owners from initials on the updated PDF. The user said SV is Sheena and SH is Shameera. Not every weekly or monthly chore has initials, so those stay unassigned.

The user was ready to involve caregivers, and asked to test with `ainotayev@gmail.com` assigned to every name. That is why the live sync still writes one user id.

### 4.4 Why the sync is not a Todoist Automation

The first plan was a Todoist Automation that reads the sheet on a schedule. That path failed for this account:

- Todoist Automations can schedule a read, but it cannot start a run when a Google Sheet cell changes.
- Google Drive can notice that a file changed. Drive cannot read spreadsheet cells.
- A Drive or Sheets connection inside Todoist is not available to this Cursor chat.
- In this Automations account, the spreadsheet readers offered were Airtable and Microsoft Excel, not Google Sheets.
- The user did not want to move the roster off Google Sheets, because next week and the week after will change.

The workable path was to publish the sheet to the web and let a scheduled run in this chat fetch the CSV, then assign Todoist tasks through the Todoist MCP already connected here.

That choice has consequences:

- The automation is this conversation, not a Todoist Automation and not a file in this repo.
- A Todoist Automation will not pick up later sheet edits.
- The published copy must keep republishing, or the sync reads a stale roster.
- Reliability depends on the Cursor timer firing, the published CSV staying reachable, and the Todoist connection still working.

The user asked whether this was reliable. The answer given at the time still holds: it is reliable enough if every run does the same fixed read. A missed run leaves the previous assignee in place. During the one-account test, Todoist itself cannot show whether the right name was read. The run reply is the check.

### 4.5 Why runs happen before each shift, not once a day

The sheet notes include same-day coverage, training, and days off. A once-a-day assignment would miss a swap that happens after the morning read. The chosen times are 15 minutes before each shift: 6:15 AM, 12:45 PM, and 6:45 PM ET.

The user asked whether NOTES could drive exceptions. The agent could parse some cover notes, with limits: a cover that starts mid-shift cannot split one shift’s chore block. The user decided to leave NOTES alone: “we can let the caregivers work it out amongst themselves.” The live prompts therefore ignore NOTES even when a note says someone is off or covering.

Same-day sheet notes do appear. On December 21 the afternoon cell said Michael and NOTES said “PAV OFF.” The afternoon run used the cell name and ignored the note.

### 4.6 Why blank cells do not clear assignees

If a future day has no name yet, wiping the assignee would leave the shift with nobody on the board. The rule is: a blank cell leaves the previous assignee unchanged. That is why December 28–31 and the empty January tab will not unassign the test account.

### 4.7 Why Health is a separate project

Caregivers currently log vitals in WhatsApp as photos plus a few lines of notes. Todoist can store that pattern: a comment, one attachment per comment, and history of who wrote it. It is a task log, not a health chart. There are no structured vital fields and no trend view.

Recurring chore tasks were the wrong place for those photos. A recurring task is one task whose date moves forward, and comments stay on that same task, so Monday’s photo and Friday’s photo would pile into one thread.

The user asked for a separate project, then named it **Health** with columns **BP**, **Bowl Movement**, and **Other**. The chore project and the shift timers were left unchanged.

Limits that still matter:

- One attachment per comment, so three photos means three comments.
- Free-plan attachments are capped at 5 MB. Paid plans are higher; ordinary phone photos usually fit.
- Todoist is SOC 2 Type II, and Todoist’s own materials say it is not HIPAA compliant. Do not treat Health as a medical record system.
- During the one-account test, every comment would show as the same person.

### 4.8 What was deliberately not automated

- Parsing NOTES for coverage.
- Assigning weekly and monthly chores from the daily roster.
- Creating a new Todoist Automation on each run.
- Changing due dates during a shift sync.
- Building caregiver-specific Todoist accounts.
- Supervisor approval of completions.
- Automatic duplication of the party-reset template.
- Putting real vitals or photos into Health.

---

## 5. Operating notes and known issues

### 5.1 Due dates can look old even when recurrence is correct

On December 15 the daily chores were moved onto that day’s occurrence. As of December 24, many daily tasks still show a due date of December 15, weekly tasks still show December 14, and some monthly tasks still show December 1. Recurring Todoist tasks stay on the last unfinished occurrence until someone checks them off. The shift sync is forbidden from changing due dates, so it will not repair this.

If the board looks overdue, the first check is whether the chores were completed, not whether the roster sync failed.

### 5.2 The one-account test hides assignment bugs

While every name maps to `61731213`, a wrong name in the sheet still produces the same Todoist assignee. Confirm the run reply, not the board, until real accounts exist.

### 5.3 January needs names before January 1

The January tab is published and empty. On January 1 the morning run will open January, find a blank Morning cell, and leave December’s last assignee in place. Fill January before that run if the roster should change.

### 5.4 February’s day-of-week column looks wrong

The February tab’s Day column repeats values such as Tues on dates that are not Tuesdays. The sync keys off the day-of-month number, not the weekday name, so assignment can still work. Anyone editing February should still fix that column.

### 5.5 Timer expiry is a hard stop

If a run does not renew a subscription before `expiresAt`, that shift stops syncing. After any gap, list subscriptions in the owning conversation and recreate any missing timer with the prompt in section 6.

### 5.6 Privacy

The published sheet URL, caregiver names, and household care details are operational secrets even though the published page is unlisted. Do not paste the published link into a public ticket. Health notes are more sensitive than the chore list.

---

## 6. How to recreate or continue the sync

Use the same Cursor conversation if it is still available. The timers are attached to that conversation.

If the timers must be recreated, subscribe three conversation timers with these names and UTC crons, and with the prompts below. After daylight saving starts, use the earlier crons from section 2.5.

Morning prompt:

```
Caregiver roster sync for the Morning shift only. Determine today's date in America/New_York.

Read the published schedule. Workbook: https://docs.google.com/spreadsheets/d/e/2PACX-1vRBHldk_XIDvBubMjpJa97PV1WqWuXLo7D3Gd3QdGfn0pmgsZqbZiJfpgEEHzgtBBSiMqUt-CaL700I/pubhtml
Month tabs and gids: December=0, January=327913097, February=1783125323. CSV: https://docs.google.com/spreadsheets/d/e/2PACX-1vRBHldk_XIDvBubMjpJa97PV1WqWuXLo7D3Gd3QdGfn0pmgsZqbZiJfpgEEHzgtBBSiMqUt-CaL700I/pub?gid=GID&single=true&output=csv
Open the tab whose name is the current month. If a later month tab exists, use that gid from the published page.

Find the row whose first column is today's day-of-month. Read only the Morning Caregiver cell. Ignore the NOTES column. Do not reassign anyone because of a coverage note.

If that cell is blank, leave every assignee unchanged. If it has a name, assign every task in Todoist section 6j6wJwHRjf79M4HJ (project 6j6wJrmQMPJP9Hqr) to user 61731213 (ainotayev@gmail.com). Every caregiver name maps to that account for this test. Skip tasks already assigned to 61731213. Do not assign any other user.

Do not create tasks, sections, projects, or Todoist automations. Do not change due dates, labels, descriptions, content, or any section other than Morning.

Then list this conversation's timer subscriptions. If caregiver-morning, caregiver-afternoon, or caregiver-night is missing or expires within 48 hours, unsubscribe the expiring one and re-subscribe it with the same name, prompt, and UTC cron: morning 15 11 * * *, afternoon 45 17 * * *, night 45 23 * * *. These UTC times are 6:15 AM, 12:45 PM, and 6:45 PM Eastern Standard Time. After US daylight saving begins, move each cron one hour earlier.

Reply with the New York date, the morning name from the cell, and whether any assignee changed.
```

Afternoon and night prompts are the same pattern, with these substitutions:

- Afternoon: read the Afternoon Caregiver cell; section `6j6wJwMp64qPX6hr`; change only Afternoon; reply with the afternoon name.
- Night: read the Night Caregiver cell; section `6j6wJwJJcCcWcwvr`; change only Night; reply with the night name.

A manual check of today’s row:

```bash
curl -sL "https://docs.google.com/spreadsheets/d/e/2PACX-1vRBHldk_XIDvBubMjpJa97PV1WqWuXLo7D3Gd3QdGfn0pmgsZqbZiJfpgEEHzgtBBSiMqUt-CaL700I/pub?gid=0&single=true&output=csv"
```

Replace `gid=0` with the current month’s gid.

---

## 7. Next decisions

These are the open items, in the order they block a real caregiver rollout:

1. Invite each caregiver to Todoist and record the real name-to-user-id map. Until then, keep the test mapping.
2. Identify SS, or leave Benny’s medicine on the test account. Confirm that M is Michael and P is Pav.
3. Fill January names, and keep automatic republish on.
4. Decide whether Health should stay visible to the whole team, including Eisa, or be restricted.
5. Decide whether caregivers will log Health entries as one task per reading, with one photo per comment.
6. Decide whether overdue daily/weekly/monthly dates should be rolled forward, or left until caregivers check the chores off.
7. After the test, change the three timer prompts so each sheet name assigns that person’s Todoist id. Keep the blank-cell and ignore-NOTES rules unless the user changes them.
8. Before March 2027, move the UTC crons one hour earlier for daylight saving.
9. Keep renewing the three timers. They currently expire on December 27, 2026.
10. If weekly or monthly owners change, update those Todoist assignees by hand. No timer does that today.

---

## 8. Source materials used to build this

- Original chore list Word document, then the updated `Chore List.pdf` with weekly/monthly initials.
- Published caregiver schedule, December / January / February tabs.
- Live Todoist projects `Weekly Chores / Shift Handoff` and `Health`.
- The Cursor conversation that owns the three shift timers.
