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
| 5. Open question | Where operation definitions are written |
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
| 3 | Define operations on the data, checked against the types and run on example data | Built, but written and run only from a system model: §5 |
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
lend {copy} to {member}
  gives: a loan
  ends: lent, already out
  already out when: exists(loans where copy = {copy} and returned on is missing)
  does:
    add loan: copy = {copy}, member = {member}, lent on = today, due = today + 21 days
```

An operation is a sentence with slots. A slot takes a record or a
plain value (`{phone: text}`); a part of the sentence in square
brackets may be left out. `gives:` is the type of its answer,
`ends:` its endings, `WAY when:` the condition for an ending, and
`does:` its body: primitive operations on repositories and values,
in the plain form. Each line is checked against the types with
nothing run. Two operations whose sentences one text could fit both
are refused where they are declared (D49).

An operation says nothing of who may ask for it or when.

*As built, this element is in the wrong place.* Operations are
written in a system document, beneath the component that offers
them, and can be run only by a scenario of a system. §5 asks where
they should be written. Specified meanwhile in
[reference/system.md](../reference/system.md), "What a component
keeps and can do" and "What an operation does, and scenarios".
Argued in R11 (D43), R12 (D45), R14 (D47), R18 (D50), R23 and R24
(D53).

### 3.7 What a fact of a domain means in the data

*Contributes:* the tie between a data model and a domain model. It
lets anything said in a domain's facts be judged on data.

A data model may name a domain (`domain: library`), a record may
say which kind of that domain it is a record of (`record of:
copy`), and a fact of the domain may be given the condition that
makes it so:

```
facts:
  {copy} is lent to {member}
    means: exists(loans where copy = {copy} and member = {member} and returned on is missing)
```

An operation may say which facts hold once it has ended in the
ordinary way (`makes true: {copy} is lent to {member}`); when the
operation is run, each such fact with a meaning is worked out on
the data and must be so. A meaning is checked with nothing run: it
must be a condition, and must speak of each kind its fact speaks
of.

This is a mapping between two models and may come to be a model of
its own (the charter's "delivers" mapping, D2); for now it is
written in the data model, the one document that names both.

Specified in reference/data.md, "What a fact of the domain means in
the records". Argued in R16, R17 (D48), R21, R22 (D52); F55.

## 4. What the model cannot say yet

| Gap | Seen in | Standing |
|---|---|---|
| Operations are written in a system document, and run only from one | §3.6 | Asked in §5 |
| "For each" of a list, in a body | R12, D32 | Next on D32's list; nothing proposed |
| The two written forms of a condition do not mix, and the plain form has no words | F47, F56, F60 | Waits for the grammar-to-model mapping (D46) |
| An operation whose body is other operations | R12.3 | Nothing proposed |
| Undoing what an operation did when a later one fails | R16.6 | Recorded |
| A record two levels inside, made in a body; totals other than `sum` | R17, R24 | Small; no example has needed them |
| Units (money, durations), and rules between fields of one record | R8 | Wait for the logic side of the fact notation (D31) |
| A data model derived from a domain model; versions | §1, rows 4 and 5 | Not begun |

## 5. Open question: where operation definitions are written

*Asked. Nothing here is built.*

By §1 an operation definition is an element of a data model. As
built it is not: `lend {copy} to {member}`, with its answer,
endings and body, is written in `library.system` beneath the
component `loans register`, and the only way to run it is a
scenario of that system. Three things follow that the definition
of §1 does not allow:

- a data model cannot be read, checked or tried without a system
  around it;
- an operation offered by two components would be written twice;
- the test of one operation (R17, "a scenario of one operation") is
  a part of the system model, though it speaks of nothing but data.

**Options.**

- (A) **Operations move to the data model.** A data document gains
  `operations:` with the definitions as they are now written. A
  component of a system then says which it offers, by their
  sentences, and nothing else about them. An example set may apply
  an operation as one of its changes and expect what follows, which
  is the test of one operation, now in the data model. *Cost:* the
  reader and the three example systems change; `can:` in a system
  becomes a list of names; an operation with no body yet (a system
  still in words) must be allowed in either place or be declared
  empty in the data model.
- (B) **Both places.** An operation may be defined in the data
  model or beneath a component. *Cost:* two homes for one element,
  and a rule for what happens when both define a sentence.
- (C) **As built**, with this document saying the element belongs
  here. *Cost:* the model and its notation disagree, and the three
  consequences above stay.

*Recommended:* A. It is what the definition says, it gives the data
model a test of its own, and it leaves a system's component saying
only what is the system's to say: who offers what.

One point to settle with A: an operation's `makes true:` (§3.7)
stays with the operation, since it ties the operation to a domain
and not to a system.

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
