# The Planning/Execution model (P/Ex)

> **Status: accepted 2026-12-14 (D10).** Iterations 0 and 1 are built;
> §6 says what each delivered. The notation is described in
> [the reference](../reference/pex.md).

## 1. Vision

P/Ex is a model of getting something done: what must become true, how
it could be made true, what has been done so far, and what to do now
that things turned out differently.

It is meant to grow into a mature, generally useful model. Five
commitments shape it.

1. **A plan is defined over a domain.** P/Ex says nothing of trips or
   websites. A domain model supplies the things a plan is about and the
   conditions that can hold of them, and every precondition and
   postcondition is written in the domain's terms.
2. **Planning and execution are one model.** A plan is not finished
   before work starts. Planning, doing and replanning go on together,
   over one model with one state.
3. **Outcomes are what a plan cares about.** An outcome is something
   that must become true. An action is one way to make it true, and
   there may be several.
4. **What happened is recorded.** Every change, to the plan or to the
   world, is an entry in a history. The current state follows from the
   history.
5. **The model distinguishes what is planned, what is claimed and what
   is checked.** That an action finished does not show its outcome
   holds. A validation does.

Knowledge and learning (what past plans teach the next one) are part of
the long-term vision and of no iteration listed here.

## 2. Use cases

| # | Who | Wants |
|---|---|---|
| 1 | Someone planning | To state what must be true at the end, break it down, and learn at once what is missing, contradictory or unreachable |
| 2 | Someone choosing how | To see the ways each outcome can be produced, and pick ones that respect the constraints, at the least cost |
| 3 | Someone doing the work | To know what can be started now, what each step requires and what it must leave true |
| 4 | Someone tracking | To know where things stand: what is done, what is validated, what is blocked and by what |
| 5 | Someone hit by a surprise | When a step fails or a fact changes: what no longer holds, what is still sound, and what must be planned again |
| 6 | Someone accountable | To see who changed what and when, and on what evidence each outcome was accepted |
| 7 | An agent or a person asked to help | A list of what is open, and a check on whatever they propose |

## 3. The elements

**Domain.** Supplied by the plan's author, outside P/Ex. It provides:

- *things*: a trip's travellers, legs and bookings; a website's pages
  and its deployment;
- *facts* about them, which make up a *situation*: what is known to be
  true at a moment;
- *conditions*: statements over a situation. A condition evaluated in a
  situation holds, fails, or is not yet known.

**Outcome.** A named condition the plan wants to hold, with a
description. An outcome may be named after its condition. The plan's
*goals* are the few outcomes it exists for, usually one; any other
outcome at the top of a plan serves them (D11).

**Decomposition.** An outcome can be broken down in two ways (D10).
Into *parts*, whatever way is taken: the outcome is achieved when its
parts are. Or under a way, into *steps* that belong to that way alone,
so that two ways may break the same outcome down differently.

**Way.** How an outcome is achieved: the action that produces it. It
has preconditions (what it *needs*), the facts it leaves true beyond
its outcome, later an estimate of what it costs and who performs it,
and possibly steps. An outcome may have several ways. One is the
*expected* way; the others are held in reserve.

Ways are written at different levels of detail (D10): *detailed*, with
needs and steps; *outlined*, a name and a remark; or only *said to
exist*, with nothing written. A reserve way is detailed when it is
needed and not before.

**Validation.** A check that an outcome really holds. *Formal*: a
condition evaluated on recorded facts. *Ad hoc*: a named person or
agent attests to it, with a note. An outcome says which validations it
needs.

**Constraint.** A rule on how actions may be performed, apart from what
they produce: a budget, a deadline, a policy ("no payment without
approval"), a safety or legal rule, a limit on a resource. A constraint
belongs to the plan, to an outcome and what lies under it, or to the
domain.

**Event and history.** An event is one change, with its time and its
author. Two families:

- *plan events*: an outcome, action, validation or constraint added,
  changed or removed; an action selected;
- *world events*: an action started, finished, failed or cancelled; a
  fact observed; a validation passed or failed.

The history is the ordered list of events. Nothing else is stored.

**State.** Derived from the history. For each condition: whether it is
*expected* (the plan would produce it), *claimed* (an action that
produces it has finished), *validated*, or *contradicted* (a fact or a
failed validation says otherwise). For each node, its lifecycle:

- an outcome is *open* (no action selected), *planned*, *ready* (what
  it requires holds), *in progress*, *claimed*, *achieved* (validated
  as far as it asks), *failed*, or *stale* (it was achieved and
  something has since contradicted it);
- a way is a *candidate*, *selected*, *ready*, *started*,
  *finished*, *failed* or *cancelled*.

## 4. What is checked

At any point in the history, over the current state:

| Check | Says |
|---|---|
| Well-formed | Every name resolves; every condition is one the domain knows; decomposition has no cycle |
| Reachable | Every goal, and every precondition of a selected action, is produced by something in the plan or already holds |
| Consistent | No two selected actions leave contradictory conditions; no event happened that the state did not permit (an action started before its preconditions held) |
| Within constraints | The selected actions respect every constraint, as planned and as executed so far |
| Complete | What is still open: outcomes with no action, validations not yet done, conditions not yet known |

A plan with open parts is not wrong. *Well-formed* and *consistent* are
refusals; the others are reports of what remains, and the last is the
list an agent or a person is given to work on (use case 7).

**Four levels of feedback** (D11). What the model says about a plan is
one of:

| Level | Meaning | The plan is |
|---|---|---|
| Cannot be read | The notation is broken | not a plan yet |
| Problem | It must change: it cannot work as written | unsound |
| Open | It is unfinished: something is yet to be decided | sound so far |
| Suggestion | It should perhaps change: advice, which the author may decline | unaffected |

Alternatives left undetailed are listed apart, as a matter of record.

Every message names the plan's own elements and the domain's own
conditions.

## 5. Dependence on other domains

| P/Ex needs | From | Until then |
|---|---|---|
| Things, facts and conditions | A domain model per plan: *Trip* and *Website* first | Each was an OCaml module (D7); since 2026-12-14 each is a document ([metamodel.md](metamodel.md)) |
| "This condition implies that one" | Constraints and logic | A condition is produced only by an action that states the same condition |
| Quantities for estimates, budgets and dates | Units of measure | Plain numbers with a named measure |
| Choosing among alternatives at the least cost | Search and optimization | Enumeration |
| A plan over any subject, with no domain written | A generic domain | Not offered |

## 6. Iterations

Each iteration is stated as outcomes, and each outcome by how it is
validated ([plan.md](../plan.md) gives the discipline). Only iteration
1 is planned in detail; the others are replanned as it teaches.

**Iteration 0. Two domains.** *(built)* *Trip* and *Website*, each with a handful
of things, facts and conditions, enough for one realistic plan of
fifteen to thirty nodes.
Validated by: a situation of each domain written as an example;
conditions that hold, fail and are unknown in it, pinned.

**Iteration 1. A plan that can be checked.** *(built)* Outcomes, actions with
alternatives, composed actions, preconditions and postconditions over
the domain; the checks *well-formed*, *reachable* and *complete*; a
first notation; `vivace check`.
Validated by: one plan per domain and six broken variants each, with
pinned messages; the same P/Ex code serving both domains with no
domain-specific branch; a first agent trial (write, repair, read).

As built: `lib/pex.ml` over `lib/trip.ml` and `lib/website.ml`;
`examples/trip/tokyo.plan` and `examples/website/bakery.plan` with
their variants pinned in `test/trip.t` and `test/website.t`; the trial
in `usability/pex-1/`. A plan is still a document here: iteration 2
reads it as the first events of a history (question 2).

**Iteration 2. History and state.** *(built)* Events, the history as the stored form, state derived
from it, lifecycles; `vivace status` and `vivace next`; questions of a
plan (`order`, `waits`, `holds`); the check *consistent* for events.
Validated by: a trip taken through a recorded history, with the status
pinned at several points of it; an event the state does not permit,
refused or reported (D12).

As built: `examples/trip/tokyo.history` and the variants pinned in
`test/history.t`. Every command takes a plan or a history; given a
history it answers for the plan in force after the events, with what
is now true as what the plan knows. A fact is *known* (from the plan),
*observed* or *claimed*, and the status says which, by whom and when.
An outcome is done when its facts hold, however that came about; so a
fact observed to be true finishes an outcome nobody worked on, and a
way tried again repeats only the steps whose facts do not hold. A way
may be tried again after it fails, up to its `tries:`, and may be
ruled out (§9); `--as-of` answers for an earlier date (§10). Not
built: `vivace log`, since the history file is the log; and the plan
document as events, which moves to iteration 4, where a change to a
plan first has to be an event.

**Iteration 3. Validation.** *(built; its trial runs with iteration 4)*
Formal and ad hoc validations; observed facts; the difference between
claimed and achieved shown in every report. With two repairs from the
second trial: every command reads one state (F13), and the story of an
outcome can be asked for (F12).
Validated by: an outcome claimed and then failing its validation; an
ad hoc validation recorded with its author; both pinned in
`test/history.t`.

**Iteration 4. Replanning.** *(built; see §12)* Failure of an action; a fact that
contradicts an achieved outcome or a precondition; what becomes stale
or open as a result; switching to an alternative; a proposal for an
open outcome checked before it is accepted.
Validated by: a cancelled flight in the trip example, with the
consequences listed and a repaired plan; an agent trial of the propose
kind.

**Iteration 5. Constraints.** Estimates, budgets and deadlines; policy
rules over actions; the check *within constraints*, on the plan and on
what has been executed.
Validated by: a plan over budget as planned; a plan within budget as
planned and over it as executed; a policy rule broken by one
alternative and met by another.

**Iteration 6. Choosing.** Selecting alternatives so that every
constraint holds, at the least cost; a catalog of actions a domain
offers; a third-party solver whose answer is checked.
Validated by: the solver and enumeration agreeing on the examples; an
infeasible plan reported with the constraint that cannot be met.

**Iteration 7. The project's own plan.** A *Project* domain, and this
project's plan and history kept in P/Ex and checked in CI.
Validated by: `docs/plan.md` replaced by a P/Ex model, with one
iteration planned, executed and closed in it.

Later, in no order yet: scheduling in time and against resources;
performers and concurrency; plans that borrow other plans; the generic
domain; knowledge and learning.

## 7. The questions, as ruled

Ruled 2026-12-14 (D10).

| # | Question | Ruling |
|---|---|---|
| 1 | How outcomes and actions relate | Both breakdowns: an outcome has parts whatever the way, or steps under one way. Outcomes have alternative ways, at different levels of detail down to "others exist" |
| 2 | What is stored | The history alone |
| 3 | How a condition is known to be produced | Rudimentary logic is part of every domain and model. The logic domain adds full predicates, quantifiers and inference |
| 4 | Which domain first | Trip and Website, both inside iteration 1 |
| 5 | When notation arrives | Iteration 1. It is extended in every iteration and sometimes reworked, and earlier tests change with it. How to design a notation in increments so that old texts stay valid is itself something to learn |

## 8. Events and the history: as ruled

For iteration 2. Three questions; every recommendation was accepted
(D12).

**What a history looks like.** One event to a line: when, who, what.
A remark may be indented beneath it.

```
history of Two weeks in Tokyo
plan: tokyo.plan

2027-01-04 Ana: started "Ask her manager"
2027-01-06 Ana: finished "Ask her manager"
2027-01-06 Ben: started "Renew by post"
2027-01-20 Ben: failed "Renew by post"
  note: the form came back, photo rejected
2027-01-21 Ana: observed: the dates are agreed
2027-01-21 Ben: chose "Renew in person" for "Ben has a valid passport"
```

The events of iteration 2 are `started`, `finished`, `failed` and
`cancelled` (of a way), `observed:` (facts seen to be true or false),
and `chose` (a reserve way made the expected one). A way is named
alone where its name is unique, and as `"WAY" for "OUTCOME"` where it
is not.

| # | Question | Options | Recommended |
|---|---|---|---|
| 1 | **Where the history is kept** | (a) A file of its own beside the plan, which names the plan. (b) One file: the plan, then its history. (c) The history only, the plan document being generated from it | **(a) now, toward (c).** The plan document is read as the first events. From iteration 4 a change to the plan is an event too, worked out by comparing the edited document with what the history says, so authors go on editing a document and never write "add" events by hand |
| 2 | **An event that breaks the plan's rules** | (a) Refused: the history cannot be read. (b) Recorded and reported as a problem. | **(b) for what can really happen**, such as a way started before its needs held: the history records what happened, and the state reports it. **(a) only for what cannot have happened**: a finish with no start, a way the plan does not have, time running backwards |
| 3 | **What finishing a way establishes** | (a) Its outcome's facts become true. (b) They become *claimed*; they count for what may start next, and are shown as claimed until validated (iteration 3) | **(b).** It is the distinction of vision commitment 5, and costs nothing before iteration 3 except the word |

## 9. Retries: as ruled

All five recommendations were accepted (D13), and are built.

The maintainer's question: Ben failed "Renew by post". Does the way
allow another try, and how is a failure that can be retried entered?

**The base.** A `failed` or `cancelled`
event ends an *attempt*, not the way. The way may be `started` again,
which is a second attempt; attempts are counted by the reader and
never written. The outcome then stands as *stopped* and `vivace next`
lists it under "Needs a decision", with both exits: start it again, or
choose a reserve way.

```
2027-01-06 Ben: started "Renew by post"
2027-01-20 Ben: failed "Renew by post"
  note: the form came back, photo rejected
2027-01-22 Ben: started "Renew by post"
```

| # | Question | Options | Recommended |
|---|---|---|---|
| R1 | **May a failed way be tried again?** | (a) Never: failure closes the way, and another try is another way in the plan. (b) Always, unless something says otherwise. (c) Only where the plan says the way can be retried | **(b).** Whether a failure is final is mostly learned when it happens (a rejected photo; a refused application), not when the plan is written. (a) fills plans with copies of ways; (c) makes authors predict failures |
| R2 | **How a failure that can be retried is entered** | (a) `failed`, then later `started`: nothing more. (b) A `retried` event. (c) The failure carries its verdict: `failed` or `failed for good` | **(a), with one new event: `ruled out "WAY"`**, with a note saying why. It closes the way, and may stand with no attempt at all (the office has shut). A separate event because the verdict often comes later than the failure, and from someone else |
| R3 | **A limit in the plan** | (a) None. (b) A key on a way: `tries: 2` | **(b).** A limit is policy or cost known in advance (an exam may be sat three times). A try beyond it can still happen, so by D12 it is recorded and reported as a problem. When the last try allowed fails, the way is ruled out without anyone saying so |
| R4 | **What a failed attempt leaves** | (a) Nothing. (b) Whatever its steps finished | **(b), by the rule already built:** facts claimed by finished steps stay; the failed way claims nothing; anything the failure changed is entered as `observed:`. A new attempt repeats only the steps whose facts do not hold |
| R5 | **`cancelled` beside `failed`** | (a) One event. (b) Two | **(b).** Cancelled is stopped by choice, failed is tried and did not work. Both end an attempt; only failures count against `tries:` |

A way that is ruled out, when it was the expected one, leaves its
outcome needing a decision among the reserve ways; with none left the
outcome is open again, and `check` reports it as it reports any outcome
without a way.

## 10. Dates, and results that depend on them: as ruled

All three recommendations were accepted (D13). Built: T1 (a) and T2.
T3 has nothing to build until there are constraints (iteration 5); it
is the rule they will be built to.

The maintainer's question: a way may have constraints that depend on
the date, which cannot be rebuilt from the log unless the entry's date
counts as the date of the action. How are constraint results recorded?

**The rule.** The state is worked out from the plan and the
history and from nothing else. No command reads the clock, and nothing
that can be worked out again is stored. What the history cannot
supply, because it depends on the world at the time, enters the
history as an event.

| # | Question | Options | Recommended |
|---|---|---|---|
| T1 | **What the date on an event means** | (a) When it happened, written by whoever records it. (b) When it was entered, stamped by the tool. (c) Both, the second written only when they differ | **(a) now; (c) when it is first needed.** The date is the action's date, as the maintainer suggests, and it is written, not stamped, so an entry made late still carries the day of the action. The cost of (a) alone: a late entry is put in at its place, so the file is not append-only, and it cannot be asked what was known when a choice was made. Replanning (iteration 4) is likely to need that, and (c) adds it without changing any line already written |
| T2 | **What "now" is** | (a) The clock. (b) The date of the last event, unless a date is given | **(b).** Whether three weeks of processing still fit before the flight depends on today. A command takes `--as-of DATE` and otherwise uses the last event's date; either way the report's first line says which. A date before the last event answers for the state as it stood then, and says how many later events it left out |
| T3 | **How a constraint's result is recorded** | (a) Every result is stored when its event is entered. (b) No result is stored: every input is a fact. (c) By what the result depends on, as below | **(c)** |

T3 (c), by what a result depends on:

| The result depends on | For example | What is recorded |
|---|---|---|
| The plan, and the facts, order and dates in the history | "Posted at least three weeks before the flight"; "nothing is paid before the dates are agreed" | Nothing. It is worked out at every reading, under the rules in force on the event's date; a change of rule is itself an event from iteration 4 |
| The world at the time, in a form a fact can state | The fee that day; the passport's expiry date; whether the office was open | The *input*, as an observation with its date. The result is worked out from it |
| A judgement | "Safe to go ahead"; a lawyer's opinion; a policy sign-off | The *verdict*, as an event with its author, date and reason. This is the ad hoc validation of iteration 3, applied to a constraint |

Every result in a report says which of the three it is: worked out,
worked out from what X observed, or judged by X on a date. A recorded
verdict that disagrees with a result that can be worked out is a
problem.

The costs of the other two. (a) keeps an audit trail that no change of
rule can disturb, and creates two sources of truth: a stored result
goes stale when a late entry or a corrected fact arrives. (b) is the
simplest model and demands that every judgement be made formal before
it can be recorded.

What (c) needs that the model lacks: facts with values. A fact today
is true, false or unknown; "the passport expires on 2029-03-01" and
"the fee is 95" are not sayable. They arrive with constraints
(iteration 5) and lean on the data model domain (finding F10).

## 11. Validation: as built

Built under D14. The notation here is open to the maintainer's
correction.

**How sure a fact is.** Every fact in the state has one of five
sources, and every report names it:

| Source | How it arises | Counts as checked |
|---|---|---|
| known from the plan | Listed under `known:` | Yes: it is given |
| claimed | Someone finished a way that makes it true | No |
| observed | An `observed:` event | Yes |
| checked, confirmed | A `confirmed "OUTCOME"` event | Yes |
| checked, rejected | A `rejected "OUTCOME"` event; the fact is then false | Yes |

**In the plan.** An outcome may say how it is to be checked:

```
outcome Somewhere to stay
  done when: Hotel in Shinjuku is reserved
  check: the confirmation names both travellers and the agreed dates
```

Such an outcome is not `done` on a claim. When its way is finished it
stands as `to check`, and `vivace next` lists it with what to look at.
An outcome without `check:` is done on a claim, and its facts are
listed under "claimed, and checked by nobody". A goal without `check:`
draws a suggestion.

**In the history.** Two events, naming an outcome and not a way:

```
2027-01-13 Ben: confirmed "Somewhere to stay"
  note: both names, 3 to 17 April
2027-01-13 Ben: rejected "Somewhere to stay"
  note: booked for March, not April
```

Confirming makes the outcome's facts checked, with the author and
date. Rejecting makes them false: the outcome is no longer done, its
way is shown as finished and then overturned, and it needs a decision
(start again, or another way).

**Formal and ad hoc.** The ad hoc validation is `check:` with a
verdict by a person. The formal one, for now, is the observation of
the outcome's own facts: when every fact of an outcome is observed,
nothing is left to check, whatever `check:` says. A formal validation
by a condition richer than the outcome's facts needs facts with values
(F10) and waits for them.

**A fact that stops holding.** A finished way whose facts no longer
hold (rejected, or observed otherwise) stops its outcome, with the
reason. This is the first part of F11. What was built on the lost
fact is still not put in doubt; that is iteration 4.

**One state for every command (F13).** When the expected way is closed
and none is chosen, no way is in force: `status` and `next` ask for
the decision, `order` places the outcome as "needs a decision",
`waits` says so, and `check` reports it open with what waits on it.

**The story (F12).** `vivace story FILE "OUTCOME"` lists the events
for the outcome and everything inside it, in order, with their notes,
and ends with where it stands now.

The three questions of this section were ruled in D15: work may start
on a claim unless the outcome is strict; one may confirm one's own
work unless the outcome is independent; `check:` is text.

**Rules.** A line `rules:` stands at the top of a plan, for all of it,
or inside an outcome, for it and everything inside it.

```
plan Two weeks in Tokyo
domain: trip
rules: strict, independent

outcome Somewhere to stay
  check: the confirmation names both travellers and the agreed dates
  rules: not strict
```

| Rule | Effect |
|---|---|
| `strict` | A fact made by an outcome that has a `check:` does not meet a need while it is only claimed. What needs it waits, and says why. A start made all the same is recorded and reported (D12) |
| `independent` | A `confirmed` by whoever finished the work is recorded, reported, and does not count: the outcome is still to be checked. Nor can they settle it by observing its facts |
| `not strict`, `not independent` | Lifts the rule for this outcome and what is inside it |

Without `independent`, a confirmation of one's own work counts and
draws a remark: in `status` under "Remarks", in `check` as a
suggestion. An outcome made `strict` in its own `rules:` with no
`check:` is a problem, since nothing could ever release what waits on
it.

These two rules are settings of P/Ex and nothing more general. They
are the first *constraints on how work may be done* (vision commitment
6), written as fixed words because there is not yet a way to state a
constraint. Iteration 5 has to replace fixed words with stated
constraints, and should be able to restate these two (finding F15).

## 12. Replanning

Iteration 4, in three slices. The first is built; the second waits on
a ruling.

### 12.1 In doubt: as built

Finding F11: a fact that stops holding changed nothing that was built
on it. Now, when a way is finished, the state keeps what it rested on:
its needs, and those of the ways it sits inside. If one of those later
stops holding, the facts the way made are *in doubt*, and so are facts
made by work that rested on them, to any depth. The outcome stands as
`in doubt`, with the chain of reasons:

```
in doubt  Somewhere to stay
          It was done, on ground that has since gone: "Reserve with
          free cancellation" rested on "the dates are agreed", which
          "Agree dates around work" rested on "Ben has leave from
          work", and now "Ben has no leave from work" (observed by
          Ben, 2027-01-25).
```

Doubt is not falsehood. The fact still holds; nobody knows whether it
should. It ends when someone looks again, by `confirmed`, `rejected`
or an observation dated on or after the loss, or when the work is
redone. Settling one outcome settles what rested on it alone.

Built on the recommendations below; all three are the maintainer's to
change.

| # | Question | Options | Recommended |
|---|---|---|---|
| P1 | **Does a fact in doubt still meet a need?** | (a) Yes. (b) No. (c) Yes, unless the outcome that made it is `strict` | **(c).** The same shape as D15 for unchecked claims: by default work goes on and the report shows the doubt; under `strict` it waits to be looked at |
| P2 | **What ends doubt** | (a) Only redoing the work. (b) Any later look: a verdict or an observation. (c) Only a verdict | **(b).** Most lost ground turns out not to matter (the dates still suit); a look should be enough to say so, and it is recorded with its author |
| P3 | **A check made before the ground was lost** | (a) Still counts: a checked fact is never in doubt. (b) Is in doubt like a claim | **(b).** The hotel confirmed for dates that are then reopened is exactly the case to catch |

### 12.2 A change to the plan: as ruled

Ruled in D16: the history names each version of the plan, and the tool
works out what differs. How changes are detected is to become
pluggable.

```
2027-01-22 Ben: changed the plan to tokyo-2.plan
  note: the post is no use; an appointment is booked
```

**What happens.** The named version becomes the plan in force from
that event on. What is true stays true; facts the new version lists as
known are added. The differences are worked out in the plan's words
(outcomes, ways and things added and removed; a changed `done when:`,
`check:`, need, limit or rule; a new expected way) and shown in
`status` under "Changes to the plan", and in the `story` of each
outcome they touch. `--as-of` a date before the change answers under
the earlier version.

**A choice holds across a change (D17).** A way chosen with `chose`
stays the expected one under the new version, whatever order that
version writes the ways in, until the version removes the way or the
history chooses again. The order in the document is the starting
point; the history owns the choice.

**Consequences, all derived.** An outcome whose `done when:` changed
is done or not by the new one. Work under way on a way the new version
lacks is reported as a problem until it is ended, and it can still be
ended. The new version is checked like any plan, against what is now
true.

**The seam for other sources (D16).** P/Ex sees a *version reference*,
a text it does not interpret, and is handed a *resolver* that turns a
reference into a plan (`?version` of `replay` in `lib/pex.ml`). Today
there is one resolver: the reference is a file name beside the
history. A git resolver would read `tokyo.plan@a1b2c3`; an editing
tool or a service would resolve its own identifiers, and could write
the event itself. Nothing else in the model would change. What is not
yet pluggable: the *detection* that a change happened. Someone writes
the event. A source that detects changes would append these events,
which makes the tool a writer of the history; that is option (b) of
the proposal, reached through this seam.

### 12.3 A proposal checked before it is accepted: as built

`vivace propose HISTORY PLAN` tries a new version against what has
happened and records nothing. It reports what differs, what the change
does to the work so far (each outcome that would stand differently,
and any work it would strand), and the check of the plan as it would
then stand. It exits with 1 if that plan has problems or work would be
stranded. Accepting the proposal is writing the `changed the plan`
event.

Not built: a proposal for one open outcome alone (a fragment to be
merged), which is how an agent asked to help with one outcome would
naturally answer. It needs a way to say where a fragment goes, and is
left until a trial shows the whole-plan form is not enough.

## 13. Limits and due dates: the notation, proposed

> **Status: accepted 2026-12-14 (D22) and built.** The questions at
> the end were ruled as recommended. "As built" follows them.

A need belongs to one way. A limit belongs to the plan or to an
outcome, and holds whichever way is taken.

### Limits

```
outcome transport is arranged for the moving day
  must: the quote of the removal firm is at most 900
  should: the removal firm is booked in writing
  by Book the removal firm
    needs: the moving day is known
  or by Hire a van and ask friends to help
```

`must:` and `should:` take what `needs:` takes: facts and comparisons
of the domain, several to a line or one to a line beneath. At the top
of a plan they hold for the whole plan.

**What a `must:` does** (question L1). No way of the outcome can start
until it holds, as if every way needed it. An outcome is not done
while it fails. If it stops holding after the outcome is done, the
outcome is no longer done and the report says what broke it, who
recorded that, and when. While it cannot be told, the report says
which value is missing, and an outcome that finds the value is waited
on, as with any comparison.

**What a `should:` does.** It never blocks. While it fails or cannot
be told it is reported under "Suggestions" in `check` and beside the
outcome in `status`.

### Due dates

```
outcome Notice is given in time
  due: 2027-05-01
outcome The flat is cleaned
  due: the moving day
outcome Notice is given in time
  due: 28 days before the moving day
```

`due:` takes a date, a named value that is a date, or a number of days
before or after either (question L3). As of the date a report is for
(the last event, or `--as-of`):

- an outcome not done after its due date is **late**, and so is listed
  in `next` and `status`, with by how many days;
- an outcome done after its due date is **done late**, kept as part of
  the record;
- an outcome that waits on something late is listed as **held up by
  something late**;
- `next` lists what is due, soonest first.

A due date that reads a value not yet known is reported as not yet
settled. The model has no durations, so nothing is forecast: "at risk"
means only "waits on something late".

### The rules as limits

`strict` and `independent` (§11) become two limits the model defines,
applied through the same machinery and reported in the same sections
as a `must:`. Their notation is question L4.

### Exit codes and reports

A broken `must:` and a late outcome are things to act on, so `check`
and `status` exit with 1 (D17). `check` lists them under "Problems";
`next` gains "Late" and "Limits broken".

### Questions

**L1. What a `must:` binds.**

- *A. It gates and it keeps holding (recommended, described above).*
  One line says "never book above 900" and the plan cannot go round it
  by another way. Cost: a `must:` that is unknown blocks work, which
  an author may not expect of a line that reads as a statement.
- *B. It is only watched.* Reported when broken, and blocks nothing.
  Simpler, and the same as `should:` with a louder voice. Cost: the
  trial's case (booking before the quote is known to be within the
  limit) is not prevented.

**L2. `should:` beside `must:`.** Recommended: yes. Two strengths are
enough to learn whether authors use the weaker one; more would be
guessing.

**L3. Days before and after in `due:`.** "Notice four weeks before the
move" was wanted in both trials and cannot be said. Recommended: allow
`N days before|after` in `due:` only. General date arithmetic belongs
to the data model (iteration 3) and would replace this.

**L4. How the two rules are written.**

- *A. Keep `rules: strict, independent` (recommended).* Two trials
  have read and written these words. Finding F15 is about the model,
  that they were special cases in code; that is met by one machinery
  and one way of reporting. Cost: two notations for what is now one
  kind of thing.
- *B. Write them as limits:* `must: be checked before it is relied
  on`, `must: be checked by someone else`. One notation. Cost: fixed
  sentences that look like the domain's facts and are not; `not
  strict` needs a way to lift a limit.

### As built

`must:`, `should:` and `due:` are read on an outcome, and `must:` and
`should:` at the top of a plan. A `must:` is added to the needs of
every detailed way beneath it when the plan is read, so `waits`,
`order` and `check` see it with no change of their own; an outlined
way is held by the standing of its outcome. A limit does not bind the
work that settles it. What an outcome made true cannot be relied on
while a limit on it is broken (`relied_on` in `lib/pex.ml`).

The rules and the limits are scoped by one function (`in_force`):
what is said on an outcome holds for everything inside it. That is as
far as finding F15 is met. A rule's meaning is still OCaml (debt H5),
and a breach of a rule is reported as a problem in what happened,
where a broken `must:` is a problem to fix: they differ because a rule
is about how work was done and a `must:` about what is true.

Differences from the proposal: `status` lists limits and dates in a
section of their own, not beside each outcome; "limits broken" also
shows in `next` beside "needs a decision", which repeats it for an
outcome that was done.

The trial is `usability/pex-4/results.md`: three of five wishes said
as meant; five faults found, three fixed; two questions raised
(findings F23, F24).

After the trial (D23): `should be done by: WHEN` is a deadline that
is wanted, read as `due:` is and reported as a `should:` is; and a
deadline about a date in a fact is a comparison with days before or
after, which the data model now reads (finding F24). `due:` itself is
unchanged.

Not built: a change to `must:`, `should:` or `due:` is not listed
among the differences between two versions of a plan; a limit cannot
be lifted for one outcome inside another.
