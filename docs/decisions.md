# Decisions

Decisions of goal, scope, semantics and notation, newest last. Each
says what was decided, why, and what was set aside. A decision is
changed by a new entry that names the one it replaces.

## D1. The host language is OCaml (2026-12-14)

OCaml 5, with third-party libraries; solvers are integrated as a domain
needs them, by binding or by subprocess.

*Why.* Algebraic types and exhaustive matching keep a meta-model's
functions honest as it changes. Menhir, official Z3 bindings and effect
handlers are at hand. It is a different language from Allegro's
implementation, so no code passes between the two.

*Set aside.* TypeScript with Langium (its strength is editor tooling,
which D4 defers); Racket with Rosette; Python; F#, Scala 3, Lean 4,
Julia.

## D2. The first domains (2026-12-14)

Planning, data modelling with a declarative transformation, the
software system model, and the mapping by which plans deliver a system.
The planning and system specifications of Allegro are the starting
point and are to be improved. Workflow, user interface, constraint and
logic programming, data and analytics, and others are placed later.
Order and detail: [domains/README.md](domains/README.md).

## D3. Vivace's semantics are decided here (2026-12-14)

The project emulates nothing of Allegro's semantics. It determines
Vivace's semantics by its own goals, and will inform Allegro of what
they require. The backing implementation must be cohesive and
consistent and adopt its own models as much as possible; it may arrive
at features similar to Allegro's.

## D4. Usability subjects: agents and the maintainer first (2026-12-14)

Usability testing starts with language-model agents and the maintainer.
Editor tooling is not needed yet. Testing with other people, and the
tooling for it, is decided later.

## D5. Notation is free of Allegro's and serves the reader (2026-12-14)

A notation here need not resemble Allegro's surface. It is chosen for
usability and comprehension, never to simplify the implementation.

## D6. No external methodology is bound yet (2026-12-14)

The project does not bind to `majodali/methodology` for now. It follows
the working practice of [charter §4](charter.md#4-approach), so that
the two can be compared. Adoption may follow.

## D7. The core: host types first, models later (2026-12-14)

Each domain is implemented first in OCaml types and functions. Parts
are ported to models later, as needed. Detail:
[charter §5](charter.md#5-the-core-host-code-first-models-as-they-are-needed).

*Why (the maintainer).* This is prototyping, so initial velocity comes
first. Porting later forces the project to analyse what is needed in
practice, where designing up front rests on assumptions. Starting with
meta-modelling gets too abstract too fast and slows things down.

*Set aside.* Meta-models as values from the start, which was the
recommendation put.

## D8. How every domain is approached (2026-12-14)

Each domain has a planned mature, robust, generally useful model. It is
delivered incrementally and need not be complete within this project:
the purpose stays prototyping, and a model can be completed before
Vivace's release. Each implements a representative set of its more
challenging features, never only a toy. The iterations of one domain
may be interleaved with those of others, by dependency and priority.

## D9. Planning becomes the Planning/Execution model (2026-12-14)

The planning model is P/Ex. It is parametric: a plan is always defined
over a domain with its own meta-model, and preconditions and
postconditions are written in that domain's terms. One or two simple
domains (a trip, a website) are defined before P/Ex is built; a generic
"anything" domain comes later. Planning, execution and replanning are
modelled together, since in practice they happen together. Over several
iterations P/Ex includes: the current state, with a lifecycle for each
node and which conditions are satisfied; history, likely as a
changelog; outcomes separated from the actions that may produce them;
constraints on how actions may be performed; and validation nodes,
formal or ad hoc. Knowledge and learning are for later. The project
will in time plan itself in P/Ex.

Proposal for the model and its iterations: [domains/pex.md](domains/pex.md),
not yet accepted.

## D10. P/Ex: the five questions, and iterations 0 and 1 accepted (2026-12-14)

1. **Outcomes and actions.** Both kinds of breakdown are supported: an
   outcome decomposed whatever the action, and a breakdown that depends
   on the action. Outcomes have alternative actions, which the search
   of iteration 6 needs. Alternatives may be given at different levels
   of detail: the expected one in full, backups in summary, or
   alternatives only said to exist and defined if needed.
2. **What is stored.** The history alone.
3. **Logic.** Rudimentary logic exists for all domains and models, as
   in real life. The logic domain is for the more sophisticated
   capabilities: full predicate expressions, quantifiers, inference.
4. **Domains.** Trip and Website, both inside iteration 1.
5. **Notation.** Needed early, and used to define the automated
   functional tests. It will be extended over the iterations and in
   some cases reworked, which changes earlier tests. One thing to learn
   from the project is the patterns of incremental DSL design, and how
   to keep it monotone: an earlier text stays valid as the notation
   grows.

Iterations 0 and 1 of [domains/pex.md](domains/pex.md) are accepted.

## D11. Goals are few; outcomes may be named after their fact; advice is a level of feedback (2026-12-14)

1. **Goals.** Goals are limited to a minimal set of project-wide
   outcomes: in most cases one, not necessarily. A top-level outcome
   that is not a goal is a separate declaration, `outcome NAME`
   (finding F1).
2. **Naming.** `goal Maya has packed` followed by `done when: Maya has
   packed` is redundant. An outcome can simply be named after its fact,
   and that fact is then when it is done.
3. **Advice.** The maintainer asked whether the model can give
   guidance ("should") as opposed to normative errors ("must"). It now
   does: *Suggestions* are a fourth level of feedback, beside reading
   errors, problems and open items. A suggestion never makes a plan
   unsound and never changes the exit code. The first three: a `done
   when:` that only repeats the name; a top-level outcome nothing
   needs; a declared thing no fact mentions. *Implemented on the
   maintainer's question and open to their correction.*

Iteration 2 of P/Ex is accepted as outlined in [plan.md](plan.md).

## D12. Events and the history (2026-12-14)

The three recommendations of
[domains/pex.md §8](domains/pex.md#8-events-and-the-history-as-ruled)
are accepted.

1. **Where the history is kept.** In a file of its own beside the
   plan, which names the plan. The direction is the history alone:
   from iteration 4 a change to the plan is an event too, worked out
   by comparing the edited document with what the history says.
2. **An event that breaks the plan's rules.** If it can have happened
   (a way started before its needs held), it is recorded and reported
   as a problem. If it cannot have happened (a finish with no start, a
   way the plan does not have, time running backwards), the history is
   refused.
3. **What finishing a way establishes.** Its outcome's facts become
   *claimed*. Claimed facts count for what may start next, and are
   shown as claimed until validated (iteration 3).

Raised by the maintainer with this ruling and **not yet decided**: how
retries work and how a retriable failure is entered
([§9](domains/pex.md#9-retries-proposed)); how results that depend on
dates are recorded
([§10](domains/pex.md#10-dates-and-results-that-depend-on-them-proposed)).
Each has options and a recommendation. Until they are ruled, the build
does the least that takes no side it cannot leave: a failure ends an
attempt, and the way may be started again.

## D13. Retries, and dates and the results that depend on them (2026-12-14)

The recommendations of
[domains/pex.md §9](domains/pex.md#9-retries-as-ruled) and
[§10](domains/pex.md#10-dates-and-results-that-depend-on-them-as-ruled)
are accepted.

**Retries.**

1. A failed way may be tried again unless something says otherwise.
2. A failure that can be retried is entered as `failed`, and the retry
   as a later `started`. Attempts are counted, never written. A way is
   closed for good by a separate event, `ruled out "WAY"`, which may
   stand with no attempt.
3. A way may carry a limit, `tries: N`. A try beyond it is recorded
   and reported as a problem (D12); when the last try allowed fails,
   the way is ruled out.
4. A failed attempt keeps what its finished steps established.
5. `cancelled` and `failed` are two events. Only failures count
   against `tries:`.

**Dates.**

1. The date on an event is the date of the action, written by whoever
   records it. A second date, when it was recorded, is added when it
   is first needed.
2. No command reads the clock. "Now" is the date of the last event
   unless a date is given with `--as-of`, and the report says which.
3. A constraint's result is recorded according to what it depends on:
   nothing, where it can be worked out from the plan and the history;
   the input, as a dated observation, where it depends on the world at
   the time; the verdict, as an event with its author, where it is a
   judgement.

*An interpretation of mine, open to correction:* `--as-of DATE` with a
date before the last event answers for the state as it stood then, and
says how many later events it left out.

## D14. The reading of `--as-of`, and iteration 3 (2026-12-14)

1. `--as-of DATE` with a date before the last event answers for the
   state as it stood then, that day's events included. Approved.
2. P/Ex iteration 3 is approved as outlined in [plan.md](plan.md).

Built under that approval, with notation that is the maintainer's to
correct ([domains/pex.md §11](domains/pex.md#11-validation-as-built)):
`check: TEXT` under an outcome; the events `confirmed "OUTCOME"` and
`rejected "OUTCOME"`; the command `vivace story`. Three questions are
left open there.

## D15. Validation: the three questions (2026-12-14)

1. **Work may start on a claimed fact** that awaits its check. A plan,
   and any node of it, can be made *strict*, and then what needs a
   checked outcome waits for the verdict.
2. **Whoever finished the work may confirm it**, and it is remarked
   on. A setting can prevent it. For now this is a setting particular
   to P/Ex; how constraints are defined in general is a broader topic,
   and later they may be stated through the logic model.
3. **`check:` is text for now.** Anything a tool evaluates raises how
   forgery is prevented, which is for later.

The trial of validation waits for iteration 4.

Built, with notation open to correction: a line `rules:` at the top of
a plan or inside an outcome, holding `strict`, `independent`, `not
strict`, `not independent`. A rule on an outcome holds for everything
inside it. *An interpretation of mine:* under `independent`, the
person who finished the work cannot settle the check by observing its
facts either, since that would undo the rule.

## D16. A change to the plan names its new version (2026-12-14)

The history names each version of the plan (`changed the plan to
FILE`), and the tool works out what differs. Ultimately the way
changes are detected is to be pluggable: integration with git, with an
editing tool, or with a service.

Built to that: the model takes a *version reference* and something
that resolves it to a plan, and knows nothing of files. The one
resolver so far reads a file beside the history. The three choices
behind "in doubt" (domains/pex.md §12.1) stand as built unless
corrected.

## D17. A choice survives a change of plan; the exit code reports only what can be fixed

2026-12-14. Asked after the third trial (finding F17).

1. **A choice recorded with `chose` holds across a change of plan.**
   The chosen way stays expected under the new version unless that
   version removes the way or the history chooses again. Rejected:
   making `chose` a shorthand for a change to the plan, which gives the
   document sole ownership and makes every choice an edit.
2. **The exit code of `check` and `status` is 0 for a problem in the
   past that nothing can fix.** It stays in every report under its own
   heading. Exit 1 means there is something to fix.

The maintainer: "I agree with both recommendations".

## D18. The data model domain: sentences, the document first, domains by name

2026-12-14. On the outline [domains/metamodel.md](domains/metamodel.md).

1. Facts are sentences; a grouped shorthand may come later if wide
   things prove tedious.
2. Iteration 1 (the domain as a document) comes before values.
3. A plan names its domain; `NAME.domain` beside the plan is used if
   present, otherwise a shipped one.
4. Values in iteration 2: date, number, text, one of a list of words.
   Amounts with units wait.

The maintainer: "I agree with all four recommendations. How a plan
finds it's domain will need to be extensible, including configured
domain resolvers. By simple name works for now."

So the lookup is a list of resolvers (`resolvers` in
`lib/registry.ml`), each given the plan's folder and the name. Two
exist: beside the plan, and shipped. Configuration of resolvers is not
built.

## D19. Data model iteration 2 approved; sentences will need a model of language

2026-12-14.

1. Iteration 2 (values) is approved as outlined in
   [plan.md](plan.md).
2. Relations between things go in iteration 2; "every" waits for
   rules in iteration 3.
3. How a comparison is written when both sides are facts is to be
   proposed with candidates alongside iteration 2's notation.
4. On the cost of sentences in grammar (finding F19): "we'll need a
   natural language sentence model to address this, at some point."
   Not placed in any iteration; listed under "Later" in
   [domains/README.md](domains/README.md).

The maintainer: "All asks approved as recommended."

## D20. The notation of values

2026-12-14. On [domains/metamodel.md §8](domains/metamodel.md#8-iteration-2-the-notation-proposed).

1. A comparison is written with a named value: the domain names a
   fact's one value with `called:`, and a plan writes `NAME is known`
   or `NAME is after ...`, against a value or another name. Rejected:
   a bound in the fact's own slot, and having both.
2. `not so:` is optional for a fact with `at most one` of a value.
3. A relation is a fact with `at most one` of a thing's slot. Rules
   that follow relations wait for iteration 3.

The maintainer: "I agree with all three recommendations, go ahead".

## D21. P/Ex iteration 5 approved; observations do not yet say what they rest on

2026-12-14.

1. P/Ex iteration 5 (constraints) is approved as outlined in
   [plan.md](plan.md). Its notation is to be ruled on before building.
2. An observation does not say what it rested on. The question stays
   open under finding F21, to be looked at again once limits are
   built.

The maintainer: "I agree with both recommendations, go ahead".

## D22. The notation of limits and due dates

2026-12-14. On [domains/pex.md §13](domains/pex.md#13-limits-and-due-dates-the-notation-proposed).

1. A `must:` gates and keeps holding: no way beneath it starts until
   it holds, and the outcome is not done while it fails. Rejected: a
   limit that is only watched.
2. `should:` stands beside `must:`: wanted, reported, never blocking.
3. `due:` takes `N days before` and `N days after`, there only.
   General date arithmetic waits for the data model.
4. `rules: strict, independent` keep their notation; they and the
   limits share one machinery of scope.

The maintainer: "I agree with all four recommendations, go ahead."

## D23. Dates in the world, a soft deadline, and what comes next

2026-12-14. On the four questions of the fourth trial
([plan.md](plan.md), findings F23 and F24).

1. `due:` stays as built, judged on the date an outcome was recorded
   done. A deadline about a date in the world is said as a comparison,
   and date comparisons take `N days before` and `N days after`
   (`the notice day of the flat is on or before 28 days before the
   moving day`). Brought forward from data model iteration 3.
2. A soft deadline is written `should be done by: WHEN`. It is
   reported as wanted and is never a problem. The recommendation was
   `should be due:`; the maintainer chose the wording.
3. Work under way on an outcome that is stopped or done (F23) is fixed
   as the first item of the next P/Ex iteration, by reporting work in
   progress apart from where the outcome's facts stand.
4. Next is the software system model, first iteration.

The maintainer: "I agree with all four recommendations, except a soft
deadline should have the form "should be done by: WHEN"".

Noted, not ruled: the hard form is still `due:` while the soft one is
`should be done by:`. Whether the hard form should read `must be done
by:` is open.

## D24. The software system model: iteration 1 and its notation

2026-12-15. On [domains/system.md §7](domains/system.md#7-questions-for-the-maintainer).

1. A step is a sentence with one of two verbs, `asks` and `tells`.
   More may be added, such as `subscribes`.
2. Participants are listed under `users:`, `components:` and
   `external systems:`. The recommendation was `parts:` and
   `outside:`; the maintainer chose the engineering words.
3. Steps happen in the order written, for now.
4. The examples are three: the small service Stays, Vivace's own
   tool, and a second invented service. (Read from "Those three
   work"; the recommendation named the first two and the alternative
   the third.)
5. The mapping from plans to a system may be tried, and is not a
   priority of this iteration.

The maintainer: "1. The two words work - we may add more such as
"subscribes". 2. Let's go with `users`, `components` and `external
systems` 3. As written works for now 4. Those three work 5. No harm
in trying, but it's not a priority in this iteration."

Still open from D23: whether the hard deadline `due:` should read
`must be done by:`.

## D25. The system model: a domain behind it, no work alone, triggers, open places, more verbs

2026-12-15. On the five questions of the first system trial, with two
points the maintainer added.

**Added by the maintainer.**

- The system model is parametric: each system has a domain model, used
  to define the elements of the solution (its data model, the content
  of exchanges, pre- and post-conditions, invariants). "The domain
  model describes the domain independent of any solution, and should
  not be confused with the data model, which is a component of the
  system."
- Letting most elements be optional during development is a facet many
  models should have. It is to be defined apart from the system model,
  "say `Incremental Development`", as a transform applicable to any
  model: a strict mode for final models, and a development mode where
  some constraints are relaxed "and which can be "solved" to indicate
  what should be worked on next". Not a priority. If taken that far,
  what is left open may carry when, how and by whom it will be
  completed.

**Ruled.**

1. The second increment goes ahead as outlined.
2. A participant does nothing alone. "All activities are between
   participants." What a component does inside is an activity between
   its subcomponents. Basic components do one thing: a stateful
   component stores and retrieves data; a function component performs
   a pure function. Rejected: a `does:` line.
3. An activity may be set going by a timer or another event. Timers
   and event sources are components and are declared, because the
   model can describe distributed systems and must be clear where an
   event originates and what configuration it needs. A defined
   environment or platform may later supply such components without
   declaration. In development mode a description will do. Rejected: a
   `when:` line.
4. "Any field can have "unknown", or "to-be-decided", with an optional
   text description attached."
5. Low-level exchanges include function and service calls: "calls",
   "gets", "sets", "updates" are valid verbs. Rejected: deferring the
   distinction.

Also noted by the maintainer: an activity may be a long workflow, from
a sender through to a receiver; it need not be modelled so.

**As built, open to correction.** The forms `WHO gets from WHOM:` and
`WHO sets in WHOM:` (the ruling gave the verbs, not the prepositions);
`unknown`, `to be decided`, `to-be-decided` or `tbd`, with the note in
brackets or after a colon.

## D26. Choice, repeat and any order; the domain model third; terms

2026-12-15. On [domains/system.md §8](domains/system.md#8-increment-2-the-notation-proposed).

1. E2: `WHO chooses:` with named ways, `WHO repeats until WORDS:`,
   `in any order:`. Built.
2. E3: the domain model comes third, ahead of opening up components.
3. E1 (what follows an ending) is not ruled: the maintainer asked for
   more detail and examples.
4. E4 (a name) is answered by definitions, recorded in
   [terms.md](terms.md). In short: a *domain* is things and concepts
   in the world; what the project called a domain is a *metamodel*;
   what defines metamodels is the *modeling system* (formally a
   metametamodel), by default a typed graph of node types, edge types
   with named roles, and attribute types; the *data model domain* is
   narrower, for the types and data structures applications use, and
   is what a system's data components are defined in.

The maintainer: "2. & 3. I agree with your recommendations." The
definitions are quoted in terms.md. The maintainer added: "I wanted
these prototypes to stay on the concrete side of things."

## D27. How a step ends; edges, gaps and facets; the rename

2026-12-15.

**What follows an ending** (system.md §8, E1). "The goal is good
ergonomics for any use case, and activity choices aren't just for
failure handling."

1. For failure handling, every `when` block says whether the activity
   stops or continues (option D).
2. For plain choices and conditionals, every ending has its own block
   (option B); "the nesting is then a visual feature that aids
   comprehension".
3. A block may forward to another activity, so that exception handling
   can be defined apart; so may a nested clause.
4. To tell the two apart: `continue` is the default "if multiple
   `when`s are present (or if no `ends:` is present, not sure which)",
   and saying it is required "when only one is present". "We may
   change these defaults later."

**As built, open to correction.** Going on is the default only where
a step has two or more `when` blocks and no `ends:` line; otherwise
each block must say, and one that does not is listed as open. Both of
the maintainer's conditions are required together because with
"multiple `when`s" alone, a step with `ends: paid, declined, no
answer` and two failure blocks would go on to reserve an unpaid stay
in silence. Forwarding is written `goes to: ACTIVITY`, as the last
line of a `when` block or of a way of a choice, and ends this
activity there.

**The modeling system** (see [terms.md](terms.md)).

5. An edge can have any number of roles.
6. "Not yet known" is represented by each metamodel, preferably
   through a facet metamodel such as Incremental Development, not by
   placeholder nodes and not in the core metamodel.
7. The rule of which formalism is used for what is agreed, and the
   current "data model" is renamed.

## D28. The system model's third increment: the domain's terms

2026-12-15. On [domains/system.md §9](domains/system.md#9-increment-3-the-domain-model-proposed).

1. M1: the things of an activity are named by kind, then written
   "the stay"; two of a kind are told apart by a word.
2. M2: the formal part of a step is a `carries:` line beneath it.
3. M3: the first check is only that each fact achieved is carried to
   something that holds it, on every way through.

The maintainer: "I agree with all three recommendations, go ahead".

**Changed in building, open to correction.** The line that names an
activity's things is `concerns:`, not `about:` as proposed: `about:`
already holds an activity's note in words, and one word for both
would have read a slip as prose.

## D29. What an activity is, and where facts come from

2026-12-15. On the third question of the second system trial, and on
the examples put to explain it. "The goal is to model a system
ergonomically, but the way these facts are being declared and used
isn't intuitive or efficient."

1. "A user receiving a message is probably enough evidence that that
   message was delivered and the activity's purpose accomplished, we
   don't need a fact, a `holds`, a `carries`."
2. "A single interaction is almost never a good candidate to build an
   activity around. An activity has a goal that delivers value
   relevant to the systems overall purpose." The hold example is to
   run from a member searching, through registering the hold,
   renewals being blocked, the book returned, the hold triggering and
   the member notified, to the member borrowing or the hold lapsing.
3. "The majority of facts used in the system are defined by the
   domain model, with a minority being defined in the system (i.e. as
   part of the solution)." A rule of thumb: where it does not hold,
   the problem may be outweighed by the solution; where it does,
   activities and their pre- and post-conditions have less
   boilerplate.

**Built.** `holds:` beneath a user is a problem; a fact carried to a
user has reached them. `check` suggests that an activity of one step
is a step of a larger one. The reference says what makes an activity
and which facts to write. `examples/systems/library.system` is the
hold written as one activity.

**Not built.** Facts defined in the system itself (point 3 implies
them). Less repetition of a fact across `achieves:`, `carries:`,
`holds:` and a step's words: proposals are in the plan.

## D30. A fact is said once

2026-12-15. On the four proposals put after D29: "I agree with all
four proposals, go ahead."

1. A step's words are read as a fact when they are one; no `carries:`
   line is needed. `show` marks each step read so. `carries:` stays
   for when words and a fact are both wanted.
2. `holds:` takes a kind: `holds: copies` is every fact about copies.
   A single fact may still be named.
3. A system may have facts of its own: a `facts:` section at the top
   of a system document, in the fact notation.
4. A participant may be bound to a thing: a user role named in
   `concerns:` (`the member`, `the borrower (a member)`) is also a
   thing of the domain's kind.

**Built.** All four. Chosen in building and open to correction: the
mark is `[fact]`; a role whose name is not a kind says its kind in
brackets; a held kind is written in the plural; a step is read as
facts only if every part between its commas is one.

**Not built.** Any check that uses the binding of a role to a thing.
A suggestion when a system's own facts outnumber the domain's.

## D31. Open questions by name; using an activity; fact reasoning waits

2026-12-15. "Agreed on `to be decided:` and `does:`."

On `holds:` and "guaranteed": "in general seems far too simplistic to
be useful. Representing and reasoning about single facts rarely
delivers value for the kinds of systems modeled. This kind of
reasoning is usually reserved to datasets and types (e.g. a library
loan system holds `Collection<BookRecord>`) and more complex predicate
calculus - so perhaps it should wait until we build out data and
logic metamodels."

**Built.** `to be decided:` at the top of a system names open
questions; a name stands wherever `unknown` may, and `check` lists the
question once with the lines that wait on it. `does: ACTIVITY` among
the steps uses another activity and goes on.

**Paused.** Nothing more is built on `holds:` and the goal check. What
exists stays and is marked provisional. A `does:` counts what the used
activity says it achieves, so that the existing check gives no false
flag; that is all.

## D32. The data model domain comes next

2026-12-15. "I agree that the data model domain should come next."

With it, six notes on where the system model goes (activities as an
imperative language, capabilities, composition, modules, other words
for elements): "No need to implement these today, we should discuss
them and put them in the backlog." They are recorded in
[domains/system.md §10](domains/system.md#10-direction-for-discussion-2026-12-15)
and are not rulings.

## D33. Defaults of the activity model; running it; examples

2026-12-15. Answers to the four questions put with the direction
notes ([domains/system.md §10](domains/system.md#10-direction-for-discussion-2026-12-15)).

1. *A component's private activity written with its owner as the
   implicit actor?* "That will be common, but components may decompose
   into distributed subcomponents, and so the same considerations
   exist." A model delays details like distributed or local, async or
   sync, "so that the one model can be built and deployed into
   different environments without changing declared behavior." So
   distributed components, asynchronous exchanges and choreography are
   the defaults. "If an explicit container or orchestrator is needed,
   then it should be declared rather than assumed." Likewise two
   components in one container, or an exchange that must wait for
   another, are declared. An exchange uses the transport that suits
   the deployment: a method invocation where possible.
2. *Move the sentence-like forms to a programming look?* Agreed, but
   "we should make the syntax friendly rather than terse code.
   Comprehension is still the main goal - not typing efficiency. In
   some cases, sentence-like forms work best, we should compare and
   decide carefully."
3. *Do users declare capabilities?* Optional, as for components.
   "Capability" means something slightly different for users; it is
   useful in defining user roles, especially in an organization with
   many systems and a standard library of roles, workflows, data and
   domain types, and components.
4. *Is running an activity a goal?* Yes. "A critical capability of the
   model is to run functional tests using activity definitions." And
   "a key part of the model is the use of example activities and data,
   even potentially using specification-by-example", perhaps as
   scenario files that inform LLM agents and act as functional tests.

The message ended mid-sentence: "Note: the activity-as-function model
will end up a complete programming language, there". The rest is to
be asked for.

**Built.** Nothing. The data model proposal
([domains/data.md](domains/data.md)) takes running and examples into
its increments.

## D34. Other words for an element are subtypes

2026-12-15. On [domains/system.md §10.5](domains/system.md#105-other-words-for-the-same-element):
"alternate words must have differentiated definitions. I'd go as far
as saying such terms represent types within the model, e.g. `system`
is a subtype of `component` with additional rules."

**Built.** Nothing; in the backlog with the rest of §10. It asks of
the modeling system that node types can have subtypes that add rules.

## D35. The data model: words first, named relation to the domain, examples in both places and forms

2026-12-15. On the questions of [domains/data-record.md R7](domains/data-record.md#r7-asked-before-iteration-1-the-notation-the-tie-to-the-domain-references-where-examples-live-ruled-d35-d36).

1. *Surface.* "We need two distinct language forms, one for each. We
   should start with words and model the data specification language
   formally so their is no ambiguity, but at some point we'll need a
   more precise functional language to define types concisely. It's
   possible the two can be blended unambiguously, but that's a
   question we need to answer in the future. For now we'll go with (A)
   words."
2. *Relation to the domain metamodel.* "(a), just name the
   relationship. Deriving one model's representation from another
   model's is a transformation involving many choices. There won't
   ever be a single canonical mapping, but there may be one or more
   standard mappings we provide."
3. *References.* Not ruled: more detail and examples asked for, now
   in data-record.md R7.3.
4. *Where examples live.* "Example data can go in either place,
   locally or in separate modules."
5. *Form of examples.* Both. "I find most activity examples and many
   structured data examples to big to fit in a table, but if they're
   small enough, a table is the best for comprehension."

On the sentence cut off in D33: it was only "... there's no avoiding
it" (that the activity-as-function model ends up a complete
programming language).

**Built.** Nothing yet; iteration 1 waits on question 3.

## D36. References: the rule, `private copy of X`, and `immutable`

2026-12-15. On [domains/data-record.md R7.3](domains/data-record.md#73-references-in-detail).

"The ultimate choice must be put in the hands of the designer, and
they should be able to declare the desired behavior, no matter what.
The designer should also be able to declare if a value is mutable or
not. Immutable values avoid the silent change issue."

Such declarations must be "(a) formally accurate and unambiguous and
(b) primarily easy to comprehend in the context of the data model's
domain, secondarily in the domain of general data modeling." `by
reference` suits general data modelling and may be confused with "for
reference"; `mutable` and `immutable` have the same problem, though
less; `as it was` is weak: "as it was when?"

"I say we go with M, but change the form to `private copy of X`. As we
go forward we should review how well the exception form matches
different use cases in terms of comprehension. We should also add
`immutable` as a qualifier - `an immutable private copy of X` may seem
wordy, and won't always be required, but it's very clear, when clarity
is necessary."

Also: "designers make mistakes. The chief way to prevent errors such
as these is collaborative design and design reviews (by person or
LLM), where such questions are asked, and comprehensive functional
testing - including automatically generated full-coverage tests."

**Built.** Data model iteration 1 (`lib/data.ml`): the rule, `a
private copy of X`, `immutable` before any type. Chosen in building
and open to correction: `told apart by:` for a key; `, if any` for a
field that may be missing; `record of: KIND` for the relation to the
domain; `immutable` on a list means the whole list and inside it
means each one; a private copy holds every field of what it copies; a
private copy is not checked against the record it was copied from.

**Not built.** Any use of `immutable`: nothing changes a record until
increment 2. Examples in a file of their own (D35.4). A way to point
to a record that is not told apart, which "the designer's choice no
matter what" would allow and the rule does not.

## D37. Keys: `identified by:`, compound and secondary; `unique`

2026-12-15. On the questions from the first data model trial
([domains/data-record.md R8](domains/data-record.md#questions-from-the-trial)).

1. "Formally we'll likely need compound keys and secondary keys, so we
   need forms for each. Is `identified by:` better then `told apart
   by:`? `unique` works for individual fields, but `identified/told
   apart by: X,Y,...` should be used for compound keys. Multiple such
   lines indicate secondary keys."
2. A private copy of part of a record: "Writing their own record is
   the simplest."
3. Where a private copy came from: agreed (nothing checked; a pointer
   beside the copy when it matters).
4. A table beneath a field: agreed.

**Built.** `identified by:` replaces `told apart by:` (the old form is
refused with a message). Answering the question put: it is better. It
is the word both an SME and a data modeller use, it reads the same in
the view ("points to a copy, by its barcode"; "identified by
barcode"), and it is positive where "told apart" is a comparison.
Several `identified by:` lines; `FIELD: TYPE, unique`; every one is
checked to differ between the records of an example set. A table
beneath a field for a list of records held inside. The two patterns
of 2 and 3 are in the reference.

Chosen in building and open to correction: the first `identified by:`
line is the one a pointer is written with; a record with only
`unique` fields is not pointed to; a unique field that may be missing
is compared only where present.

## D38. Data model increment 2, as built on "Go ahead"

2026-12-15. "Go ahead with increment 2". No notation was ruled
beforehand; these were chosen in building and are open to correction.

- `repositories:` with `NAME: keeps RECORDS`. Every repository has
  the same five operations. A record is kept in one repository; one
  that is not identified is kept inside its holder.
- Questions: `RECORDS`, `RECORDS where CONDITION`, `how many ...`;
  named under `questions:`; asked with `vivace ask FILE SET QUESTION`.
- Conditions in words: `is`, `is not`, `is one of`, `is before/after`,
  `is on or before/after`, `is more than/less than/at least/at most`,
  `is missing/given`, `includes`, `is empty`; `and`, `or`, `not`,
  brackets; `'s` to go through a pointer or into a record held inside.
- An example set may begin `from:` another and then `add a`, `change
  the`, `remove the`, in order; a change is whole or not at all.
- `expect:` gives a question's answer in an example set; `refused:`
  gives changes that must be refused. Both are checked.
- Refused: changing an `immutable` field; changing what identifies a
  record; removing a record that is pointed to; a duplicate of what
  identifies; a pointer to nothing.

The operations are not yet a notation of their own: they exist as the
changes of an example set. Increment 3 is where a step of an activity
would name them.

## D39. A relationship may be declared two-way

2026-12-16. On the first question of the second data model trial
([domains/data-record.md R9](domains/data-record.md#r9-iteration-2-built-repositories-questions-changes-and-expectations-then-asked-the-other-way-along-a-pointer-removal-ruled-d39-d40)): "Yes,
we should allow relationships to be declared as two-way, which means
that any software that implements such a model has to guarantee
referential integrity."

**Built.** On the record pointed to: `bicycles: every bicycle whose
owner is this customer`. It is not written in examples; it follows
from the pointer and so cannot disagree with it. In questions it is a
list (`is empty`, `includes`). Referential integrity was already
checked in every example set (no pointer to nothing; no removal of a
record pointed to) and is now stated in the reference as a duty of
whatever implements the model.

Chosen in building and open to correction: the words `every RECORD
whose FIELD is this RECORD`; that the other way is declared on the
record pointed to and not on the pointer.

**Not built.** Asking about each of the records that point here
(`bicycles's make is Trek`). Questions 2 to 4 of that section are not
answered yet.

## D40. No synonyms yet; what removal does is declared

2026-12-16. On questions 2 to 4 of the second data model trial.

2 and 3. "Let's hold off on any synonyms and shorthand forms for
now." No second name for a record; no everyday variants of the
conditions.

4. "I agree, the behavior needs to be declarable."

**Built.** On the pointing field: nothing (the removal is refused),
`, removed with the RECORD`, or `, cleared when the RECORD is
removed`. Removal with a record follows on along every pointer that
says the same. `show` says what a removal did.

Chosen in building and open to correction: both phrases; that they
name the record pointed to and leave "this record" unsaid; that in a
list or set of pointers "cleared" takes that one out.

## D41. Lifecycle rules are not a single type's to state

2026-12-16. On the removal phrases of D40: "The wording could be
improved. The main thing is that referential integrity and lifecycle
or business rules are outside the scope of a single type, unless that
type is strictly defined in terms of another type. E.g. "when removing
a customer, also remove each of their owned bicycles" is a business
rule. Transferring a bicycle from the in-house bicycle repository to
the customer repository would implement the same behavior, but is
defined relative to the repositories and system as a whole."

"For weak entities we could annotate the `owner` relationship to
indicate whether the item can have no owner and/or ownership can be
transferred. For that I would have modifiers like `required` and
`immutable` or alternatively `optional` and `transferrable`. These
kinds of declarations fit into the whole domain of object model
relationship semantics. We could consider having different
relationship types that indicate composition, association, etc."

**Consequence.** `, removed with the RECORD` and `, cleared when the
RECORD is removed` (D40) put a business rule on a type. They stand in
the code until what replaces them is ruled; the proposal is in
[domains/data-record.md R10](domains/data-record.md#r10-relationships-held-inside-belongs-to-points-to-and-where-business-rules-go-ruled-d42).

**Built.** Nothing.

## D42. Belongs to; nothing of removal on a plain field

2026-12-16. On the five questions of
[domains/data-record.md R10.4](domains/data-record.md#r10-relationships-held-inside-belongs-to-points-to-and-where-business-rules-go-ruled-d42): "All
recommendations approved".

1. `, removed with the RECORD` and `, cleared when the RECORD is
   removed` are withdrawn (this amends D40). A field that uses one
   gets a message saying what to write.
2. Composition is written `owner: belongs to a customer`.
3. Removing a record removes what belongs to it, and what belongs to
   that. Any other removal of a record that is pointed to is refused.
4. No new modifier words. `, if any`: there may be none. `immutable`:
   never transferred. `immutable` is now written after the type, for
   every field (`lent on: date, immutable`), with `, if any` and
   `, unique`, in any order; before the type it is refused with the
   corrected line.
5. No further kinds of relationship until an example needs one.

**Built.** All five, in `lib/data.ml`, the examples, the reference
and `test/data.t`. A copy of the library now `belongs to` its title.

**Chosen in building, open to correction.** Inside a list `immutable`
still stands before the element (`a list of immutable private copies
of parts`), since after the type it speaks of the whole list. `show`
says "removed when that record is" on the field that belongs; the
owner's own description does not yet list what goes with it (F40).
No usability trial was run for this change.

## D43. Data model increment 3: what a component keeps and can do

2026-12-16. "Go ahead with increment 3". No notation was ruled
beforehand; as with D38, what follows was chosen in building and is
open to correction.

**Built.**

- `data: NAME` at the top of a system names a data model, found as a
  file ending in `.data` beside the system that calls itself that.
- `keeps: REPOSITORY, ...` beneath a component. One component keeps a
  repository; a repository nothing keeps is listed as still open.
- `can:` beneath any participant: operations, each a sentence with
  slots that are records (`lend {copy} to {member}`), and beneath it
  `about:`, `gives: TYPE`, `ends:`, `adds:`, `changes:`, `removes:`,
  `reads:`. What an operation touches must be in a repository its
  component keeps.
- A step addressed to a participant that has `can:` must be one of
  its sentences. Checked: the sentence, the kind of thing in each
  slot, the endings named, and the verb against what the operation
  does. `show` marks the step `[operation]` and lists a component's
  operations with the steps that use each.
- The examples are gathered: each system's domain, data model and
  system are now together in `examples/systems/`.

**Chosen in building, open to correction.**

1. An operation is written as the sentence a step will use, not as a
   name with a list of parameters. It follows the fact notation
   (D10) and D33 ("friendly rather than terse code").
2. The words `can:`, `keeps:`, `gives:`, `adds:`, `changes:`,
   `removes:`, `reads:`.
3. A participant with `can:` is closed: every step to it must be one
   of its operations. One without is not checked.
4. A slot takes a record; a thing of the activity fits it by the
   kind the record is a `record of:`. So typed slots need a domain.
5. `holds:` (facts, D28) and `keeps:` (repositories) now stand side
   by side beneath a component. `holds:` waits on D31.

**Not built.** Slots for plain values; what an operation needs
beforehand and makes true; the answer of a step used later; the
steps inside a component; a check that the data model and the system
name the same domain.

## D44. An operation says what it makes true; the notation of D43 stands

2026-12-16. On the three asks after the third system trial:

1. On saying one thing once (F43): "Agreed as recommended". An
   operation says what it makes true as facts of the domain, and
   `holds:` follows from `keeps:` where a record is a `record of:` a
   kind.
2. On what increment 4 needs first: "Can you give more details and
   examples for this?" Answered in
   [domains/data-record.md R12](domains/data-record.md#r12-increment-4-proposed-what-it-takes-to-run-an-activity-on-data-ruled-d45);
   not ruled.
3. On the notation of D43: "I accept the notation - it looks
   reasonable, and we can always change it later if we uncover
   issues with it."

**Built (1).** `makes true: FACT, FACT` beneath an operation, written
with the operation's slots. A step that names the operation carries
those facts of the things it names. A component holds what its
operations make true, and every fact about the kinds of the records
it keeps. The library example now has no `carries:` and no `holds:`.
This takes up the fact reasoning paused by D31, for this much only.

**Chosen in building, open to correction.** The words `makes true:`;
that it speaks of the ordinary ending only (what other endings make
true is question 3 of §12).

## D45. Increment 4: the answer of a step, plain values, bodies, order

2026-12-16. On the four questions of
[domains/data-record.md R12.5](domains/data-record.md#125-questions): "All
recommendations approved."

1. A step names what it is given with `gives: the NAME` beneath it.
2. Plain values may stand in slots, with `{NAME: TYPE}` for two of a
   type.
3. An operation's body is written in the data model's change lines
   and conditions now; a body as an inner activity comes later.
4. Order: the answer of a step; then bodies, with only the values the
   library example needs; then scenarios; plain values in slots when
   a scenario first needs one.

**Raised with it, not ruled.** Whether the natural-language style is
slowing the work, and whether to work out the model's semantics in a
simpler, less ambiguous definition language first and build the
natural-language form afterwards. The maintainer likes the direction
of the present style, plans a metamodel of grammar-to-model mappings
so that a DSL's forms are independent of the model, expects both a
natural-language and a terse scripting form, and is content to
continue as now if it is not slowing the work too much. The response
is in [plan.md](plan.md).

**Built.** Nothing yet.

## D46. The model apart from its reader; a plain form for the new parts

2026-12-16. On whether the natural-language style slows the work, the
position put was: keep the words already built; separate the model
from its reader first; write the new parts that carry most of the
semantics in a plain, unambiguous form, and give them words once the
semantics have settled. This reverses D35 (words first, a concise
form later) for operation bodies, values and scenarios only. "I agree
with your recommendations. Go ahead with increment 4."

**Built.**

- *The engine.* `Data.add`, `Data.change`, `Data.remove` and
  `Data.row_faults` keep and change records by the model's rules and
  read no text. Example sets remove records through it; scenarios
  run wholly on it. Not yet moved: an example set's own adding and
  changing, which still check values as they read them (debt H11).
- *The answer of a step* (D45.1): `gives: the NAME` beneath a step.
- *Bodies* (D45.3), in the plain form: `WAY when: VALUE SIGN VALUE`,
  and `does:` with `add`, `change`, `change every`, `remove`, `remove
  every`, `give`; values `{slot}`, `{slot}.field`, `today`, `+ N
  days`, `count(...)`.
- *Scenarios* (D33): `scenario NAME` in a system, with `of:`, `from:`,
  `today:`, `the THING: KEY`, `WHO chooses: WAY`, `expect:`; run by
  `check`, shown by `show FILE SCENARIO`. The library system has
  three.

**Chosen in building, open to correction.** Every word and sign of
the plain form; that conditions after `where` stay those of
questions; that a step in free words is passed over; that a
`repeats until` block is run once; `ends: done` and `stopped, WAY`.

**Not built.** Plain values in slots (D45.2 and D45.4: when a
scenario first needs one); a full separation of the two readers from
their checks.

## D47. One language for the plain form; numbered keys; lists held inside; plain values

2026-12-16. On the five proposals of
[domains/data-record.md R14](domains/data-record.md#r14-asked-after-the-fourth-trial-one-expression-language-new-keys-lists-inside-plain-values-ruled-d47):
"All recommendations approved, go ahead in the recommended order".

1. One expression language for the plain form: a condition is the
   same after `where`, in `WAY when:` and in a scenario; a field is
   reached one way.
2. A new key is declared on the record in the data model, not worked
   out in a body.
3. A record is added to a list held inside another with `add RECORD
   to {SLOT}.FIELD: ...`.
4. Plain values stand in slots (D45.2), with the scenario giving the
   values.
5. Bodies are checked against the data model with nothing run.

Order: 1 and 5 together, then 2, 3, 4.

**Built.** All five.

- `lib/expr.ml`: an expression is read once into a tree, checked
  against the data model (`Expr.check`, `Expr.fits`), and worked out
  against the records kept (`Expr.eval`). Guards, bodies and what a
  scenario expects all use it; `lib/run.ml` no longer reads values
  itself (debt H12 paid for the system side).
- `FIELD: text, numbered from J-1` on a field; `Data.add` gives the
  next number, in a body and in an example set.
- `add RECORD to {SLOT}.FIELD: ...`; `change {SLOT}: ...`, `remove
  {SLOT}`.
- `{NAME: TYPE}` and `{TYPE}` slots; a step fills one with the value
  or with `the NAME`; a scenario line `the NAME: VALUE`.
- The examples are `examples/systems/library.system`, converted, and
  `repairs.system` with `repairs.data`, new.

**Chosen in building, open to correction.**

- The words and signs: `.` for a field; `=`, `!=`, `<`, `<=`, `>`,
  `>=`; `is empty`, `is missing` and their `not`; `includes`;
  `exists(...)`, `count(...)`; `and`, `or`, `not`; `/` in a key.
  `is` no longer compares: `copy is {copy}` is refused with a message
  that says to write `=`.
- After `where`, a name that is a field of the record is the field;
  anything else is a value written out. A value with `and`, `or`,
  `is`, `not`, `where`, `includes`, a comma, a sign or a dot between
  letters in it must be quoted.
- Types are strict where they are known: a number worked out is not
  written to a text field (`job number = count(repair jobs) + 1` is
  refused; the fourth trial wrote it and got `6` among `J-1`...).
  Text and `one of` are one type to the check.
- `numbered from FIRST`: the next number is one more than the highest
  there is with the same words before it, and never less than FIRST;
  leading zeros are kept. A removed record's number can be given
  again if it was the highest.
- A scenario's expectation is a named question of the data model or
  an expression; the things of the activity are slots in it
  (`{member}`, `{repair job}`).
- What a body has wrong is reported once by `check`, not again by
  each scenario that runs into it.

**Not built.** The questions and example sets of a `.data` file are
still in words (`loans where returned on is missing and due is before
2026-12-20`) and read by their own code: two languages for conditions
remain across the two documents, one within each. Bringing questions
onto `Expr` waits on whether the words stay as a second form of the
same model (D46). A step's answer that is a list or a plain value;
text joined to text; changing one record held inside a list; a sum
across a list.
**After the fifth trial** (`usability/system-5`, F49 to F52), fixed
without a ruling, being faults and not notation: of two sentences a
step's words fit, the one with more words of its own is taken; `the
NAME: missing` gives no value; `count(...)` and `exists(...)` take a
list; a list of records held inside is shown; `includes` of such a
list is refused; no scenario is run while a condition or a body has a
problem. What it raised for a ruling is in
[domains/data-record.md R16](domains/data-record.md#r16-asked-after-the-fifth-trial-questions-on-the-same-model-a-facts-meaning-optional-slots-a-scenario-of-one-operation-ruled-d48).

## D48. The next increment approved; more than one reading is never taken in silence

2026-12-16. On the seven proposals of
[domains/data-record.md R16](domains/data-record.md#r16-asked-after-the-fifth-trial-questions-on-the-same-model-a-facts-meaning-optional-slots-a-scenario-of-one-operation-ruled-d48):
"All recommendations approved, in the recommended order." That is:
questions read onto the same tree, keeping their words as a second
written form (1); `makes true:` tied to `does:` by a fact defined as
a condition on the records (5); a slot that may be left unfilled (3)
and a scenario of one operation (4); a field of each of a list (2).
Undoing when an activity stops is recorded and not built (6); words
for `WAY when:` wait for 1 (7).

With it, a concern: "when you say 'of two sentences a step's words
fit', are we silently resolving ambiguous parses? We should analyze
all cases where a text could be interpreted multiple ways."

**The answer was yes.** The rule added after the fifth trial (the
sentence with more words of its own is taken) chose between two
readings and told the author nothing unless a later check happened
to fail. It was a decision of notation made as a fix, which the
working practice does not allow. The audit asked for is
[ambiguity.md](ambiguity.md).

**Built.**

- The audit: every place found where a reader takes one of several
  readings, each run, classed as reported, stated or silent.
- Faults under any policy, fixed: words in quotes in a step are
  never the sentence's own words; a record cannot stand where a
  plain value is taken; two records that share a name or a plural,
  and two files that call themselves one data model, are refused.
- *Interim, until the ruling below:* a step whose words fit more
  than one sentence is reported as a suggestion naming both; the
  choice itself is unchanged.
- Of proposal 1: the model and engine of a data model
  (`lib/data_model.ml`) now stand apart from its reader
  (`lib/data.ml`), with the expression tree between them; a
  question in words is read to that tree (`Data.to_expr`) and worked
  out by `Expr.eval`. One evaluator; every pinned output unchanged.
  A question's own checks (`Data.cond_faults`) stay with the words:
  they are about which word goes with which type (`before` of a
  date, `more than` of a number), and both are `<` on the tree. Not
  yet: `today` in a question, which needs an example set to say what
  day it is.

**Waiting on the maintainer:** the policy for more than one reading,
[ambiguity.md §5](ambiguity.md#5-what-is-asked-of-the-maintainer),
in five groups with a recommendation for each.

## D49. A text with more than one reading is refused, not resolved (2026-12-16)

**Asked:** the five groups of
[ambiguity.md §5](ambiguity.md#5-what-is-asked-of-the-maintainer).

**Ruled.** "1. A - agreed. 2. Let's go with C for now while we get
the metamodel formally defined and then compare the aesthetic and
ergonomic outcomes for B and C later. 3. Agreed. 4. A - agreed.
5. Agreed."

1. *Two things the author declared, that some text could mean
   both:* refused where they are declared, naming both.
2. *Something declared against free text:* refused whenever both
   readings are possible; quotes or a marker say which. Option B
   (take the declared reading and say so) is to be compared with
   this once the metamodel is formally defined.
3. *Where a value ends:* one rule. A value with a separator or a
   word of the language in it is in quotes, and nothing inside
   quotes is read. A slot that can be cut in more than one place
   without quotes is refused.
4. *Said twice:* a line that may stand once is a problem when it
   stands twice; a fact beside its denial is a problem. No "last
   wins".
5. *Kinds of value:* one rule per kind, shared by every reader.
   Names ignore capitals and spacing; a number is its value; a date
   must exist; whole days only.

**How "both are possible" (2) was read in building.** The other
reading has to be supported by something declared: the word is one
of the field's own `one of` values, or a field of the record; the
words are one word away from a fact of the domain, or part of a
line is a fact and part is not. An open text field declares no
values, so there a word of the language (`today`, `missing`) keeps
its stated meaning and quotes give the text. This reading is mine
and is open to correction.

**Built, in the system and data readers.**

- (1) Two sentences of one participant where a step that is one can
  be read as the other; two slots of one name in a sentence; two
  identified records where one name begins with the other; a
  question named twice, or named as a question is written. The rule
  "the sentence with more words of its own is taken" is withdrawn.
- (1, 3) A step that still reads as more than one sentence, or whose
  slots can be cut in more than one place, is a problem listing
  every reading.
- (2) A step to a participant with no `can:` whose words are one
  word from a fact, or part fact and part not: a problem. Step words
  wholly in quotes are only words. `is not X` where `not X` is one
  of the field's values; `= today`, `= not done` and the like where
  that is one of the field's values; a word after `where` that is
  both a field and a value of the field compared: problems. New
  with it: `this.FIELD` says the field of the record at hand
  outright.
- (3) In words, a value with a comma outside quotes is refused
  (`includes a, b`); a list of values is cut only at commas outside
  quotes.
- (4) `about:`, `data:`, `domain:`, `started by:`, `record of:`, and
  under a sentence or a step `does:`, `ends:`, `gives:`, are
  problems when written twice in one place. A fact and its denial
  under one `needs:` or `achieves:` is a problem. Lines that add to
  a list (`users:`, `needs:`, `carries:`, `holds:`, a second
  `identified by:`) may repeat as before.

**Not built yet.** The plan and fact readers (P1 to P44), with (5)
where it changes them, in the next P/Ex iteration with F23. One
tokenizer under every reader (a host-code debt). Named record slots
(`{NAME: RECORD}`), which would lift the refusal of two slots of one
record.

**D48, built since (2026-12-16).** 1: `today` in a question, and
`today: DATE` in an example set. 5: `facts:` in a data model, each
with `means: CONDITION`; what an operation `makes true:` is checked
against it after its body runs in a scenario. 4: `of operation:
SENTENCE` in a scenario. 2: a field of each of a list, `where` over
a list, `sum(...)`. The details chosen in building are listed in
[domains/data-record.md R17](domains/data-record.md#r17-increment-6-built-one-model-for-every-condition-what-a-fact-means-in-the-records)
and are open to correction. 3 waits on a question of notation
([R18](domains/data-record.md#r18-asked-how-a-step-leaves-out-an-optional-slot-ruled-d50)).

## D50. An optional part of a sentence, in square brackets (2026-12-16)

**Asked:** [domains/data-record.md R18](domains/data-record.md#r18-asked-how-a-step-leaves-out-an-optional-slot-ruled-d50):
what a step writes when a slot may be left unfilled. A: the sentence
always whole. B: the words around the slot optional with it.

**Ruled.** "Optional words B".

**Built.** `register {name: text} with {phone: text} [and email
{email: text}]`. A step is written with the part or without it;
without, the part's slots have no value. Chosen in building, and
open to correction:

- The brackets say the slot may be left out; its type is not also
  written `if any`.
- Where the part's words stand in a step, they are that part. A
  value that holds those words is written in quotes, as for any
  word of the sentence (D49, 3). This is the meaning of the
  brackets, stated in the reference; it is not a choice made between
  two declared things.
- Against every other sentence of the participant, both ways of
  writing the sentence are checked where declared, as D49 does.
- A slot that may be left out cannot be written to a field that is
  never missing: found with nothing run.
- A scenario of the operation leaves the slot's line out.
- One optional part to a sentence for now.

## D51. After the sixth trial (2026-12-16)

**Asked:** the proposals of
[domains/data-record.md R19](domains/data-record.md#r19-asked-after-the-sixth-trial-a-fact-wherever-a-condition-stands-list-answers-coverage-ruled-d51).

**Ruled.** "Approve as recommended": in the order 1 (a fact wherever
a condition stands), 2 (a list answer is compared in order, values
with a comma in quotes) with 6 (the trace shows values), 3 (coverage
of endings and of facts with no meaning, as open points), 4 (a
question in either written form). 5 (the answer of a step as the
user it creates) apart, as its own proposal. 7 is kept as evidence.

## D52. After the seventh trial (2026-12-16)

**Asked:** the proposals of
[domains/data-record.md R21](domains/data-record.md#r21-asked-after-the-seventh-trial-an-unmet-need-this-a-question-inside-a-question-ruled-d52).

**Ruled.** "Approve proposals": all eight as recommended, in the
order 1 with 5, then 3, 4, 2, with 6 to 8 alongside.

1. An unmet need refuses the activity: it does not start, nothing
   changes, and a scenario can expect that.
2. `needs:` may also hold a condition of the plain form on what the
   activity starts with. Not facts about things made on the way.
3. A fact about the record at hand, after `where`, as `this`.
4. A named question inside another, in the plain form only; `show`
   says which form each question was read in.
5. Where a fact under `achieves:` has a meaning, the records judge
   it and the carried-fact note is not given.
6. `when` blocks no scenario went into are open points; the untested
   list waits until every scenario is as expected.
7. A meaning that does not speak of a kind its fact speaks of is a
   problem; `show` lists facts with no meaning.
8. A line number only where a line is at fault; `show` of a scenario
   not as expected exits non-zero.

**Built**, all eight
([domains/data-record.md R22](domains/data-record.md#r22-increment-8-built-an-activity-refused-achieves-judged-on-the-records)).
Chosen in building and open to correction:

- The words for expecting a refusal are `ends: refused`, reusing
  `ends:`. The run ends `refused, since FACT is not so`.
- An unexpected refusal is the scenario's one problem; its other
  expectations are not then reported.
- A part of `needs:` is taken as plain form when it has `=`, `<`,
  `>` or `(`. It is read when the file is checked, and its slots
  only when a scenario runs.
- Under the hood the record at hand is the slot `{this RECORD}`,
  which also reaches an outer record from an inner `where`
  (`customers where exists(bicycles where this belongs to {this
  customer})`). That spelling works but is not offered as notation.
- A named question stands only at the start or straight after
  `count(` or `exists(`; one named above, not below.
- Where 5 applies, an activity no scenario runs has its goal neither
  flagged nor judged; it is listed under "Activities no scenario
  runs".

## D53. After the eighth trial (2026-12-17)

**Asked:** the proposals of
[domains/data-record.md R23](domains/data-record.md#r23-asked-after-the-eighth-trial-records-held-inside-how-a-step-ends-conditions-under-needs-ruled-d53).

**Ruled.** "Approve proposals": all as recommended, in the order 4
with 5 and 6, then 1, then 2.

1. A record held inside is made in a body in brackets: `address =
   (street = {street}, town = {town})`.
2. A scenario says how a step with nothing to run ends, by the
   step's words: `renew the loan of the copy ends: renewed`.
3. A `when` block no run can enter stays listed as untested.
   Nothing built.
4. A part of `needs:` or `achieves:` may be a condition in which
   facts stand.
5. `ends: refused, since FACT` says which need.
6. A name in such a condition is checked with nothing run.
7. A step's answer that is "if any": not now; to be taken with
   proposal 5 of §19 as one proposal on what a step gives.
8. Kept as evidence.

**Built:** 1, 2, 4, 5, 6
([domains/data-record.md R24](domains/data-record.md#r24-increment-9-built-conditions-under-needs-and-achieves-a-scenario-decides-how-a-step-ends)).
Chosen in building and open to correction:

- A part of `needs:` or `achieves:` is a condition when it has `or`,
  begins with `not`, or has `=`, `<`, `>` or `(`. A part with `and`
  alone is still read as one fact: the comma is the `and` there.
- A condition is judged on the records only. The carried-fact check
  (D31) is neither given nor refused for it.
- In brackets, one level only: a record held inside a record held
  inside is not yet made this way. Where the field holds no record,
  one part in brackets is still a condition (`kept = (status =
  done)`); the field's type decides, so there is one reading.
- The step is named by its words exactly as the activity has them.
  If the same words stand in two steps, the line speaks of both.
- A scenario may not say how a step ends where the operation has a
  body or a `WAY when:`; that is a problem, not an override.


**D49, built for the plan and fact readers (2026-12-17).** Cases P1
to P44 ([ambiguity.md §6](ambiguity.md)); pinned in
`test/ambiguity.t`. Chosen in building and open to correction:

- A name of an outcome is refused, unless in quotes, when it has a
  fact's own words with an undeclared thing where a thing stands,
  or has a comma and a part that reads as a fact. A wider measure
  (one word away from a fact) refused sound names and was dropped.
- `known:`, `must:`, `should:` and the lines of things may repeat
  and add up; every other line of a plan is said once.
- Text in quotes is compared exactly; names are not (rule 5 gives
  names only).
- `#` begins a comment only with a space or the line's end after
  it; `#word` in the middle of a line is refused. A check, a note
  and a way's name may stand whole in quotes.
- A domain's file is matched without regard to capitals. If two
  files beside a plan differ only in capitals, neither is chosen
  and the domain is not found.
- A domain's `facts:` and `values:` may repeat (a system appends
  its own facts); `domain:` and `about:` may not.
- A plural may not begin with `goal`, `plan`, `outcome`, `must`,
  `should`, `by` or `history`.
- Not changed: P13 (the form blamed is the nearest by slots that
  do not fit); P35 (a sound plan does not say which domain file
  was used).

**D23, item 3, built (2026-12-17).** Work under way that the
standing of its outcome does not show is listed apart from it, in
`status` ("Work under way that the standing does not show") and in
`next`: a way under way on an outcome that is done or stopped, and
a second way under way beside the one reported. It is not a
problem of `check` and does not change the exit code. Open to
correction: whether it should be a problem.

## D54. After the ninth trial (2026-12-17)

The eight points of [usability/pex-5/results.md](../usability/pex-5/results.md),
each as recommended. The maintainer: "Approve recommendations".

1. One name in two kinds is refused where declared, whatever the
   domain's sentences.
2. `check` of a plan reports a `must:` that would keep its own
   outcome from starting. Whether a limit that is unknown should
   block a start at all is a question for the next P/Ex iteration.
3. Every `#` line that is refused is reported in one run.
4. `status` shows an outcome's `check:` beneath it until it is done
   or waits to be checked. Where a comment may begin is not changed;
   it is weighed with the tokenizer.
5. That a name's need for quotes depends on the domain's facts is
   kept as evidence for the comparison of 2B and 2C (D49).
6. Text is compared as written. A remark says when a text the plan
   asks for and one recorded differ only in capitals.
7. A second way started on an outcome that has one under way draws
   a remark at the event; work under way that the standing does not
   show is a suggestion of `check` on a history.
8. "Every bed" and definitions are evidence for the logic side of
   the fact notation (D31); nothing built.

**Built:** 1, 2, 3, 4, 6, 7 (`test/ambiguity.t`). Chosen in
building and open to correction:

- Point 2 is a problem, not a suggestion, so a plan with such a
  limit is "not sound". It is reported when no outcome of the plan
  is done when the value is known, or the value is given only by
  `also gives:` of a way under the limited outcome. A limit never
  binds the outcome that finds its value out (D21), so a value
  found out by an outcome under the limited one is no deadlock; a
  first version of the check reported that case wrongly, against a
  pinned example, and was narrowed. Not covered: a finder that
  itself needs work the limit blocks.
- Point 3 holds for plans and histories; the other readers still
  report the first.
- Point 6 looks only at texts in quotes that fail to hold.

## D55. The data model domain stands apart from the software system model (2026-12-17)

The maintainer, on the rewritten `domains/data.md`: "you've defined
the data model domain as a subdomain of the software system domain.
That is reasonable, as there are no other applications of the data
model domain within the prototype project, but we should define it
as independent of the software system domain. It doesn't require
knowledge of how it is used, or of any SSM elements such as
components and activities. A data model is a set of related data
type definitions and other elements. A data model can include
operation definitions, although primitive operations such as
arithmetic and basic operations on collections and other structured
types should be assumed. Nothing about activities, steps,
scenarios, should be known by the data model metamodel."

Earlier, on the same document: its sections must say their purpose
and what they contribute to the definition of the domain; a
proposal must state its purpose and define its terms.

**Done.** [domains/data.md](domains/data.md) defines the data model
alone, by element. What a system does with a data model (what a
component keeps and offers, steps checked against operations,
needs and achieves judged on data, scenarios, and the proposal on
an operation's answer) is
[domains/system.md §11](domains/system.md#11-a-system-on-a-data-model).
The proposals and increments in the order they happened are
[domains/data-record.md](domains/data-record.md).

**Follows from it, and not built.** As built, an operation is
defined in a system document beneath a component, and the data
reader (`lib/data.ml`) reads `domain:` but nothing of a system;
`lib/system.ml` holds the operation definitions and `lib/run.ml`
runs them. By this ruling the definition is the data model's.
Where it is written is asked in
[domains/data.md §5](domains/data.md#5-where-operations-are-written)
(since ruled: D56). Recorded as host-code debt H14.

**As practice.** A domain's document defines the domain as it
stands, by element, each with what it contributes; the order of
events is kept in a record beside it. `domains/system.md` §1 to §10
and `domains/pex.md` are still in the order of events and are owed
the same treatment.

## D56. Operations are defined in the data model (2026-12-17)

**Asked** in [domains/data.md §5](domains/data.md#5-where-operations-are-written):
where operation definitions are written. Options: (A) in the data
model, a component listing the sentences it offers; (B) in either
place; (C) as built, beneath a component. A was recommended.

**Ruled** by the maintainer: "Yes, operations are defined as part of
a data model to maintain its consistency and correctness and provide
encapsulation. Operations that cannot be defined within a data model
(e.g. if they require multiple system components) are defined as
activities. Go ahead and make the move."

**Built.**

- A data document has `operations:`; each operation is written
  there as it was beneath `can:`. `vivace check FILE.data` reads
  every operation against the types; `vivace show FILE.data` lists
  them in full.
- A component's `can:` lists sentences only. A line of the data
  model that is at fault is reported from a system as "line N of the
  data model".
- The example systems (`library`, `repairs`) and the inline systems
  of `test/system.t` were moved over.
- Specified in [reference/data.md](reference/data.md#operations)
  and [reference/system.md](reference/system.md), "What a component
  keeps and can do".

**Chosen in building, open to correction.**

1. A sentence under `can:` is matched to the data model's without
   regard to capitals and spacing; otherwise word for word, slots
   and all.
2. A definition beneath `can:` is a problem, not read; so is a
   sentence the data model does not define, a sentence listed twice
   by one component, and a component's `can:` in a system that names
   no data model.
   What an external system or a user can be asked (`can:` beneath
   it, as the text service of trials 3 and 4) is not an operation of
   the system's data model, and is still written where it stands.
3. `makes true:` moved with the operation. It can name only facts
   of the domain the data model names, so a fact declared by a
   system's own `facts:` cannot stand there. The library example's
   fact "{member} has been reminded that {copy} is waiting" moved
   from `library.system` to `library.domain` for this.
4. Two operations whose sentences one text could fit both (D49) are
   refused where one component offers both, as before, and not in
   the data model on its own.
5. The files of trials 3 to 8 under `usability/` were moved over in
   place, so that the tests that run them still do. They are no
   longer the text the subjects wrote or were given: that text is in
   the history before this decision. In trial 8 the fact of point 3
   moved from the given and written systems to the given domain.
6. The four systems under `docs/ambiguity-inputs/system/` have no
   data model beside them and are left as they were written.

**Not built.**

- An example set that applies an operation and expects what
  follows: the test of one operation, in the data model (part of
  option A). It is still a scenario `of operation:` in a system.
- The data model's check of its operations is the system reader's,
  run on a stand-in system of one component that keeps every
  repository (H14, part paid): operations are still read by
  `lib/system.ml` and run by `lib/run.ml`.

## D57. An activity uses what its operations give back (2026-12-17)

**Asked** in domains/system.md §11.6 (as it then stood): one rule in
place of "only a single record that is always there", and four
choices of notation.

**Ruled** by the maintainer: "11.6 approved as recommended." That is:
the rule; (a) A, an answer given with one of the operation's endings
and usable inside that `when` block; (b) A, `the hold's member`; (c)
A, `gives: the newcomer (a member)`; (d) plain values now, lists
with "for each".

**Built:** (a), (b) and (d).
[domains/system.md §11.6](domains/system.md#116-an-activity-uses-what-its-operations-give-back)
says what each is; "Bring a copy back" and two scenarios of it are
in `examples/systems/library.system`; pinned in `test/system.t`.

**Not built:** (c). With the ruling the maintainer added that the
answer need not be "someone already taking part", and set a wider
direction (D58) that (c) is one case of. It is taken up in the
proposal that D58 asks for. Also not built: the rewriting of "Join
the library", which needs (c); a trial.

**Chosen in building, open to correction.**

1. An operation gives its answer with its ordinary ending only (the
   first of `ends:`), since only then is its body run. `gives: T
   when WAY` naming another ending is refused.
2. A new primitive of the plain form, `first(RECORDS where
   CONDITION, by FIELD)`: of the records found, the one with the
   least of the field. Nothing could pick one record of several
   before, and "is the title held" has to. With none found the
   operation is refused.
3. `the hold's member` is refused where the field may be missing.
4. A fact carried by a step is said in the step's words (`the copy
   is set aside for the hold's member`); the model does not yet know
   it is the member another step names otherwise.
5. `show` prints, beneath a step, what its name was given.
6. `a hold, if any` cannot be named by a step; the message says to
   give it with an ending.

## D58. A record of the data model may be an element of the system (2026-12-17)

**Direction set** by the maintainer, with the ruling of D57:

> "elements of a data model may represent elements of the system
> model, i.e. they are model entities. This is common with system
> elements that are instances of a type (e.g. users with a certain
> role). Note that the result of an activity step can be a model
> element that can then be used as a participant in the activity. I
> don't believe we've specified that behavior yet. Similarly, it is
> possible to define other system components as entities of entity
> types, e.g. a loan record, a phone (an external system). This way
> these entities may have their behavior defined by activities,
> rather than assumed and implemented via repositories and services
> (e.g. a staff member interrogates and updates the loan directly
> rather than updating the loan repository, a message is sent to a
> phone directly, rather than to a texting service)."
>
> "an entity might not be 'someone [or something] already taking
> part' - the entity might be created by the activity/step."
>
> "any system element could conceivably be represented by an entity,
> e.g. two versions of a service component, even two versions of an
> activity. The only requirement is that such entities share a
> common interface, which is used to interact with the specific
> instance. For activities that is the interface used by the `calls`
> step. This may require a little adjustment to some metamodel
> definitions."
>
> "There is no rule to decide when to use an entity and when to use
> a repository or service component - it's up to the system designer
> and whatever is more natural."

**Not yet specified or built.** The proposal that gives it a rule
and a notation is
[domains/system.md §12](domains/system.md#12-a-record-that-takes-part):
six choices, (a) to (f), each with options, costs and a
recommendation, and one question on what "the `calls` step" refers
to, since as built an activity is used by `does:` and `goes to:`
and `calls` is a verb between two participants.

## D59. A record that takes part: the six choices (2026-12-17)

**Asked** in domains/system.md §12 (as it then stood): the rule, and
(a) to (f).

**Ruled** by the maintainer:

- (a) "A is best, but we might provide a short hand for option C -
  e.g. "member*: ....", but this is not a priority."
- (b) "A works, but w need a form where multiple entities of the
  same type can be named - e.g. "member A messages member B ..." or
  just "A messages B" - we'd need a form to bind these names. The
  general form (e.g. "the hold's member") is preferable when
  unambiguous and not too verbose."
- (c) "Agreed - A now, B optionally later."
- (d) "Agreed - A".
- (e) "Yes, for most system components the interface is defined by
  the steps it participates in. We can declare abstract component
  types as system elements and use them as participants in
  activities, and mark concrete components as
  implementing/belonging to that type. Concrete components can
  belong to multiple abstract types, and different participant
  types can belong to the same abstract type (e.g. a user can
  perform a check that is usually automated, an internal component
  can perform a step sometimes performed by an external system)."
- (f) "Agreed A. Correction, yes I meant `does:` and `goes to:` not
  `calls:`. Also note: there should be two interface kinds - one for
  participants and one for activities - the two are not
  interchangeable."

**Built:** (a) A, (b) A, (c) A, (d) A, and part (c) of D57 (`gives:
the newcomer (a member)`).
[domains/system.md §12.4](domains/system.md#124-what-is-built)
says what each is. "Join the library" is added to the library
example, and "Bring a copy back" now tells `the hold's member`.
Pinned in `test/system.t`.

**Chosen in building, open to correction.**

1. The bare name of a sort (`member`) still means the one thing of
   that name the activity concerns; `the member` is that thing
   taking part.
2. (d) is applied to components only: a user or an external system
   that is each a record keeps nothing.
3. A step to one record with an operation must have that record in
   the slot of its type; an operation with no such slot is refused
   for such a step.
4. Naming the one a step is with changes what is checked and shown;
   a step in words still runs nothing.

**Not built, and proposed.**

- The `member*` shorthand: not a priority, by the ruling.
- A form to name several of one type. Names are bound today in
  `concerns:` (`a first member`), by `gives:`, or reached; whether a
  shorter form is wanted is asked in
  [§12.5](domains/system.md#125-open-a-shorter-name-for-one-of-several).
- Abstract types of participant, and the two kinds of interface:
  ruled in principle by (e) and (f); the notation is asked in
  [§12.6](domains/system.md#126-open-abstract-types-of-participant-and-the-two-kinds-of-interface).

## D60. Naming, abstract types of participant, and three points of the metamodel (2026-12-17)

**Ruled** by the maintainer on domains/system.md §12.5 and §12.6:

- "On naming: what is built is sufficient for now."
- "On abstract types of participant: A is where we should start."
  With two wrinkles noted and left: "`roles` is a term often used
  for categories of users, and what the `users` section defines
  today are essentially user roles. So the word "roles" could end
  up being ambiguous"; and "What is declared in `users` is a kind
  or type (i.e. a set of individuals), but what is defined in
  components and external systems are individuals, so `is` is
  semantically slightly different i each case. It can still work as
  stated, but there's a chance of some confusion or ambiguity down
  the line. We can wait to deal with it if it arises."

**Built:** `roles:` and `is:`
([domains/system.md §12.6](domains/system.md#126-abstract-types-of-participant));
pinned in `test/system.t`.

**Chosen in building, open to correction.**

1. Nothing is written beneath a role (§12.6 (b) A, as recommended;
   the ruling named only (a)).
2. A step to a role runs nothing in a scenario, so a scenario does
   not yet say which participant plays it ((c) is not built).
3. A fact carried to a role is not checked for who keeps it.
4. The title line counts roles only where there are some.

**Asked** by the maintainer: "How do we declare that a type in a
data model may be used as a participant, i.e. is a data entity, but
not a user, component or external system? Should we add an `entity`
declaration?" Answered with options in
[domains/system.md §13.1](domains/system.md#131-a-record-type-that-takes-part-and-is-none-of-the-three-sorts);
an `entities:` section of the system is recommended. Ruled and
built with D61.

**Stated** by the maintainer, as true of the metamodel:

- "A system model can have multiple data models - typically if
  different components need them." As built a system has one. What
  it takes is proposed in
  [domains/system.md §13.2](domains/system.md#132-a-system-on-several-data-models).
- "The rule that a data type can only have one repository is not
  accurate - different components could keep different repositories
  for the same data if needed." As built the data reader lets a
  record be listed under two repositories, but its records are held
  by type, so the two are one collection. What it takes is proposed
  in
  [domains/data.md §4.1](domains/data.md#41-several-repositories-of-one-type).
  The reference's sentence "Every record that is identified is kept
  in one" is corrected to "in at least one".



## D61. An `entities:` section (2026-12-17)

**Ruled** by the maintainer on domains/system.md §13.1: "Build
entities section". That is option A, as recommended: a fourth
section of the system in which each line names a record type of the
data model that takes part and is not a user, a component or an
external system.

**Built:**
[domains/system.md §12.7](domains/system.md#127-an-entity-a-record-type-that-takes-part-and-is-none-of-the-three-sorts);
specified in reference/system.md, "A record that takes part";
pinned in `test/system.t`.

- The name is the record's own; `(each ...)` is refused there.
- An entity keeps the repository its records are in; `keeps:`
  beneath it is refused.
- Beneath `can:` stand sentences of the data model's operations.
- Without `data: NAME` an entity is refused.

**Chosen in building, open to correction.**

1. A system with entities and no components is not reported as
   lacking components.
2. An entity may belong to a role.
3. Where two participants are each one record type, a step with
   `the job` is refused as having two readings (D49). Until now it
   was read as the first declared, silently: a fault of D59 as
   built, found here. Whether two such participants should be
   allowed, and how told apart, is not decided.
4. No example in `examples/` uses the section; the test is a small
   system of one entity.

**Still asked:** a system on several data models
(domains/system.md §13.2) and several repositories of one type
(domains/data.md §4.1).

## D62. Several data models; what a repository is (2026-12-18)

**Ruled** by the maintainer on domains/system.md §13.2:

- (a) "I prefer B, to support encapsulation and modularity." The
  data model is named beneath each component.
- (b) "No - agreed. Activities and steps can translate from values
  in one model to values in another, all the way to full graph
  transforms, but there are no pre-defined inherent relationships."
- (c) "Scenarios need to reference multiple data models if
  necessary. I don't understand the options you provide, can you
  give examples?" Asked again with examples in §13.2 (c).
- (d) "as described in (b), activities and steps can hold values
  from different models, compare them and translate between them,
  but only simple values."

**Stated** by the maintainer on domains/data.md §4.1: "With multiple
repositories of a single type, we may be getting confused over
terminology and approach. 'Repository' refers to any component that
stores a set of values of a given type, e.g. a system of record for
a specific data set, a secondary store/cache/denormalized store, or
a dataset stored for a single activity or transaction. Nothing ties
a data type to a repository, although entities will maintain
references to any repository they need to keep updated. Any
operation that retrieves, queries or updates a data set will happen
as an activity or step that interacts with the specific repository -
so naming the repository is not necessary."

**Follows:** `repositories:` is to leave the data model (D38 put it
there); the options of data.md §4.1 are withdrawn; D61's rule that
an entity keeps the repository its records are in is to change.
What is understood, what it changes and four points asked are in
[domains/system.md §13.3](domains/system.md#133-a-repository-is-a-component-not-part-of-a-data-model).

**Nothing is built.** Asked: §13.2 (c), and §13.3 (a) to (d).

## D63. A repository is a component; what a scenario starts from (2026-12-18)

**Ruled** by the maintainer: "Approve recommendations", on the five
put with D62:

- domains/system.md §13.2 (c): A. A scenario says what each
  component begins with; a start named once for the system waits.
- §13.3 (a): A. One component may store several types.
- §13.3 (b): A. A field that points to a record is followed only
  among what one component stores.
- §13.3 (c): A. An entity is its own record; where a repository
  also holds it, the activity says so in a step.
- §13.3 (d): §13.3 and §13.2 built together.

Confirmed with them, by the same approval: the reading of D62 (d),
that an activity may hold records of several models and only plain
values pass from one model's operation to another's.

**Built:** §13.3 whole and §13.2 (c);
[domains/system.md §13.3](domains/system.md#133-a-repository-is-a-component-not-part-of-a-data-model).
`repositories:` is refused in a data model; `keeps:` names record
types; each component's records are its own; an operation is held
to what its component stores; `from:` may say what each component
begins with; `in COMPONENT:` beneath `expect:`. Pinned in
`test/system.t` and `test/data.t`. Every example and trial record
was moved to the new form.

**Not built:** §13.2 (a), `data: NAME` beneath a component, and with
it (b) and (d). This departs from (d) above: the two were to be
built together. What is left is said in §13.2.

**Chosen in building, open to correction:** six points, listed in
§13.3. Two need the maintainer's eye:

1. `in COMPONENT:` beneath `expect:` is notation nobody ruled on.
2. The library example was restructured to fit §13.3 (b): the
   `membership` component is gone and `lend` takes an address as
   two values. Finding F64 argues the rule may be too strict where
   a step only names the record a field points to.

**Changed outside what was asked:** D61's rule that an entity keeps
the repository its records are in now reads: an entity is its own
record and stores no other. The trial records under `usability/`
were edited in place, as with D56; `usability/system-8/written`
also had `lend` changed as the example's was.

## D64. A repository defined in a data model (2026-12-18)

**Stated** by the maintainer, while §13.2 (a) was being built: "One
reason we may want to include `repository` in the data model domain
is to define operations that are specific to a data model or that
maintain data model integrity. A system model repository component
could then declare it implements that repository."

**Answered** with a proposal and four points to rule in
[domains/system.md §13.4](domains/system.md#134-a-repository-defined-in-a-data-model-implemented-by-a-component).
Nothing is built. §13.2 (a), a data model named for a component, is
held until this is ruled: `implements:` would be where it is named.

## D65. Repository definitions and `implements:` (2026-12-18)

**Ruled** by the maintainer: "Approve recommendations", on the four
points of domains/system.md §13.4: (a) the word is `implements:`;
(b) `keeps:` and `can:` beneath a component stay; (c) an operation
may stand outside every definition, and one inside is held to what
its definition stores; (d) a component may implement several
definitions and several components one.

**Built:** `repositories:` in a data model, each with `stores:` and
`operations:`; `implements:` beneath a component; the data model's
own check holds an operation to what its repository stores. The
library's loans register is a definition. Specified in
reference/data.md, "Repositories", and reference/system.md.

**Chosen in building, open to correction:** four points, listed in
§13.4.

**This changes D63:** `repositories:` in a data model is no longer
refused; it has the new meaning. The older form (`NAME: keeps
RECORDS`) is refused with the new one shown.

## D66. A data model named beneath a component: built (2026-12-18)

Ruled as D62 (a) B, (b), (d); held for D64, which D65 settled
without changing where the model is named. **Built:**
`data: NAME` beneath a component;
[domains/system.md §13.2](domains/system.md#132-a-system-on-several-data-models).
Pinned in `test/system.t` on a workshop whose stockroom has a data
model of its own.

**Chosen in building, open to correction:** five points, listed in
§13.2. The two that are choices of meaning: the top-level `data:`
stays as the default, and a thing crosses from one model to another
by its kind and what identifies it.

**Not built:** `implements: NAME of MODEL`, floated in D64. One
way to name a component's model is enough until another is wanted.


## D67. Persistence and relationships: what a participant knows (2026-12-30)

**Asked** by the maintainer for "a firm position on how we reason
about persistence and relationships", so that "designers and users
… reason about a system's behavior the same way they would with any
other conventional system."

**Ruled**, over two exchanges:

1. *Every expression is an object.* "To reduce ambiguity we should
   treat all expressions as object expressions (possibly partially
   resolved) … An expression with an unresolved field that
   references a foreign object should not contain the key, but
   should contain an incomplete object, with that object's key
   field(s) populated, but all undefined subfields raising an error
   when accessed." Also: "objects may have only some fields resolved
   by a step's results, so remain partially resolved."
2. *Knowledge is per participant.* "The activity model requires
   knowledge per participant. Knowledge must be explicitly shared
   via steps." What a participant knows is the basis of the rest.
3. *Integrity is per store.* "We assume data integrity for
   individual repository components, but not for the system as a
   whole. This is where guarantees or other behaviors must be
   defined … We need to support correctness checking during analysis
   wherever possible … and identify cases where correctness cannot
   be checked."
4. *The step rule* (naming the record a field points to needs only
   the reference): "Agreed".
5. *What an answer is*: a copy. What it includes: "only as much as
   is needed for any subsequent expressions … If analysis can tell
   exactly what fields and related objects will be read to what
   depth, then a fetch step can leave that detail implicit."
   Keeping a copy up to date is done "explicitly early in an
   activity (or in a separate polling activity), implicitly (i.e.
   optimistically) when a write may fail due to a version check, or
   not at all", or by updates published to subscribers.
6. *A reference to something removed in another store*: handled
   the same three ways.
7. *`expect:`*: "the observer is a participant like any other. It
   only exists when tests are being run." Backdoor access for it is
   "not a priority".
8. *Two copies that disagree*: the system of record has priority,
   "but in other cases there may be different resolutions"; copies
   in two stores "likely need a version key". Held with
   denormalization: "we can hold off on denormalization for now."
9. *A value declared a record* (and not an object): "not a
   priority".

**Built:** `check` works out what each participant knows at each
step, and a step that names what its beginner was never given is a
problem; the record a field points to may always be named, and its
own fields are read only where its record is had; an answer is read
as it was when given; what a scenario expects is asked of one
component's records, part by part; `show FILE COMPONENT` lists the
fields that point to what the component does not store. The library
has its `membership` component again. Written in
[domains/system.md §14](domains/system.md#14-persistence-and-relationships-what-a-participant-knows).

**Chosen in building, open to correction:** seven points, listed in
§14.4. The one of most weight: who knows the things an activity
concerns at its start.

**Not built:** what a step passes beyond what identifies a record
(an operation that reads a field of a record its component does not
store, supplied by the step); a partial object completed by another
object of the same identity that the participant was given;
guarantees, a system of record, version keys (held, point 8); a
list of what cannot be checked. Five open points are in §14.6.

**This changes D63:** its third point (a pointer is followed only
among what one component stores) now reads: a pointer may always be
named; its target's fields are read where the target's record is
had, from an answer, from one's own store, or passed in a step.

**Changed outside what was asked:** examples and trial records were
edited where the new checks found a fault; each is listed in §14.5.
`usability/system-2` was left as it was written and now has two
problems.

## D68. At the start, only the starter knows what an activity concerns (2026-12-30)

**Asked** in building D67: who knows the things of `concerns:` when
an activity starts. As first built, whoever starts it and every
user; that let a known fault through (desk staff setting a copy
aside for a member nobody had told them of).

**Ruled** by the maintainer: "Starter only".

**Built:** whoever starts the activity knows the things it
concerns; a participant that is a thing knows itself; any other
knows a thing only once a step passes it, or where `concerns:` says
it has it at the start: `a copy (with the borrower)`. The library's
first activity now reaches the waiting member through the hold, as
its second did.

**Chosen in building, open to correction:**

1. The words: `(with WHO)` after a thing in `concerns:`, and `and`
   between several (`with borrower and desk staff`). It names who
   has the thing in place of the starter, so the starter is written
   too where it also has it.
2. A plain value the scenario supplies (`the street`) is brought by
   whoever names it first, and passed from there like anything
   else. `concerns:` lists things, and has no place to say who
   brings a value.
3. `(with WHO)` may follow a participant that is a thing (`the
   member (with desk staff)`): the desk staff know who the member
   is.
4. While an activity does not say who starts it, every user is
   taken to know its things.

**Changed outside what was asked:** the trial records under
`usability/` (systems 3 to 8) were given `(with ...)` for each user
the earlier rule let name a thing. That keeps what each trial wrote
meaning what it meant; it does not say the trial's model is right.
The examples were corrected instead
([domains/system.md §14.5](domains/system.md#145-what-the-new-checks-found)).

