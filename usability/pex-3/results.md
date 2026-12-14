# P/Ex trial 3: validation and replanning

2026-12-14. Agents as subjects, each fresh, each given the reference,
the tool and the files its task names. One run per task. What the
subjects wrote is in `written/`.

## Results

| Task | Result | Runs of the tool | Notes |
|---|---|---|---|
| Replan (`replan.md`): a cancelled route and withdrawn leave | Success: a new version of the plan and four events; `check` reports no problems; `next` points at the right action | 16 | Used `propose` five times before recording. Added a `strict` rule of its own judgement, wrongly placed once |
| Verify (`verify.md`): five questions, then a rejection and a confirmation recorded | Seven of seven answered correctly; both events accepted at the first attempt | about 18 | Read the `check:` text from the plan file, because no report printed it |

## What worked

- `propose` before recording. It caught two things the subject says it
  would have missed: the new version silently reverted a recorded
  choice of way, and it would have told the travellers to pay an agent
  while the dates were in doubt.
- "In doubt" with its chain of reasons: "I had thought of the dates; I
  had not thought of the hotel."
- Claimed against checked, and the `independent` rule, were read
  correctly from the reports.
- Both subjects recorded new kinds of event (`ruled out`, `changed the
  plan`, `rejected`, `confirmed`) correctly at the first attempt.

## Friction, most serious first

1. **Views disagreed again** (verify). `waits` said "waits on nothing"
   and `order` put the hotel before the dates while `status` showed
   both waiting on a fact in doubt. Fixed below; the cause is F13
   again.
2. **A recorded choice does not survive a change of plan** (replan).
   `chose` made a reserve way the expected one; the new version put
   the ways back in the document's order. Only `propose` showed it.
   Finding F17; a question for the maintainer.
3. **`strict` was read the wrong way round** (replan): put on the
   outcome that should wait, when it belongs on the outcome waited
   for. The message was enough to correct it.
4. **A problem in the past cannot be fixed, and the report said "1
   problem to fix"** (verify). Fixed below, and it raises what the
   exit code should say. A question for the maintainer.
5. **In doubt hid "to check"**, and no report printed the `check:`
   text for an outcome in doubt (verify). Fixed below.
6. **A checked fact shown as firm while its outcome is in doubt**
   (replan). Fixed below.
7. **Confirmed on hearsay** (verify). Carl confirmed the dates on Ana's
   word, and Ana did the work: `independent` was satisfied because
   Carl typed it. Evidence, and who really checked, are not modelled.
   The maintainer has said forgery is for later (D15).
8. **Rejection says more than is true** (verify). Rejecting the hotel
   makes "Hotel in Shinjuku is not reserved", while a reservation
   exists for the wrong month and nothing prompts anyone to cancel it.
   A fact with a value would say it (F10, F14).
9. Words: "under way" for a whole whose parts are partly done and
   where nothing is in progress; "stopped" and "not started" not
   explained in the reference; "Can start now: nothing" beside a
   decision whose answer is to start something; the counts in the
   heading of `check` changing with the history. Starting a reserve way
   without `chose` draws no remark.

## Changed because of the trial

- `waits`, `holds` and `order` no longer treat a fact that is in doubt,
  or waiting for its check, as settled.
- An outcome in doubt shows its `check:` text.
- A fact in doubt is marked so in the list of facts.
- In `check`, problems in what happened have their own section, which
  says nothing there can be fixed, and they no longer make the plan
  "not sound".
- The reference explains each state.

## Limits

One run per task; one model family; agents. The replan subject found
`propose` unprompted because the reference's section on changing the
plan leads with it.
