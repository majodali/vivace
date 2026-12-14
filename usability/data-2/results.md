# Data model trial 2: dates and amounts in a plan

2026-12-14. One fresh agent, given the two references, the tool, the
moving-house domain and plan of trial 1, and `task.md`. One run. What
it wrote is in `written/`.

## Result

Success. The domain and plan were changed to carry the moving day, the
notice day, a quote and who each contact belongs to; the history was
written; `check` passed on all three at the first attempt. 36 runs of
the tool, most of them probes the subject made to test the edges. The
subject found seven things the tool got wrong, which is the trial's
main result.

## What worked

- Values, limits, names and comparisons were written correctly from
  the reference alone, including a name with no slots and a relation
  with `at most one`.
- The change of moving day put the removal booking in doubt, naming
  the old day, the new one, who changed it and when. "A firm booked
  for the 12th has to be asked again."
- Error messages for a wrong value, an unknown thing and a wrong word
  were each enough to fix the fault.

## What the tool got wrong, and what was done

| # | Fault | Done |
|---|---|---|
| 1 | A suggestion said nothing needs the outcome that finds the quote, while `waits` and `order` showed the booking waiting on it | Fixed: a need that compares a value counts as a need of what finds it |
| 2 | `2027-13-45` was accepted as a date | Fixed: a date is a day that exists |
| 3 | `observed: the moving day is 2027-06-12` was taken as a comparison, and the day stayed unknown | Fixed: `NAME is VALUE` states the value |
| 4 | Finishing a way claimed "the notice day is known" and both comparisons, with no date anywhere | Fixed: what follows from values is worked out and never claimed. The outcome shows as under way, and says which value to record |
| 5 | A comparison worked out from an observed value was listed as claimed when a way finished afterwards | Fixed by 4 |
| 6 | A comparison that flipped was attributed to whoever observed the first of its values | Fixed: it carries the date and author of the latest value it reads |
| 7 | The notice was put in doubt by the change of day although its comparisons still held | Fixed: work that rests on a comparison rests on the comparison, which is worked out again; work that rests on a value being known rests on the value |

## Not fixed

- **What is put in doubt depends on how the history was written.**
  Work recorded as started and finished is put in doubt; the same
  thing recorded only as `observed:` is not. The reference now says
  so. Whether an observation should carry what it rested on is a
  question (finding F21).
- **Nothing looks forward.** A change of day says what finished work
  it unsettles, and nothing about work not yet done that reads the
  day. `vivace holds` gives that list from the plan.
- **A wrong comparison word gets the value's message.** `is before
  900` says "before 900" is not a number.
- `status` and `next` exit with 0 while outcomes are in doubt.

## What the subject wanted to say and could not

| Wanted | Where it lands |
|---|---|
| A limit that belongs to the plan or the outcome, whichever way is taken: "the quote must be at most 900" | P/Ex iteration 5 (constraints) |
| Date arithmetic: "notice at least four weeks before the moving day" | Data model iteration 3, or 5 with constraints |
| "Not yet given": a denial, or an unset, for a fact with a value | Open; the reference says the value is simply not known |
| A relation that constrains other facts; joint ownership | Data model iteration 3 (rules) |
| A booking or a quote that is *for* a date, so that a new date unsettles it however it was recorded | Modelling: a fact with the date in it. Shows that F21 matters |
| Money with a currency | Units, later |
| A value that is provisional or firm | Open |

## Limits

One run, one agent. The subject probed well beyond the task, which is
why this run found more than trial 1; a second subject would find
other edges.
