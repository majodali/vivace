# The data model domain

Status: proposed (2026-12-15). Nothing is built. D32 put this domain
next; [terms.md](../terms.md) says what it is: the types and data
structures applications use (classes, collections, queries,
persistence), narrower than the modeling system, and what a system's
data components are defined in. Not to be confused with a domain
model, which describes the world whatever the solution (D25).

## 1. Vision

A mature data model says what data a system keeps and passes, well
enough that

- a component can declare the state it holds and the operations on it
  as types, and a step of an activity can be checked against them
  ([system.md §10.2](system.md#102-composition-and-capabilities));
- a component that is not decomposed can be fully given as activities
  over a library of simple repositories (§10.3), and so be run;
- example data can be written beside the types, checked against
  them, and used by scenarios that are both explanation and
  functional test (D33);
- a first data model can be derived from a domain metamodel by a
  transformation, and a new version related to the old.

## 2. Use cases

1. Write the records a library keeps; have the tool say what is
   malformed or undecided.
2. Write a few example records; have them checked against the types.
3. Ask a question of the example data (which loans are overdue on a
   date) and read the answer.
4. Say that a component keeps a repository of loans, and have a step
   that adds or finds a loan checked.
5. Run a scenario: given these records, when this activity runs with
   these inputs, these records are expected.

## 3. The elements

| Element | What it is |
|---|---|
| **Simple type** | text, number, date, yes or no, one of a list of words. The value types of the fact notation, reused |
| **Record type** | A named thing with named fields, each of a type; a field may be optional |
| **Collection type** | A list, a set, or a map from a key to a value, of any type |
| **Key** | The fields that tell one record of a type from another |
| **Reference** | A field whose value is another record, held by its key and not copied |
| **Repository** | A kept collection of records of one type, with a fixed set of operations: add, get by key, find where, change, remove |
| **Condition** | What `find where` takes: comparisons of fields, joined by `and`, `or`, `not`. Grows into the logic model |
| **Example set** | Named records written out, checked against their types |
| **Scenario** | Example sets before and after, and what was done between. Increment 4 |

Any place may be `unknown` or named under `to be decided:`, as in a
system (D25, D31).

## 4. A sketch of the notation

Two surfaces for the same content. A is nearer the fact notation, B
nearer a programming language.

**A. In words**

```
data Library records
domain: library

a loan has:
  copy: a copy
  member: a member
  lent on: date
  due: date
  returned on: date, if any
  told apart by: copy, lent on

a copy has:
  barcode: text
  title: a title
  condition: one of good, worn, withdrawn
  told apart by: barcode

kept:
  loans: every loan
  copies: every copy

examples: a quiet week
  copies:
    | barcode | title        | condition |
    | B-104   | Middlemarch  | good      |
  loans:
    | copy  | member | lent on    | due        |
    | B-104 | Ana    | 2026-12-01 | 2026-12-22 |
```

**B. As declarations**

```
record Loan {
  copy: Copy
  member: Member
  lentOn: Date
  due: Date
  returnedOn: Date?
  key (copy, lentOn)
}

repository loans: Collection<Loan>
```

Collections in A read `a list of loans`, `a set of titles`, `a map
from barcode to copy`.

## 5. Increments

1. Types, records, collections, keys and references; example sets
   checked against them; `check` and `show`.
2. Repositories and their operations; conditions; a question asked of
   an example set and answered.
3. Used from a system: a component keeps repositories and declares
   typed operations; steps are checked against them. Begins
   capabilities (system.md §10.2).
4. Scenarios: an activity run against repositories filled from an
   example set, with the records expected afterwards. The first
   functional test of a system.
5. A data model derived from a domain metamodel by a transformation.
6. Versions: a new data model related to the old; data carried over.

## 6. Iteration 1, proposed

*Outcome.* A reader given the reference writes the records and three
example rows of a small service at the first or second attempt, and
the tool catches a wrong type, a missing field and a reference to a
record that is not there.

*Built.* `NAME.data` documents read into OCaml types (D7);
`vivace check`; `vivace show FILE [TYPE or EXAMPLE SET]`; Library and
Stays written; a trial by a fresh agent.

*Not in it.* Repositories' operations, conditions, any link from a
system, derivation, versions.

## 7. Questions for the maintainer

1. **The surface.** A (words) or B (declarations)? *Cost of A:* longer
   to type; field names with spaces need care where they are used in
   conditions later. *Cost of B:* reads as code to a domain expert,
   and brings camel-case names that differ from the words used in the
   domain and the system. *Recommended:* A, with `a list of X` for
   collections. B's brackets could be accepted as another spelling
   later if the programming forms of activities call for it.
2. **Relation to the domain metamodel.** (a) Records are written by
   hand and may name the domain kind they stand for (`a copy` above is
   the domain's kind and also a record). (b) Records are derived from
   the domain's kinds and facts from the start. *Recommended:* (a)
   now, with a record allowed to say which kind it is a record of;
   (b) as increment 5, when there are two hand-written models to
   compare a derivation with.
3. **References.** Not ruled; see §7.3 below.
4. **Example data: where.** In the data document under `examples:`,
   or in files of their own. *Recommended:* in the document for
   increment 1; scenario files of their own from increment 4, which
   may name an example set to start from.
5. **Tables for examples.** Rows in a table with a heading, as
   sketched, or one record per block with `field: value` lines.
   *Recommended:* tables, with the block form allowed for a record
   with a nested list.

Ruled by D35: 1 words (a second, concise form later); 2 by hand,
naming the relation; 4 either place; 5 both forms.

### 7.3 References, in detail

When a loan has `copy: a copy`, either the loan points to a copy kept
elsewhere, or it holds the copy's values inside itself.

**Pointing (a reference).** The copy is a record of its own, in
`copies`. The loan holds only what tells that copy apart.

```
copies:
  | barcode | title       | condition |
  | B-104   | Middlemarch | good      |
loans:
  | copy  | member | due        |
  | B-104 | Ana    | 2026-12-22 |
```

Change the copy's condition and every loan sees it. A loan of `B-999`
is a fault: no such copy. Removing a copy that loans point to is a
question the model must answer.

**Holding inside.** An address has no life of its own; it is part of
a member.

```
a member has:
  name: text
  address: an address
an address has:
  street: text
  town: text
```

Two members at one address hold two addresses. Nothing can point to
an address. In an example it is written within its member.

**The options.**

- *R, the rule.* A field whose type has `told apart by:` points;
  one whose type has none is held inside. Nothing more is written.
  *Cost:* a record with a key cannot be held as it was at a moment.
  A sale that must keep the price and title as sold, though the
  title's record changes later, cannot be said. And adding a key to a
  type changes the meaning of every field of that type elsewhere.
- *E, every field says.* `copy: a copy, by reference`. *Cost:* more
  words on nearly every field, for a choice that is nearly always the
  one the rule would make.
- *M, the rule with one exception written.* As R, and a field may say
  that it keeps the values as they were: `title sold: a title, as it
  was`. *Cost:* one more form to learn; the action-at-a-distance cost
  of R remains.

*Recommended:* M. A reference says nothing of how it is stored (a
foreign key, a pointer, an address on a network), in keeping with D33.
