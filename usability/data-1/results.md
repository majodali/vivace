# Data model trial 1: a domain of one's own

2026-12-14. One fresh agent, given `docs/reference/domain.md`,
`docs/reference/pex.md`, the tool and `task.md`. One run. What it
wrote is in `written/`.

## Result

Success. A domain for moving house (5 kinds, 11 facts) and a plan over
it (1 goal, 19 other outcomes, two outcomes with reserve ways), both
passing `check` at the first attempt. Four runs of the tool, no
failures. So this trial says nothing about the failure messages; those
are pinned in `test/model.t` and untried by a reader.

## What worked

- The domain notation was written correctly from the reference alone,
  including a fact with the same kind twice and names with articles
  and apostrophes.
- A fact defined in one file and used in another caused no confusion.

## What the subject wanted to say and could not

This is the trial's main result: an independent list of what the model
lacks, from someone modelling a domain they chose the facts for.

| Wanted | Where it lands |
|---|---|
| Dates and deadlines: "before the day", a month's notice | Increment 2 (values), then P/Ex constraints |
| "Every room", "each of them": the three boxing facts are written out in three places, and a fourth room would be missed silently | Increment 3 (rules); not planned before now as a notation for plans. Finding F20 |
| Relations between things: an employer belongs to a person. "Tom has told Mira's bank" is a valid sentence | Increment 2 or 3: a fact relating two things, with a rule on how many. Finding F20 |
| Two facts that cannot both hold (has the keys; keys handed back) | Increment 3 |
| A kind limited to a fixed set, or with sorts (a rented home) | Increment 2 (one of a list of words) |
| "Or" between facts; which of two ways happened | P/Ex: the history records the way; facts do not |
| Who does a way | F3 (performers), open |

## Friction

1. `vivace domain NAME` had to be run in the file's folder. Fixed: it
   takes a path.
2. The reference never showed a fact's definition and its use
   together. Fixed: a plan over the example domain.
3. Not stated: what a name may contain; how two slots of one kind are
   told apart; that a fact with no slot is one fact for the plan; which
   words a kind may not take. Fixed in the reference.
4. "Sound and complete" is a strong claim for "every need is met": the
   plan ties nothing to the moving day. Not changed; the wording is a
   question for the next P/Ex review.
5. "1 goal, 20 outcomes" counts the goal among the outcomes and reads
   as a miscount. Not changed; same review.
6. `order` shows expected ways only, and neither says so nor mentions
   reserves. Not changed; same review.
7. The check gives no feedback on wording, though the reference
   advises on it. No change planned: it is a judgement.
8. Way names that state an order ("Box the study first") while nothing
   orders the work. A plan can only order by facts.

## Limits

One run, one agent, a task with no failures. The failure messages for
domains have had no reader.
