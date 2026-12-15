# Data model trial 1: a bicycle repair shop

2026-12-15. One fresh agent, given `docs/reference/data.md`, the tool
and `task.md`; no examples. One run. What it wrote is in `written/`
(with the one line changed afterwards to the form it first tried,
which now reads, and `told apart by:` respelled `identified by:` after
D37).

## Result

Success. Five record types and an example set, sound at the third
check; the two failed checks were both on one line, a list of private
copies. Both questions (which fields point and which hold inside;
what an example must write for a part used) were answered correctly
from `show`. 19 checks in all, 8 of them deliberate breakages to read
the messages.

## What worked

- Pointing or holding inside was chosen by the rule without
  hesitation, and a private copy was reached for unprompted for "the
  price as charged".
- `immutable` on the booked-in date, as meant.
- The messages for a pointer written as a block, a bad date, a bad
  word, a missing record and two records told apart alike were each
  enough to fix the fault. "The pointer messages are the best in the
  tool."
- "Not checked: whether the examples are true to the world" was
  called honest and useful.

## Faults found, and what was done

| | Fault | Done |
|---|---|---|
| 1 | A list of private copies had no grammatical spelling; only `a list of a private copy of a part` read | Fixed: `a list of private copies of parts` |
| 2 | "is not a type" listed the types without private copies, `immutable` or `if any` | Fixed |
| 3 | `immutable` could not stand inside a list | Fixed: `a list of immutable dates` |
| 4 | `an immutable list` did not say whether the list or each element is frozen | Fixed: the field says the whole; an element says itself |
| 5 | `show` printed nested records under `-:`, which is not what is written | Fixed: `a part:` |
| 6 | The reference named examples and a document the subject did not have | The trial's fault, not the reference's |
| 7 | Not said: how an empty list is written, that column order is free, that a word of `one of` may have spaces, what heads a private copy in an example | Fixed in the reference |
| 8 | A pointer to nothing listed the same key twice after a duplicate | Fixed |

## Wanted and not sayable (for the maintainer)

1. **Unique, apart from identity.** `told apart by` is the only way
   to say unique, so a customer unique by phone and also by email
   cannot be said, and every bicycle names its owner by phone number.
2. **A private copy of part of a record**, or with something added (a
   quantity). The copy demands every field.
3. **Where a private copy came from.** A copy with a part number that
   no part has is sound, so a typo passes.
4. **Frozen from a moment**: "a finished job's parts are frozen", not
   always frozen.
5. **Rules between fields**: finished is known exactly when status is
   done or collected. Known to be absent (conditions, increment 2).
6. **A table beneath a field**, for a short list of small records
   held inside; a price sat at 14 spaces of indent.
7. No money, whole number or duration; a unit lives in the field's
   name.
