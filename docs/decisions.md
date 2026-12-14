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
