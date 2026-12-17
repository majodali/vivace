# Ninth trial (P/Ex 5): the plan and fact readers under D49

2026-12-17. Subject: a fresh agent with `pex.md`, `domain.md`, the
binary and [task.md](task.md). Its report in full: [report.md](report.md);
its files: [written/](written/).

## Outcome

The domain was sound at the first check. The plan took 7 runs of
`check`, the history 5. All three end with no problems. Of the 13
planted mistakes, 8 were reported with a message that was enough
(a, c, d, e, g, h, i, k); `2.50` and `2.5` were one value (l).

## Faults found, and what was done

| # | Fault | Done |
|---|---|---|
| 1 | A comparison that stands only under `should:` or `must:` was never worked out from recorded values: "not known to be so yet" for ever; an outcome `done` and its limit "cannot be told" at once | Fixed: the facts a plan speaks of include its limits. An old fault (iteration 5), not of this increment |
| 2 | `Water is sorted` and `The opening day is set` refused as the fact `{bed} is {size}`, though `sorted` and `set` are no sizes | Fixed: a name is taken for a fact with an undeclared thing only when its value slots fit |
| 3 | A name that is a fact, with a `done when:` that has that fact and one more, was refused | Fixed: accepted; the name's fact is said once and more is said |
| 4 | In a history a `#12` without quotes also gave "does not name its plan" and "does not say whose it is" | Fixed |
| 5 | A note in quotes in a history kept its quote marks in `story` | Fixed |
| 6 | `2027-02-30` on an event: the message did not say the day does not exist | Fixed |
| 7 | `1.5 days after`: the message did not say N is whole | Fixed |
| 8 | `observed: the plumber quotes 1,150` gave "no fact like "150"" | Fixed: the message of a plan |

## Not fixed: for the maintainer (ruled in D54; 1, 2, 3, 4, 6, 7 built)

1. **A person named as a bed is accepted** when no sentence of the
   domain could then be read two ways. D49 rule 1 says "refused
   where declared"; as built it is refused only when a sentence
   would have two readings. Options: (A) as built; (B) refuse one
   name in two kinds always. Recommended: B. It is the rule as
   ruled, costs no example, and a domain that later gains a
   sentence cannot then break a plan.
2. **`check` calls a plan sound that cannot proceed**: a `must:`
   on a goal that compares a value which only work under the goal
   finds out. Nothing starts until every limit holds, so nothing
   ever starts. Options: (A) a limit that is unknown does not block
   a start, only one that is false; (B) keep the block and have
   `check` report a limit that waits on its own outcome's work.
   Recommended: B first (a report, no change of meaning), A as a
   question for the next P/Ex iteration.
3. **Only one `#` line is reported per run**, and errors arrive in
   stages. Recommended: collect them; a host-code matter (H13).
4. **`check: see ticket # 12`** (a space after `#`) becomes "see
   ticket" without a word, and nothing prints a check back.
   Options: (A) as built; (B) a comment begins only at the start of
   a line, or after two spaces; (C) show each outcome's check in
   `status`. Recommended: C now; B is a change of notation to weigh
   with the tokenizer.
5. **Whether a name needs quotes depends on the domain's facts**,
   so a fact added to a domain can make a sound plan unreadable.
   This is rule 2 (2C) doing what it says. Kept as evidence for the
   comparison of 2B and 2C that D49 defers.
6. **Text compares by capitals, names do not.** A label recorded as
   `"Bed #3, herbs"` and needed as `"bed #3, herbs"` leaves the
   outcome `ready` with no hint. Recommended: keep the rule (D49
   rule 5 names names only), and add a remark when two texts differ
   only in capitals.
7. **Hidden work**: the message offers `finished` for a way whose
   outcome another way has made done, says nothing when the second
   way starts, and `check` of the history omits it. Recommended:
   say it at the `started` event as a remark, and list it under
   `check` as a suggestion.
8. **What could not be said**: "every bed" (each outcome written
   three times); "open when every bed is dug and sown and the water
   is on" as a definition (it took `also gives:` on an umbrella
   way, and a start and finish of that way in the history); being
   sown and the day of sowing as one fact. These are the logic side
   of the fact notation (D31, paused) and stand as evidence for it.
