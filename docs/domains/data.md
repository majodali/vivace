# The data model domain

This document defines the data model domain as it now stands. It is
ordered by what the model is, not by when each part was built.

| Section | What it gives |
|---|---|
| 1. Purpose | What the domain is for, and how far it has got |
| 2. Words used here | Each term the rest relies on, with an example |
| 3. The model | Its parts, one by one: what each says, why it is there, where it is specified and where it was argued |
| 4. What the model cannot say yet | The known gaps, in one place |
| 5. Open proposal | The one thing waiting for a ruling |
| 6. How it got here | One line for each increment and trial |

Beside it: the notation in full is in
[reference/data.md](../reference/data.md) and
[reference/system.md](../reference/system.md); every proposal with
its options, and every increment as it was built, is in
[data-record.md](data-record.md) (cited below as `R7`, `R12`);
rulings are in [decisions.md](../decisions.md) (`D35`); what trials
taught is in [findings.md](../findings.md) (`F45`).

## 1. Purpose

The data model domain says what data a software system keeps and
passes: the types and structures an application uses (records,
collections, questions, what is kept where). It is narrower than
the modeling system, and it is not a domain model, which describes
the world whatever the solution ([terms.md](../terms.md), D25,
D32).

Within the prototype it has one job: to make a model of a system
something that can be **run and tested**, not only read. A system
model says who asks whom for what ([system.md](system.md)). With a
data model beside it, the same activities can be checked against
typed operations and then run on example records, so that a
scenario is both an explanation and a functional test (D33).

A mature data model lets its user do five things. The first three
are built; the last two are not begun.

| # | A user can | State |
|---|---|---|
| 1 | Say what records a system keeps, and have the tool find what is malformed or undecided | Built (§3.1 to §3.3) |
| 2 | Write example records, and ask questions of them | Built (§3.4, §3.5) |
| 3 | Say what a component keeps and can do, and run an activity of the system on example records, with what is expected afterwards | Built, with one gap that §5 proposes to close (§3.6 to §3.9) |
| 4 | Derive a first data model from a domain model by a transformation | Not begun |
| 5 | Relate a new version of a data model to the old, and carry data over | Not begun |

## 2. Words used here

The examples are from `examples/systems/library.data` and
`library.system`.

| Word | Meaning | Example |
|---|---|---|
| **Record** | A named thing with named fields | `a loan has: copy, member, lent on, due` |
| **Repository** | Where records of some types are kept | `loans register: keeps loans` |
| **Example set** | Named records written out as tables, checked against their types | `examples: a quiet week` |
| **Question** | Records of one type, or a count of them, where a condition holds | `loans where returned on is missing` |
| **Condition** | Something that is so or not so of records. One model (§3.5), two written forms: in words, and the *plain form* with signs and brackets | `due is before 2026-12-20`; `due < 2026-12-20` |
| **Fact** | A sentence of the domain model about things of the world | `the copy is lent to the member` |
| **Meaning** (of a fact) | The condition on the records that makes the fact so | `exists(loans where copy = {copy} and ...)` |
| **Component** | A part of a system that keeps repositories and can be asked to do things | `loans register` |
| **Operation** | One thing a component can do, declared as a sentence with slots | `lend {copy} to {member}` |
| **Slot** | A place in an operation's sentence for a record or a plain value | `{copy}`, `{phone: text}` |
| **Answer** | What an operation gives back to whoever asked | `gives: a loan` |
| **Ending** | One of the named ways an operation can end | `ends: lent, already out` |
| **Body** | What an operation does to the records, so that it can be run | `does: add loan: copy = {copy}, ...` |
| **Activity** | Exchanges between the participants of a system toward a goal | `activity Borrow a copy` |
| **Step** | One line of an activity: someone asks or tells someone something. When it is addressed to a component and its words fit one of that component's operations, the step is that operation being asked for, with the step's things in the slots | `member asks loans register: lend the copy to the member` |
| **Thing of an activity** | Something the steps may speak of by name. It exists from the start (`concerns: a copy, the member`), or is a value a participant gives in a step (`the phone`), or is the answer of an earlier step | `the copy`, `the loan` |
| **Scenario** | One run of an activity on an example set, with what is given and what is expected | `scenario Tom asks twice` |

## 3. The model

Each part says what it contributes, shows its notation in a line or
two, and points to its specification and its argument.

### 3.1 Records and their fields

*Contributes:* the shape of the data. Everything else in the model
is about records.

A record has named fields. A field's type is a simple type (`text`,
`number`, `date`, `yes or no`, `one of good, worn, withdrawn`), a
collection (`a list of`, `a set of`, `a map from ... to ...`), or
another record. After the type a field may say `if any` (it may be
missing), `immutable` (it never changes), `unique`, or `numbered
from J-1` (the tool gives the next). A record may say which kind of
the domain it is a record of (`record of: copy`). Any place may be
`unknown` or `to be decided`.

Specified in reference/data.md, "A record" and "Types". Argued in
R4 (words, not declarations, D35), R7, R8 (D37), R14 (numbering,
D47).

### 3.2 Identity, and how records relate

*Contributes:* what makes two records different, and what one
record is to another. This decides what an example may contain and
what a removal does.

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
whose member is this member`). Rules of the business across records
("when a customer leaves, remove their bicycles") are not on types;
they are written in operation bodies (§3.6).

Specified in reference/data.md, "Pointed to, or held inside" to
"When a record that is pointed to is removed". Argued in R7.3
(D36), R9 (D39, D40), R10 (D41, D42).

### 3.3 Repositories

*Contributes:* where records live, which is what a component of a
system can then be said to keep.

```
repositories:
  catalogue: keeps titles, copies, holds
  loans register: keeps loans
```

Every repository can add, get by identity, find where a condition
holds, change and remove. A record that is not identified is kept
inside its holder.

Specified in reference/data.md, "Repositories". Argued in R9 (D38).

### 3.4 Example sets

*Contributes:* concrete data, checked against the types. They are
what questions are asked of and what scenarios start from.

An example set is tables of records under a name. A set may begin
as another and state changes (`add`, `change`, `remove`), each
checked for type, identity and pointers. It may say `today:` and
may `expect:` the answers to questions.

Specified in reference/data.md, "Examples", "Expecting answers",
"An example set that begins as another". Argued in R7, R9 (D38).

### 3.5 Conditions and questions: one model, two written forms

*Contributes:* the single language in which anything is said to be
so of the records. Questions, an operation's guards and body, a
fact's meaning and a scenario's expectations all use it, so each is
checked the same way with nothing run.

A condition or value is a tree (`lib/expr.ml`): fields, values,
comparisons, `and`, `or`, `not`, records with a condition, `count`,
`exists`, `sum`, a field of each of a list, `this` for the record
at hand. A tree is checked against the types, fitted to a field, or
worked out on records. Two written forms read to it: words
(`returned on is missing and due is before 2026-12-20`) and the
plain form (`returned on is missing and due < 2026-12-20`). A
question may be written in either and named; a named question may
stand inside another in the plain form.

Specified in reference/data.md, "Questions and conditions". Argued
in R14 and R15 (D47), R16 and R17 (D48), R21 and R22 (D52). The two
forms cannot be mixed in one condition, which three trials have
marked (§4).

### 3.6 Operations: what a component can do

*Contributes:* the typed interface between a system's activities
and its data. This is where the system model and the data model
meet.

In a system that names a data model, a component says what it
keeps and what it can do:

```
  loans register:
    keeps: loans register
    can:
      lend {copy} to {member}
        gives: a loan
        ends: lent, already out
        already out when: exists(loans where copy = {copy} and returned on is missing)
        does:
          add loan: copy = {copy}, member = {member}, lent on = today, due = today + 21 days
        makes true: {copy} is lent to {member}
```

An operation is a sentence with slots. A slot takes a record or a
plain value (`{phone: text}`); a part of the sentence in square
brackets may be left out. `gives:` is its answer, `ends:` its
endings, `WAY when:` the condition for an ending, `does:` its body,
`makes true:` the facts of the domain that hold afterwards. Two
sentences that a step could fit both are refused where declared
(D49).

Specified in reference/system.md, "What a component keeps and can
do" and "What an operation does, and scenarios". Argued in R11
(D43, D44), R12 (D45), R18 (D50), R23 and R24 (D53).

### 3.7 What a fact of the domain means in the records

*Contributes:* the join between the three models. A domain's fact,
an operation's `makes true:` and an activity's `needs:` and
`achieves:` are all judged on the same records.

```
facts:
  {copy} is lent to {member}
    means: exists(loans where copy = {copy} and member = {member} and returned on is missing)
```

With a meaning given, the fact may be written by its words wherever
a condition stands in a system; a scenario checks what an operation
makes true after its body has run, and works out what an activity
needs at its start and achieves at its end.

Specified in reference/data.md, "What a fact of the domain means in
the records". Argued in R16, R17 (D48), R19, R20 (D51), R21 to R24
(D52, D53); F55.

### 3.8 Activities on the data

*Contributes:* the check that an activity, written as steps between
participants, asks only for what components can do, with things of
the right types.

A step addressed to a component is matched to one of its
operations, and the things it names must fit the slots. The things
an activity may name come from three places: `concerns:` (what
exists at the start), a value a participant gives in a step, and
the answer of an earlier step, named beneath it:

```
  member asks loans register: lend the copy to the member
    gives: the loan
  member asks loans register: extend the loan by a week
```

The third is built only for an answer that is a single record and
is always there. §5 proposes the rest.

Specified in reference/system.md, "The answer of a step". Argued in
R12.1, R12.2 (D45), R14 (D47).

### 3.9 Scenarios

*Contributes:* the functional test. This is the capability the
domain exists for within the prototype (D33).

```
scenario Tom gets the copy Ana brings back
  of: Get a title that is out
  from: before Tom asks
  today: 2026-12-10
  the copy: B-104
  the member: M-9
  expect:
    ends: done
    still out: B-104 / 2026-12-10
```

A scenario runs an activity's steps in order on an example set. It
gives the things that exist at the start, the choices participants
make, and how a step ends where the model does not yet say. A need
that is not so refuses the activity before anything changes, and a
scenario can expect that. `expect:` holds the ending and the
answers to questions. `show` gives the run step by step. After the
scenarios, `check` lists what none of them tested: activities,
operations, endings, `when` blocks. A scenario may also be of one
operation alone.

Specified in reference/system.md, "What an operation does, and
scenarios". Argued in R12.4, R13 (D45, D46), R16 to R24 (D48 to
D53); F45, F57.

## 4. What the model cannot say yet

| Gap | Seen in | Standing |
|---|---|---|
| An activity cannot use an operation's answer unless it is one record that is always there | F34, F56, F60 | Proposed in §5 |
| "For each" of a list, in a step or a body | R12, D32 | Next on D32's list; nothing proposed |
| A component opened up into inner components, with an operation's body as an activity inside it | R12.3 (B) | Later; bodies in the plain form stand meanwhile |
| The two written forms of a condition do not mix, and the plain form has no words | F47, F56, F60 | Waits for the grammar-to-model mapping (D46) |
| Undoing what was done when an activity stops part-way | R16.6 | Recorded; a rule of the business |
| A record two levels inside, made in a body; totals other than `sum` | R17, R24 | Small; no example has needed them |
| A `when` block shown to be unreachable | R23.3 | Would need the reasoning paused by D31 |
| A data model derived from a domain model; versions | §1, rows 4 and 5 | Not begun |

## 5. Open proposal: an activity uses what its operations give back

*Asked. Nothing here is built.*

### 5.1 The purpose

The domain's job is to run an activity on data (§1). To run, each
step must know which records and values it is about. They reach an
activity in three ways (§3.8): it starts with them, a participant
gives them, or an operation gives them back. The third way is the
ordinary one in any real activity (find something, then act on what
was found), and it is the one the model mostly lacks: a step may
name its operation's answer only when the answer is a single record
that is always there.

The cost has been the same in three trials (F34, F56, F60). Authors
worked round it by declaring, as existing at the start, things the
activity is supposed to find or create, and then having each
scenario supply them by hand. Two activities of the library show
it:

- **Bring a copy back.** The desk asks the catalogue whether the
  title is held. If it is, the copy is set aside for the member who
  holds it. The operation gives `a hold, if any`. The step cannot
  name it, so the activity declares "the member" in `concerns:` and
  every scenario names one, even the scenario in which nobody is
  waiting.
- **Join the library.** A newcomer asks to join; the desk enrols
  them, which gives a member record. That record is the newcomer,
  and nothing says so: the activity has a participant and a record
  that are one person, unlinked.

A scenario that supplies by hand what the activity should have
found tests less than it appears to. The proposal is done when both
activities are written with nothing in `concerns:` but what exists
at the start, and their scenarios give only that.

### 5.2 The rule proposed

One rule, in place of the present restriction:

> A step may name the answer of its operation, whatever the
> operation says it gives. From then on the name is a thing of the
> activity, with the type the operation declares. Where it may be
> used follows from that type, and is checked with nothing run.

What "follows from the type" means differs for four kinds of
answer. Each is a consequence of the rule, and each needs one
choice of notation:

| The answer is | So the name may be used | To choose |
|---|---|---|
| A record that may not be there (`a hold, if any`) | Only where it is known to be there | How the model knows: §5.3 |
| A record with fields that point to others | And so may what it points to | How a step says that: §5.4 |
| A record that is someone already taking part | As that participant, and the participant as it | How the step says who it is: §5.5 |
| A plain value, or a list | Where a value stands; a list where "for each" stands | Whether now: §5.6 |

### 5.3 An answer that may not be there

- (A) The operation says with which of its endings it gives the
  record: `ends: held, not held` and `gives: a hold when held`. The
  step names it (`gives: the hold`), and `the hold` may be used
  only inside the step's `when held:` block. A body that ends
  `held` without giving one is a problem. *Cost:* such an operation
  must have endings.
- (B) A branch of its own beneath the step: `when there is a hold:`
  and `when there is none:`. *Cost:* a second kind of branch beside
  `when WAY:`, and two ways to say one thing where the operation
  has endings too.
- (C) The name may be used anywhere, and a run that finds none
  refuses the step. *Cost:* found only by a scenario that happens
  to go that way, against checking with nothing run.

*Recommended:* A. Presence is already what an ending is for, and
the reason there is none then has a name.

### 5.4 What the answer points to

With the hold named, the member who waits is the hold's `member`
field.

- (A) A step's words may reach through a field that points: `the
  hold's member`, wherever a thing is named, to any depth. It is
  the words for `{hold}.member` of the plain form. What stands
  before `'s` must be a thing of the activity and what follows a
  field of its record, or the line is refused (D49). *Cost:* one
  new form in a step's words.
- (B) Named where given: `gives: the hold, the member of the hold`.
  *Cost:* a line for every such use.
- (C) Not at all: the scenario gives the member, as now.

*Recommended:* A.

### 5.5 An answer that is someone already taking part

- (A) The step says who it is, in the form `concerns:` already has
  for a participant who is a thing: `gives: the newcomer (a
  member)`. From that step on the newcomer is that record. *Cost:*
  one form with two uses: in `concerns:` the record exists at the
  start, here it begins to.
- (B) In words: `gives: the member, who is the newcomer`. *Cost:* a
  second form for one idea.
- (C) On the `users:` line (`newcomer (a member)`), with `gives:
  the newcomer`. *Cost:* it says of every activity what is true
  only after this one has run.
- (D) Not at all.

*Recommended:* A.

### 5.6 A plain value, or a list

- A plain value (`gives: the fee`) used by later steps where a
  value stands, as a value a participant gives already is.
  *Recommended:* now; it is the rule with nothing added.
- A list (`gives: the overdue loans`). It has no use until a step
  can say "for each" (§4). *Recommended:* with that, not now.

### 5.7 What is asked

1. The rule of §5.2.
2. §5.3: A, B or C.
3. §5.4: A, B or C.
4. §5.5: A, B, C or D.
5. §5.6: plain values now, lists later.

Order recommended, if approved: §5.3 with §5.4 (together they are
"Bring a copy back"), then §5.5 ("Join the library"), then §5.6;
then a trial that rewrites both activities and their scenarios, as
§5.1 says.

## 6. How it got here

| Step | What it added to the model | Ruled | Record | Trial and findings |
|---|---|---|---|---|
| Iteration 1 | Records, types, identity, pointing and holding inside, example sets (§3.1, §3.2, §3.4) | D35, D36, D37 | R6 to R8 | `usability/data-3` |
| Iteration 2 | Repositories, questions, changes, expectations (§3.3 to §3.5) | D38 to D40 | R9 | `usability/data-4` |
| Relationships | `belongs to`; business rules kept off types (§3.2) | D41, D42 | R10 | |
| Increment 3 | A component keeps and can do; steps checked against operations (§3.6, §3.8) | D43, D44 | R11 | `usability/system-3`; F41 to F44 |
| Increment 4 | Operation bodies; a step's answer named; scenarios (§3.6, §3.8, §3.9) | D45, D46 | R12, R13 | `usability/system-4`; F45 to F48 |
| Increment 5 | One expression model; plain values in slots; numbering (§3.5, §3.6) | D47 | R14, R15 | `usability/system-5`; F49 to F52 |
| Increment 6 | Questions on the one model; a fact's meaning; a scenario of one operation; an optional part of a sentence (§3.5 to §3.7, §3.9) | D48, D50 | R16 to R18 | `usability/system-6`; F55, F56 |
| Increment 7 | A fact wherever a condition stands; needs and achieves worked out; what no scenario tested (§3.7, §3.9) | D51 | R19, R20 | `usability/system-7`; F57, F58 |
| Increment 8 | An activity refused by an unmet need; `this`; a question inside a question (§3.5, §3.9) | D52 | R21, R22 | `usability/system-8`; F59, F60 |
| Increment 9 | Conditions under `needs:` and `achieves:`; a record held inside made in a body; a scenario decides how a step ends (§3.6, §3.9) | D53 | R23, R24 | Not yet trialled |
