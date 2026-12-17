# Domains

The domains this project models and the order they are taken in. Every
domain is approached as D8 says: a vision of a mature model, delivered
in increments that may be interleaved with other domains' increments.
The plan in force is [plan.md](../plan.md).

## The first set

| Domain | What it tests | Specification |
|---|---|---|
| **Trip** and **Website** | Two small subject domains for plans to be about: things, facts, conditions | In [pex.md](pex.md), iteration 0, until they outgrow it |
| **Planning/Execution (P/Ex)** | A model that is parametric over another. Planning, execution and replanning in one model; state derived from a history; outcomes apart from actions; constraints; validation; unknowns and proposals; search with a solver whose answer is checked | [pex.md](pex.md) (proposed) |
| **Software system** | Incremental specification from informal to formal. Decomposition and refinement. Goals and what guarantees them. A model that is valid but flagged | [system.md](system.md) (iteration 1 built) |
| **Plans deliver a system** | The first mapping between two independent models | To write |
| **The fact notation** (was "data model") | How a metamodel is written as a document: kinds, fact forms with roles, values. A first piece of the modeling system | [metamodel.md](metamodel.md) (iterations 1 and 2 built) |
| **Data model domain** | The types and data structures applications use: classes, collections, queries, persistence. It stands on its own and knows nothing of systems (D55); a system's components keep and offer what it defines ([system.md §11](system.md#11-a-system-on-a-data-model)) | [data.md](data.md), with its record in [data-record.md](data-record.md) |
| *(earlier entry, now split between the two above)* **Data modelling and transformation** | A schema derived from a model by a transformation that is itself a model. A new version of a model related to the old. The first model written as a document and read by another | [metamodel.md](metamodel.md) (proposed) |

P/Ex is first. The order of the rest is decided at the close of P/Ex's
early iterations, when its needs of other domains are known.

## Drawn out of the work

Under D7 the languages that describe a meta-model are not designed
ahead. They are specified when the host-code debts in
[findings.md](../findings.md) show what they must say: structure
(what a meta-model's elements are), constraints and logic (what its
checks are written in), transformation (what relates two models).

**Incremental development** (D25) is the first such facet named: the
rule that elements of a model may be missing or marked undecided
while it is being written, with a report of what is open, and a
strict mode for a finished model. P/Ex, the data model and the system
model each have their own version of it today (finding F28). It is to
be defined once, as a transform applicable to any model; what is left
open may then carry when, how and by whom it will be completed. Not
yet a priority.

## Later

A model of natural-language sentences, so that a fact's sentence
agrees with the names that fill it (D19, finding F19). Scheduling
under resource limits, physics with units of measure,
workflow, user interface, logic programming as a domain for end users,
data and analytics.
