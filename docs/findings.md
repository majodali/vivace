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
| H1 | Each domain's facts are an OCaml type, and each form of fact is written out again as two phrases, a constructor and a destructor (`lib/trip.ml`, `lib/website.ml`). The two domains differ only in this data | The kinds of thing; each form of fact with its slots and their kinds; the phrase that states it and the phrase that denies it |
| H2 | A plan's notation is read by hand-written code that knows each key and where it may appear, and repeats that knowledge in its error messages (`lib/pex.ml`, `read`) | The elements of the plan model, which may sit inside which, and the key that writes each |
| H3 | Every check is an OCaml function over the plan, and its message is a format string beside it (`lib/pex.ml`, `check`) | A check as a statement over the model's elements, with the explanation given when it fails |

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
*Status.* Open; planned for iteration 2.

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
*Status.* Open; descriptions are cheap and can come with iteration 2.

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
