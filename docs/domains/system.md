# The software system model

> **Status: accepted 2026-12-15 (D24). Iteration 1 is built.** §7
> holds the questions as they were put; D24 records the rulings, which
> changed the words of §4 (`components:`, `external systems:`). The
> notation as built is in [the reference](../reference/system.md). Allegro's
> `next/models/specs/software-system.md` was read as input and is not
> followed where this differs (D3, D5).
>
> Sections 1 to 10 are the proposals and rulings in the order they
> were made. **§11 defines, as the model now stands, what a system
> adds when it names a data model**: what a component keeps and
> offers, steps checked against operations, scenarios, and the one
> open proposal there.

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


## 11. A system on a data model

This section defines what the software system model adds when a
system names a data model. It is written as the model now stands,
by element. The data model itself is defined in
[data.md](data.md) and knows nothing of what is here (D55). The
proposals and increments behind each part are in
[data-record.md](data-record.md) (`R12`); the notation in full is
in [reference/system.md](../reference/system.md).

*Why it is here.* A system model says who asks whom for what. With
a data model beside it, the same activities can be checked against
typed operations and then run on example data, so that a scenario
is both an explanation and a functional test (D33). That is the
purpose of everything below.

### 11.1 Words used here

A data model's own words (record, repository, operation, slot,
answer, ending, example set, question, fact, meaning) are defined
in [data.md §2](data.md#2-words-used-here).

| Word | Meaning | Example |
|---|---|---|
| **Component** | A part of a system. With a data model, it may keep repositories and offer operations | `loans register` |
| **Activity** | Exchanges between the participants of a system toward a goal | `activity Borrow a copy` |
| **Step** | One line of an activity: someone asks or tells someone something. When it is addressed to a component and its words fit an operation that component offers, the step is that operation being asked for, with the step's things in its slots | `member asks loans register: lend the copy to the member` |
| **Thing of an activity** | Something the steps may speak of by name. It exists from the start (`concerns: a copy, the member`), or is a value a participant gives in a step (`the phone`), or is the answer of an earlier step | `the copy`, `the loan` |
| **Scenario** | One run of an activity on an example set of the data model, with what is given and what is expected | `scenario Tom asks twice` |

### 11.2 What a component keeps and offers

*Contributes:* the place where the system model and the data model
meet. It says which part of the system is answerable for which
data and which operations.

A system names a data model (`data: Library records`). A component
says which repositories it keeps (`keeps: loans register`) and
which operations it can be asked for (`can:`). A component holds
the facts its operations make true and every fact about the kinds
it keeps (D44).

An operation is defined in the data model
([data.md §3.6](data.md#36-operations)); beneath `can:` a component
lists the sentences of those it offers and nothing more (D56). A
definition written beneath `can:`, a sentence the data model does
not define, and a sentence listed twice are problems. Two sentences
one component offers that one text could fit both are refused there
(D49).

What cannot be defined within one data model, as when it takes more
than one component, is not an operation: it is an activity (D56).

What an external system or a user can be asked is not an operation
of the system's data model: it keeps none of that data. Its
sentences are still written beneath it (chosen in building D56,
open to correction).

Specified in reference/system.md, "What a component keeps and can
do". Argued in R11 (D43, D44).

### 11.3 Steps checked against operations

*Contributes:* the check that an activity asks components only for
what they offer, with things of the right types.

A step addressed to a component is matched to one of its
operations, and the things it names must fit the slots. The things
an activity may name come from three places: `concerns:` (what
exists at the start), a value a participant gives in a step, and
the answer of an earlier step, named beneath it:

```
  member asks loans register: lend the copy to the member
    gives: the loan
  member asks loans register: extend the loan by a week
```

The third is built only for an answer that is a single record and
is always there. §11.6 proposes the rest. A step's `when WAY:`
blocks follow the endings of its operation.

Specified in reference/system.md, "The answer of a step" and "How
a step ends". Argued in R12.1, R12.2 (D45), R14 (D47).

### 11.4 What an activity needs and achieves, judged on data

*Contributes:* an activity's `needs:` and `achieves:`, written in
facts of the domain, become things that are so or not so of the
data at its start and end.

Where the data model gives a fact a meaning
([data.md §3.7](data.md#37-what-a-fact-of-a-domain-means-in-the-data)),
the fact may be written by its words wherever a condition stands in
a system: under `needs:` and `achieves:`, after `WAY when:`, in a
scenario's `expect:`. Each part of `needs:` or `achieves:` is a
fact or a condition. A fact under `achieves:` that has a meaning is
judged on the data at the end of each scenario and not by the
carried-fact reasoning (D31, paused).

Specified in reference/system.md, "In the terms of a domain".
Argued in R19, R20 (D51), R21 to R24 (D52, D53).

### 11.5 Scenarios

*Contributes:* the functional test of a system (D33).

```
scenario Tom gets the copy Ana brings back
  of: Get a title that is out
  from: before Tom asks
  today: 2026-12-10
  the copy: B-104
  the member: M-9
  expect:
    ends: done
    still out: B-104 / 2026-12-10
```

A scenario runs an activity's steps in order on an example set of
the data model. It gives the things that exist at the start, the
choices participants make, and how a step ends where the model does
not yet say. A need that is not so refuses the activity before
anything changes, and a scenario can expect that. `expect:` holds
the ending and the answers to questions. `show` gives the run step
by step. After the scenarios, `check` lists what none of them
tested: activities, operations, endings, `when` blocks. A scenario
may also be of one operation alone. That test speaks of nothing but
data, and its place in the data model is proposed but not built
([data.md §5](data.md#5-where-operations-are-written)).

Specified in reference/system.md, "What an operation does, and
scenarios". Argued in R12.4, R13 (D45, D46), R16 to R24 (D48 to
D53); F45, F57.

Not yet: a `when` block shown to be unreachable (R23.3); `WHO
chooses:` ways in the list of what was not tested; undoing what
was done when an activity stops part-way (R16.6).

### 11.6 Open proposal: an activity uses what its operations give back

*Asked. Nothing here is built.*

**The purpose.** To run, each step must know which records and
values it is about. They reach an activity in three ways (§11.3):
it starts with them, a participant gives them, or an operation
gives them back. The third way is the ordinary one in any real
activity (find something, then act on what was found), and it is
the one the model mostly lacks: a step may name its operation's
answer only when the answer is a single record that is always
there.

The cost has been the same in three trials (F34, F56, F60). Authors
worked round it by declaring, as existing at the start, things the
activity is supposed to find or create, and then having each
scenario supply them by hand. Two activities of the library show
it:

- **Bring a copy back.** The desk asks the catalogue whether the
  title is held. If it is, the copy is set aside for the member who
  holds it. The operation gives `a hold, if any`. The step cannot
  name it, so the activity declares "the member" in `concerns:` and
  every scenario names one, even the scenario in which nobody is
  waiting.
- **Join the library.** A newcomer asks to join; the desk enrols
  them, which gives a member record. That record is the newcomer,
  and nothing says so: the activity has a participant and a record
  that are one person, unlinked.

A scenario that supplies by hand what the activity should have
found tests less than it appears to. The proposal is done when both
activities are written with nothing in `concerns:` but what exists
at the start, and their scenarios give only that.

**The rule proposed.** One rule, in place of the present
restriction:

> A step may name the answer of its operation, whatever the
> operation says it gives. From then on the name is a thing of the
> activity, with the type the operation declares. Where it may be
> used follows from that type, and is checked with nothing run.

What "follows from the type" means differs for four kinds of
answer. Each is a consequence of the rule, and each needs one
choice of notation:

| The answer is | So the name may be used | To choose |
|---|---|---|
| A record that may not be there (`a hold, if any`) | Only where it is known to be there | How the model knows: (a) below |
| A record with fields that point to others | And so may what it points to | How a step says that: (b) |
| A record that is someone already taking part | As that participant, and the participant as it | How the step says who it is: (c) |
| A plain value, or a list | Where a value stands; a list where "for each" stands | Whether now: (d) |

**(a) An answer that may not be there.**

- (A) The operation says with which of its endings it gives the
  record: `ends: held, not held` and `gives: a hold when held`. The
  step names it (`gives: the hold`), and `the hold` may be used
  only inside the step's `when held:` block. A body that ends
  `held` without giving one is a problem. *Cost:* such an operation
  must have endings. This part is a change to the operation's
  definition, and so to the data model.
- (B) A branch of its own beneath the step: `when there is a hold:`
  and `when there is none:`. *Cost:* a second kind of branch beside
  `when WAY:`, and two ways to say one thing where the operation
  has endings too.
- (C) The name may be used anywhere, and a run that finds none
  refuses the step. *Cost:* found only by a scenario that happens
  to go that way, against checking with nothing run.

*Recommended:* A. Presence is already what an ending is for, and
the reason there is none then has a name.

**(b) What the answer points to.** With the hold named, the member
who waits is the hold's `member` field.

- (A) A step's words may reach through a field that points: `the
  hold's member`, wherever a thing is named, to any depth. It is
  the words for `{hold}.member` of the plain form. What stands
  before `'s` must be a thing of the activity and what follows a
  field of its record, or the line is refused (D49). *Cost:* one
  new form in a step's words.
- (B) Named where given: `gives: the hold, the member of the hold`.
  *Cost:* a line for every such use.
- (C) Not at all: the scenario gives the member, as now.

*Recommended:* A.

**(c) An answer that is someone already taking part.**

- (A) The step says who it is, in the form `concerns:` already has
  for a participant who is a thing: `gives: the newcomer (a
  member)`. From that step on the newcomer is that record. *Cost:*
  one form with two uses: in `concerns:` the record exists at the
  start, here it begins to.
- (B) In words: `gives: the member, who is the newcomer`. *Cost:* a
  second form for one idea.
- (C) On the `users:` line (`newcomer (a member)`), with `gives:
  the newcomer`. *Cost:* it says of every activity what is true
  only after this one has run.
- (D) Not at all.

*Recommended:* A.

**(d) A plain value, or a list.**

- A plain value (`gives: the fee`) used by later steps where a
  value stands, as a value a participant gives already is.
  *Recommended:* now; it is the rule with nothing added.
- A list (`gives: the overdue loans`). It has no use until a step
  can say "for each". *Recommended:* with that, not now.

**What is asked.** The rule; then (a) A, B or C; (b) A, B or C; (c)
A, B, C or D; (d) plain values now, lists later. Order recommended,
if approved: (a) with (b), which together are "Bring a copy back";
then (c), "Join the library"; then (d); then a trial that rewrites
both activities and their scenarios.

### 11.7 How it got here

What each increment added to a system's use of a data model. What
it added to the data model itself is in
[data.md §6](data.md#6-how-it-got-here).

| Step | What it added | Ruled | Record | Trial and findings |
|---|---|---|---|---|
| Increment 3 | `data:`; a component keeps and can do; steps checked against operations; `makes true:` carried by a step (§11.2, §11.3) | D43, D44 | R11 | `usability/system-3`; F41 to F44 |
| Increment 4 | A step's answer named; scenarios (§11.3, §11.5) | D45, D46 | R12, R13 | `usability/system-4`; F45 to F48 |
| Increment 5 | Plain values given by a step or a scenario (§11.3) | D47 | R14, R15 | `usability/system-5`; F49 to F52 |
| Increment 6 | A scenario of one operation; a step that leaves out an optional part (§11.5) | D48, D50 | R16 to R18 | `usability/system-6`; F55, F56 |
| Increment 7 | A fact wherever a condition stands; needs and achieves worked out; what no scenario tested (§11.4, §11.5) | D51 | R19, R20 | `usability/system-7`; F57, F58 |
| Increment 8 | An activity refused by an unmet need; `achieves:` judged on data (§11.4, §11.5) | D52 | R21, R22 | `usability/system-8`; F59, F60 |
| Increment 9 | Conditions under `needs:` and `achieves:`; a scenario decides how a step ends (§11.4, §11.5) | D53 | R23, R24 | Not yet trialled |
| D56 | Operation definitions moved to the data model; `can:` lists sentences (§11.2) | D56 | | Not yet trialled |
