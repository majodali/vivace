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
| Things, facts and conditions | A domain model per plan: *Trip* and *Website* first | Each is an OCaml module (D7) |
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

**Iteration 2. History and state.** Events, the history as the stored
form, state derived from it, lifecycles; `vivace status`, `vivace next`
and `vivace log`; the check *consistent* for events.
Validated by: a trip taken through a recorded history, with the status
pinned after each event; an event the state does not permit, refused.

**Iteration 3. Validation.** Formal and ad hoc validations; observed
facts; the difference between claimed and achieved shown in every
report.
Validated by: an outcome claimed and then failing its validation; an
ad hoc validation recorded with its author.

**Iteration 4. Replanning.** Failure of an action; a fact that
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

## 8. Events and the history: proposed

For iteration 2. Three questions, each with a recommendation.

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
