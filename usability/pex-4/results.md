# P/Ex trial 4: limits and deadlines

2026-12-14. One fresh agent, given the two references, the tool, the
moving-house domain and plan of data model trial 2, and `task.md`. One
run. What it wrote is in `written/`.

## Result

Partial. The plan was changed and passes `check`; the history was
written; the reports at both dates were read correctly. Three of the
five wishes were said as meant. Two could not be:

- "notice at least 28 days before the moving day" was written as a
  `due:`, which judges the day the outcome was recorded done, not the
  notice day the fact states;
- "would like the deposit back within 14 days" has no soft form:
  `due:` is always a problem when missed.

25 runs of the tool; one failure, a comparison with an offset, whose
message showed the fault and not the fix.

## What worked

- `must:` said the limit once and held for both ways; the subject
  removed the same comparison from a way's needs.
- The broken limit was "right and well explained. 'Change what broke
  it, or change the plan' is what the couple needs to hear."
- `--as-of` a day after the notice was due gave "what the couple
  needs: notice was due yesterday, and the way to do it is ready".
- `should:` for a preference between ways, through a fact one way
  gives.

## What the tool got wrong, and what was done

| # | Fault | Done |
|---|---|---|
| A | Work finished while a `must:` could not be told showed as done, exit 0: not knowing the quote got a better report than knowing it was too high | Fixed: the outcome is stopped, the limit is listed, exit 1 |
| B | A way started on an outcome that is stopped, or done again, shows nowhere as under way | Not fixed. It is older than limits: where an outcome's facts hold, its standing ignores a new attempt. Finding F23 |
| C | `due:` is judged on the date of the event, not a date the fact states. Notice given on the 10th and written down on the 20th is "5 days late", and filed where nothing can be fixed | Not fixed: a question for the maintainer |
| D | Transport done nine days early and then undone by the revised quote was "9 days late", with six more lines for what waits on it | Fixed: what was done in time and is undone by a limit is not late. What is held up by a late outcome is one line |
| E | `check` on a history did not say which date it used | Fixed |

## Friction

1. An outcome named "Notice is given in time" shows `done` in the tree
   while late; lateness is only at the bottom.
2. The message for starting work before a `must:` held calls it "what
   it needs", and there is no such `needs:` line.
3. The same `must:` blocks the reserve way too (hiring a van waits for
   the firm's quote). It is what was asked for, and odd.
4. `next` exits with 0 while showing broken limits and late outcomes;
   `status` and `check` exit with 1.
5. Nothing says the booking still stands when only its limit broke.

## What the subject wanted to say and could not

| Wanted | Where it lands |
|---|---|
| A comparison with an offset: "the notice day is on or before 28 days before the moving day" | A question for the maintainer: now, or with date arithmetic in the data model |
| A soft deadline | A question for the maintainer |
| An outcome that is optional within a goal | Open |
| A limit that applies to one way and stays in force after it finishes | Open: a need is not checked again once its way is done |
| A preference between ways | Iteration 6 (choosing) |

## Limits

One run, one agent, who probed beyond the task. No person has yet
read these reports.
