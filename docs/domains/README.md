# Domains

The domains this project models, why each is on the list, and the order
proposed. The order depends on the open decision of
[charter §5](../charter.md#5-the-core-proposed-not-decided) and is not
settled until that is.

Each domain gets one specification in this folder when its turn comes.

## The first set

| # | Domain | What it tests | Starting point |
|---|---|---|---|
| 1 | **Structure** (data modelling) | A meta-model as a value: element kinds, fields, containment, references, cardinality. Conformance of a model to it. Comparing two models | New. Doubles as the language meta-models are written in |
| 2 | **Planning** | A domain with rich structural claims. Unknowns, proposals and their checking. Search over choices and completion from a catalog, with a third-party solver whose answer is checked. Failure messages in domain words | Allegro's `next/models/specs/planning.md`, to be improved |
| 3 | **Constraints** | The language claims are written in, shared by every domain. Evaluating a claim, leaving it undecided when a value is unknown, and handing it to a solver | New, drawn out of what planning needs |
| 4 | **Transformation and change** | A transformation written as a model. A schema derived from a structure model. A new version of a model related to the old, with claims about what is preserved | New |
| 5 | **Software system** | Incremental specification from informal to formal. Decomposition and refinement. Goals and what guarantees them. A model that is valid but flagged | Allegro's `next/models/specs/software-system.md`, to be improved |
| 6 | **Plans deliver a system** | The first mapping between two independent models: a plan's outcomes are a system model's elements, and what no plan delivers is listed | The "delivers" mapping of the system specification |

Rows 1, 3 and 4 are extracted from the work on rows 2, 5 and 6, and not
built ahead of them: planning is the first domain with users, and it
drives what structure and constraints must provide.

A graph library serves planning and the system model. It states no
relation between them.

## Later

Scheduling under resource limits (optimization proper), physics with
units of measure, workflow, user interface, logic programming as a
domain for end users, data and analytics. Each is taken up and placed
in the order when the first set has shown what it needs.
