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
