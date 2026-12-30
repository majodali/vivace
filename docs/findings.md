# Findings

What the prototype has learned. This register is the project's main
product beside the working code.

A finding is recorded when a domain, a test or a trial shows something
about Vivace's design that was not known before: a concept that was
needed, one that was not, a notation that read badly, a semantic rule
that two domains disagree on.

Each entry has:

- **What was found**, in one or two sentences.
- **Evidence**: the example, test or trial that shows it.
- **Consequence for Vivace**: what changes in the design here.
- **Consequence for Allegro**: the requirement or the challenge it puts
  to the platform, naming the Allegro decision by its title where one
  bears on it. "None" when there is none.
- **Status**: open, acted on (with the commit), or set aside (with the
  reason).

Entries are numbered F1, F2, … and are never renumbered.

## Host-code debts

Charter principle 2: where host code does what a model could, it is
listed here until a model replaces it.

| # | Host code | What a model would have to say to replace it |
|---|---|---|
| H1 | *Paid 2026-12-14.* Each domain was an OCaml type with its phrases, constructors and destructors. A domain is now a document (`domains/*.domain`, read by `lib/model.ml`) | The document says the kinds, each form of fact with its slots, and the phrases that state and deny it. It cannot yet say values, how many, or what follows from what |
| H2 | A plan's notation is read by hand-written code that knows each key and where it may appear, and repeats that knowledge in its error messages (`lib/pex.ml`, `read`) | The elements of the plan model, which may sit inside which, and the key that writes each |
| H4 | Where an outcome stands and what each event does are OCaml functions (`lib/pex.ml`, `standing` and `replay`), and the words for each state are strings beside them | The states an element can be in, what moves it between them, and what each kind of event changes |
| H5 | The rules `strict` and `independent` are keywords whose meaning, scope and messages are OCaml (`lib/pex.ml`, `rules_in_force`, `awaits_check`, `own_work`) | A constraint: what it applies to, what it forbids, how strongly, and what is said when it is broken |
| H6 | What differs between two versions of a plan is worked out by an OCaml function that knows each element and property, with a sentence for each (`lib/pex.ml`, `differences`) | Nothing more than the model itself: its elements, what identifies one, and its properties. A comparison should follow from those |
| H7 | The comparisons a value takes, their words, how each kind of value is written and read, and the sentences made for a named value are OCaml (`lib/model.ml`, `comparisons`, `scan_*`, `domain`). "At most one" is the only rule a domain can state, and it is a keyword | A kind of value as a model element with its order and its written form; a rule as a statement over facts, of which "at most one" is an instance; a derived fact as a definition |
| H3 | Every check is an OCaml function over the plan, and its message is a format string beside it (`lib/pex.ml`, `check`) | A check as a statement over the model's elements, with the explanation given when it fails |
| H11 | Partly paid (D48): `lib/data_model.ml` holds the data model and its engine with no reader in it. Still: `lib/data.ml` and `lib/system.ml` read, check and give meaning in one pass. The engine (`Data.add`, `change`, `remove`, `row_faults`) and the scenario runner (`lib/run.ml`) work on the model alone, but an example set still checks values as it reads them, and a system's checks are inside its reader | The model as data apart from any notation, with its rules stated on it; each notation a mapping to it (the grammar-to-model metamodel the maintainer plans) |
| H12 | Partly paid (D47): expressions are a tree with a check and an evaluator (`lib/expr.ml`), read by a hand-written parser. Statements are still read by hand in `lib/run.ml`, and the questions of a `.data` file have their own conditions and their own reader (`Data.parse_cond`, `Data.holds`) | One model of expressions and statements, shared by questions, bodies, scenarios and the logic side of the fact notation; each written form a mapping to it |
| H13 | Each reader cuts its own text: what a value is, what quotes do and where a list is cut are written separately in `lib/system.ml`, `lib/data.ml`, `lib/expr.ml` and the plan and fact readers, and D49 made them agree case by case, by hand. What "one word away from a fact" means (`Domain.Tools.near`) is a measure in host code | A declared grammar with one tokenizer under it, which can be checked once for two rules that match one text |
| H14 | Operations are written in the data model (D56), but still read by the system reader (`lib/system.ml`) and run by `lib/run.ml` from a scenario of a system. The data model's own check of them (`operation_problems` in `lib/registry.ml`) builds a stand-in system of one component and keeps what is said of the data model's lines | Operations read and run by the data model's own code; an example set that applies one |
| H15 | What a component's operation may read is found by a list the expression checker writes to as it goes (`Expr.read_log`), and a pointer to a record stored elsewhere is let pass by a setting the runner flips while an operation runs (`Data_model.stored`). Both are state outside the model, set and unset by hand | "What this expression reads" as a result of checking it; "what is stored here" as part of the records a body is run on |
| H16 | Which data model reads a line is a setting the system reader swaps as it goes (`store`, by participant and by step), and the runner is handed each component's model through a list set beside it (`Run.models`). The step's component is found from its words before the step is read | Each participant holding its own model, and a step read against the model of the one it is with |
| H17 | Who knows what (D67) is worked out by a pass in the system reader that finds things in a step's free words by matching their names as text, and keeps each participant's knowledge as a list of names. In a scenario, an answer's copy is the whole of the giver's records as they were, kept beside the thing's name; what the copy holds is not worked out | Each step holding the objects it passes, as the model's own values, and an answer holding the fields later steps read |

### H8. Reading and reporting, three times over

Each model reads its document, resolves names and reports problems,
open items and suggestions in its own OCaml (`lib/pex.ml`,
`lib/model.ml`, `lib/system.ml`). Stands in for a model of documents
and of findings about them (F28).

### H9. A gap is a placeholder in the system model's code

`lib/system.ml` keeps an undecided participant as a stand-in name and
an undecided field as its own text, and finds them again by looking.
The maintainer prefers gaps described in a facet metamodel, apart
from the core model (D27, F29). Stands in for that facet.

### H10. A system's own facts are text appended to its domain's document

`Registry.model ?extra` joins the system's `facts:` block to the
domain's text and reads the whole. A model of one metamodel extending
another (the modeling system's business) would replace it. Messages
about a fault in the system's own facts give the system's line 2, not
the line of the fact.

## Entries

### F1. A plan needs supporting outcomes that are not goals

*Found.* Both write subjects put every outcome at the top as a `goal`;
one plan reported "13 goals". The notation has no place for an outcome
that supports the goals and is not part of any one of them, so the word
"goal" stops meaning what the plan exists for.
*Evidence.* `usability/pex-1/results.md`, both write trials; the
reference's own example does the same with "Hosting exists".
*Consequence for Vivace.* Proposed: allow `outcome NAME` at the top of
a plan, and keep `goal` for what the plan exists for. Old plans stay
valid. A check could then report a top-level outcome that no goal
depends on.
*Consequence for Allegro.* None.
*Status.* Acted on (D11): `outcome NAME` at the top; goals kept few.

### F2. Readers ask questions the model can answer and the tool cannot

*Found.* The read subject answered seven questions by tracing facts by
hand, and named four it wanted from the tool: an order of work, what
can start now, what an outcome waits on, and what is held up if a fact
never comes true. The file's order suggests a work order that the
model does not have.
*Evidence.* The read trial, friction list.
*Consequence for Vivace.* A model needs queries as well as checks, and
they are as much part of its usability as its notation. For P/Ex,
`next` is already in iteration 2; `order`, `why` and `blocked by` join
it.
*Consequence for Allegro.* Bears on "A tool reads a phase's result and
adds no analysis of its own": the result of checking must hold the
derived relations (what waits on what), not only verdicts.
*Status.* Acted on in iteration 2: `next`, `order`, `waits` and
`holds`. Still unanswered by a command: what follows if a way proves
unsuitable (iteration 4), and what a person's absence holds up (F3).

### F3. Who does the work has no place in the model

*Found.* People are declared as things, but who carries out a way is
only in the way's name. "Rosa falls ill" could be answered for her
reviews (facts) and not for the work named after her.
*Evidence.* The read trial, question 6.
*Consequence for Vivace.* The performer of a way is an element of
P/Ex, not of each domain. It is in the vision (§3) and in no iteration
yet.
*Consequence for Allegro.* None.
*Status.* Open; to place in an iteration.

### F4. A precondition that holds for everything has no form

*Found.* "Nothing can be fixed until both have leave" had to be
repeated on each way, and one subject missed one. A way's needs cover
its steps, which helps only where the work is under one way.
*Evidence.* Both write trials.
*Consequence for Vivace.* Candidates: needs on an outcome with parts,
holding for all its parts; or a plan-level `needs:`. Related to the
constraints of iteration 5.
*Consequence for Allegro.* None.
*Status.* Open.

### F5. A domain's facts carry meaning that only their wording conveys

*Found.* Both write subjects had to guess whether "is booked" meant the
seat reserved or the whole purchase. The domain lists phrases and says
nothing of what each means or how they relate.
*Evidence.* Both write trials.
*Consequence for Vivace.* A fact form needs a description, shown by
`vivace domain`. Beyond that, relations between facts ("paid for"
implies "booked") are domain rules, which the rudimentary logic of D10
should be able to state.
*Consequence for Allegro.* Supports "A system is described in the
language of its domain, and that language grows with the
understanding".
*Status.* Descriptions are built (the `about` of a fact form). Relations
between facts are open.

### F6. The same phrase template works in two domains with no shared code about either

*Found.* P/Ex has no branch on the domain. A domain supplies kinds and
forms of fact; reading, printing, near-miss messages and the checks
are written once.
*Evidence.* `lib/pex.ml` and `lib/domain.ml` name neither domain;
`test/trip.t` and `test/website.t` run the same checks.
*Consequence for Vivace.* The interface between a parametric model and
its parameter is small at this stage: things, facts, and three-valued
truth. Debt H1 is its data.
*Consequence for Allegro.* A model parametric over another model is a
mapping kind the inventory does not list among its candidates ("one
model's values typed by another's" is the nearest).
*Status.* Recorded.

### F7. Messages that state the fix were enough to repair a plan unread

*Found.* Both repair subjects fixed every fault in one edit from the
messages alone and never opened the reference. Where a message gave no
fix (the cycle, an undeclared thing), the subject said so.
*Evidence.* Both repair trials.
*Consequence for Vivace.* Charter principle 7 holds up: a failure
message should say what would repair it. The notation's keys are
learnt from messages that list what may be written at that place.
*Consequence for Allegro.* Agrees with the planning loop's own
finding, that the loops converged from the refusal text alone.
*Status.* Acted on (the messages were completed in this commit).

### F8. Deriving state from facts made retries and corrections cost nothing

*Found.* An outcome is done when its facts hold, not when a way is
marked finished. Three behaviours then needed no code of their own: a
fact observed to be true finishes an outcome nobody worked on; a later
observation corrects an earlier claim; a second attempt at a way
repeats only the steps whose facts do not hold.
*Evidence.* `test/history.t`, the cases "What is observed is true from
then on" and "He tries again"; no branch in `lib/pex.ml` for any of
the three.
*Consequence for Vivace.* Keep bookkeeping about ways (attempts, who,
when) apart from truth about the world (facts), and derive the first
kind of state from the second wherever possible.
*Consequence for Allegro.* Supports "A change to a model is a mapping
from the old one" read as: the stored thing is the changes, and every
standing is a question asked of them.
*Status.* Recorded.

### F9. Which additions kept old texts valid, and which did not

*Found.* D10 asks what makes a notation grow without breaking what was
written. Iteration 2 gives a first sample. Kept every earlier text
valid: a new kind of document that points at the old one (the
history); new commands over the same model. Broke something: a new
required field on a fact form (`about`), which touched every form of
both domains, in host code; and two improved messages, which changed
pinned output.
*Evidence.* The diff of iteration 2: no line of either example plan
changed; `lib/trip.ml` and `lib/website.ml` changed on every form.
*Consequence for Vivace.* A new concern is cheapest as a new document
or a new optional key. A new required property of an existing element
needs a default or it is a rework; a model of the domain (H1) would
have to say which properties may be absent.
*Consequence for Allegro.* Bears on how a language "grows with the
understanding": growth by addition is free only for what is optional.
*Status.* Recorded; to be added to at each iteration.

### F10. Constraints over dates and amounts need facts with values

*Found.* Working through the maintainer's question on date-dependent
constraints: the inputs such constraints need ("the passport expires
on 2029-03-01", "the fee is 95") cannot be stated. A fact is true,
false or unknown.
*Evidence.* [domains/pex.md §10](domains/pex.md#10-dates-and-results-that-depend-on-them-as-ruled).
*Consequence for Vivace.* Facts need values before iteration 5. That
is the first real dependence of P/Ex on the data model domain, and
argues for interleaving a first iteration of it before constraints.
*Consequence for Allegro.* None yet.
*Status.* Open; to be placed when iteration 5 is planned.

### F11. A fact that stops holding changes nothing that was built on it

*Found.* Leave granted and then withdrawn was entered as an
observation of the denial. The observation replaced the claim without
trace; the outcome returned to `ready` as if never attempted; and an
outcome finished on the strength of that leave (the dates) stayed done,
with no remark. Both record subjects expected a remark and said so.
*Evidence.* `usability/pex-2/results.md`, friction 1;
`usability/pex-2/written/`.
*Consequence for Vivace.* F8 has a cost: deriving "done" from present
facts alone forgets what a fact used to be. A fact needs its own
history, and a finished way needs to remember what it relied on, so
that a reversal can mark what rests on it as in doubt. This is the
centre of iteration 4 and should shape it: in doubt is a third thing,
neither done nor undone.
*Consequence for Allegro.* Bears on "A change to a model is a mapping
from the old one": the consequences of a change must be derivable, not
only the new state.
*Status.* Acted on. Iteration 3: a finished way whose facts no longer
hold stops its outcome and says why. Iteration 4: what was finished on
the lost fact, to any depth, is in doubt until looked at again. A
fact's own history is still not kept: `story` shows it for an outcome.

### F12. Readers want the story of an outcome, not only where it stands

*Found.* Three subjects looked in the status for what had been tried:
the failures, their reasons, the choice made. The status shows the
present. The history file holds the story, in the order of time and
not by outcome.
*Evidence.* `usability/pex-2/results.md`, friction 2 and 8.
*Consequence for Vivace.* A view of the history by outcome (what was
tried, by whom, how it ended) belongs beside `status`. D12 dropped
`vivace log` because the file is the log; that holds for the order of
time and not for this question.
*Consequence for Allegro.* None yet.
*Status.* Acted on in iteration 3: `vivace story`.

### F13. Views of one state disagreed where each made its own assumption

*Found.* With the expected way's tries used up and no choice made,
`status` asked for a decision, while `order` and `check` treated the
reserve way as chosen, and `waits` said the outcome waited on nothing.
Each command had been given a slightly different reading of "the plan
in force".
*Evidence.* The read trial, `usability/pex-2/results.md`, friction 6;
`plan_now` in `lib/pex.ml` drops closed ways for some commands only.
*Consequence for Vivace.* One derived state, and every view a
projection of it. Here the state is derived twice, by host code (H4),
which is how the views drifted.
*Consequence for Allegro.* A concrete case for "A tool reads a phase's
result and adds no analysis of its own".
*Status.* Acted on in iteration 3: where the expected way is closed and
none is chosen, no way is in force, for every command. The state is
still derived by host code in more than one function (H4).

### F14. With true-or-false facts, formal validation collapses into observation

*Found.* Iteration 3 was to offer formal validations (a condition) and
ad hoc ones (a judgement). The ad hoc kind is distinct and useful. The
formal kind had nothing to say: a condition over true-or-false facts
that checks "Hotel in Shinjuku is reserved" is that fact, observed.
*Evidence.* [domains/pex.md §11](domains/pex.md#11-validation-as-built),
question V3.
*Consequence for Vivace.* The second place, after constraints (F10),
where facts with values are the missing piece: "the confirmation's
dates equal the agreed dates" is a formal check and needs both dates
to be values. This strengthens the case for a first data model
iteration before P/Ex iteration 5.
*Consequence for Allegro.* None yet.
*Status.* Open.

### F15. The first constraints arrived as fixed words

*Found.* Two things the maintainer asked for are constraints on how
work may be done: wait for the check (`strict`), and do not check your
own work (`independent`). With no way to state a constraint, each
became a keyword with its meaning in host code, a scope rule
(inherited downward, lifted with `not`), and its own messages.
*Evidence.* D15; `rules_in_force`, `awaits_check` and `own_work` in
`lib/pex.ml`.
*Consequence for Vivace.* Every such keyword is a small host-code debt
of the same shape: who it applies to, what it forbids, what is said
when it is broken. That shape is what a constraint notation has to
cover, and these two are its first test cases: "the confirmer of an
outcome is not the finisher of its way" needs people as things (F3)
and a relation over events. Scoping by containment with a way to lift
it worked without comment and is worth keeping.
*Consequence for Allegro.* A case for the four strengths: `strict` and
`independent` change a broken rule from advice to a problem, which is
a strength setting on a rule that otherwise stays the same.
*Status.* Open; for iteration 5.

### F16. A version reference and a resolver were enough to keep files out of the model

*Found.* The maintainer wants the way changes are detected to be
pluggable (git, an editing tool, a service). Building the file-based
form, the model needed only two things from outside: a text naming a
version, which it does not interpret, and a function from that text to
a plan. Comparing versions, deriving consequences and trying a
proposal are all inside the model and know nothing of where a version
came from.
*Evidence.* `replay ?version` and `propose` in `lib/pex.ml`; the file
resolver is twenty lines of `lib/registry.ml`.
*Consequence for Vivace.* The same seam probably serves every model
that has versions: reference, resolver, comparison in the model's own
words. The comparison is hand-written per model today (`differences`,
debt H6) and is the part a metamodel should give for free.
*Consequence for Allegro.* "A change to a model is a mapping from the
old one": here the mapping is computed from two values, not stored,
and the store only needs to name values.
*Status.* Recorded.

### F17. A choice recorded in the history is lost when the plan changes

*Found.* `chose` makes a reserve way the expected one by reordering the
plan in force. A new version of the plan replaces the plan in force,
and its document order wins: the choice is silently undone unless the
author also reorders the ways in the new document. The replan subject
was saved only by `propose` listing it as a difference.
*Evidence.* `usability/pex-3/results.md`, friction 2.
*Consequence for Vivace.* Two things claim to say which way is
expected: the document and the history. Either a choice is state that
survives a change of plan (and the document's order is only the
starting point), or `chose` is shorthand for a change to the plan and
should be one. The general point: where a model is edited as a
document and also changed by events, each property needs one owner.
*Consequence for Allegro.* Bears on "Two models relate only through a
declared mapping": the plan and its history overlap here with no
stated rule for which prevails.
*Status.* Settled by D17: the history owns the choice.

### F18. Three trials in a row found views that disagree

*Found.* Trial 2 found `status`, `order`, `check` and `waits` reading
the plan in force differently (F13). It was fixed for one case. Trial
3 found the same fault in a new case, a fact in doubt. Each new kind
of standing (to check, in doubt, strict) had to be taught to each view
separately, and one was missed each time.
*Evidence.* `usability/pex-2/results.md` friction 6;
`usability/pex-3/results.md` friction 1; `plan_now` (since removed) in `lib/pex.ml`,
which re-encodes the state as a plan with known facts so that the
plan-only analysis can be reused.
*Consequence for Vivace.* This is the strongest evidence so far for
charter principle 2 and for porting the core to models (D7's "B
later"): the state and its views are derived by hand in host code
(H4), and the cost shows as repeated, user-visible inconsistency. The
next P/Ex work should make the waits-on analysis read the state
directly, and drop the re-encoding.
*Consequence for Allegro.* Direct support for "A tool reads a phase's
result and adds no analysis of its own".
*Status.* Narrowed, 2026-12-14. One question, `relied_on`, now says
whether a fact can be relied on, and both the standing of an outcome
and the waits-on analysis ask it; one record, `reading`, is what
`check`, `order`, `waits` and `holds` are asked of. The state's facts
are no longer re-encoded as a plan's `known:` for the analysis. Still
by hand: the standing of an outcome and the analysis are two
derivations in host code (H4), so the same class of fault can recur in
what they compute beyond facts. Doing it once caught a case the trial
had not: without `strict`, `waits` made the itinerary wait on dates in
doubt while `status` called it ready.

### F19. The first port from host code to a model changed no output

*Found.* Trip and Website were two OCaml modules. They are now two
documents, and one generic module stands for any domain: a fact is the
number of its form and the names in its slots. Every pinned output of
every test was unchanged; 220 lines of OCaml went, and the reader that
replaced them is of similar size and serves any domain.
*Evidence.* `lib/model.ml`, `domains/`, `test/model.t`; the diff of
the commit that removed `lib/trip.ml` and `lib/website.ml`.
*Consequence for Vivace.* D7's order worked here: two instances in
host code showed exactly what the document had to say, and nothing
more was designed. The typed constructors of the OCaml domains bought
nothing a check on the document does not give. One thing was lost: a
slot is filled by a name, and the document cannot make "Peas is sown"
read well. Sentences as the notation (D18, Q1) carry a cost in
grammar that fields would not.
*Consequence for Allegro.* A small case for "a tool reads a model and
adds no analysis of its own": the domain-specific code was all data.
*Status.* Recorded.

### F20. A plan needs to speak of every thing of a kind, and of what belongs to what

*Found.* The trial subject wrote the facts for three rooms in three
places, and gave each person's bank a name that only looks owned
("Mira's bank"). A fourth room would be missed in silence, and "Tom
has told Mira's bank" is a valid sentence.
*Evidence.* `usability/data-1/results.md`;
`usability/data-1/written/move.plan`.
*Consequence for Vivace.* Two things the outline put in "rules"
(increment 3) are wanted by a plan's author at once: quantifying over
a kind in a need or a `done when:`, and a relation between things that
other facts can follow. Both are the logic of D10 reaching the
notation of plans, and both bear on Q1: with sentences, a relation is
one more fact form, which is the case for sentences; "every" needs a
construct either way.
*Consequence for Allegro.* None yet.
*Status.* Open; to be placed when increment 2 is planned.

### F21. Derived facts needed three corrections before they behaved as one thing

*Found.* Comparisons and "is known" were first built as facts like any
other, with their truth copied in from the values. The second trial
found the seams: a finished way could claim them with no value; one
worked out from an observation was listed as a claim; one that flipped
was attributed to the wrong person; and work resting on a comparison
that still held was put in doubt. Each was a place where the state
treated a derived fact as a stored one.
*Evidence.* `usability/data-2/results.md`, faults 4 to 7; `settle` in
`lib/pex.ml`.
*Consequence for Vivace.* A fact that follows from others is a
different kind of element from one that is stated, and a model has to
say so: it has no author, it cannot be claimed, checked or put in
doubt, and its history is that of what it reads. This is the first
concrete requirement on the logic of D10, and it came from a trial,
not from design. A second point: doubt is carried by finished work and
not by observations, so the same event recorded two ways gives two
answers. Whether an observation should say what it rested on is open.
*Consequence for Allegro.* Bears on stored against computed state: the
faults were all of the kind "a computed thing was stored and went
stale or took on a stored thing's properties".
*Status.* The four faults are fixed; the question on observations is
open.

### F22. P/Ex took values without learning what a value is

*Found.* P/Ex was given facts with values through three questions it
asks of the domain: which facts cannot both be true, what a fact that
follows from others is worth, and what it was worked out from. Nothing
in `lib/pex.ml` knows of dates, numbers or comparisons, and no pinned
output of the earlier iterations changed.
*Evidence.* The additions to `Domain.S` in `lib/domain.ml`; the commit
"Data model iteration 2, first part".
*Consequence for Vivace.* The first evidence on how one model is
parametric over another (the central test of P/Ex in
`domains/README.md`): the interface that sufficed is logical, not
structural. P/Ex needs to know how facts bear on each other, and
nothing of how they are built. That is a candidate for what a "domain"
is to any model defined over one.
*Consequence for Allegro.* Supports relating models through a declared
interface of claims in place of shared structure.
*Status.* Recorded; to be tested again by constraints and by the
software system model.

### F23. The standing of an outcome is decided by its facts, and work on it can vanish

*Found.* The fourth trial started a second way on an outcome whose
limit was broken, and later on one that was done again. In neither
case did any report show work under way. Standing is derived first
from whether the outcome's facts hold; an attempt in progress is
looked at only if they do not.
*Evidence.* `usability/pex-4/results.md`, fault B; `standing` in
`lib/pex.ml`.
*Consequence for Vivace.* F8 (done is derived from facts, not from
work) has a second cost after F11: an outcome is one thing in the
reports while two things are true of it, where its facts stand and
what work is going on. They are independent, and one word cannot
carry both. This is also what made "in doubt", "to check" and "limit
broken" each a special case of standing (F18, H4).
*Consequence for Allegro.* A state machine with one state per element
does not fit an element with two independent aspects.
*Status.* The report is built as D23 ruled (2026-12-17): work under
way that the standing of its outcome does not show is listed in
`status` and `next`, apart from the standing. The model question is
still open: the first thing to settle when the state of an outcome is
given a model.

### F24. A deadline is about a date in the world, and the history has two dates

*Found.* `due:` compares the due date with the date of the event that
made the outcome done. The trial's wish was about another date: the
day notice was given, which is a value in a fact. Notice given on the
10th and recorded on the 20th is reported late; the reverse passes.
*Evidence.* `usability/pex-4/results.md`, fault C.
*Consequence for Vivace.* D13 took the date of an event to be the date
of the action. That holds while facts carry no dates. With values, a
fact can state when something happened, and the model now has two
times: when it happened and when it was recorded. A deadline, a limit
and "as of" each need to say which they mean. Most of what the subject
wanted is a comparison between two dates with an offset, which is the
data model's arithmetic and not P/Ex's `due:`.
*Consequence for Allegro.* The two-times problem is general to any
model with a history of statements about dated things.
*Status.* Ruled in D23: `due:` is about the record; a date in the
world is compared, with days before or after. Open: nothing yet says
of an event when the thing happened as distinct from when it was
written down.

### F25. A limit said once was the first thing a plan's author could not get wrong by omission

*Found.* With needs alone, the quote's limit had to be written on each
way, and the reserve way lacked it. As a `must:` it was written once;
the trial subject removed the copy from the way's needs unprompted,
and the reports explained the breach without the plan saying how it
could arise. The cost showed at once: a limit holds for ways it was
not meant for, and one that cannot yet be told blocks everything
beneath it.
*Evidence.* `usability/pex-4/results.md`; `test/limits.t`.
*Consequence for Vivace.* Supports stating what must hold apart from
how work is done (the charter's claims, and D9's constraints). The
scope of a limit needs to be sayable more finely than "this outcome
and all beneath it".
*Consequence for Allegro.* None new.
*Status.* Recorded.

### F26. A notation easy to write lets what it cannot say pass silently

*Found.* The first system trial wrote a model that passed at the first
attempt. A third of what the description said (three branches, work
done alone, a nightly schedule) went into `about:` lines, and `check`
called the result complete.
*Evidence.* `usability/system-1/results.md`; `written/lockers.system`.
*Consequence for Vivace.* "Can begin in words" (system.md §1) needs a
second half: words the model does not read must show as such in every
report. An informal part is an open item of a particular kind, not a
comment. The same holds of `note:` in a plan.
*Consequence for Allegro.* Its draft says a check that rests on a
description is "assumed". The trial supports making that visible from
the first level, before any check exists.
*Status.* Partly met: `check` now says what it does not check. Open:
marking prose that stands in for model.

### F27. Writing a model forces decisions, and the model then shows them as given

*Found.* The description did not say which component tells the depot.
The notation needs a sender, so the writer picked one and reported
"an invented design decision that the notation forced me to make
silently".
*Evidence.* `usability/system-1/results.md`, item 7.
*Consequence for Vivace.* "Not knowing is a state" has so far meant a
fact not known or an outcome with no way. Here it is a place in a
structure with no filler: someone tells the depot, and who is open. A
notation needs a way to leave a place open and have it listed. P/Ex
has the same gap for "who" and the data model for a thing not yet
named.
*Consequence for Allegro.* Its "undetermined" details cover kinds and
synchrony, not participants. This is a wider case.
*Status.* Ruled in D25 and built for the system model: any place may
be `unknown` or `to be decided`, with a note. Not yet in P/Ex or the
data model.

### F28. Three models, and three copies of the same reading and reporting

*Found.* The system model was built beside P/Ex and the data model
without touching them. It has its own reader over the shared outline,
its own "closest name", its own report of problems, open items and
suggestions, its own verdict line and exit codes. So have the other
two.
*Evidence.* `lib/system.ml`, `lib/model.ml`, `render` in `lib/pex.ml`.
*Consequence for Vivace.* What is common is now visible: a document
of headed lines; named elements with descriptions; references by name
with a suggestion when wrong; items sorted as problem, open or
suggestion, each with a line; a verdict. That is the first candidate
for a meta-model drawn from the work (D7): a model of documents and
of findings about them. Views that answer "what of this element" are
a second.
*Consequence for Allegro.* None new.
*Status.* Recorded as debt H8.

### F29. What is optional while a model is written is a facet of its own

*Found.* The maintainer, on the first system iteration: letting
elements be missing during development should be defined apart from
any one model, as a transform that gives a model a development mode
and leaves it a strict one, and whose gaps can be "solved" for what
to work on next.
*Evidence.* D25. Each of the three models has "Still open" coded
separately, and none has a strict mode (F28, H8).
*Consequence for Vivace.* The first meta-level operation asked for by
name: a transform from a meta-model to a relaxed meta-model, plus a
report of the difference between an instance and strictness. With
P/Ex it closes a loop: the open places of a model are outcomes of a
plan to finish it. The notes on `unknown` are the start of "when, how
and by whom".
*Consequence for Allegro.* Supports treating partiality as a mapping
between two models and not as optional fields in one.
*Status.* Recorded; not a priority.

### F30. "Data model" names two things

*Found.* D25 separates the domain model, which describes a domain
apart from any solution, from a system's data model, which is a
component of the system. Vivace's `docs/domains/metamodel.md` uses "data
model" for the first and plans features of the second (data checked
against it, a schema derived from it).
*Evidence.* D25; data-record.md R1 and §5.
*Consequence for Vivace.* The two need two names, and the later
increments of data.md belong where a system's data model is derived
from its domain model.
*Status.* Ruled in D27. The document is renamed to
`docs/domains/metamodel.md`; the data model domain is not begun.

### F31. A guarantee can be had by declaring it

*Found.* The first check of a goal asks that a fact achieved is
carried to a participant that holds its kind. The trial subject met
it for "the member has been sent a reminder" by writing that the
email service holds such facts: "a trick, not a truth". The same
check passed for a fact carried on a request, inside a repeat that
may not run, begun by someone not decided.
*Evidence.* `usability/system-2/results.md`, faults 8 and 10.
*Consequence for Vivace.* "Guaranteed" needs to say what it rests on,
as observations do (F21): here, on two declarations of the author's
and nothing else. The report should name them. A check is worth its
strength only if the strength is shown.
*Consequence for Allegro.* Its four strengths of a check's result
("decided", "assumed", ...) answer this; the trial is evidence that
one word, "guaranteed", is not enough.
*Status.* Set aside by D31: reasoning about single facts is too thin
to be worth more work; it waits for the data and logic metamodels.

### F32. One thing not decided is one thing

*Found.* "The catalogue or the desk staff, not settled" was written
`unknown (...)` in four places and listed as four open items. It
could not be given `holds:`, so a goal stayed flagged for want of a
decision and not for want of design.
*Evidence.* `usability/system-2/results.md`, item 3.
*Consequence for Vivace.* What the maintainer described for the
Incremental Development facet (D27): a gap is a node of its own,
named, with what is known of it, and the places that wait on it refer
to it. Writing `unknown` in place is the placeholder, repeated. A gap
also has structure the note cannot carry: here, "one of these two".
*Consequence for Allegro.* None new.
*Status.* Built (D31): `to be decided:` names a question once. The
structure of a gap ("one of these two") is still only a note.

### F33. A fact said four times is a notation that has not found its place for facts

*Found.* The maintainer, on the examples of the second system trial:
four or five lines each stating a variant of one fact (the goal in
words, `achieves:`, a step's words, its `carries:`, a `holds:`).
*Evidence.* D29; `usability/system-2/written/library.system`.
*Consequence for Vivace.* D28 put the formal part beside the words to
keep a slip from passing as prose (F26). The cost is repetition, and
repetition invited facts about messages, made only so that a check
would pass (F31). Two different things were being checked with one
device: that a goal is reached, and that the model is formal.
*Consequence for Allegro.* "Every element has two parts", informal and
formal, needs a notation in which the two are usually one line.
*Status.* Addressed by D30: a step's words are the fact, and `holds:`
takes a kind. The library example went from eleven `carries:` and
`holds:` facts to two lines of `holds:`. Not yet tried on a reader.

### F34. A user role and a thing of the domain are the same person, and nothing says so

*Found.* Writing the hold as one activity needed two members: the one
who waits and the one who has the copy. They are two user roles
(`member`, `borrower`) and also two things of the domain's kind
`member` ("the waiting member", "the borrowing member"). The notation
has no way to say that the participant `borrower` is the thing "the
borrowing member".
*Evidence.* `examples/systems/library.system`.
*Consequence for Vivace.* A participant is a type with many instances
(Allegro's draft says so). In an activity, a participant stands for
one of them, and the domain's facts are about that one. The binding
of a participant to a thing of the domain is the missing link between
the two metamodels, and the first concrete case of a mapping between
a system and its domain model.
*Consequence for Allegro.* Its "instance annotation" covers how many;
this is which.
*Status.* The binding can be written (D30: `concerns: the borrower (a
member)`). Nothing is checked of it yet.

### F35. A rule that follows from another declaration is learned from the tool, not the page

*Found.* In the first data model trial the subject chose pointing or
holding inside correctly every time, and said the messages that
explain the rule at the point of error ("points to a part kept
elsewhere, since a part is told apart by part number") were the best
in the tool. The one failure was a spelling, not the idea.
*Evidence.* `usability/data-3/results.md`.
*Consequence for Vivace.* A default with one written exception (D36)
works when every view says which way each field went and every error
says why. `show` stating the consequence of each declaration is what
makes an implicit rule safe.
*Consequence for Allegro.* The same may hold of inferred properties
generally: infer, then always display the inference.
*Status.* Holds for one subject.

### F36. Identity and uniqueness are one device, and they are two things

*Found.* `told apart by` both says what makes a record itself and is
the only way to say that a value is unique; and it decides what is
written wherever the record is pointed to.
*Evidence.* `usability/data-3/results.md`, "wanted and not sayable" 1.
*Consequence for Vivace.* A question for the maintainer
(domains/data-record.md R8).
*Consequence for Allegro.* None new.
*Status.* Ruled and built (D37): `identified by:`, several lines, and
`unique`.

### F37. A line that belongs to the notation can be taken for a field

*Found.* Writing an example, a field named `about` was read as the
record's description, silently.
*Evidence.* The first draft of the notice line in
`examples/systems/library.data`.
*Consequence for Vivace.* Fields and the notation's own lines share
one place and one form (`NAME: REST`). The reference now names the
three reserved words; nothing warns.
*Consequence for Allegro.* A notation in words has reserved words
too, and they are harder to see than keywords.
*Status.* Open.

### F38. Examples that carry their expected answers were written right at once

*Found.* In the second data model trial a reader wrote five questions,
their expected answers in two example sets, and a before-and-after,
and all of it was accepted at the first check. The one thing missing
was the negative case: a change expected to be refused had to be left
as a fault, until `refused:` was built.
*Evidence.* `usability/data-4/results.md`.
*Consequence for Vivace.* Specification by example needs both halves
from the start: what must hold and what must be refused. The second
is as much a statement of the model as the first.
*Consequence for Allegro.* A model's examples are tests when each
carries what is expected of it, and only then.
*Status.* Holds for one subject.

### F39. A pointer can be followed one way only

*Found.* "Customers who have no bicycles" could not be asked: the
bicycle points to its owner and nothing lets a question start from
the customer.
*Evidence.* `usability/data-4/results.md`, "wanted and not sayable" 1.
*Consequence for Vivace.* The fact notation has no direction (a fact
form has roles); the data model introduced one by putting a relation
in a field. A question for the maintainer (domains/data-record.md R9).
*Consequence for Allegro.* A typed graph's edges are read both ways;
a record notation must give the other way back.
*Status.* Ruled and built (D39).

### F40. A removal phrase on a field was a business rule in a type's clothes

*Found.* `owner: a customer, removed with the customer` (D40) read
well and was accepted at first sight by the second trial's notation,
yet it put on one type a rule that is the system's: the same end can
be reached by moving a record between repositories.
*Evidence.* D41, the maintainer's review.
*Consequence for Vivace.* A type states only what follows from what
the record is; `belongs to` is the one such lifecycle statement.
Business rules wait for increment 3 (operations and steps) and until
then are spelled out in examples. Two gaps remain: reading the owner
does not show what is removed with it unless it declares the way
back (`every bicycle whose owner is this customer`), and `immutable`
has two positions (after a field's type; before an element inside a
list).
*Consequence for Allegro.* Relationship kinds (composition,
association) belong in the data metamodel as edge types with their
own rules, not as options on a field.
*Status.* Built (D42); the two gaps are open.

### F41. A system with operations was written sound at the second check

*Found.* Given a domain, a data model and the references, a fresh
agent wrote three components keeping three repositories, fifteen
operations and an activity of twenty-two steps, sound at the second
run of `check`; the four set mistakes each drew a message that named
the fault. `show COMPONENT` answered "which steps use the stockroom"
and "what can the job sheet do that no step uses" at once.
*Evidence.* `usability/system-3/`.
*Consequence for Vivace.* Operations as sentences with record slots
can be written from the reference alone.
*Status.* Kept.

### F42. Two sentences that begin alike were matched to the wrong one

*Found.* `register {customer}` took the step `register the bicycle
of the customer`, and the message blamed `concerns:`.
*Evidence.* `usability/system-3/results.md`, part 2.
*Consequence for Vivace.* Sentence matching by the words around
slots is ambiguous by nature; the sentence model the maintainer
foresaw for facts is needed here too.
*Status.* Fixed for this case: the sentence whose slots all hold
concerned things is taken, and a message says which sentence a step
was read as when more than one fits. Also fixed from the trial: the
message for a record the component does not keep names the
operation and the component; `show` keeps `reads:` in the plural;
an unused operation is no longer listed as open.

### F43. With operations, one thing is said up to four times

*Found.* `mark {repair job} collected` (operation), `changes: a
repair job` (effect), `carries: the repair job is collected` (step),
`holds: repair jobs` (component) are four statements of about one
idea, joined only by the writer. An operation's endings are repeated
under each step that handles them.
*Evidence.* `usability/system-3/results.md`, part 5, items 15, 17,
18; `examples/systems/library.system` needed `carries:` on eight
steps once its components had operations.
*Consequence for Vivace.* An operation should say what it makes true
(a fact of the domain) and, per ending, what it does; `holds:` should
follow from `keeps:` where a record is a `record of:` a kind. This is
the fact reasoning paused by D31, and it now has the data model it
was waiting for. A question for the maintainer.
*Consequence for Allegro.* Operations, facts and records are three
views of one state; the modelling system needs the mappings between
them as models, not as repeated text.
*Status.* Ruled and built in part (D44): `makes true:`, and `holds:`
following from `keeps:` and from operations. Endings are still
repeated under each step.

### F44. What an activity with operations still cannot say

*Found.* In order of how much the trial felt them: (1) the answer of
a step used later (`book a job` gives a repair job, yet "the repair
job" must be in `concerns:` from the start); (2) plain values in
slots (a phone number, a date), though facts allow `{date}`; (3)
which field or state an operation changes, and what each ending
does to the records; (4) more than one of a kind, or none ("for each
part used"); (5) a step in the speaker's own words that names the
operation separately, as `carries:` does for facts; (6) no rule for
choosing among the six verbs once operations say what they do.
*Evidence.* `usability/system-3/results.md`, part 5.
*Consequence for Vivace.* (1) to (4) are the activity-as-language
direction (system.md §10.1) and the operation bodies increment 4
needs; (6) supports the position that the verb should follow from
the operation.
*Status.* Open; (1), (2) and (3) are proposed for increment 4.

### F45. The first scenario found a fault in its own example

*Found.* The first run of the first library scenario stopped at step
2: the member sent to ask for a title already had a hold on it in
the example set. Nothing in `check` had shown it before.
*Evidence.* D46; `examples/systems/library.system`, "Tom asks twice".
*Consequence for Vivace.* Running an activity against example data
tests the activity and the data together, as D33 expected.
*Status.* Kept.

### F46. Bodies and scenarios were written from the reference, with about 25 runs

*Found.* A fresh agent gave five operations bodies, moved a record
from `concerns:` to a step's answer and wrote two scenarios that
pass. It took three runs on the file and some twenty on copies made
to find out what could be said. `show SCENARIO` answered which
records were added and changed at which steps.
*Evidence.* `usability/system-4/`.
*Consequence for Vivace.* The plain form is writable; the cost was
in not knowing what is expressible and in the tool accepting what it
did not understand.
*Status.* Kept.

### F47. The tool stored what it could not work out

*Found.* `job number = "J-" + count(repair jobs) + 1` was stored as
that text, and a list of records was set to a word. A goal could not
speak of a record a step is given, so moving a record from
`concerns:` to an answer cost the activity its `achieves:`; an
operation could not make a fact true of the record it gives. One
refused step produced a problem for every expectation after it.
*Evidence.* `usability/system-4/results.md`, parts 2, 3 and 5.
*Status.* Fixed: a value that cannot be worked out, or of the wrong
shape for its field, is refused; `achieves:` and `makes true:` may
speak of the record given; a run that does not reach its end is one
problem; `show` says which fields a step changed. Not fixed: a body
is checked against field types only when a scenario runs it; `needs:`
is not checked against a scenario's records.

### F48. What bodies cannot say, and the plain form as three small languages

*Found.* Not sayable: (1) a new key for an added record; (2) adding
to a list held inside a record (the heart of the trial's domain: a
piece of work in a repair job); (3) values the caller supplies, so
that no scenario can be about a new customer; (4) a condition on a
slot directly (`{repair job}.work done is empty`), which must be
wrapped as `count(... where key is {slot} and ...) > 0`. On the plain
form: conditions are words inside `where` and signs outside it, with
the signs the poorer of the two; a field is reached as `{job}.status`
in a body and `owner's email` in a condition; a change is `status:
done` in an example set and `status = done` in a body. "It is where I
stopped reading the file aloud and started debugging it", acceptable
for a part declared provisional.
*Evidence.* `usability/system-4/results.md`, part 5.
*Consequence for Vivace.* The plain form should be one expression
language, not three: the same conditions and the same way to a field
wherever a value or a condition stands. That is debt H12 stated as a
requirement, and it is the model the words will later map to.
*Consequence for Allegro.* Expressions, conditions and statements
are one metamodel shared by questions, operation bodies, scenarios
and (later) rules.
*Status.* Addressed by D47 for bodies, guards and scenarios: one
language, plain values in slots, numbered keys, adding to a list held
inside. The questions of a data model are still in words.

### F49. One language was learned at once, and its checks found five of six mistakes before anything ran

*Found.* The fifth system trial's subject wrote ten conditions and
bodies in the one expression language, with plain values in slots, a
numbered key and a list added to, and had a clean `check` at the
fifth run. Of six mistakes made on purpose, five were reported with
nothing run (a date compared with a word, `is missing` of a list, a
number in a date field, a field that is not there, a field never
set); the sixth, a value a scenario leaves out, only when its step
ran. "It works well and the typing is strict."
*Evidence.* `usability/system-5/results.md`, parts 2 and 3.
*Consequence for Vivace.* The order semantics-first, words-later
(D46) held up: the tree in `lib/expr.ml` is small, and every check
is stated on it and not on text.
*Consequence for Allegro.* Expressions as a model with sorts, apart
from any written form, make static checking cheap.
*Status.* Recorded.

### F50. One language in the system, and a second beside it in the data model

*Found.* The subject called the result "really two languages": a
data model's questions say `is`, `is before`, `'s`; the plain form
says `=`, `<`, `.`. A question could not say `day >= today`, so
"still to come" meant one thing as a question and would have meant
another in a scenario. Lists were "second-class": a list held inside
could not be counted, shown or expected (fixed after the trial:
`count(...)` of a list, and its records are shown), and a field of
each of its records still cannot be reached.
*Evidence.* `usability/system-5/results.md`, part 5.
*Consequence for Vivace.* Questions should be read onto the same
tree, their words as a second written form of it; `today` then
exists for both. Proposed in domains/data-record.md R16.
*Consequence for Allegro.* The same.
*Status.* Open; put to the maintainer.

### F51. A plain value is declared clearly and filled weakly

*Found.* Declaring `{born: date}` was clear. Filling it was not: a
step's words stand in a slot by position, under any name (`the date
of birth`), and the scenario must repeat that name; two sentences
that begin alike were matched by the order they were written in, and
a slot swallowed the rest of the longer one (fixed: the sentence
with more words of its own is taken); `the phone: missing` was kept
as the word "missing" (fixed); no slot can be left unfilled, so an
optional telephone number needed two operations and the activity
could use only one. Braces in `expect:` (`{appointment}.state`) read
oddly beside steps that say "the appointment".
*Evidence.* `usability/system-5/results.md`, parts 2 and 5.
*Consequence for Vivace.* A step is a sentence with values in it,
and values in free text are where words cost most (the question of
D46). Proposed in domains/data-record.md R16: an optional slot; the names a
scenario may use.
*Consequence for Allegro.* A sentence pattern needs a stated rule for
which pattern wins and where a value ends.
*Status.* Two faults fixed; the rest open.

### F52. What a scenario and a body still do not say

*Found.* (1) `makes true:` is not tied to `does:`: an operation may
claim a fact its body does nothing towards. (2) A scenario runs a
whole activity, so an ending no activity reaches is never tried. (3)
An activity that stops has no way to undo what its earlier steps
did: a refused booking left the patient just registered. (4) An
operation used in no step is not pointed out by `check`. (5) After a
static problem, scenarios still ran and their counts misled (fixed:
nothing is run). (6) `WAY when:` conditions "read as code" where the
rest reads as prose; `does:` was found fine as it is.
*Evidence.* `usability/system-5/results.md`, part 5.
*Consequence for Vivace.* (1) and (3) are the logic side: a fact and
the records that make it true need one definition (D31 paused this).
(2) asks for a scenario of an operation. (6) is where words would
pay first.
*Consequence for Allegro.* None beyond the above.
*Status.* Open; (1) to (4) and (6) put to the maintainer.

### F53. A tie-break added as a fix was a decision of notation, and it was one of many

*Found.* After the fifth trial a rule was added without being put
to the maintainer: of two sentences a step fits, the longer wins. An
audit then found, across the system, data and expression readers,
twenty-five places where a text has more than one reading, and the
plan and fact readers a further forty-four; about
fifteen of the first and thirty-three of the second were resolved in silence by first match, longest match or a
fallback to free words, and four of those were plain faults (a cut
made inside quotes, a record taken as a text, two records of one
plural, two files of one name).
*Evidence.* [ambiguity.md](ambiguity.md); `test/system.t`, "More
than one reading".
*Consequence for Vivace.* Every reader written by hand makes these
choices where nobody sees them. A reader derived from a declared
grammar could check the grammar itself for two rules that match one
text, once, where it is declared. Until then: no tie-break without a
ruling, and each one listed and pinned.
*Consequence for Allegro.* The grammar-to-model mapping needs an
ambiguity check on the mapping, not on each text; and one tokenizer
(what a value is, what quotes do) under every notation.
*Status.* Four faults fixed; ruled as D49 (see F54).

### F54. Refusing every second reading cost the examples nothing

*Found.* D49 turned the silent choices of the system, data and
expression readers into problems: at the declaration where two
declared things clash, and at the text where a declared reading
meets free words. None of the six example systems and none of the
example data models needed a change. Three files written in earlier
trials now show a problem, each for a pair of sentences where one is
the other with words added (`register {name} born {born}` beside
`register {name} born {born} with phone {phone}`), which is the case
the withdrawn tie-break had been added for.
*Evidence.* `test/system.t` and `test/data.t`, the sections naming
D49; [ambiguity.md §6](ambiguity.md#6-after-the-ruling-d49).
*Consequence for Vivace.* Strictness is cheap when the text is
written with the notation in mind; what it costs a new author is not
known until a trial. The pair "a sentence, and the same with an
optional part" is wanted by authors and is now refused: the optional
slot of D48 (3) is the answer to it and should come before the next
trial. The measure of "nearly a fact" is a guess (H13).
*Consequence for Allegro.* The comparison the maintainer asked for
(refuse, against take the declared reading and say so) needs the
grammar declared, so that both policies are one switch on one check
and not two sets of hand-written cases.
*Status.* Built for three readers; the plan and fact readers next.

### F55. A fact's meaning in the records joins the three models, and found nothing wrong in the examples

*Found.* With `facts:` in a data model (a fact of the domain, and
the condition on the records that makes it so), a scenario now
checks what an operation `makes true:` against what its body did.
Seven such claims in the library and repair examples were checked
the first time they ran, and all held, the two denials included
(`the copy is not lent to the borrower` after a return). Breaking a
body on purpose (a return that moves the due date and leaves the
loan open) is caught at the step, before the expectations at the end
of the scenario fail for the same cause.
*Evidence.* `examples/systems/library.data`, `repairs.data`;
`test/system.t`, "What a fact means in the records";
[domains/data-record.md R17](domains/data-record.md#r17-increment-6-built-one-model-for-every-condition-what-a-fact-means-in-the-records).
*Consequence for Vivace.* This is the first mapping between two
metamodels that is checked by running: domain fact, to condition on
data, to the effect of a system's operation. It is small (a
condition for each fact), it is written once in the document that
already names both sides, and it turns `makes true:` from words
checked for form into a claim tested. The same meanings can test
what an activity `needs:` and `achieves:`, which would bring back
the reasoning paused by D31 with the records as its ground.
*Consequence for Allegro.* A mapping between models can start as
"what this fact means over there", a condition for each fact,
before any general transformation language exists.
*Status.* Built for operations with a body. Not yet: `needs:` and
`achieves:` of an activity; facts with two things of one kind. Which
fact of the domain an operation's words are is matched in host code
(`System.fact_form` and the operation's `checks`), a debt of the
kind of H10.

### F56. Sixth trial: the increment was usable at once; the rule against silent readings was held against the tool

*Found.* A fresh subject, with the two references and the tool,
gave the clinic operations with bodies, an optional part, meanings
for the domain's four facts, a question that speaks of `today`, a
scenario of the activity and six of single operations. The check
was clean on the third run after editing (the fifth trial took five
with less asked). Eight planted mistakes were each reported; seven
before anything ran. Of the new parts the subject called the
meaning of a fact "the best idea in the notation", the scenario of
one operation "easy and valuable" (five of seven scenarios), and the
optional part good. The criticisms that matter:

1. A body that contradicts what it `makes true:` passes when no
   scenario runs it, and nothing said which were not run.
2. Having said that nothing is chosen between two readings, the tool
   was caught choosing: a list answer in `expect:` is compared
   without order and cut at every comma; a fact with words added
   (`is kept and well`) passed; an optional slot with no line in a
   scenario of an operation is taken as left out.
3. The reference listed as "not yet" three things it documents
   above, and its rule on quotes in `expect:` was false.
4. Two written forms of a condition stand a few lines apart in one
   data model (`state is booked` in a question, `state = booked` in
   a meaning), and a fact, once given a meaning, cannot be asked by
   its words in `expect:` or a condition.
5. 2C is too strict for an honest sentence near a fact ("the
   appointment was kept" must be quoted).
6. The answer of a step cannot be the user it creates (`the
   patient`): F34 again.
*Evidence.* `usability/system-6/` (task, given, results, written).
*Consequence for Vivace.* A rule stated absolutely is audited by its
readers; each remaining silent choice now reads as a fault, which is
the right pressure. The fact meanings want to be used wherever a
condition stands, which would also give `needs:` and `achieves:`
something to be checked against. (4) is the cost of D46's two forms
arriving in one document before the mapping between them exists.
*Consequence for Allegro.* Coverage (what no test ran) belongs with
the test model from the start. Evidence for the later comparison of
2B with 2C: (5).
*Status.* Fixed: (1) for bodies, as a line after the scenarios; the
fact with words added, and the closest fact is the one named; the
reference; a quoted value in `expect:`; three messages. Put to the
maintainer: [domains/data-record.md R19](domains/data-record.md#r19-asked-after-the-sixth-trial-a-fact-wherever-a-condition-stands-list-answers-coverage-ruled-d51).

### F57. With meanings, the two examples showed what they had never tested

*Found.* Once facts could be asked by their words and coverage was
reported, the library and repair examples, both "as expected"
throughout, listed five points between them: endings no scenario
reaches (`already in the workshop`, `nothing done`), and facts made
true with no meaning to check them (`{repair job} is finished`).
The library's `needs:` and `achieves:` were worked out on the
records for the first time and held.
*Evidence.* `vivace check examples/systems/repairs.system`;
`test/system.t`.
*Consequence for Vivace.* "As expected" said nothing about how much
was expected. The open points are now the honest measure of a
system's tests, and the examples are left showing theirs.
*Consequence for Allegro.* The reasoning D31 paused (does the
activity reach its goal) has a ground to restart from: facts with
meanings, worked out on records at the start and end of a run.
*Status.* Built (D51, 1 and 3). Trialled (F58).

### F58. Seventh system trial: the model was extended, and `needs:` is where it stopped

*Found.* A fresh subject, given the references, the binary and the
repair shop model, added an activity, operations, facts with
meanings, questions and scenarios. Sound with every scenario as
expected after 10 check runs, with no line left untested, and all 7
planted mistakes reported. What stood in the way, most serious
first:

1. What an activity needs, when not so at the start of a scenario,
   is a problem of the file and not something a scenario can expect;
   and the run carries on past it. The subject could not write "Ana
   comes too early" as a passing test.
2. `needs:` speaks only of things the activity concerns at its
   start. An activity that makes its own things, or needs something
   of a plain value, cannot say what it needs.
3. A fact stands by its words only where a slot or thing fills each
   kind. Inside `where`, about the record at hand, the condition has
   to be written out again.
4. Three different mistakes (a fact after `where`, a question
   half in words, a fact with no meaning) drew one message about
   what follows `is`.
5. The two written forms of a question brought little: `show` does
   not say which was read, a named question cannot be counted, and
   the data reference still listed counting as missing.
6. A meaning is taken as given: one that does not speak of its slots
   (a tautology) passes, and `show` does not list the facts that
   have none.
7. The trace printed a value with a comma unquoted, where `expect:`
   wants it quoted.
8. Untested lines are told of operations' endings only, not of an
   activity's `when` blocks; and one failing scenario makes the list
   balloon.
9. `achieves:` is still reported under "Goals not guaranteed" unless
   a step makes it true, though the records at the end show it.
10. A missing repository is reported at `[line 1]`; `show` of a
    failing scenario exits 0; the system reference said nothing is
    checked of `needs:`.

*Evidence.* `usability/system-7/results.md`, `written/`;
`test/system.t` ("The seventh trial's files").
*Consequence for Vivace.* Fixed at once, no notation in them: the
messages of 4 (each mistake now has its own), the quoting of 7, the
two references of 5 and 10. The rest are decisions and are put in
[domains/data-record.md R21](domains/data-record.md#r21-asked-after-the-seventh-trial-an-unmet-need-this-a-question-inside-a-question-ruled-d52).
The pattern across 1, 2 and 9: `needs:` and `achieves:` are judged
twice, once on carried facts (paused by D31) and once on records
(D51), and the two do not yet agree on what they are.
*Consequence for Allegro.* A precondition is part of what is tested:
a test must be able to say "this is refused because the need is not
met", so an unmet need has to be an outcome and not a fault of the
test.
*Status.* Plain faults fixed; proposals ruled (D52), built and trialled (F60).

### F59. A condition written back lost its brackets, and answered wrongly

*Found.* While building D52 (4). A question in the plain form is
kept as text and read again when asked. The text was written from
the tree without brackets, so `(a or b) and c` came back as `a or b
and c`. `count(repair jobs where (status = done or status =
collected) and status = waiting)` answered 2; it is 0. Nothing
reported it: both readings are sound.
*Evidence.* `test/system.t` ("a condition written back with its
brackets"); `Expr.written`.
*Consequence for Vivace.* Fixed: a part that is itself `and`, `or`
or a `where` keeps its brackets. Since D51 (4), any bracketed
plain-form question could have been wrong; none of the pinned
examples was. The cause is the same as H13: a model kept as text
and read twice. The tree should be what is kept.
*Consequence for Allegro.* A notation that is both read and written
needs the round trip tested as a property (read, write, read: the
same tree), not case by case.
*Status.* Fixed. The round trip is tested over every tree of a few
shapes, three deep (`test/test_vivace.ml`, "plain form").

### F60. Eighth system trial: the new parts held; the model's own gaps came next

*Found.* A fresh subject extended the library model with the parts
of D52. Both checks clean of problems, 12 scenarios as expected,
after 16 check runs on the working files. Refusal, `this`, a
question by name, a plain need and the meaning check were each used
correctly from the reference, and five of eight planted mistakes
drew a message that was enough. The bracketed question (F59) was
checked by hand and was right. Not reached: "no line about anything
untested", and joining with an address. What stood in the way, most
serious first:

1. An operation cannot make a record held inside (a member's
   address) from values it is given. Six guesses, six messages, none
   saying it cannot be done. The subject weakened the data model.
2. Untested `when` blocks that no run can enter stay listed for
   ever; nothing says a block is unreachable, and a scenario cannot
   say how a step with no body ends.
3. A fact with a meaning, made true by an operation with no body,
   was neither checked nor listed. One given scenario made a false
   fact "true" this way and nothing said so.
4. `achieves:` cannot say "or", and the message misread the
   sentence.
5. A step's answer that is "if any" cannot be used by later steps,
   so the scenario names the waiting member even when nobody waits.
6. A plain need naming something no scenario gives is found only
   when a scenario runs.
7. "Refused" is three things (an activity, an operation's ending, a
   body); `ends: refused` passes whatever need refused it.
8. `this` and a question's name exist only in the plain form, so one
   file mixes words and signs line by line. The subject called the
   two unmixable forms "the largest standing cost of the notation".
9. A question used above where it is written, and a fact said in
   words about the record at hand, drew messages with no pointer.
10. The untested lines were printed beside "Not sound"; a suggestion
    made the subject reword a goal to avoid the word "member".

*Evidence.* `usability/system-8/results.md`, `written/`;
`test/system.t` ("The eighth trial's files").
*Consequence for Vivace.* Fixed at once, no notation in them: 3 is
now listed as untested, and facts with no meaning are listed for
operations without a body too; the messages of 4 and 9; the message
of 1 now says it cannot be done; a plain need's message says what a
`{NAME}` there is; the untested lines wait until nothing is a
problem. The rest are decisions, put in
[domains/data-record.md R23](domains/data-record.md#r23-asked-after-the-eighth-trial-records-held-inside-how-a-step-ends-conditions-under-needs-ruled-d53).
Extending a given model turned its loose ends into the extender's
problems as soon as facts had meanings: the tool now shows what a
model does not test, and a model with dead branches cannot be made
quiet. That is the tool working; it needs a way to answer it.
*Consequence for Allegro.* Three trials running, the cost named is
the same: two written forms of one condition, not mixable. The
grammar-to-model mapping (D46) is what would remove it, and the
evidence for doing it before more notation is now strong.
*Status.* Plain faults fixed; proposals ruled (D53) and built. Not trialled.


### F61. The plan and fact readers under D49: thirty silent choices, and what refusing them cost

*Found.* Of the 44 cases of the audit, 33 were choices made in
silence. Refusing them changed one line of one example (an
outcome's name, `Travel is booked`, that has a fact's words about a
thing the plan does not declare; it is now in quotes) and no pinned
answer to a question. The first measure tried for "a name that is
nearly a fact" (the one used for a step's words, F53) refused sound
names in two examples (`Pages built`, `The site is launched`); it
was narrowed to a fact's own words with an undeclared thing.
*Evidence.* `test/ambiguity.t`; `examples/trip/tokyo.plan`;
`docs/ambiguity.md` §6.
*Consequence for Vivace.* As F54 for the system readers: the rule
costs sound texts almost nothing. The two measures of "nearly a
fact" now differ between the plan reader and the system reader,
which is the tokenizer debt (H13) again: each reader carries its
own idea of where free words end. The audit's own domain was
unsound under the rule, so a rule about readings is partly a rule
about what may be declared.
*Consequence for Allegro.* A check of a vocabulary for sentences
that can collide once values are put in slots is cheap and found
real collisions in a domain written to be ordinary.
*Status.* Built. Not trialled on a reader. P13 (which form to blame
for a sentence that is no fact) is still a guess; P35 is unchanged.

### F62. Ninth trial: the refusals held, and the reader walked into the paused logic

*Found.* A fresh reader wrote a domain, a plan and a history from a
brief written to tempt (`ticket #12`, `1,200`, names like facts,
`ana`). Sound in 13 checks. Eight of thirteen planted mistakes were
reported well enough to fix without the references. Three faults
were in the new work (a name with no value of the domain in it
taken for a fact; a fact-named outcome refused one more condition;
false errors after a `#` in a history). The worst fault was old: a
comparison under `should:` or `must:` alone was never worked out,
because the facts a plan "speaks of" left limits out.
*Evidence.* `usability/pex-5/results.md`, `report.md`;
`test/ambiguity.t` (the garden).
*Consequence for Vivace.* (1) A list of "the facts a plan speaks
of" kept by hand beside the plan's type went stale when the type
grew: the same shape as H13, a model walked by code that does not
know its own fields. A metamodel that can enumerate "every literal
in a plan" removes the class. (2) The brief's plain sentences ("open
when every bed is dug and sown", "every bed") are definitions and
quantifiers: the paused logic side (D31) is what a first-time
writer reaches for first, and its absence cost three copies of each
outcome and a fake way. (3) Rule 2C has a cost the audit did not
show: a plan's readability depends on its domain's later growth.
*Consequence for Allegro.* A deadline or limit over a derived value
needs the derivation to be driven by the limit as well as by the
goal; "sound" must include "can start".
*Status.* Eight faults fixed. Eight points put to the maintainer
(`results.md`).

### F63. Building D56 and D57: three things the moves uncovered

Not from a trial: seen while moving operations into the data model
and letting a step name more of what an operation gives.

- **An operation could not pick one record of several.** "Is the
  title held" has to give *a* hold, and several members may hold one
  title. The plain form had `count`, `exists` and `sum`, and nothing
  that chooses. `first(RECORDS where CONDITION, by FIELD)` was added
  (D57). Others of its kind will be wanted (the last; the one with
  the most), and "primitive operations on collections are assumed"
  (D55) does not yet say which.
- **An answer was already given only with the ordinary ending.** A
  body runs only then, so `gives: a loan` beside `ends: lent,
  already out` never gave a loan when the copy was out, and a later
  step could still name it. `gives: T when WAY` now says so for an
  answer that may be absent; the older form still lets a later step
  name what an earlier ending may not have given.
- **A fact a system declared could not follow its operation.** With
  operations in the data model, `makes true:` can name only the
  domain's facts. The library's "has been reminded" fact moved to
  its domain (D56). Whether a system's own `facts:` still has a use
  for anything an operation makes true is open.

### F64. Building D62: a repository as a component, and what following a pointer costs

Not from a trial: seen while moving repositories out of the data
model and giving each component its own records.

- **The move itself was small for the examples.** Of the systems in
  `examples/` and the trial records, only the library broke a new
  rule. The others already had each operation on the component that
  stored what it touched.
- **"Followed only among what one component stores" reads harder on
  a step than on an operation.** In an operation the rule is plainly
  right: `lend` read the member's address from a component with no
  members, and now takes the street and town as values. In a step
  the library's `the hold's member` only *names* the member, and the
  hold already holds what identifies that member; nothing of the
  member's record is read. The rule as ruled refuses it all the
  same, so the catalogue was made to store the members and the
  `membership` component went. Naming the one a field points to, and
  reading that one's fields, may be two things; the ruling treats
  them as one. *Put to the maintainer.*
- **Only plain values pass between components, and an address is
  not one.** To pass where a member lives, `lend` takes two texts.
  A record held inside another (D53) cannot be handed from one
  component's operation to the next. Wider records will want it.
- **Two stores of one type at once made `expect:` ambiguous**, and
  D49 says an ambiguous line is refused, so `in COMPONENT:` had to
  be added before any such scenario could expect anything. `needs:`
  and `achieves:` have the same gap and no form yet.
- **A second store goes stale with nothing said.** In the test, a
  board that begins empty refuses "show the job as done" for a job
  only the book has. That is the model working; nothing in it yet
  says that one store is meant to follow another.

### F65. Building D67: what "who knows what" found in the corpus

Not from a trial: seen while building the check of what each
participant knows, and asking what a scenario expects of one store
at a time.

- **The check found a real fault in every example with a data
  model, and in every trial record after the first.** A mechanic
  starts a job given to someone else; an email service is asked to
  note a copy it was never told of; a clinician writes at an
  appointment the receptionist booked. Each read naturally and had
  passed three or more reviews. The fix was a step or a few words
  in each.
- **Free words now carry meaning.** "Remind the member" and "remind
  the member that the copy is waiting" differ: the second passes
  the copy. That is what makes the fixes short, and it means the
  wording of a step that names no operation is no longer free.
  A step's words that come close to a fact of the domain are then
  refused as having two readings (D49), which took three tries to
  word round in two of the fixes.
- **A user knowing every thing of `concerns:` let one known fault
  through**: the desk staff setting a copy aside "for the member"
  they have not been told of. D68 ruled that only the starter knows
  them, and `(with WHO)` says who else has one. That found the
  fault, and three more in the same activity: the desk staff were
  never told the copy, the title, or whose hold had lapsed.
- **Under D68 a trial record can be kept to its meaning without
  being corrected.** Adding `(with ...)` for each user the earlier
  rule let through says what the record assumed. That was used for
  the trial records; the examples were corrected.
- **Nothing says who brings a plain value.** `the street` is taken
  to be brought by whoever names it first. `concerns:` lists things
  of the domain's kinds, and a value has no line of its own.
- **A system written in facts alone cannot say that a step makes a
  thing.** The second trial's kiosk makes a loan and is found to
  name what it was never given. Only an operation's answer says so.
- **Asking one store at a time cost three lines in the corpus.**
  Two became two lines each. The third, a count over a fact whose
  meaning reads two stores, could not be asked at all and was
  removed. Joined parts (`A or B`, each of its own store) had to be
  allowed, or an activity's own `achieves:` could not be judged.
- **The stricter step rule is gone and nothing replaced it for
  operations.** `lend` still takes a street and a town, though the
  position would let it read them from a member passed whole.

