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
| `NAME.domain` documents; `lib/model.ml`; `docs/domains/data.md` §1 to §8 | "the data model", "a domain" | A notation for writing a metamodel: a first, concrete piece of the modeling system. Kinds are node types; a fact form is an edge type whose slots are its roles; a value slot is an attribute; `at most one` limits a role |
| Trip, Website, the trials' moving and garden documents | "domains" | Metamodels |
| P/Ex, the system model | "models", "meta-models" | Metamodels, written in OCaml and not yet in the modeling system (debts H2 to H8). P/Ex takes another metamodel as a parameter; the system model will |
| A plan, a history, a system document | "a plan", "a system" | Models |
| `docs/domains/data.md` increments 4 to 6 (data checked against a model, a schema derived, versions) | "the data model" | Nearer the data model domain, which is not begun |

## Open

Raised with the maintainer 2026-12-15; see the plan.
