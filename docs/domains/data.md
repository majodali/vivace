# The data model domain

> **Status: accepted 2026-12-14 (D18). Iteration 1 is built.** §7
> records the questions and how they were ruled. The notation is
> described in [the reference](../reference/domain.md).

## 1. Vision

A data model says what kinds of thing there are, what can be said
about them, and what must hold of what is said. It is meant to grow
into a model one would use to describe the data of a real system: to
check data against, to derive a database schema from, and to carry
data from one version of itself to the next.

Five commitments shape it.

1. **A data model is a document.** It is written in a notation, read
   and checked by the tool, and never compiled into the tool. The Trip
   and Website domains, which are OCaml today, become two such
   documents, and a plan's author can write a third.
2. **What is said is a fact, and a fact can carry values.** "Ben has
   leave from work" is a fact. So is "Ben's passport expires on
   2029-03-01". A fact is stated in a sentence, and the model gives the
   sentence.
3. **Not knowing is a state.** Any fact may be unknown. A data model
   never fills a gap with a default or an empty value, and a rule over
   an unknown fact answers "not known", with what would settle it.
4. **Rules are part of the model.** How many values a fact may have,
   which facts must be present, and what follows from what are stated
   in the model in its own terms, and a failure is explained in those
   terms.
5. **A transformation is a model.** The schema of a database is
   derived from a data model by rules that are themselves written
   down, checked and read. So is the passage of data from one version
   of a model to the next.

This domain is the first place where Vivace's own meta-modelling is
drawn out of the work (D7): a data model document is the answer to
host-code debt H1, and the comparison of two versions is the answer to
H6.

## 2. Use cases

| # | Who | Wants |
|---|---|---|
| 1 | The author of a plan | To describe the domain the plan is about, without touching the tool |
| 2 | Someone planning | To say a need or a check in terms of values: a date before another, an amount under a limit |
| 3 | Someone designing a system's data | To state what is recorded and what must hold, and learn what is missing, contradictory or ambiguous |
| 4 | Someone with data | To check it against the model and be told, in the model's words, what breaks which rule |
| 5 | Someone building the system | A database schema derived from the model, and for each table and column, the part of the model it came from |
| 6 | Someone changing the model | What differs between two versions, what happens to data already held, and what cannot be carried over |
| 7 | An agent or person asked to help | A list of what is open, and a check on whatever they propose |

## 3. The elements

**Kind.** A sort of thing: traveller, place, page. A thing has a kind
and a name.

**Value kind.** A sort of value: a date, a number, a text, or one of a
list of words the model gives ("economy", "business"). Amounts with
units come later (§7, Q4).

**Fact form.** A sentence with slots, each slot a kind or a value
kind: `{traveller} has leave from work`,
`{traveller}'s passport expires on {date}`. A form has a description,
and, where it can be denied, the sentence that denies it.

**Fact.** A form with its slots filled. Its truth is known or unknown.

**Rule.** A statement over the facts that must hold. The first are
about number: a traveller's passport has at most one expiry date. Later
ones are conditions and consequences: a passport is valid for a trip
when it expires after the trip returns.

**Data.** A set of facts, with what is unknown left unsaid. In P/Ex
the facts come from a history; elsewhere, from a document.

**Transformation.** Rules that derive one model from another, with a
record of what came from what.

**Version.** A model related to the one it replaces: what differs, and
how data held under the old one is stated under the new.

## 4. A sketch of the notation

For orientation; each iteration's notation is settled when it is
planned. The iteration 1 part restates what `vivace domain trip`
prints today.

```
domain: trip
about: people travelling: documents, journeys, places to stay

kinds: traveller, place, journey, stay

facts:
  the dates are agreed
    about: The travellers have settled when they leave and return.
    not so: the dates are not agreed

  {traveller} has a visa for {place}
    about: The traveller holds the visa that the place requires.
    not so: {traveller} has no visa for {place}
```

With values (iteration 2):

```
  {traveller}'s passport expires on {date}
    about: The last day the passport is valid.
    at most one for each traveller

  the trip returns on {date}
    at most one
```

and in a plan:

```
needs: Ben's passport expires after 2027-06-01
```

## 5. Increments

Each is a step toward §1, and they may be interleaved with other
domains' (D8).

| # | Delivers | Why then |
|---|---|---|
| 1 | The data model document: kinds, fact forms, descriptions. Trip and Website as documents. P/Ex reads its domain from a document; an author writes their own | Pays H1. Everything later is said in this document |
| 2 | Values: value kinds, facts that carry them, "at most one", comparisons in conditions. P/Ex uses them in needs, `done when:`, observations and checks | F10 and F14. Unblocks P/Ex iteration 5 (constraints) |
| 3 | Rules and consequences: what must be present, what follows from what. Derived facts ("valid for the trip") | The rudimentary logic of D10, in its first real use |
| 4 | Data as a document, checked against a model, with every failure explained | Use case 4; needed before a schema means anything |
| 5 | A transformation, written as a model, from a data model to a database schema, with what came from what | The charter's "transformations as models" |
| 6 | Versions: what differs between two models, and data carried from one to the next | H6; the charter's "change as a mapping from the previous version" |

Not in any increment listed: queries over data, performance, a
database connection.

## 6. Iteration 1, proposed

| Outcome | Validated by |
|---|---|
| A data model can be written as a document and checked: unknown kinds in a slot, two forms that read the same, a form with no way to deny it where one is needed, each explained | Pinned examples of each failure |
| Trip and Website are documents shipped with the tool; `lib/trip.ml` and `lib/website.ml` are gone | Every pinned output of every existing test unchanged |
| A plan names its domain; a document beside the plan is used if there is one, else a shipped one | A test with a third domain written beside its plan |
| An author who has only the reference can write a domain and a plan over it | A trial: a fresh agent writes a domain it was not shown (moving house) and a plan over it, and `check` passes |
| H1 is closed, and what the document could not say is recorded | `docs/findings.md` |

Not in iteration 1: values, rules, any change to what a plan can say.

**As built.** All five outcomes are met. `lib/model.ml` reads and
checks the document; `domains/trip.domain` and `domains/website.domain`
are carried in the binary; lookup is a list of resolvers (D18). The
trial is `usability/data-1/results.md`: a domain and a plan written
correctly at the first attempt, and a list of what the document could
not say (finding F20). What the trial did not test: the failure
messages, which no reader has yet met.

## 7. Questions for the maintainer (ruled in D18: C, keep the order, by name, the four value kinds)

**Q1. Facts as sentences, or things with fields?**

- *A. Sentences (recommended).* The model lists forms of fact. This
  continues what plans already read and write; each fact is known or
  unknown by itself, so there are no empty fields; and a fact can
  relate several things without a made-up record to hold it. Cost: a
  thing with twenty properties is twenty sentences, and deriving
  tables means grouping facts, which is real work in increment 5.
- *B. Things with fields.* `traveller: passport expiry: date`. Compact,
  familiar, and close to a schema. Cost: plans and messages need
  sentences anyway, so each field needs a phrase as well; "unknown"
  becomes an empty field; and relations among several things need
  their own construct.
- *C. Sentences, with a grouped shorthand later* if wide things prove
  tedious. This is A now, with B's compactness as a notation over it.

Recommended: C.

**Q2. Iteration 1 before values, or values first?** Values are what
P/Ex is waiting for, and iteration 1 adds nothing a plan can say.
Recommended: keep the order. Adding values to two OCaml domains first
would write the code that iteration 1 then deletes.

**Q3. How a plan finds its domain.** Recommended: `domain: NAME` as
now; a file `NAME.domain` beside the plan is used if present, otherwise
the shipped one. The alternative is always to name a file.

**Q4. Which values in iteration 2.** Recommended: date, number, text,
and one of a list of words. Amounts with units (money, durations,
distances) wait for the units work listed under "Later", with "the fee
is 95" written as a number until then.
