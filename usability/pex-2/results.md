# P/Ex trial 2: the history

2026-12-14. Agents as subjects, each fresh, each given only the files
its task names. One run per task except *record*, run twice. The tasks
are beside this file; what the subjects wrote is in `written/`.

## Results

| Task | Given | Result | Runs of the tool | Notes |
|---|---|---|---|---|
| Record (`record.md`), first run | plan, reference, tool | Success: the history read on the first attempt, with no error | 4 | The reference it was given was out of date: it lacked `ruled out`, `tries:` and `--as-of` |
| Record, second run | the same, with the current reference | Success: read on the first attempt | 4 | Wrote almost the same history; did not use `ruled out` |
| Read (`read.md`) | plan, history, reference, tool | Eight of eight answered; seven correct, one hedged on a point the tool leaves open (whether an outlined way can start) | 15 | Found `--as-of` from `vivace help` alone |
| Repair (`repair.md`), `broken.history` | plan, tool; no reference | Success: nine changes, the history reads | 4 of `status` | Two changes were guesses it flagged itself |

## What worked

- Both record subjects wrote a history that read at the first attempt,
  from a prose account told out of order.
- The messages alone were enough to repair nine faults without the
  reference.
- *Claimed* against *observed* was read correctly and used: the read
  subject answered "has anyone checked the hotel?" from it, unprompted
  on how.
- `--as-of` answered "how did things stand on the evening of the
  10th".
- A broken rule was found and explained from the status.

## Friction, most serious first

1. **A fact that stops holding leaves no trace** (both record
   subjects). Ben's leave was granted, then withdrawn. Entered as
   `observed: Ben has no leave from work`, it replaced the claim; the
   outcome went back to `ready` as if never asked; and the dates agreed
   on that leave stayed `done` with no remark. Both subjects expected
   one. Finding F11.
2. **The status shows the present and forgets the story** (three
   subjects). Once another way is chosen, two failures and their notes
   appear nowhere. Finding F12.
3. **Errors arrive in layers** (repair). The counts went 5, 1, 3. The
   message now says that names and order are checked once every line
   reads.
4. **Two repairs could not be decided from the messages**: which of
   two dates out of order is wrong, and when a missing `started`
   happened. Probably nothing can decide them; the subject said so in
   its notes, which is the right outcome.
5. **`ruled out` was not used** for "he gave up on the post", by
   either record subject; the second had it in its reference. The
   tries were used up, so nothing required it. Whether giving up
   should be recorded when the tool already knows is unclear to a
   writer.
6. **Outputs that disagree with each other** (read): after the tries
   are used up, `status` asks for a decision while `order` and `check`
   treat the reserve way as already expected; `waits` says the stopped
   outcome "waits on nothing".
7. **Joined by hand** (read): which outcome is done on whose word;
   what a choice costs. Both are fixed below.
8. Wanted and not there: what one person can do (F3); a list of facts
   nobody has checked (iteration 3); deadlines (F10); work under way
   for a long time; the events between two dates.

## Changed because of the trial

- A done outcome's line in `status` says on whose word.
- A decision lists each choice with its note, and says when the plan
  holds that other ways exist.
- `next` says "nothing" under "Can start now" instead of leaving the
  section out.
- A thing not declared: the message says the line to change is in the
  plan.
- The reference says who may be named, and that `--as-of` includes the
  day's events.

## Limits

One run per task, two for record; one model family; the subjects are
agents; the first record run had a stale reference, which is why it
was run again. The trial shows the tasks can be done and where they
rub. It does not measure how often.
