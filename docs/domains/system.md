# The software system model

> **Status: accepted 2026-12-15 (D24). Iteration 1 is built.** §7
> holds the questions as they were put; D24 records the rulings, which
> changed the words of §4 (`components:`, `external systems:`). The
> notation as built is in [the reference](../reference/system.md). Allegro's
> `next/models/specs/software-system.md` was read as input and is not
> followed where this differs (D3, D5).

## 1. Vision

A system model says who and what takes part in a system, what they do
together and why, and how far that has been worked out. It is meant to
grow into a model one would use to design a real service: begun as a
few lines of prose, made precise where precision is known, checked at
every step, and tied to the plans that build it.

Five commitments shape it.

1. **It can be begun in words.** A system with two names and a
   sentence each is a valid model. Nothing has to be formal before
   something else can be said.
2. **What is not worked out is listed, not guessed.** A part with no
   description, an activity with no goal, an exchange whose content is
   not said: each is open, the model is still valid, and one report
   lists all of them (the charter's "not knowing is a state").
3. **Detail is added in place.** A part is opened up into inner parts;
   an exchange is spelled out as an activity; a goal in words gains a
   statement in a domain's facts. What was said before stays said, and
   the tool checks the two levels agree.
4. **A goal belongs to someone, and the model says what it rests on.**
   For each goal: guaranteed by what the model states, not guaranteed
   and why, or not yet decidable and what would decide it. A goal that
   is not guaranteed is flagged; the model stays valid.
5. **It is parametric over a domain model** (D25). Every system has a
   domain model, which describes the domain apart from any solution.
   The elements of the solution are defined in its terms: what
   exchanges carry, what a stateful component holds (the system's data
   model, which is part of the system and is not the domain model),
   pre- and post-conditions, invariants, goals. The domain model is a
   document of [metamodel.md](metamodel.md). What builds the system is a plan
   ([pex.md](pex.md)) whose outcomes are this model's elements.
6. **Every activity is between participants** (D25). Nothing is done
   alone. What a component does inside is an activity between its
   subcomponents, down to basic components that do one thing: a
   stateful component stores and retrieves; a function component
   computes. A timer or an event source is a component, declared, so
   that a distributed system says where each event comes from.

Commitment 2, that what is not worked out is listed, is not the
system model's own. It is a facet, *incremental development*, to be
defined once for any model: a development mode in which constraints
are relaxed and the gaps can be worked through, and a strict mode for
a finished model (D25; not yet a priority).

What this domain tests that the first two did not: a second
meta-model beside P/Ex, so what two models share can be seen and
drawn out (D7); refinement, where one model is two levels of itself;
and the first mapping between independent models.

## 2. Use cases

| # | Who | Wants |
|---|---|---|
| 1 | Someone with an idea for a service | To write down who uses it, what it is made of and what happens, in minutes, and have it checked |
| 2 | Someone joining the work | To ask of any participant: what is asked of it, what does it ask of others, in which activities |
| 3 | A designer | To open up one part or one exchange without rewriting the rest, and be told where the levels disagree |
| 4 | A designer | To know which goals the design guarantees, and for each that falls short, which element must check something |
| 5 | Someone planning the build | A list of what no plan delivers yet, and a plan's outcomes tied to the elements they deliver |
| 6 | An agent or person asked to help | A list of what is open, and a check on whatever they propose |

## 3. The elements

**Participant.** Whoever or whatever takes part. Three kinds: a
**user** (a role a person or agent acts in), a **part** (something the
system is made of), an **outside system** (something it uses and does
not own). Each has a name and a description.

**Exchange.** One participant asks or tells another something. It has
a direction and a content. It may name the ways it can end.

**Activity.** Exchanges toward a goal, started by one participant.
Its steps are exchanges, choices made by a named participant, and
repeats.

**Goal.** What the participant who starts an activity wants to be
true at its end. First in words; later also as facts of a domain.

**Inside.** A part opened up: its inner parts, and the activities
between them. An exchange spelled out: the activity that carries it
out.

**Open.** Anything left unsaid that a later step will need. Any place
may also be marked `unknown` or `to be decided`, with a note (D25).

**Check.** What a part verifies before it acts or answers. Goals rest
on these.

Later, and not designed here: properties such as how long an exchange
may take; a part realised by code; versions of a system.

## 4. A sketch of the notation

For orientation, and subject to §7. Lines marked with a number arrive
in that increment (§5).

```
system Stays
about: Travellers find and reserve places to stay.
domain: stays                                              (4)

users:
  traveller: someone planning a trip
  host: someone offering a place

components:
  site: where travellers search and reserve
  ledger: keeps what is reserved

external systems:
  card service: takes card payments

activity Reserve a stay
  started by: traveller
  goal: the traveller holds a paid reservation
  goal: {stay} is reserved and {stay} is paid for          (4)
  traveller asks site: which places are free on my dates
  traveller tells site: the place I want
  site asks card service: take the payment
    ends: paid, declined, no answer                        (2)
  when declined:                                           (2)
    site tells traveller: the payment failed
  site tells ledger: the stay is reserved
  site tells host: a stay was reserved

inside site                                                (3)
  components:
    search: finds free places
    checkout: takes a reservation through payment

inside Reserve a stay: site asks card service              (3)
  checkout asks card service: reserve the amount
  checkout asks card service: take the amount
```

What it reads like matters more than what is cheap to parse (D4). The
form of a step is question S1.

## 5. Increments

They may be interleaved with other domains' (D8).

| # | Delivers | Why then |
|---|---|---|
| 1 | The top level: users, parts, outside systems; activities as steps, each with who starts it and a goal in words. Checked; what is open listed; a view of each participant | Use cases 1, 2 and 6. The smallest thing worth writing |
| 2 | How exchanges end, choices and who makes them, repeats, steps that need no order. A participant that cannot tell which branch was taken is reported | Real activities fail and branch; needed before goals mean anything |
| 3 | Opening up a part and spelling out an exchange, with the two levels checked against each other | Use case 3; the charter's refinement |
| 4 | Content and goals in a domain's facts; checks on parts; each goal guaranteed, not guaranteed or not decidable, with why | Use case 4; the first use of the data model by a model other than P/Ex |
| 5 | Plans deliver a system: a plan's outcomes name elements; what no plan delivers is listed | Use case 5; the mapping the charter asks for. May be taken earlier, after 1 |
| 6 | Versions, properties that add up along an activity, a part realised by code | When the earlier ones show what they need |

## 6. Iteration 1, proposed

**Outcomes, each with how it is validated.**

1. *A system document is read and checked.* `vivace check
   stays.system` names every problem with its line: a step between
   names that are not participants (with the closest name), two
   participants of one name, an activity started by nobody.
   Validated by a pinned test of one right document and each kind of
   wrong one.
2. *A model is valid from its first lines.* A document with a name and
   one user checks clean, and `check` lists under "Still open" what a
   fuller model would say: descriptions missing, an activity without a
   goal, a participant that takes part in nothing. Validated by a
   pinned test that grows one document in four steps.
3. *Each participant can be asked about.* `vivace show stays.system`
   gives the participants and who exchanges with whom; `vivace show
   stays.system site` gives what is asked of the site and what it asks
   of others, by activity. That second list is the part's interface,
   derived and never written. Validated by pinned output on both
   examples.
4. *Two examples.* Per question S4.
5. *A trial.* A fresh agent, given the reference and a page of prose
   about a system, writes its model; a second is given a model it has
   not seen and three questions to answer from the views alone.
   Measured: runs to a clean check, answers right, and every place the
   notation or a message misled.

**Not in iteration 1.** How an exchange ends, branches, order other
than as written, anything inside a part, content beyond words, goals
checked.

**What it is expected to show.** How much of reading, naming, "closest
name" and "still open" is the same code as P/Ex and the data model
use. That shared layer is the candidate for the first piece of
Vivace's own meta-modelling.

### As built

`lib/system.ml` reads a system document, checks it and shows it. All
five outcomes are met, with three examples (D24) in
`examples/systems/`; the pinned test is `test/system.t`. Differences
from the proposal: an activity with no starter is open, not a
problem, so that a model is valid at every step; `check` also makes
two suggestions (a goal that speaks of someone no step reaches; a
first step begun by someone other than the starter).

The trial is `usability/system-1/results.md`: both tasks done at the
first attempt; eight faults, seven fixed; findings F26 to F28. The
mapping to plans was not tried.

### After the trial (D25)

Built: the verbs `calls`, `gets from`, `sets in` and `updates` beside
`asks` and `tells`; any place written `unknown` or `to be decided`,
with a note, and listed under "Still open"; a fourth example,
`lockers.system`, that follows a parcel from sender to recipient in
one activity and is set going at night by a declared timer.

## 7. Questions for the maintainer

**S1. How a step is written.**

- *A. A sentence with one of two verbs (recommended).* `traveller asks
  site: which places are free`, `site tells host: a stay was
  reserved`. `asks` expects an answer, `tells` does not; the direction
  is the word order. Cost: two fixed words where authors may reach
  for "sends", "notifies", "calls"; the tool must say so helpfully.
- *B. An arrow.* `traveller -> site: which places are free`. Compact
  and familiar from sequence diagrams. Cost: not a sentence, and
  whether an answer is expected has to be said some other way.
- *C. Any sentence naming two participants.* `site notifies the host
  that a stay was reserved`. Reads best. Cost: the tool guesses
  direction and content from word order, and a participant mentioned
  in the content is taken for a party. Better revisited with the
  sentence model (D19).

**S2. The words for participants.**

- *A. `users:`, `parts:`, `outside:` (recommended).* Short and plain.
  "User" covers a person or an agent in a role. Cost: "part" is vague
  beside "component" or "service".
- *B. `users:`, `components:`, `external systems:`.* The usual
  engineering words. Cost: heavier, and "component" suggests more
  structure than a first sketch has.

**S3. The order of steps.**

- *A. As written, until increment 2 (recommended).* Steps happen in
  the order of the lines. Increment 2 adds a way to say that some need
  no order. Cost: early models state more order than they mean.
- *B. Derived from the start.* A step follows another only when it
  uses what the other produced, as Allegro's draft has it. Truer.
  Cost: needs content precise enough to derive from, which a first
  sketch does not have.

**S4. The examples.**

- *A. A small service, Stays, and Vivace itself (recommended).* Stays
  shares its subject with the Trip domain and is easy to judge.
  Vivace's own tool, described as users, parts and activities, is a
  system we know in detail, and gives the "plans deliver a system"
  mapping a real plan to meet (this project's). Cost: describing the
  tool takes care to keep honest as the tool changes.
- *B. Stays and a second invented service.* Cheaper. Cost: nothing
  real to hold the model against.

**S5. When the mapping to plans is taken.** Recommended: straight
after iteration 1, ahead of increments 2 to 4, with a deliberately
small scope (an outcome names an element; undelivered elements are
listed). It is the charter's first test of two independent models
meeting, and it needs only names from the system model. The
alternative is to deepen the system model first.

## 8. Increment 2: the notation, proposed

> **Status: ruled 2026-12-15 (D26, D27) and built**, with changes: a
> `when` block ends with `stops`, `continues` or `goes to: ACTIVITY`;
> going on is the default only where every ending has its block (two
> or more `when` blocks and no `ends:` line). The text below is the
> proposal as put. The notation as built is in
> [the reference](../reference/system.md). E3: the domain model comes
> third (§9). E4 was answered by [terms.md](../terms.md).

```
activity Reserve a stay
  started by: traveller
  goal: the traveller holds a paid reservation
  traveller repeats until a place suits:
    traveller asks site: which places are free on my dates
  traveller chooses:
    pay now:
      site calls card service: take the payment
        ends: paid, declined, no answer
        when declined:
          site tells traveller: the payment failed
        when no answer:
          site tells traveller: try again later
    pay on arrival:
      site tells host: the traveller will pay on arrival
  in any order:
    site sets in ledger: the place is reserved
    site tells host: a stay was reserved
  site tells traveller: the reservation is confirmed
```

**How a step ends.** `ends:` beneath a step names the ways it can
end. The first is the ordinary one, and the steps that follow are
what happens then. A `when ENDING:` block beneath the step says what
happens instead; after it the activity is over and its goal is not
reached, unless the block's last line is `and continues`. An ending
with no `when` is listed under "Still open": nothing says what happens
then.

**A choice.** `WHO chooses:` with a named branch for each way, each
holding steps. After the branches the activity goes on.

**A repeat.** `WHO repeats until WORDS:` over the steps beneath it.
The named participant decides when it is over.

**No order.** `in any order:` over steps that may happen in any order
or together.

**What is checked.** A participant that acts differently in two
branches and was told nothing by which to know the branch is reported
(a choice it did not make, or an ending of a step it took no part
in). Reported as a suggestion until goals are checked.

### Questions

**E1. What follows an ending other than the ordinary one.**

- *A. The activity ends there unless the block says `and continues`
  (recommended).* Most other endings in the trial were failures that
  stop the work: no compartment, a wrong code. Cost: a rule to learn,
  that the first ending is the one that goes on.
- *B. Every ending has its own block, the ordinary one too, and the
  rest of the activity sits inside one of them.* Nothing implicit.
  Cost: the main line of an activity drifts to the right with every
  step that can fail.
- *C. The activity always goes on after a `when` block unless it says
  `stops`.* Cost: the common case needs the extra word, and forgetting
  it describes a system that reserves a stay nobody paid for.

**E2. The forms of choice, repeat and no order.** Recommended as
above: `WHO chooses:`, `WHO repeats until WORDS:`, `in any order:`.
The alternative for a choice is a question with answers, `traveller
decides how to pay:`, which reads better and costs a second free-text
place per choice.

**E3. When the domain model comes in.** The outline had it fourth,
after opening up components. Recommended: third, ahead of opening up.
It is what makes the model parametric, and stateful and function
components can hardly be described without saying what they hold and
compute. Cost: refinement, the charter's other test for this domain,
waits one iteration longer.

**E4. The name of Vivace's model of domains.** The project calls it
"the data model" (`docs/domains/metamodel.md`, `lib/model.ml`), and D25
keeps "data model" for a part of a system. Recommended: rename ours
to "the domain model", and move what data.md plans for data proper
(data checked against a model, a database schema derived from it) to
where a system's data model is defined from its domain model. Cost: a
rename across the documents, done once.

## 9. Increment 3: the domain model, proposed

> **Status: ruled 2026-12-15 (D28) and built.** One change: an
> activity's things are named with `concerns:`, because `about:` was
> taken. The text below is the proposal as put; the notation as built
> is in [the reference](../reference/system.md).

A system names the metamodel of its domain, written in the fact
notation ([metamodel.md](metamodel.md)), as a plan does:

```
system Stays
domain: lodging

activity Reserve a stay
  started by: traveller
  about: a stay, a place, a traveller
  needs: the place is free for the stay
  goal: the traveller holds a paid reservation
  achieves: the stay is reserved, the stay is paid for
  traveller asks site: which places are free on my dates
    carries: the place is free for the stay
  site calls card service: take the payment
    carries: the price of the stay
  site sets in ledger: the place is reserved for these nights
    carries: the stay is reserved
```

- `about:` names the things an activity concerns, each by its kind.
  In the lines beneath, "the stay" is that one thing.
- `carries:` beneath a step says what it carries in the domain's
  terms: facts, and named values. The words after the step's colon
  stay as they are.
- `needs:` and `achieves:` on an activity are its pre- and
  post-condition, as facts. `goal:` stays in words; `achieves:` is its
  formal part.
- `holds:` on a component (not shown) says which facts it keeps: the
  first statement of a system's data, before the data model domain.

**Checked.** Every fact and kind exists in the metamodel. Each fact an
activity `achieves:` is carried by some step that reaches a component
that holds it, on every way to the activity's last step: the first
check of what a goal rests on. One that is not is flagged; the model
stays valid.

### Questions

**M1. How the things of an activity are named.**

- *A. `about:` with a kind each, then "the stay" (recommended).* Reads
  as prose. Two of a kind are told apart by a word: `about: an old
  stay, a new stay`. Cost: the tool matches "the old stay" to a
  declared thing by its words.
- *B. Slots left open, as in the metamodel:* `{stay} is reserved`.
  Nothing to declare. Cost: two stays in one activity cannot be told
  apart, and braces in every line.

**M2. Where the formal part of a step goes.**

- *A. A `carries:` line beneath the step (recommended).* Words and
  facts side by side; either may be missing. Cost: a second line for
  most steps of a finished model.
- *B. In place of the words:* `site sets in ledger: the stay is
  reserved`, read as a fact when it is one. Shorter. Cost: a typing
  slip turns a fact into prose in silence, which is finding F26
  again.

**M3. How far the first check goes.** Recommended: only "every
achieved fact is carried to something that holds it, on every way
through". Pre-conditions of steps, invariants on components and
values compared with one another wait for the iteration after.

### As built

A system finds its domain as a plan does (`Registry`), and reads facts
with the same tools (`Domain.Tools`): the things an activity concerns
are declared to them as "the stay", and for `holds:` every kind is
declared as "a stay". Nothing of the fact notation was changed. The
check walks the nested steps once for each fact achieved. Flags are a
section of `check` of their own, "Goals not guaranteed", and do not
change the exit code.

Not built: `needs:` is read and shown and nothing is checked of it;
an activity reached by `goes to:` is not followed.

### Saying a fact once (D30)

A step's content is tried as facts: if every part between commas
reads as a fact of the domain about things the activity concerns, the
step carries them and is marked `[fact]` in `show`; otherwise it is
words. `holds:` takes a kind, which matches any achieved fact with a
slot of that kind. A top-level `facts:` block is appended to the
domain's document before it is read, so the system's own facts are
checked by the same reader. `concerns: the ROLE` or `the ROLE (a
KIND)` declares a thing named "the ROLE" of that kind and records the
binding.

Known limits. A step whose words happen to read as a fact is taken as
one whether meant or not; the mark in `show` is the only guard. A
held kind is broader than the facts a component truly keeps. Nothing
yet uses the binding of a role to a thing beyond naming it. Appending
text to a domain's document is host code standing in for a model that
extends another (debt H10).

## 10. Direction, for discussion (2026-12-15)

Notes from the maintainer, recorded as given; none is ruled or built.
The response to each is the working position, open to correction.

### 10.1 Activities as an imperative language

*Note.* "Activities look something like an imperative programming
language, and we should consider using that metaphor, since it's a
comfortable space for most users and LLMs." It could include
expressions to construct content, variables scoped to a part of the
activity, calling other activities as functions (like `does:`, with a
result), matching calls and assignments by type, and branches, loops
and exception handling that look more like the programming
constructs. "Exchanges within activities are almost always
asynchronous, and we model users as if they are components. We should
either follow this approach closely, or if there is a better approach
explicitly clarify how the activity model differs."

*Position.* Follow it for control and data, and say plainly where an
activity is not a program:

1. **There is no single actor.** A program is one component's view;
   an activity between participants is the view from above, and every
   step names both ends. An activity that implements a capability of
   one component is the other case, and reads as a method of it.
2. **A value is known to whoever received it.** A variable is scoped
   by block and also by who holds it; using a value a participant was
   never given is the fault to check (the present check of who knows
   which way was taken is one case of it).
3. **Someone decides.** A branch or a loop's end is decided by a
   named participant, on what it knows.
4. **Sending does not wait.** `tells` goes on at once; `asks` waits
   for an answer; steps may be in any order; a wait may last days.
5. **A failure is an ending, not a thrown exception.** There is no
   call stack across participants; a handler is beside the step that
   can fail. It can look like try and catch.

It needs types and expressions, so it follows the data model.

### 10.2 Composition and capabilities

*Note.* Components are composed of inner components, with private
activities that implement the capabilities the outer component
exposes. Components declare capabilities: interfaces and declared
behaviours, such as what state is held. Activities can then be
checked more easily, and a component with the same capabilities can
be substituted.

*Position.* Agreed, and this is what takes the place of `holds:` and
the goal check (D31). A step would name an operation of the receiver
and be checked against it: that it exists, what it is given, what it
returns, how it can end. The six verbs may then follow from the kind
of operation and not be chosen at each step.

### 10.3 Components that are not decomposed

*Note.* They still declare capabilities, and implement them directly
as functions and persistent state, imported from a module or written
in the component's body in a separate DSL or model. With a library of
simple repository components, a component can be fully implemented by
activities as method definitions and repositories for state.
Activities can model synchronous exchanges, so purely synchronous
methods can be modelled.

*Position.* Agreed; it refines D25 (stateful and function
components). The repository library is the first thing the data
model domain should deliver to the system model.

### 10.4 Modules

*Note.* Models can be broken into modules, to simplify, encapsulate
or provide reusable libraries.

*Position.* A domain document beside a system is already one module
found by name (D20). Needed: importing by name, what a module shows
and hides, and the configured resolvers of D20.

### 10.5 Other words for the same element

*Note.* Components can be composed of users and teams, so
`organization` or `organization unit` may describe those more
accurately. Components in large systems can be whole, independently
operated subsystems with their own stores, clients, services and
development and deployment cycles, for which `system` or `subsystem`
may serve. "There is value in have alternative terms for many
elements of the system, if it helps comprehension."

*Position.* One element, several words: `users:`, `components:` and
`external systems:` are already this. A word with no difference in
meaning invites a reader to invent one, so each word should either
carry a small rule that is checked (an organization unit contains
people and units; a subsystem has a boundary of its own) or be said
to be a word only.

*Ruled (D34).* Alternate words must have differentiated definitions,
and such terms are types within the model: `system` is a subtype of
`component` with additional rules. So there is no "word only" case.
Each term is a subtype with its own rules, and anything said of a
component holds of it. The present `users`, `components` and
`external systems` are to be read the same way when this is built.

### 10.6 Ruled since (D33)

Choreography, distributed components and asynchronous exchanges are
the defaults; a container, an orchestrator, co-deployment or a wait
is declared. Friendly syntax over terse code, compared case by case.
Capabilities are optional for users and components; for users they
serve role definitions. Running activities as functional tests is a
goal, with example activities and data as scenarios.

### 10.7 Order

Item 2 is begun (D43): a participant says what it can do and steps
to it are checked.

1. The data model domain: types, collections, repositories.
2. Capabilities on components; steps checked against them.
3. The activity notation revised towards programming forms.
4. Inner components and private activities.
5. Modules.
6. Other words for elements (small; can come at any point).

