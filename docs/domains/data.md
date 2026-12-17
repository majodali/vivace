# The data model domain

This document defines the data model domain as it now stands. The
domain stands on its own: a data model does not know how it is
used, and nothing here speaks of components, activities, steps or
scenarios. Those belong to the software system model, and how a
system uses a data model is defined there
([system.md §11](system.md#11-a-system-on-a-data-model)) (D55).

| Section | What it gives |
|---|---|
| 1. What a data model is | The definition, its boundary, and how far it has got |
| 2. Words used here | Each term the rest relies on, with an example |
| 3. The model | Its elements, one by one: what each says, why it is there, where it is specified and where it was argued |
| 4. What the model cannot say yet | The known gaps, in one place |
| 5. Where operations are written | The ruling (D56), what was built, and what was chosen in building |
| 6. How it got here | One line for each increment |

Beside it: the notation in full is in
[reference/data.md](../reference/data.md); every proposal with its
options, and every increment as it was built, is in
[data-record.md](data-record.md) (cited below as `R7`, `R12`);
rulings are in [decisions.md](../decisions.md) (`D35`); what trials
taught is in [findings.md](../findings.md) (`F45`).

## 1. What a data model is

A data model is a set of related data type definitions and other
elements that go with them: the collections in which data is kept,
conditions and questions over the data, example data, and
definitions of operations on the data. It describes the types and
structures an application uses ([terms.md](../terms.md), D25, D32).

**Its boundary.**

- It is not a domain model, which describes the world whatever the
  solution. A data model may say how it relates to one (§3.7), and
  that is its only tie to another model.
- It does not know who uses it. Which part of a system keeps a
  collection, who asks for an operation, in what order and to what
  end: none of that is in a data model.
- Primitive operations are assumed, not defined: arithmetic and
  comparison on simple values, and the basic operations on
  collections and other structured types (add, get, find, change,
  remove, count, sum, reach a field). A data model defines
  operations built from these (§3.6).

A mature data model lets its user do five things.

| # | A user can | State |
|---|---|---|
| 1 | Define types and how they relate, and have the tool find what is malformed or undecided | Built (§3.1 to §3.3) |
| 2 | Write example data, and ask questions of it | Built (§3.4, §3.5) |
| 3 | Define operations on the data, checked against the types and run on example data | Built: defined and checked here (§3.6, §5). Run only by a scenario of a system so far (§4) |
| 4 | Derive a first data model from a domain model by a transformation | Not begun |
| 5 | Relate a new version of a data model to the old, and carry data over | Not begun |

## 2. Words used here

The examples are from `examples/systems/library.data`.

| Word | Meaning | Example |
|---|---|---|
| **Type** | What a value may be: a simple type, a collection, or a record | `date`; `a list of text`; `a loan` |
| **Record** | A type with named fields | `a loan has: copy, member, lent on, due` |
| **Repository** | A named collection in which records of some types are kept | `loans register: keeps loans` |
| **Example set** | Named records written out as tables, checked against their types | `examples: a quiet week` |
| **Condition** | Something that is so or not so of the data. One model (§3.5), two written forms: in words, and the *plain form* with signs and brackets | `due is before 2026-12-20`; `due < 2026-12-20` |
| **Question** | Records of one type, or a count of them, where a condition holds | `loans where returned on is missing` |
| **Operation** | A named thing that can be done to the data, defined as a sentence with slots | `lend {copy} to {member}` |
| **Slot** | A place in an operation's sentence for a record or a plain value | `{copy}`, `{phone: text}` |
| **Answer** | What an operation gives back | `gives: a loan` |
| **Ending** | One of the named ways an operation can end | `ends: lent, already out` |
| **Body** | What an operation does, in primitive operations | `add loan: copy = {copy}, ...` |
| **Fact** | A sentence of a domain model about things of the world | `the copy is lent to the member` |
| **Meaning** (of a fact) | The condition on the data that makes the fact so | `exists(loans where copy = {copy} and ...)` |

## 3. The model

Each element says what it contributes, shows its notation in a line
or two, and points to its specification and its argument.

### 3.1 Types, records and fields

*Contributes:* the shape of the data. Every other element is about
values of these types.

A record has named fields. A field's type is a simple type (`text`,
`number`, `date`, `yes or no`, `one of good, worn, withdrawn`), a
collection (`a list of`, `a set of`, `a map from ... to ...`), or
another record. After the type a field may say `if any` (it may be
missing), `immutable` (it never changes), `unique`, or `numbered
from J-1` (the next is given when a record is added). Any place may
be `unknown` or `to be decided`.

Specified in reference/data.md, "A record" and "Types". Argued in
R4 (words, not declarations, D35), R7, R8 (D37), R14 (numbering,
D47).

### 3.2 Identity, and how records relate

*Contributes:* what makes two records different, and what one
record is to another. This decides what example data may contain
and what a removal does.

`identified by: barcode` tells records of a type apart; there may
be several such lines. Between two records there are three
relationships:

| Relationship | Written | Meaning |
|---|---|---|
| Held inside | `address: an address`, an address not being identified | Part of its holder, with no life of its own |
| Points to | `member: a member` | Two records with lives of their own; one pointed to cannot be removed |
| Belongs to | `title: belongs to a title` | Identified, but exists only while its owner does; removed with it |

`a private copy of X` keeps the values as they were. The other way
along a pointer is declared where it is wanted (`loans: every loan
whose member is this member`). A rule across records that is a
choice and not a consequence of the types ("when a customer leaves,
remove their bicycles") is not on a type; it is written in an
operation (§3.6).

Specified in reference/data.md, "Pointed to, or held inside" to
"When a record that is pointed to is removed". Argued in R7.3
(D36), R9 (D39, D40), R10 (D41, D42).

### 3.3 Repositories

*Contributes:* where records are kept, so that there is something
for a question to be asked of and for an operation to change.

```
repositories:
  catalogue: keeps titles, copies, holds
  loans register: keeps loans
```

A repository has the primitive operations of a kept collection:
add, get by identity, find where a condition holds, change, remove.
A record that is not identified is kept inside its holder.

Specified in reference/data.md, "Repositories". Argued in R9 (D38).

### 3.4 Example sets

*Contributes:* concrete data, checked against the types. It is what
a question is asked of and what an operation is tried on.

An example set is tables of records under a name. A set may begin
as another and state changes (`add`, `change`, `remove`), each
checked for type, identity and pointers. It may say `today:` and
may `expect:` the answers to questions.

Specified in reference/data.md, "Examples", "Expecting answers",
"An example set that begins as another". Argued in R7, R9 (D38).

### 3.5 Conditions and questions: one model, two written forms

*Contributes:* the single language in which anything is said to be
so of the data, or worked out from it. Questions, an operation's
conditions and body, and a fact's meaning all use it, so each is
checked the same way with nothing run. It is also where the assumed
primitive operations on values and collections live.

A condition or value is a tree (`lib/expr.ml`): fields, values,
comparisons, sums and differences, `and`, `or`, `not`, records with
a condition, `count`, `exists`, `sum`, a field of each of a list,
`this` for the record at hand. A tree is checked against the types,
fitted to a field, or worked out on data. Two written forms read to
it: words (`returned on is missing and due is before 2026-12-20`)
and the plain form (`returned on is missing and due < 2026-12-20`).
A question may be written in either and named; a named question may
stand inside another in the plain form.

Specified in reference/data.md, "Questions and conditions". Argued
in R14 and R15 (D47), R16 and R17 (D48), R21 and R22 (D52). The two
forms cannot be mixed in one condition (§4).

### 3.6 Operations

*Contributes:* what can be done to the data beyond the primitives,
defined once, typed, and able to be run. It is also the home of a
rule across records that the types do not imply (§3.2).

```
operations:
  lend {copy} to {member}
    gives: a loan
    ends: lent, already out
    already out when: exists(loans where copy = {copy} and returned on is missing)
    does:
      add loan: copy = {copy}, member = {member}, lent on = today, due = today + 21 days
```

Operations are defined in the data model, so that what keeps its
data consistent and correct is said with the data and nowhere else
(D56).

An operation is a sentence with slots. A slot takes a record or a
plain value (`{phone: text}`); a part of the sentence in square
brackets may be left out. `gives:` is the type of its answer,
`ends:` its endings, `WAY when:` the condition for an ending, and
`does:` its body: primitive operations on repositories and values,
in the plain form. Each line is checked against the types with
nothing run.

An operation says nothing of who may ask for it or when.

An operation that cannot be defined within one data model, as
when it needs more than one keeper of data, is not an operation of
a data model: whoever uses the data model describes it in their own
terms (D56).

The check of a data model reads each of its operations against the
types. Specified in [reference/data.md](../reference/data.md),
"Operations". Argued in R11 (D43), R12 (D45), R14 (D47), R18 (D50),
R23 and R24 (D53); where it is written, D56 (§5).

## 4. What the model cannot say yet

| Gap | Seen in | Standing |
|---|---|---|
| An operation is run only by a scenario of a system: an example set cannot yet apply one and expect what follows | §5 | Proposed with D56's option A; not designed |
| An operation's `makes true:` can name only a fact of the domain the data model names | §5 | Chosen in building; open to correction |
| "For each" of a list, in a body | R12, D32 | Next on D32's list; nothing proposed |
| The two written forms of a condition do not mix, and the plain form has no words | F47, F56, F60 | Waits for the grammar-to-model mapping (D46) |
| An operation whose body is other operations | R12.3 | Nothing proposed |
| Undoing what an operation did when a later one fails | R16.6 | Recorded |
| A record two levels inside, made in a body; totals other than `sum` | R17, R24 | Small; no example has needed them |
| Units (money, durations), and rules between fields of one record | R8 | Wait for the logic side of the fact notation (D31) |
| Several repositories of one type are two names for one collection | D60 | Proposed in §4.1 |
| A data model derived from a domain model; versions | §1, rows 4 and 5 | Not begun |

### 4.1 Open proposal: several repositories of one type

*Asked. Nothing here is built.*

**The purpose.** Ruled in principle (D60): "The rule that a data
type can only have one repository is not accurate - different
components could keep different repositories for the same data if
needed." A model should be able to say that loans are kept in a
register and, separately, in an archive.

**What is true as built.** A data document may already list one
record under two repositories; nothing refuses it. But the records
of an example set are held by type, not by repository: there is one
set of loans, whatever the repositories say. A question (`loans
where ...`) and a body (`add loan: ...`) speak of the type. So two
repositories of one type are two names for one collection, which is
not what is meant.

**What must be chosen.**

**(a) What a question or a body means where a type has several
repositories.**

- (A) It names the repository: `loans in archive where ...`, `add
  loan to archive: ...`. Where a type has one repository nothing
  changes and nothing is added. Where it has several and none is
  named, the line is refused, not resolved (D49).
- (B) A question with no repository is over all of them together; a
  body must still name one.
- (C) An operation says once which repositories it works on.

*Recommended:* A.

**(b) Identity.** What identifies a record does so within one
repository: the same loan may be in the register and in the
archive. *Recommended:* so; a field that points to a record then
says, where the type has several repositories, which one it means,
and is refused if it does not.

**(c) Example sets** give the records of each repository, where a
type has several: a table headed by the repository in place of the
type.

**Cost of building.** The state a question is asked of and a body
is run on becomes one collection for each repository; the reader of
examples, the questions and the bodies all change. No example needs
it yet.

## 5. Where operations are written

*Ruled (D56) and built.*

Until D56 an operation was written in a system document, beneath
the component that offered it. Three things followed that the
definition of §1 does not allow: a data model's operations could
not be read or checked without a system around it; an operation
offered twice would be written twice; and nothing kept a change to
the data in one place. The maintainer ruled that operations are
defined as part of a data model, to maintain its consistency and
correctness and to provide encapsulation.

**What was built.**

- A data document has `operations:`, each operation written as in
  §3.6.
- `vivace check` of a data model reads every operation against the
  types: slots, answer, endings, conditions and each line of a body.
- `vivace show` of a data model lists its operations in full.

**Chosen in building, open to correction.**

- An operation's `makes true:` stays with the operation. The facts
  it may name are those of the domain the data model names. A fact
  that only a user of the data model declares cannot stand there:
  the library example's "has been reminded" fact moved to its
  domain for this reason.
- Two operations whose sentences one text could fit both are not
  refused in the data model itself, only where one keeper offers
  both.

**Not built.** An example set that applies an operation and expects
what follows: the test of one operation, in the data model. It is
still written as a scenario of a system (§4).

## 6. How it got here

Increments 3 to 9 were built for a system's use of a data model;
the rows below give only what each added to the data model itself.
The other half of each is in
[system.md §11.7](system.md#117-how-it-got-here).

| Step | What it added to the data model | Ruled | Record |
|---|---|---|---|
| Iteration 1 | Types, records, identity, pointing and holding inside, example sets (§3.1, §3.2, §3.4) | D35, D36, D37 | R6 to R8 |
| Iteration 2 | Repositories, questions, changes, expectations (§3.3 to §3.5) | D38 to D40 | R9 |
| Relationships | `belongs to`; rules across records kept off types (§3.2) | D41, D42 | R10 |
| Increment 3 | Operations as sentences with typed slots, answers and endings (§3.6) | D43 | R11 |
| Increment 4 | Operation bodies (§3.6) | D45, D46 | R12, R13 |
| Increment 5 | One expression model; plain values in slots; numbering (§3.5, §3.6) | D47 | R14, R15 |
| Increment 6 | Questions on the one model; a fact's meaning; an optional part of a sentence (§3.5 to §3.7) | D48, D50 | R16 to R18 |
| Increment 8 | `this`; a question inside a question (§3.5) | D52 | R21, R22 |
| Increment 9 | A record held inside, made in a body (§3.6) | D53 | R23, R24 |
| D55 | The domain defined apart from the system model; this document rewritten | D55 | |
| D56 | Operations defined in the data model, and checked there (§3.6, §5) | D56 | |
