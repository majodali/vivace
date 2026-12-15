# Terms

The maintainer's definitions of 2026-12-15 (D26), then how what is
built maps to them. Where a document of this project uses a word
otherwise, this page is right and the document is to be corrected.

## The definitions

**Domain.** "A set of related things and concepts in the real world."

**Metamodel.** A model of a domain, which defines "how models of
things within those domains can be constructed". What this project
has called a domain (Trip, Website, P/Ex, the system model) is a
metamodel.

**Modeling system.** What metamodels are defined in: "a metamodel of
metamodels", formally a *metametamodel*; "those terms don't fly so
well in non-technical company". It "can use different
metametamodels, but the default is a typed graph formalism, with
named `node` types, `edge` types (with named node `roles` for directed
edges), and scalar/attribute types for defining attributes on nodes,
edges or roles". The words `entity` and `relationship` may stand for
node and edge. It is still to be defined, "but not necessarily
implemented".

**Data model domain.** "Something narrower, concerned with defining
types and data models that applications might use - classes, data
structures, scalar precisions etc." Within the system model, "the data
components are defined using the data model domain, which can define
object classes, collections, graphs, queries, persistence, etc for
practical purposes".

The modeling system "is intended to handle more abstract cases than
the data model domain, although they overlap in applicability and can
fully map to each other without much difficulty".

**Domain model** (D25). In the system model: the description of the
domain "independent of any solution", in whose terms the solution's
elements are defined. Not the system's data model, which is a
component of the system.

## What is built, in these terms

| Built | Called so far | Is |
|---|---|---|
| `NAME.domain` documents; `lib/model.ml`; `docs/domains/metamodel.md` §1 to §8 | "the data model", "a domain" | A notation for writing a metamodel: a first, concrete piece of the modeling system. Kinds are node types; a fact form is an edge type whose slots are its roles; a value slot is an attribute; `at most one` limits a role |
| Trip, Website, the trials' moving and garden documents | "domains" | Metamodels |
| P/Ex, the system model | "models", "meta-models" | Metamodels, written in OCaml and not yet in the modeling system (debts H2 to H8). P/Ex takes another metamodel as a parameter; the system model will |
| A plan, a history, a system document | "a plan", "a system" | Models |
| `docs/domains/metamodel.md` increments 4 to 6 (data checked against a model, a schema derived, versions) | "the data model" | Nearer the data model domain, which is not begun |

## Ruled since (D27)

- **An edge may have any number of roles.** So a fact form of one,
  two or more slots is an edge type as it stands.
- **"Not yet known" is not part of a core metamodel.** "Each metamodel
  must define how it represents "not yet known" elements." Placeholder
  nodes are possible and not favoured. Preferred: a *facet metamodel*
  such as Incremental Development, which does not belong to the core
  metamodel and is "intended for additional description, process
  information or metadata", with "nodes that describe gaps or what
  process is still to happen". A facet metamodel can be applied to a
  domain metamodel "without having to reinvent". Facets can also add
  common features to a metamodel, though the maintainer prefers
  transforms for that.
- **Which formalism for what.** A system's domain model is written in
  the modeling system; its data components in the data model domain;
  the passage from one to the other is a transformation written as a
  model. The data model domain is itself to be a metamodel in the
  modeling system.
- **The rename.** `docs/domains/data.md` is now
  [domains/metamodel.md](domains/metamodel.md), the fact notation.
  The word `domain` in the notation itself (`domain: trip`,
  `trip.domain`) is unchanged; whether it should change is open.
