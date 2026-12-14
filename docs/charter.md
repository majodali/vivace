# Charter

What this project is for, what it leaves out, and how it works. This
document changes only by a decision recorded in
[decisions.md](decisions.md).

## 1. Goal

Validate the high-level design and the ergonomics of Vivace by
modelling specific domains and running functional and usability tests
on those models and their languages.

Two things come out of it:

1. **A design for Vivace that has been used.** Its concepts, semantics
   and notations, each shown on at least two domains.
2. **Requirements for Allegro.** What the platform must provide for
   Vivace to be built on it, stated as findings with evidence
   ([findings.md](findings.md)).

## 2. Scope

Vivace, as Allegro's Part V rulings describe it: the meta-models and
tools for constructing models, inspecting them, transforming them,
relating them and searching them.

In scope:

- Meta-modelling: defining the language a model is written in, with its
  types, its claims and its notation.
- Models as values: construct, inspect, compare, check.
- Declared mappings between models, transformations as models, and a
  change to a model as a mapping from its previous version.
- Unknowns in a model, proposals for them from any source, and checking
  every proposal.
- Search and optimization, with third-party solvers.
- Textual notations, and the messages a modeller reads when a check
  fails.

Out of scope:

- Allegro's kernel, its evaluation model and its extension mechanism.
  Nothing here emulates them (D3).
- Proof portability, a package ecosystem, performance.
- Editor tooling, until people other than the maintainer are test
  subjects (D4).

## 3. Principles

1. **Vivace's semantics are decided here, by this project's goals.**
   Allegro's rulings and its two model specifications are informed
   input. They do not bind. Where this project departs from them, the
   departure is a finding.
2. **The implementation uses its own models.** The backing
   implementation is cohesive and consistent, and wherever it can, a
   part of Vivace is written as a Vivace model. A meta-model is a
   model. A transformation is a model. Where host code does something a
   model could, that is a debt, and it is listed.
3. **Notation serves the reader.** A notation is chosen for usability
   and comprehension. Ease of implementation is not a reason for a
   notation.
4. **A domain earns a concept.** A concept enters the core when a
   domain needs it, and stays when a second domain uses it. Nothing is
   built for a domain not yet modelled.
5. **No solver is trusted.** A candidate from a solver, a person or an
   agent is checked against the model before it is accepted.
6. **Every result says what it rests on.** A check that was decided, one
   that was sampled and one that was assumed are reported differently.
7. **A failure is written for the modeller.** It names the model's own
   elements, in the domain's words, and says what would repair it where
   that is known.

## 4. Approach

### 4.1 The cycle, per domain

1. **Specify.** One document in `docs/domains/`: the use cases, the
   elements, the claims, the unknowns, the mappings to other models, the
   notation, and the examples. Short, and revised as the build teaches.
2. **Write the examples first.** Each use case becomes an example model
   with the output expected of it, including broken variants and the
   message each should produce. The examples are the acceptance test.
3. **Build in vertical slices.** Each slice takes one use case from
   notation to result. The meta-model before its notation, since the
   notation is a view of the model.
4. **Test usability** (§4.3).
5. **Record findings**, and revise the specification and the core.

### 4.2 Functional tests

- **The corpus.** Example models under `examples/<domain>/`, run through
  the command-line tool, with their expected output pinned as dune cram
  tests. A change in any message shows in a diff.
- **Unit and property tests** for the core, with Alcotest and QCheck.
- **Solver cross-checks.** Where two solvers or a solver and an
  enumeration can answer the same question, a test compares them.

CI builds and runs every test on each push.

### 4.3 Usability tests

The first subjects are language-model agents and the maintainer (D4).

**Agent trials.** A fresh agent receives the domain's reference, a task
and the command-line tool, and nothing else. Task kinds:

| Kind | The agent is asked to | Measures |
|---|---|---|
| Write | Model a situation described in prose | Success; attempts until the model checks; whether the model means what the prose said |
| Repair | Fix a broken model given only the tool's message | Success; attempts; whether the message alone was enough |
| Read | Answer questions about a model it did not write | Correct answers |
| Extend | Add a requirement to an existing model | Success; how much of the model changed |
| Propose | Fill an unknown the tool lists | Success; attempts |

Each task has a mechanical oracle where one exists, and a rubric where
it does not. Trials are scripted and repeatable, so a notation change
can be compared before and after. A baseline in a mainstream tool, on
the same task, is added where one is fair.

**Maintainer review.** The maintainer reads each domain's examples and
messages and writes models by hand. Comments are findings.

People as subjects, and the tooling they need, come later.

### 4.4 Working practice

- **Decisions.** The maintainer decides goals, scope, semantics and
  notation. Each such decision is put with its options, their costs and
  a recommendation, and is logged when made. Implementation choices are
  made in the work and logged only when a later reader would ask why.
- **Small changes that stand alone.** Each commit builds and passes.
  Each pull request delivers one slice or one document, and says how it
  was verified.
- **Documents stay few.** This charter, the decision log, the findings
  register and one specification per domain. A document that repeats
  the code is deleted.
- **The specification and the code agree.** A change that makes them
  differ changes both.

## 5. The core: proposed, not decided

Principle 2 has a consequence that should be settled before the first
domain is built. Two shapes are possible.

| | A: meta-models as host types | B: meta-models as values |
|---|---|---|
| What it is | Each domain's meta-model is a set of OCaml types, and its checks are OCaml functions | A meta-model is data: element kinds, their fields and references, their claims and their notation. A model is a value that conforms to one. A small core describes meta-models, and describes itself |
| Gives | The compiler checks every domain function. Quick to start | Compare, query, check, parse and print are written once for every domain. A transformation or a mapping can name a meta-model's elements, so it can be a model. A meta-model can be written in a Vivace notation |
| Costs | A transformation is host code. Nothing generic exists without code generation. Principle 2 fails | Domain logic written in OCaml loses static typing over models, until typed accessors are generated from the meta-model. More to design before the first result |

**Recommended: B, grown from the domains.** The core is built only as
far as the domain in hand needs.

It has a second consequence, for the order of the domains. Three of the
domains on the list are the core's own languages:

- data modelling is what describes a meta-model's structure;
- constraint and logic programming are what state its claims;
- a transformation language is what relates two of them.

So these domains are not modelled after the core exists. Modelling them
is building the core, and each is tested as a domain in its own right.
[The domain roadmap](domains/README.md) is ordered on that reading.
