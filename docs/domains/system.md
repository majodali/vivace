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
> offers, steps checked against operations, scenarios, and how an
> activity uses what its operations give back. **§12 defines a
> record of the data model that takes part in steps**, and roles.
> **§13 holds the open proposals.**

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
| **Component** | A part of a system. With a data model, it may store records (it is then a repository, D62) and offer operations | `loans register` |
| **Activity** | Exchanges between the participants of a system toward a goal | `activity Borrow a copy` |
| **Step** | One line of an activity: someone asks or tells someone something. When it is addressed to a component and its words fit an operation that component offers, the step is that operation being asked for, with the step's things in its slots | `member asks loans register: lend the copy to the member` |
| **Thing of an activity** | Something the steps may speak of by name. It exists from the start (`concerns: a copy, the member`), or is a value a participant gives in a step (`the phone`), or is the answer of an earlier step | `the copy`, `the loan` |
| **Scenario** | One run of an activity on an example set of the data model, with what is given and what is expected | `scenario Tom asks twice` |

### 11.2 What a component keeps and offers

*Contributes:* the place where the system model and the data model
meet. It says which part of the system is answerable for which
data and which operations.

A system names a data model (`data: Library records`). A component
says which records it stores (`keeps: loans`) and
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

Where an answer's name may be used follows from the type the
operation declares (§11.6). A step's `when WAY:` blocks follow the
endings of its operation.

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

### 11.6 An activity uses what its operations give back

*Contributes:* the third way a thing reaches an activity. With it an
activity finds or makes what it works on, and `concerns:` holds
only what exists at the start. *Ruled (D57); built, lists excepted.*

**The rule.**

> A step may name the answer of its operation, whatever the
> operation says it gives. From then on the name is a thing of the
> activity, with the type the operation declares. Where it may be
> used follows from that type, and is checked with nothing run.

| The answer is | So the name may be used | State |
|---|---|---|
| A record that is always there (`gives: a loan`) | From that step on | Built before |
| (a) A record given with one ending (`gives: a hold when it is held`) | Only inside the step's `when it is held:` block | Built |
| (b) A record with fields that point to others | And so may what it points to: `the hold's member` | Built |
| (c) A record that is someone or something taking part | As that participant | Built with §12 |
| (d) A plain value (`gives: a number`) | Where a value stands | Built |
| (d) A list | Where "for each" stands | Not built: waits for "for each" |

```
activity Bring a copy back
  concerns: a copy, a title, the borrower (a member)
  ...
  desk staff asks catalogue: is the copy's title held
    gives: the hold
    when it is held:
      desk staff updates catalogue: set the copy aside for the hold's member
    when it is not:
      desk staff updates catalogue: put the copy back on the shelf
```

The member who waits is no longer declared at the start and given
by each scenario: the catalogue's answer says who it is. This
activity and two scenarios of it are in
`examples/systems/library.system`.

**Chosen in building, open to correction.**

1. An operation gives its answer with its ordinary ending, the first
   of `ends:`, because only then is its body run. `gives: T when
   WAY` with another ending is refused.
2. To give one record of several, the plain form gained
   `first(RECORDS where CONDITION, by FIELD)`: the one with the
   least of that field. Nothing in the language could pick one
   record before. With none found the operation is refused.
3. `the hold's member` is refused where the field may be missing
   (`if any`): the model cannot yet say "where it is there" of a
   field.
4. A fact a step carries is said in the step's words: `the copy is
   set aside for the hold's member`. Nothing yet tells the model
   that this is the same member another step names otherwise.
5. `show` prints what a name was given, beneath its step.

Specified in reference/system.md, "The answer of a step", and
reference/data.md, "Operations". Argued in R12.1 (D45), F34, F56,
F60; ruled D57.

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
| D57 | A step names an answer given with one ending, reaches what it points to, and names a plain value (§11.6) | D57 | | Not yet trialled |

## 12. A record that takes part

*Contributes:* a step that is with one particular member, loan or
phone, and not with "whoever fills that place". A record of the
data model may be an element of the system; which elements are
modelled so is the designer's choice. *Direction D58; ruled D59, D60, D61;
built as §12.4, §12.6 and §12.7 say.*

### 12.1 The purpose

Today a participant is named once for the whole system and stands
for "whoever fills that place": the user `member`, the component
`loans register`, the external system `text service`. A step is
between two such names. It cannot say *which* member, loan or
phone.

Three things the examples need cannot be said for that reason:

- **Tell the member who waits.** In "Bring a copy back" the hold
  says who waits (`the hold's member`, §11.6). The next step,
  `email service tells member: ...`, can only address "a member":
  nothing ties it to the one the hold names.
- **A newcomer becomes a member.** In "Join the library" a step
  makes a member record. That record is the person who asked, and
  from then on they take part as a member. The model has a
  participant and a record with nothing between them.
- **Act on the thing itself.** A staff member looks at a loan and
  changes it; a message goes to a phone. As built, the step must go
  to a component that keeps loans, or to a texting service. That
  is one design among several, and the model forces it.

The direction (D58): a record of the data model may *be* an element
of the system. Such a record takes part in steps as itself. Which
elements are modelled so is the designer's choice; the model gives
no rule.

### 12.2 Words used here

| Word | Meaning | Example |
|---|---|---|
| **Entity type** | A record type of the data model that a system says stands for its elements of one sort | The record `member`, for the users called `member` |
| **Entity** | One record of an entity type. It is a thing of an activity and also takes part in its steps | The member M-9 |
| **Interface** | What can be asked of every entity of one type, whichever it is | Of any loan: `extend {loan} by a week` |
| **Takes part** | Begins a step or is addressed by one: stands before or after the verb | `desk staff asks the loan: ...` |

"Thing", "participant", "step" and "answer" are as in §11.1.

### 12.3 The rule

> A system may say that a sort of participant is each a record of
> one type. A thing of that type may then stand in a step wherever
> that participant may, and the step is with that one. A thing
> becomes able to take part as soon as the activity has it: at the
> start, from a step's answer, or reached through another thing.

### 12.4 What is built

| | Ruled (D59) | As built |
|---|---|---|
| (a) Where the link is said | On the participant's line | `member (each a member): wants a title and will wait for it`, for a user, a component or an external system |
| (b) How a step names the one it is with | The thing's own name where the participant's would stand | `email service tells the hold's member: ...`; `clerk asks the job: close the job` |
| (c) What can be asked of one | Its operations with a slot of its own type, the sentence written whole | A step to `the job` must have the job in `{job}`; an operation with no such slot is not asked of one job |
| (d) Who keeps its records | The participant itself | A component that is each a record stores those records, with no `keeps:` line |
| §11.6 (c) | `gives: the newcomer (a member)` | From that step on the participant `newcomer` is the record given |

```
users:
  member (each a member): wants a title and will wait for it
  newcomer: someone who is not on the library's books yet

activity Join the library
  started by: newcomer
  ...
  desk staff sets in membership: enrol the name of the street in the town with card the card number
    gives: the newcomer (a member)
  desk staff tells the newcomer: here is your card
```

Both activities of §11.6 are now written with nothing in
`concerns:` but what exists at the start, in
`examples/systems/library.system`.

**Several of one type** are told apart by the names the activity
gives them. Three ways exist: at the start, `concerns: a first
member, a second member` (a word before the kind), then `the first
member tells the second member: ...`; from a step, `gives: the
hold`; and reached, `the hold's member`. §12.5 asks whether a
shorter name is wanted.

**Chosen in building, open to correction.**

1. The bare name of the sort (`member`) means what it did: the one
   thing of that name the activity concerns. `the member` is that
   thing taking part.
2. (d) is applied to components only. A user or an external system
   that is each a record keeps nothing: its records are kept by
   whichever component says so.
3. Naming the one a step is with changes what `check` verifies and
   what `show` prints. A step in words to one member still runs
   nothing.
4. The shorthand for "the participant's name is the record's name"
   (`member*`) is not built: ruled not a priority.

Specified in reference/system.md, "A record that takes part".

### 12.5 A shorter name for one of several

Asked: whether a name that is not `the` and a kind (`A`), or a short
name for a thing reached by a long path, is wanted. Ruled (D60):
"what is built is sufficient for now." Nothing more is built.

### 12.6 Abstract types of participant

*Contributes:* a step written with what a participant does, and not
with which participant does it. A user can then do a check that is
usually automated, or a component a step an external system
sometimes does, with the activity unchanged. *Ruled D59 (e), D60;
the first part built.*

```
roles:
  checker: decides whether a member may borrow

users:
  desk staff: lend books and take them back at the desk
    is: checker
components:
  rules engine: applies the lending rules
    is: checker, notifier

activity Ask to borrow
  started by: member
  member asks checker: may I borrow
  checker tells member: you may
```

A role is declared under `roles:`. A user, a component or an
external system says `is: ROLE, ROLE` beneath its line: one may
belong to several, and those of different sorts to one. A step is
written with the role where a participant stands. Nothing is
written beneath a role: what one does is what the steps written
with it say, and `show` lists who belongs. A participant that
belongs to a role takes part wherever the role does.

**Noted by the maintainer, and left until it bites (D60).**

- "Roles" is a common word for categories of users, and what
  `users:` declares are in effect user roles. The word may come to
  be ambiguous.
- What `users:` declares is a type, a set of individuals; what
  `components:` and `external systems:` declare are individuals.
  `is:` therefore says something slightly different beneath each.

**Not built.**

| What | Standing |
|---|---|
| A role's own `can:` list, which each that belongs must offer (§12.6 (b) B, as proposed) | When a scenario needs to run a step to a role |
| Which concrete participant a scenario runs for a role (`checker: rules engine`) | Recommended, not ruled; a step to a role runs nothing today |
| The interface of an activity: what `does:` and `goes to:` rely on, so that two versions stand for one another. A kind of interface apart from a participant's, and not interchangeable with it (D59 (f)) | Waits for an example with two versions of one activity |

Specified in reference/system.md, "Roles".

### 12.7 An entity: a record type that takes part and is none of the three sorts

*Contributes:* a way to say that a loan, a job or a phone takes
part without calling it a user, a component or an external system.
*Asked with D60; ruled D61; built.*

**The purpose.** §12.4 lets a loan take part, but only by declaring
a component: `loan (each a loan)`. A loan is not a component of the
system in the sense the others are; the designer chose to model it
as data that acts. The model lets that be said.

**The term.** An *entity* is a record type of the data model whose
records take part in activities as themselves, and that is not a
user, a component or an external system. It is a fourth sort of
participant.

**What is built.** A fourth section of the system:

```
entities:
  job: one piece of work
    can:
      close {job}

activity Close a job
  started by: clerk
  concerns: a job
  clerk asks the job: close the job
    when closed:
      the job tells clerk: the job is closed
```

| | |
|---|---|
| The name | Is the record's own, as the data model has it. `(each a job)` is not written there, and is refused |
| Taking part | As §12.3 and §12.4 say of any participant that is each a record: `the job`, a thing a step gives, a thing reached with `'s` |
| What it keeps | It is its own record and stores no other (D63). A `keeps:` line beneath it is refused; where a component also stores that record, a step of the activity tells it |
| What can be asked of it | Beneath `can:`, sentences of the data model's operations (D56), as beneath a component. Each asked of one job has the job in its own slot (§12.4 (c)) |
| What it holds | The facts about its own kind, as a component that keeps those records does |
| Without a data model | Refused: an entity is a record of one |

`(each a RECORD)` stays for a user, a component or an external
system whose instances are records.

**Chosen in building, open to correction.**

1. A system with entities and no components is not reported as
   lacking components: what does its work may be entities alone.
2. An entity may be said to belong to a role (`is: ROLE`), as the
   other three sorts may.
3. Where two participants are each one record type (an entity and
   a component, or two users), `the job` has two readings, and the
   step is refused (D49). Before this it was read as the first
   declared, silently; that was a fault of §12.4 as built. Whether
   two such participants should be allowed, and told apart how, is
   not decided.
4. No example in `examples/` uses the section yet; it is pinned in
   `test/system.t` on a small system of one entity.

**The options that were put** (A ruled):

- (A) **A fourth section of the system, `entities:`.** Each line
  names a record type of the data model:
  ```
  entities:
    loan: one lending of a copy
      can:
        extend {loan} by a week
    phone: a customer's own telephone
  ```
  The name is the record's, so `(each a loan)` is not written. An
  entity takes part as §12 says, keeps the repository its records
  are in, and may list what can be asked of it. *Cost:* a fourth
  sort of participant; each rule that names a sort ("only a
  component keeps", "a user holds nothing") needs a line for it.
- (B) **In the data model**: a record type is marked as an entity
  where it is defined, and any system that names the data model may
  have it take part. *Cost:* by D55 the data model does not know it
  is used by a system, so "entity" would need a meaning there on
  its own (say: a type with identity and operations of its own).
  That is a change to the data model's definition.
- (C) **As built**: a component that is each a record. *Cost:* the
  model calls a loan a component.

Specified in reference/system.md, "A record that takes part".

## 13. Open proposals

*Asked.* Three things the maintainer raised with D60. The first is
ruled and built (§12.7); the second is below and is not built. The
third is the data model's and is in
[data.md §4.1](data.md#41-several-repositories-of-one-type).

### 13.1 A record type that takes part and is none of the three sorts

Ruled (D61) and built: an `entities:` section. It is now
[§12.7](#127-an-entity-a-record-type-that-takes-part-and-is-none-of-the-three-sorts).

### 13.2 A system on several data models

*Ruled (D60, D62, D63); built (D63, D66).*

**The purpose.** "A system model can have multiple data models -
typically if different components need them" (D60). As built a
system has one (`data: NAME`); a second is refused.

**Ruled (D62).**

| | Ruling | What it means |
|---|---|---|
| (a) How they are named | B: beneath each component, "to support encapsulation and modularity" | `data: Post records` beneath a component; its `keeps:` and `can:` are read in that model |
| (b) A record of one model pointing to a record of another | No. "Activities and steps can translate from values in one model to values in another, all the way to full graph transforms, but there are no pre-defined inherent relationships" | Each model stands alone; a record of one identifies a record of another by a plain value, and only an activity relates them |
| (d) An activity's things across models | "activities and steps can hold values from different models, compare them and translate between them, but only simple values" | Read as: an activity may hold records of several models at once; what passes from one model's operation to another's is plain values (text, numbers, dates), not records. *This reading is open to correction* |

```
components:
  loans register: who has which copy
    data: Library records
    can:
      lend {copy} to {member}
  post room: sends copies out
    data: Post records
    can:
      book a parcel for {address: text}
```

**(c) What a scenario starts from. Ruled (D63): A, in each
scenario; built.** "Scenarios need to reference multiple data models
if necessary" (D62). An *example set* is a named set of records
written in a data model. A scenario says what each component that
stores records begins with:

```
scenario The board is behind
  of: Close a job
  from:
    book: one open
    staff list: one open
```

A component not named begins empty. Each takes from its set the
records of the types it stores. The form on one line, `from: a quiet
week`, is kept: every component takes its part of that one set.

Not built: (B), a start named once for the system (`starts:`). It
waits until scenarios are seen to repeat their starts.

**(a), (b), (d) as built (D66).**

```
components:
  book: the record of every job
    implements: job book
  stockroom: the parts, kept apart from the jobs
    data: Parts
    implements: stock book
```

| | As built |
|---|---|
| Naming | `data: NAME` beneath a component. What it implements, stores and can do is read in that model. Only a component names one, and one only |
| The system's own | `data: NAME` at the top stays: it is the model of every component that names none, and of the activities' things |
| Records apart | A component with its own model has its own records. Nothing in one model points into another, since each type is read in its own model |
| A thing handed across | A thing of the activity is of a kind of the domain. A component's own model knows it as its own record of that kind (`record of: job`), by what identifies it: the workshop's job is the stockroom's job slip |
| Plain values | Pass as they are |
| A scenario | Says what each begins with (`stockroom: a full shelf`, a set of its own model) and asks it `in stockroom:`. A line outside `in` is asked of the system's own model |
| Messages | A line of a component's model is given as "line N of the data model NAME" |

**Chosen in building, open to correction.**

1. The top-level `data:` is kept as the default. The ruling said
   "beneath each component"; a system of one model would otherwise
   say it for each.
2. A thing crosses by its kind and what identifies it. D62 (d) says
   only simple values pass: what identifies a record is taken as
   one. No field of the record crosses.
3. A thing whose kind has a record only in a component's own model
   may still be named in `concerns:` and by a scenario.
4. A fact's meaning in the records (`facts:` of a data model) is
   read from the system's own model only.
5. Which component a step is with is found from the step's words
   before it is read, to know which model reads it. A participant
   that is each a record of another model is not handled.

### 13.3 A repository is a component, not part of a data model

*Stated by the maintainer (D62); ruled and built (D63).*

**The statement.** "'Repository' refers to any component that stores
a set of values of a given type, e.g. a system of record for a
specific data set, a secondary store/cache/denormalized store, or a
dataset stored for a single activity or transaction. Nothing ties a
data type to a repository, although entities will maintain
references to any repository they need to keep updated. Any
operation that retrieves, queries or updates a data set will happen
as an activity or step that interacts with the specific repository -
so naming the repository is not necessary."

**As understood.**

1. A repository is an element of the system: a component that
   stores records. It is not an element of a data model. A data
   model has types, operations, facts, questions and example sets.
2. Several components may each store records of one type, each its
   own set. No one of them is the type's home.
3. An operation runs because a step asks a participant for it. What
   it reads and changes is what *that participant* stores. So a
   question or a body never names a repository.
   [data.md §4.1](data.md#41-several-repositories-of-one-type)
   (a) is answered: none of its options is needed.

**What is built (D63).**

| Before | Now |
|---|---|
| `repositories:` in a data model named each and the records it kept | Refused there, with a message that says where it goes |
| `keeps: loans register` beneath a component named a repository of the data model | `keeps: loans, holds` names the record types the component stores |
| One set of records for each type, for the whole system | One set for each component and type |
| An operation could read any record | It reads and changes what its component stores; anything else is a problem |
| A scenario's `from:` named one example set | §13.2 (c) |
| A scenario's `expect:` asked the one set | Where a type is stored by more than one, the line stands beneath `in COMPONENT:`; without it the line is refused (D49) |
| An entity kept "the repository its records are in" (D61) | It is its own record and stores no other |

**Ruled (D63)**, each as recommended:

| | Ruling | As built |
|---|---|---|
| (a) One component, several types | Yes | `keeps: titles, copies, holds` on the catalogue |
| (b) A field that points to a record | Followed only among what one component stores | In an operation: reading a type the component does not store is a problem. In a step, as first built: `the hold's member` was reached only where the component that gave the hold stored members. D67 changed this: the member may always be named, and is known there by what identifies it ([§14](#14-persistence-and-relationships-what-a-participant-knows)) |
| (c) An entity and the repositories that hold its records | The activity writes the step | `the loan tells loans register: ...`; nothing is passed on unwritten |
| (d) Order | With §13.2 | §13.3 and §13.2 (c) are built; §13.2 (a) is not |

**Chosen in building, open to correction.**

1. `from: EXAMPLE SET` on one line is kept, and means that each
   component takes its part of that set. The ruling named only the
   form with a line for each.
2. `in COMPONENT:` beneath `expect:` is new notation. It was not
   asked: without it nothing could be expected of a type two
   components store.
3. `needs:` and `achieves:` have no such form. A condition there
   that reads a type stored by more than one is refused, and cannot
   yet be written.
4. A record type no component stores is still held for the scenario
   (as before), so that an unfinished system runs; `check` lists
   such types under "Still open" once any component stores
   something.
5. A slot may hold a record its component does not store: the
   record's identity is used, its fields are not read, and a field
   that points to it is not checked for a record being there.
6. The library example changed to fit (b): `lend` now takes the
   street and town as values (it read the member's address from a
   component that stores no members), and the catalogue stores the
   members (the hold it gives is followed to its member). The
   `membership` component is gone. Finding F64 says what this cost.

The four points as they were asked:



**(a) May one component store several types?** The library's `take
{copy} back from {member}` changes a loan and a hold in one
operation.

- (A) Yes: `keeps: loans, holds`. An operation may read and change
  any type its component stores.
- (B) No: one type each. An operation over two types becomes an
  activity between two components (D56).

*Recommended:* A. B turns most of the library's operations into
activities.

**(b) A field that points to a record** (`member: a member` in a
loan), where the component asked does not store members.

- (A) Followed only among what the one component stores. Elsewhere
  it is known by what identifies it, and an activity asks whoever
  stores it. `the hold's member` in a step is then reached only if
  the component that gave the hold stores members too.
- (B) Followed wherever some component of the same data model
  stores the record. *Cost:* which component, where two do, is a
  choice nothing makes.

*Recommended:* A. It is (b) of §13.2 applied between components.

**(c) An entity and the repositories that hold its records.**
"Entities will maintain references to any repository they need to
keep updated."

- (A) The entity is its own record. Where a repository also holds
  it, the activity says so in a step: `the loan tells loans
  register: ...`.
- (B) The entity lists them (`updates: loans register`), and each
  change to it is passed on with no step written.

*Recommended:* A first: the behaviour is then in the activity,
which D58 gives as the reason for an entity. B is less to write
and hides a step.

**(d) The order of building.** This, then several data models
(§13.2). Both change the reader, the runner, every example and the
trial records. *Recommended:* build §13.3 and §13.2 together, once
(a) to (c) and §13.2 (c) are ruled.

### 13.4 A repository defined in a data model, implemented by a component

*Asked (D64); ruled and built (D65), all four points as recommended.*

**As built.** In the data model, `repositories:` and beneath each
name `stores:` and `operations:` with the operations in full. In the
system, `implements: NAME` beneath a component, read as the `keeps:`
and `can:` the definition stands for. The library's loans register
is written so. Pinned in `test/system.t`.

**Chosen in building, open to correction.**

1. Inside a definition an operation is written in full, not listed
   by its sentence: the definition is where it lives.
2. An operation belongs to one definition or to none.
3. The problem that says an operation reads what its repository
   does not store still words its advice for a component (`keeps:`).
4. `show` of a component prints `implements:` and also the `keeps:`
   and `can:` that follow from it.

*The proposal as it was put:*

**The purpose.** Stated by the maintainer after D63 was built: "One
reason we may want to include `repository` in the data model domain
is to define operations that are specific to a data model or that
maintain data model integrity. A system model repository component
could then declare it implements that repository."

**The terms.** A *repository definition* would be an element of a
data model: a name, the record types it stores, and the operations
that belong to it. It holds no records. A *repository component* is
a component of a system that stores records (§13.3). To *implement*
a definition is for a component to store those types and offer
those operations, with its own records.

```
# in the data model
repositories:
  loans register:
    stores: loans
    operations:
      lend {copy} to {member} at {street: text} in {town: text}
      take {copy} back from {member}

# in the system
components:
  loans desk: records which copy is lent to which member
    implements: loans register
```

**What it would give.**

- The rule "an operation reads and changes only what is stored
  with it" becomes the data model's own: checked there, with no
  system. Today it is checked only once a component lists the
  operation (§13.3), and the data model's own check uses a stand-in
  system (debt H14).
- A component says one line in place of `keeps:` and `can:`, and
  cannot offer half of what keeps the data whole.
- It is where a data model is named for a component, which is what
  §13.2 (a) still wants: `implements: parcel book of Post records`.
  For that reason §13.2 (a) is held until this is ruled.

**What it does not undo.** D62 stands: several components may
implement one definition, each with its own records, and no type
has one home. `repositories:` would return to the data model with
this new meaning, not the old one (a named collection).

**What must be chosen.**

**(a) The word in the system.**

- (A) `implements: NAME`. *Cost:* one more word beside `is:`.
- (B) `is: NAME`, as for a role (D60). *Cost:* a role has nothing
  beneath it and a repository definition brings records and
  operations, so one word would mean two things; the maintainer
  already noted that `is:` strains (D60).

*Recommended:* A.

**(b) Do `keeps:` and `can:` beneath a component stay?**

- (A) Yes. A component may still store and offer what no
  definition groups: a cache, a store for one activity.
- (B) No. Every store implements a definition.

*Recommended:* A. D62 names stores "for a single activity or
transaction", which a data model should not have to foresee.

**(c) May an operation stand outside every definition?**

- (A) Yes: `operations:` at the top of a data model stays, for
  what works on values alone or is offered piecemeal.
- (B) No.

*Recommended:* A, and what stands inside a definition is held to
the types that definition stores.

**(d) May a component implement several definitions, and several
components one?** *Recommended:* yes to both; the first is a
component that stores what two definitions name, the second is D62.

**Cost of building.** The data reader gains a section and the check
of each definition; the system reader gains one line beneath a
component. The examples can stay as they are under (b) A and (c) A,
and be moved one at a time.


## 14. Persistence and relationships: what a participant knows

*Asked* by the maintainer for a firm position (D67), so that a
system written here is reasoned about as any conventional system of
several components is.

### 14.1 The purpose

A system of several components has no one place where all its
records are. Each component has its own, and what one knows of
another's is what it was sent. This section says what that means for
a model: what a field that points to another record gives, who may
read what, when a copy goes stale, and what a test may ask. It lets
`check` find, with nothing run, a step that uses what its
participant could not know.

### 14.2 Words used here

| Word | Meaning |
|---|---|
| store | The records one component keeps (`keeps:`). Each component's are its own |
| object | What an expression gives. Every expression gives an object, never a bare key |
| partial object | An object of which only what identifies it is known. Reading any other field of it is an error |
| to know a thing | To have it as an object, whole or partial. A participant knows what it stores and what a step has passed to it |
| to pass | A step's words name a thing; the one addressed then knows it as the one who spoke did |
| answer | What an operation gives back to the step that asked (`gives:`). A copy, taken when given |
| observer | Whoever checks what a scenario expects. It takes part only when a test is run |
| start values | The plain values a scenario supplies (`the street: 4 Mill Lane`) |

### 14.3 The position

1. **Records live in stores.** A component's records are its own.
   The same record in two stores is two records, and they may
   disagree.
2. **An expression gives an object.** `the hold's member` is a
   member. Where the member's record is not at hand it is partial:
   what identifies it is there, and reading its name is an error.
   An object may be whole in some fields and partial in others.
3. **What is at hand is what the participant knows.** A component
   knows its own store. Every participant knows what steps of this
   activity have passed to it. Nothing else: knowledge is shared by
   steps. At the start, whoever starts the activity knows the
   things it concerns; another has one only where `concerns:` says
   so (D68).
4. **A step passes what its words name.** The one who begins a step
   must know each thing and value the words name, and whom it
   addresses where that is a thing. The one addressed knows them
   afterwards, and knows who spoke where that is a thing. The one
   who asked knows the answer, as does the one who gave it.
5. **An answer is a copy.** It is as the giver's records were when
   it was given, and holds what later expressions read of it, as
   far as the giver's store reaches. `the hold` from a catalogue
   that stores titles and holds has its title whole and its member
   partial. A copy can go stale; a component's own store cannot.
6. **Integrity is within one store.** A field that points to a
   record of a type the same component stores is checked. One that
   points to a type stored elsewhere is not, and may point to
   nothing.
7. **Staleness and broken references are the model's to handle.**
   By a step that asks again, by an operation that refuses on a
   condition (an optimistic write), by a notice handled in another
   activity, or not at all. Declared guarantees, a system of
   record, and version keys are held with denormalization (D67,
   point 8).
8. **The observer is a participant.** What a scenario expects is
   asked of one component's records. Parts joined with `and`, `or`
   and `not` are each asked of the component that stores what that
   part reads; a single part that follows a field from one store
   into another is refused.
9. **Three outcomes of analysis.** Sound; a problem; cannot be
   told. The third is to be listed, and is not yet.

### 14.4 What is built

| | |
|---|---|
| Naming a field that points | `the hold's member` may stand in a step wherever the hold is known. It is whole where the hold's source stores members, partial otherwise |
| Reading through a partial object | `the hold's member's address` is a problem unless the one addressed stores members, and so reads it itself |
| Who knows what | Worked out by `check` along every way through the activity. A step whose beginner names what it was never given is a problem |
| At the start | Whoever starts the activity knows the things of `concerns:`. `a copy (with the borrower)` says another has one in the starter's place |
| After a choice or a step with several endings | What is known is what every way that goes on has in common |
| `in any order:` | Each step beneath is checked against what was known before the block |
| An answer | In a scenario, read as the giver's records were when it was given |
| What a scenario expects | Asked of the one component that stores every record type the line reads; refused where none does, or several do |
| `show FILE COMPONENT` | Lists the fields that point to records the component does not store |

**Chosen in building, open to correction:**

1. *Who knows the things of `concerns:` at the start.* Ruled
   since (D68): whoever starts the activity, and whoever
   `concerns:` names for a thing, as `a copy (with the borrower)`.
   The words `(with WHO)`, `and` between several, and three smaller
   points are listed under D68.
2. *A participant that is a thing knows itself*, and one addressed
   by it knows who spoke.
3. *What is known of a thing of `concerns:` at the start is
   partial*: which one, not its record. A path through it (`the
   copy's title`) is read by the component addressed, where that
   stores the record.
4. *Free words pass what they name.* In a step that is not an
   operation, a thing's name found in the words (`remind the member
   that the copy is waiting`) is passed.
5. *A repeat's steps are taken to happen at least once.*
6. *An activity used with `does:` is checked on its own*: what its
   participants were told before it is not carried in.
7. *A role, and a participant not yet decided, are not checked.*

### 14.5 What the new checks found

Each was changed so that the corpus checks clean.

| Where | Found | Changed to |
|---|---|---|
| `library.system`, Get a title that is out | The email service names the copy and was never told of it | `catalogue calls email service: remind the member that the copy is waiting` |
| `library.system` | Under D63 the catalogue stored members so that `the hold's member` could be written | The `membership` component is back, with `enrol`; the catalogue stores titles, copies and holds |
| `library.system`, both activities (D68) | The desk staff name the copy, the title and the member, and were told of none | `borrower tells desk staff: I am returning the copy`; the title is read from the copy (`is the copy's title held`); the member is reached through the hold in the first activity too |
| `library.system`, Get a title that is out (D68) | The borrower has the copy, and the member who starts the activity does not | `concerns: a title, a copy (with the borrower), ...` |
| `library.system`, the way "to let it lapse" (D68) | The desk staff close the hold of a member nobody named to them | A step added: `catalogue tells desk staff: the hold of the member on the title has lapsed` |
| `stays.system`, Reserve a stay | The site asks the ledger about the place and the stay before the traveller has named either | `traveller asks site: can I have the place for the stay` |
| `repairs.system`, Bring a first bicycle in | The mechanic starts a repair job that was given to the counter staff | A step added: `counter staff tells mechanic: the repair job is ready to start` |
| `repairs.system`, a scenario | `{repair job}.bicycle.owner.name` reads the job sheet's records and the customer book's | Two lines: `{repair job}.bicycle: KW70001` and `{bicycle}.owner.name: Kit Wu` |
| Trial records under `usability/` (systems 4 to 8) | The same faults, in what the trials were given or wrote; and one line counting copies by a fact that reads two stores | Changed in the same way; the counting line was removed |
| Trial records, systems 3 to 8 (D68) | Users who are not the starter name things they were never told of | `(with ...)` added in `concerns:` for each such user, so that each record means what it meant when written |

`usability/system-2/written/library.system` is left as written. It
has ten problems under D68. Two were there under D67: a kiosk names
the member, whom nobody passed to it, and a loan, which its own
step makes (§14.6, b).

### 14.6 Open

**(a) Who knows what at the start.** Ruled (D68): the starter,
and whoever `concerns:` names. Still open within it: a plain value
the scenario supplies is taken to be brought by whoever names it
first, since nothing says who brings a value.

**(b) A thing a step makes, where no operation gives it.** In a
system written in facts alone, a loan or a stay is listed in
`concerns:` and made by a step. Only an operation's answer
(`gives:`) says a step makes a thing, so a component that makes one
is found to name what it was never given.

**(c) What a step passes beyond what identifies a record.** By the
position, an operation may read a field of a record its component
does not store, where the step passes it whole. As built, such a
read is still a problem in every case, so `lend` takes the street
and the town as plain values. Building it means working out, for
each operation, what it reads of each slot, and checking each step
that fills the slot.

**(d) A fact whose meaning reads two stores.** `{copy} is on the
shelf` may mean that no loan and no hold has it. Asked of one copy,
its parts are asked of the loans register and the catalogue in
turn. Counted over all copies (`count(copies on the shelf)`), it
would join the two stores row by row, and is refused.

**(e) A partial object completed by another the participant
has.** By the position, `the hold's member's address` may be read
where the participant was given that member whole in an earlier
step. As built it is not: the writer names the one that was given
(`the member on file's address`). Whether the two are the same
member is known only when run, so this is also the first case of
what cannot be checked; such places are not yet listed.
