# Data model trial 2: repositories, questions, before and after

2026-12-15. One fresh agent, given `docs/reference/data.md`, the tool,
the bicycle shop of trial 1 and `task.md`. One run. What it wrote is
in `written/`, with its third example set respelled under `refused:`,
a form the trial asked for and which was built afterwards.

## Result

Success. Repositories, five named questions with expected answers,
ten new records, a second example set made from the first by five
changes, and three changes meant to be refused: all written in one
edit and accepted at the first check. The last question was answered
with `ask` through two pointers (`bicycle's owner is 555 0101`).

## What worked

- The before-and-after form "was obvious to write".
- The refusals "say what to do instead".
- Questions checked against the types before being asked caught
  mistakes with useful reasons.
- Nested tables and empty lists were guessed right.

## Faults found, and what was done

| | Fault | Done |
|---|---|---|
| 1 | `show` said a refused change had been made | Fixed: a change is whole or not at all, and only what was done is listed |
| 2 | No way to say "this is expected to be refused"; the file had to be left unsound | Built: `refused:` |
| 3 | Nothing said that expectations had been asked | Fixed: "10 things expected of the examples hold" |
| 4 | Text compared with regard to capitals, silently | Fixed: without regard |
| 5 | `ask` printed whole records where only their names were wanted | Fixed in part: what identifies each is printed first |
| 6 | "is over 10": "over 10 is not a number" | Fixed: the message names the comparisons |
| 7 | A wrong record name in a question listed no records | Fixed |
| 8 | Reference: order of sections, exit codes of `ask` and of "Still open", singular names, `is DATE`, tables for private copies, inheritance of `expect:` | Fixed |

## Wanted and not sayable (for the maintainer)

1. **Who points to a record**: "customers who have no bicycles", "a
   customer's jobs". Only the forward direction can be asked.
2. **`is one of`** in a condition, to avoid repeating `status is`.
   Built after the trial.
3. **Another name for a record** in questions: "jobs" for "repair
   jobs".
4. **Words a shop owner uses**: "has no email" for `is missing`,
   "costs more than" for `price is more than`.
5. Comparing two fields, asking about a list held inside, totals, and
   rules between fields: known to be absent.
6. A key that contains `/` or a comma cannot be written.
