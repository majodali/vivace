# The Planning/Execution model (P/Ex)

> **Status: proposed 2026-12-14.** Nothing is built. §7 lists the
> questions to settle before iteration 1; the rest is written under the
> recommended answer to each.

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
description. An outcome may *require* other conditions to hold first.
The plan's *goals* are the outcomes it exists for.

**Action.** A way to produce one or more outcomes. It has
preconditions, the postconditions it leaves true, optionally an
estimate of what it costs, and optionally who or what performs it. An
action is either *performed* (work done outside the model) or
*composed* (a set of sub-outcomes that together produce it). An outcome
with several actions has *alternatives*; one is *selected*.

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
- an action is a *candidate*, *selected*, *ready*, *started*,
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

**Iteration 0. Two domains.** *Trip* and *Website*, each with a handful
of things, facts and conditions, enough for one realistic plan of
fifteen to thirty nodes.
Validated by: a situation of each domain written as an example;
conditions that hold, fail and are unknown in it, pinned.

**Iteration 1. A plan that can be checked.** Outcomes, actions with
alternatives, composed actions, preconditions and postconditions over
the domain; the checks *well-formed*, *reachable* and *complete*; a
first notation; `vivace check`.
Validated by: one plan per domain and six broken variants each, with
pinned messages; the same P/Ex code serving both domains with no
domain-specific branch; a first agent trial (write, repair, read).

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

## 7. Questions before iteration 1

| # | Question | Options | Recommended |
|---|---|---|---|
| 1 | **How outcomes and actions relate** | (a) An outcome has alternative actions; an action is performed or composed of sub-outcomes. (b) Outcomes decompose into outcomes directly, and actions sit only at the leaves | **(a).** It lets two alternatives break an outcome down differently, which (b) cannot say. It costs one more level in simple plans; the notation can hide an outcome's single action |
| 2 | **What is stored** | (a) The history alone, with the plan and its state derived. (b) The plan as a document, with a separate log of execution | **(a).** Replanning during execution is then nothing special, and "who changed what" is answered for the plan too. It costs a notation for events as well as for plans; a plan written as a document is read as its initial events |
| 3 | **How a condition is known to be produced** | (a) By an action that states the same condition, until the logic domain exists. (b) Wait for the logic domain | **(a)**, with the limit recorded as a finding when an example hits it |
| 4 | **Which domain first** | (a) Trip, then Website. (b) Website, then Trip | **(a).** Trip has dates, money, documents and outside events (a cancellation), which later iterations need. Website follows within iteration 1, to keep P/Ex from growing trip-shaped |
| 5 | **When notation arrives** | (a) In iteration 1. (b) After the library has settled | **(a).** Agent trials need it, and notation is where usability is judged |
