# System model trial 2: failures, choices and a domain

2026-12-15. One fresh agent, given the two references
(`docs/reference/system.md`, `domain.md`), the Stays example with its
domain, the tool and `task.md`. One run. What it wrote is in
`written/`.

## Result

Success, with what the description left open still open. A library
service was written as a domain of 5 kinds and 13 facts and a system
of 7 activities. `check` never failed to read either (no exit 1 or
2) in 18 runs. The first check of the system gave 5 goals flagged;
the final one gives 12 places not decided, all from the description,
and 1 flag that cannot be cleared without deciding something.

The three questions were answered from the tool's output. On the
third, whether the loan is recorded whichever way the member borrows,
the subject tested the tool by removing a `carries:` line and saw the
way named in the flag.

## What worked

- `ends:` for a failure and `when` blocks alone for plain outcomes
  were chosen as intended, without help.
- `unknown (...)` was used for everything the description did not
  decide, as asked, and not decided silently (the fault of trial 1).
- The flag was trusted and understood: "the check is per way".
- The subject kept an `achieves:` knowing it would stay flagged,
  "rather than deleting it to get a clean report".

## What was wrong, and what was done

| # | Fault | Done |
|---|---|---|
| 1 | A component that holds a fact did not hold its denial, and the message did not say so | It now holds both |
| 2 | `show` printed `ends:` for a step that had only `when` blocks | Fixed |
| 3 | A flag gave the activity's line, not the step's | The first step that carries the fact |
| 4 | A fact carried to an undecided participant: "add `holds:` beneath the component" | "carried to someone not yet decided" |
| 5 | "Who exchanges with whom" left out steps begun by someone undecided | Counted on a line of their own |
| 6 | The message for an empty `when` block could not be read | Reworded |
| 7 | The reference still said goals are not checked; did not say a denial may be written, that `continues` may stand alone, or that `needs:` is not checked | Said |
| 8 | `holds:` is accepted under a user and an external system; the reference says a component | Open: question for the maintainer |
| 9 | "Where it can finish: at its last step" is one line for an activity whose last step differs by way | Left |
| 10 | A guarantee is given for a fact carried on an `asks` to an external system, inside a repeat, begun by someone undecided | Left: finding F31 |

## What could not be said

1. **The same steps after either way of a choice**, begun by whoever
   served the member. Written three times.
2. **Handing over and coming back**, or handing over to a way of the
   same activity. `goes to:` never returns, and nothing checks that
   the activity gone to achieves what this one promised.
3. **One undecided thing, said once.** "The catalogue or the desk
   staff" is one decision and appears as four open items; it cannot
   be given `holds:`.
4. **For each.** One reminder for each overdue loan. `concerns:` is
   one loan, and the guarantee is about one.
5. **What sets an activity going when it is a fact becoming true.**
   Ruled in D25 to be a declared component; the reference gives only
   the timer as an example.
6. **What holds where an activity stops.** "Nothing is lent."
7. **No copy of a title.** The domain cannot say "none"; a second
   fact was invented that the tool cannot relate to the first.

## Read

The notation of increments 2 and 3 was written right at the first
attempt, and the check was used as intended. The guarantee is weaker
than its name: it can be met by declaring that someone "holds" a
fact. Findings F31 and F32.
