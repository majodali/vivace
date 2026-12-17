# The data model domain

Status: iteration 1 built (2026-12-15); see §8. D32 put this domain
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

Ruled by D36: M, written `a private copy of X`, with `immutable`.

## 8. Iteration 1, as built

`lib/data.ml` reads a `NAME.data` document into OCaml types. `vivace
check` and `vivace show FILE [RECORD or EXAMPLE SET]` work on it.
Examples: `examples/systems/library.data`, `stays.data`. Reference:
[reference/data.md](../reference/data.md). Trial:
`usability/data-3/results.md` (sound at the third check; eight
faults, seven fixed, one the trial's own).

The outcome was met in part: the subject wrote records and examples
at the third attempt, not the first or second, for want of a spelling
that now exists. The three catches (wrong type, missing field,
pointer to nothing) were each understood from the message.

Not built: examples in a file of their own. Not checked: a private
copy against what it was copied from; anything of `immutable`.

### Questions from the trial

1. **Unique apart from identity.** A customer unique by phone and by
   email; and a bicycle that names its owner by phone number reads
   poorly. *Options:* (a) `unique: FIELD` beside `told apart by:`;
   (b) several `told apart by:` lines, each a way to tell records
   apart, the first used to point. *Recommended:* (b); it adds no
   word and says what an SME means, "you can find a customer by phone
   or by email".
2. **A private copy of part of a record.** *Options:* (a) `a private
   copy of a part's name and price`; (b) leave it, and write a small
   record of one's own (`a part used has: name, price, quantity`).
   *Recommended:* (b) for now; it needs nothing new, and (a) can be
   added when the cost of (b) is seen.
3. **Where a private copy came from.** *Options:* (a) nothing, as now;
   (b) an example's private copy must match a record of that type in
   what tells it apart, unless marked otherwise. *Recommended:* (a),
   with the origin written as a pointer beside the copy when it
   matters (`part: a part` and `as charged: a private copy of a
   part`).
4. **A table beneath a field**, for a short list of small records
   held inside. *Recommended:* yes; D35.5 already allows both forms
   at the top, and the same reasoning holds one level down.
5. Frozen from a moment, rules between fields, and units (money,
   whole numbers, durations) wait for conditions and the logic model.

Ruled by D37 and built: `identified by:`, compound and secondary;
`unique`; one's own record for a partial copy; nothing checked of a
copy's origin; a table beneath a field. `told apart by:` in the
sketches above is the earlier spelling.

## 9. Iteration 2, as built

Repositories, questions and conditions, example sets made from
others by changes, and expectations (D38). Reference:
[reference/data.md](../reference/data.md). Trial:
`usability/data-4/results.md` (accepted at the first check; eight
faults, all addressed).

`immutable` now means something: a change to such a field is refused.
A question is checked against the types before it is asked.

Not built: questions that take a value when asked; comparing two
fields; asking about each of a list held inside; totals; what happens
to pointers on removal other than refusal; examples in a file of
their own.

### Questions from the trial

1. *(Ruled and built, D39.)* **Who points to a record.** "Customers who have no bicycles" and
   "a customer's jobs" cannot be asked. *Options:* (a) a condition on
   what points here: `customers where no bicycle's owner is this
   customer`; (b) declare the other direction on the record, as a
   named view: `bicycles: every bicycle whose owner is this
   customer`, then `customers where bicycles is empty`.
   *Recommended:* (b). It is said once, it reads well in the record,
   and every question after it is simple. It costs one more kind of
   line in a record.
2. **Another name for a record** ("jobs" for "repair jobs").
   *Recommended:* allow `a repair job (repair jobs, also jobs) has:`.
3. **A shop owner's words** ("has no email", "costs more than").
   *Recommended:* not now. Each added synonym is one more thing that
   may or may not work; the sentence model (later) is where this
   belongs.
4. **What happens when a pointed-to record is removed.** Today:
   refused. The designer should be able to say otherwise (D36: "the
   ultimate choice must be put in the hands of the designer").
   *Options on the pointing field:* refuse (default); remove the
   pointing record too; clear the field (only if `if any`).
   *Recommended:* say it on the field when it is not the default,
   in words to be chosen with you.

Ruled by D40: 2 and 3 held off; 4 built.

## 10. Relationships

Proposed after D41; every recommendation of §10.4 was approved and
built (D42).

### 10.1 The principle

A type says what a record is. What happens across records when one
is removed or moved is of two sorts:

- It follows from what the record *is*: a record defined in terms of
  another cannot outlive it. That belongs on the type.
- It is a choice of the business: "when a customer leaves, remove
  their bicycles". That belongs with the repositories and the system,
  as a rule or as steps of an activity.

### 10.2 Three kinds of relationship

| Kind | Written | Meaning |
|---|---|---|
| **Held inside** (exists) | `address: an address`, where an address is not identified | Part of its holder, with no name of its own |
| **Belongs to** (new) | `owner: belongs to a customer` | An identified record defined in terms of another: a weak entity. It is kept and pointed to, and it exists only while what it belongs to exists |
| **Points to** (exists) | `mechanic: a member of staff` | Two records with lives of their own. The one pointed to cannot be removed while pointed to; anything else is a business rule |

Modifiers on a relationship, as the maintainer set out:

| | Said by | Default |
|---|---|---|
| May there be none | `, if any` (exists) | There must be one |
| May it change to another | `immutable` (exists) | It may change (be transferred) |

### 10.3 Where business rules go

Not on a type. Until the system can state them (increment 3: steps of
an activity that name a repository's operations), an example set
states the removals one after another, in order, and integrity
refuses any that come too early.

### 10.4 Questions, as they were put

1. **Withdraw the two phrases of D40** (`removed with`, `cleared
   when`) from fields. *Recommended:* yes. Cost: the example of a
   customer leaving becomes three lines where it was one, until
   rules exist.
2. **The word for composition.** (a) `owner: belongs to a customer`;
   (b) `owner: a customer, as its part`; (c) the modelling words,
   `owner: composition of a customer`. *Recommended:* (a). It is what
   an SME says, and it reads the right way round: the bicycle belongs
   to the customer. Cost: it says nothing to a data modeller looking
   for "composition" until the reference tells them.
3. **What `belongs to` means on removal.** (a) Removing the owner
   removes what belongs to it, by definition. (b) Removing the owner
   is refused while anything belongs to it; the belonging only
   forbids the part from existing alone. *Recommended:* (a): it is
   the one lifecycle rule that follows from the type, and (b) is no
   different from pointing.
4. **The modifiers.** Keep `if any` and `immutable`, or add
   `required`, `optional`, `transferable`? *Recommended:* keep the
   two there are, and no new words, since one pair of words then
   covers every field. But `immutable` reads wrongly before a record:
   `owner: an immutable customer` seems to say the customer never
   changes. *Proposed:* for a relationship, write it after: `owner:
   belongs to a customer, immutable`, and consider the same position
   for every field (`lent on: date, immutable`), which would match
   `, if any` and `, unique`.
5. **More kinds** (aggregation, many-to-many with its own data,
   ordered). *Recommended:* none until an example needs one.

## 11. Increment 3, as built

D43. A system names a data model (`data: NAME`); a component `keeps:`
repositories and says what it `can:` do, each operation a sentence
with slots that are records; steps addressed to it are checked
against those sentences. The notation is in
[reference/system.md](../reference/system.md#what-a-component-keeps-and-can-do),
the example in `examples/systems/library.system`.

This begins capabilities (system.md §10.2). What it leaves for
increment 4 (scenarios): an operation says which records it adds,
changes, removes or reads, and not which ones or how. To run an
activity against a repository, an operation needs a body: the
repository operations of §3 (add, get by key, find where, change,
remove) applied to its slots. That is also where a business rule
such as "when a customer leaves, remove their bicycles" is written
(§10.3).

## 12. Increment 4, proposed

Scenarios: an activity run against repositories filled from an
example set, with what is expected afterwards (D33). Three things are
missing before an activity can be run. Each is put with options and
a recommendation; none is built.

### 12.1 The answer of a step, used later

*Today.* Everything an activity speaks of is declared at its top,
whether it exists yet or not:

```
activity Get a bicycle repaired
  concerns: the customer, a bicycle, a repair job
  counter staff asks job sheet: book a job for the bicycle
  mechanic updates job sheet: start the repair job
```

`book a job for {bicycle}` gives a repair job, and nothing says that
"the repair job" of the next step is that one. Run against data, the
second step would not know which job to start.

*Options.*

- (A) The step names what it is given, beneath it:

  ```
    counter staff asks job sheet: book a job for the bicycle
      gives: the repair job
    mechanic updates job sheet: start the repair job
  ```

  `gives:` is the word the operation already uses. The repair job
  exists from that step on, has the type the operation gives, and
  leaves `concerns:`, which then lists only what exists at the start.
  Using it before that step, or on a way that did not pass it, is a
  problem.
- (B) As an assignment, in the manner of a program (system.md
  §10.1): `the repair job = counter staff asks job sheet: book a job
  for the bicycle`. Shorter; reads less like a sentence, and puts the
  result before the act.
- (C) Leave it implicit: the first thing of the right type that is
  not yet known takes the answer. Nothing to write; fails silently
  when two of a type are in play.

*Recommended:* (A). A list is named the same way (`gives: the waiting
jobs`), and picking one from it is a step of the one who picks:
`mechanic chooses from the waiting jobs: the repair job`.

### 12.2 Plain values in slots

*Today.* A slot takes a record. A text service cannot be given a
phone number, nor a renewal a date:

```
      text {customer} that {repair job} is finished     # the gateway knows no customers
```

*Proposed.* The simple types of the data model may stand in a slot,
as they already may in a fact of the domain (`{stay} costs
{number}`). Two of one type are told apart by a name before a colon:

```
      send {text} to {phone: text}
      renew the loan of {copy} until {date}
```

In a step, such a slot is filled by a value the activity has: one
named in `concerns:` with its type (`a new due date (a date)`), a
field of a thing (`the customer's phone`, as questions already write
paths), the answer of an earlier step, or a value written out
(`2026-12-20`, `"your bicycle is ready"`).

*Options for the named form.* (a) `{phone: text}`, as fields are
written; (b) `{text phone}`. *Recommended:* (a).

*Cost.* Matching a step to a sentence gets harder when a slot may
hold free text; a written-out text would need quotation marks.

### 12.3 What an operation does

*Today.* `lend {copy} to {member}` says `adds: a loan` and `ends:
lent, already out`. It does not say which loan, with what in its
fields, or when it ends "already out". Nothing can be run.

*Options.*

- (A) **A body in the data model's own words.** The lines an example
  set already uses to change records (`add a RECORD:`, `change the
  RECORD KEY:`, `remove the RECORD KEY`) and the conditions questions
  already use, with the operation's slots as the values:

  ```
      lend {copy} to {member}
        gives: a loan
        ends: lent, already out
        already out when: there are loans where copy is {copy} and returned on is missing
        does:
          add a loan:
            copy: {copy}
            member: {member}
            lent on: today
            due: 21 days after today
        makes true: {copy} is lent to {member}
  ```

  `adds: a loan` then follows from the body and need not be written.
  A business rule has its home here:

  ```
      close the account of {customer}
        ends: closed, has open jobs
        has open jobs when: there are repair jobs where bicycle's owner is {customer} and status is not collected
        does:
          remove every bicycle where owner is {customer}
          remove the customer {customer}
  ```

  Cost: a small language of values is needed (`today`, `21 days
  after`, a count, a sum), and "every ... where" for changing many.
- (B) **A body as an activity inside the component**, between inner
  components, the repositories being library components with fixed
  operations (add, get, find, change, remove). This is the direction
  of system.md §10.2 and §10.3 and is the general form. Cost: inner
  components, private activities and 12.1 must all be built first,
  and a one-line effect becomes several steps.
- (C) **No body.** A scenario states the records expected after the
  activity, and the tool checks only that the operations named could
  have touched them (`adds:`, `changes:`). Cheapest; nothing is run,
  so it is a review aid and not a test.

*Recommended:* (A) for an operation on the repositories its own
component keeps, since every word of it exists already in the data
notation; (B) later, as the way a component is opened up, with (A)
remaining the body of the innermost operations.

### 12.4 A scenario, to show where these lead

```
scenario: Kai borrows the last copy
  of: Borrow a copy
  from: one shelf                       # an example set of the data model
  the copy: B-104
  the member: M-7
  today: 2026-12-01
  expect:
    ends: lent
    loans where member is M-7: B-104 / 2026-12-01
    how many loans: 3
```

The activity's steps are run in order against the example set; a
step to a user is passed over or answered by a line of the scenario;
`expect:` is the block example sets already have, with how the
activity ended.

### 12.5 Questions

1. The answer of a step: (A) `gives: the NAME` beneath the step, (B)
   assignment, (C) implicit. *Recommended:* (A).
2. Plain values in slots, with `{NAME: TYPE}` for two of a type.
   *Recommended:* yes.
3. An operation's body: (A) the data model's change lines and
   conditions, (B) an inner activity, (C) none. *Recommended:* (A)
   now, (B) later.
4. Order. *Recommended:* 12.1, then 12.3 (A) with only as many
   values as the library example needs, then scenarios (12.4); plain
   values in slots (12.2) when a scenario first needs one.

## 13. Increment 4, as built

D45, D46. The notation is in
[reference/system.md](../reference/system.md#what-an-operation-does-and-scenarios);
the examples are the three scenarios of
`examples/systems/library.system`.

The first run of the first scenario found a fault in the example
itself: the member it sent to ask for a title already had a hold on
it in the example set, so the activity stopped at its second step.
That is what a functional test is for (F45).

## 14. After the trial of increment 4: proposed next

From F47 and F48. All five were approved (D47) and are built; see
§15.

1. **One expression language** for the plain form, replacing the
   three: a condition is the same after `where`, in `WAY when:` and
   in a scenario; a field is reached one way. Then `already started
   when: {repair job}.status != waiting` and `nothing done when:
   {repair job}.work done is empty` are both sayable, and "is there
   one" has a form of its own (`exists(customers where ...)`).
   *Recommended first*: it is the model the words will map to, and
   the rest builds on it.
2. **A new key**: (a) a function in the body, `next(repair jobs)`
   and text joined, `"J-" & next(...)`; (b) declared on the record in
   the data model (`job number: text, numbered J-1, J-2, ...`), so
   that `add` need not set it. *Recommended:* (b); how a key arises
   is a fact about the record, not about one operation.
3. **Adding to what is held inside**: `add piece of work to {repair
   job}.work done: description = ..., minutes = ...`.
   *Recommended:* as written here.
4. **Plain values in slots** (D45.2), now needed: a scenario cannot
   be about a new customer without them. *Recommended:* after 1,
   with the scenario giving the values (`the name: "Mei Chen"`).
5. **Static checks of bodies**: every value checked against its
   field's type without running a scenario. Follows from 1.

Order recommended: 1 and 5 together, then 2, 3, 4.

## 15. Increment 5, as built

D47. The notation is in
[reference/system.md](../reference/system.md#what-an-operation-does-and-scenarios)
and, for `numbered from`, [reference/data.md](../reference/data.md#a-record).
The examples are `examples/systems/library.system` and
`examples/systems/repairs.system`.

**The model of an expression** (`lib/expr.ml`) is a tree of twenty
kinds of node: a word (a field of the record at hand, or a value
written out), quoted text, `missing`, `today`, a slot, a field of a
record, a span of days, a key of several parts, records with a
condition, `count`, `exists`, sum and difference, a comparison, `is
empty`, `is missing`, `includes`, `and`, `or`, `not`. Three things
are done with a tree, and none reads text:

- *checked*: its sort (a known type, a value written out, missing, a
  condition, records) and what is wrong with it, given the type of
  each slot and the record at hand;
- *fitted* to a field: whether a value of that sort may be written
  there;
- *worked out* against the records kept, to a value with its type, a
  truth or records.

A written form is then only a reader that makes the tree. The plain
form is the first; the words of questions (`returned on is missing
and due is before 2026-12-20`) could be a second reader onto the same
tree, and that is the natural next step for the data model's own
questions (not built; see D47).

**What the static check found at once.** Run on what the fourth
trial's subject wrote, it reported `job number = count(repair jobs) +
1` as a number written to a text field, the fault that had given a
job the number `6` among `J-1` to `J-5` and was seen then only in a
scenario's answer.

## 16. After the trial of increment 5: proposed next

From F50 to F52 (`usability/system-5/results.md`). None is built;
each is the maintainer's to rule.

1. **Questions on the same tree.** Read a data model's questions and
   an example set's conditions onto `Expr`, so that there is one
   model of a condition. Either (a) the questions keep their words
   (`returned on is missing and due is before 2026-12-20`) as a
   second written form of the tree, or (b) they move to the plain
   form too and words come back later for both. *Recommended:* (a).
   It is the first real case of two written forms over one model,
   which is what the grammar-to-model mapping is for, and the words
   exist and were liked. Cost: a second reader, and a rule for where
   the two may be mixed (recommended: nowhere; a document part is in
   one form).
2. **A field of each of a list** (`{job}.work done.minutes`,
   `count(... where ...)` over a list held inside, a sum).
   *Recommended:* after 1, as one addition to the tree (a list is
   records too), not as special cases.
3. **A slot that may be left unfilled**: `{phone: text, if any}`,
   and a step or scenario that says nothing for it. *Recommended:*
   yes; it removes the paired operations.
4. **A scenario of one operation**: `scenario NAME` with `of
   operation: SENTENCE` and slot values, to try endings no activity
   reaches. *Recommended:* yes, small, and it is the unit test
   beneath the functional one.
5. **`makes true:` tied to `does:`**: a fact of the domain defined
   by a condition on the records (`{copy} is lent to {member}` means
   `exists(loans where copy = {copy} and member = {member} and
   returned on is missing)`), then checked after the body runs.
   *Recommended:* next after 1, since it needs conditions to be one
   model; it reopens the fact reasoning paused by D31 on firmer
   ground, and is the bridge between the domain's facts and the data
   model.
6. **Undoing when an activity stops.** *Recommended:* not yet;
   record it. It is a rule of the business (a registered patient may
   well stay), and belongs with activities as an imperative language
   (the system backlog).
7. **Words for `WAY when:`.** *Recommended:* wait for 1; if
   questions keep their words as a second form, the same reader
   gives `WAY when:` words at no further cost.

Order recommended: 1, then 5, then 3 and 4, then 2.

## 17. Increment 6, as built so far

Of the proposals of §16, approved as D48, in their order.

**1. Questions on the one tree.** A question in words is read to the
expression tree and worked out by its evaluator. `today`, bare, as
the value of a comparison is the day; an example set says it
(`today: 2026-03-09`), and a set that begins as another keeps its
day unless it says its own. A question that speaks of `today` where
no day is said is a problem.

**5. `makes true:` tied to `does:`.** The data model says what a
fact of its domain means in its records:

```
facts:
  {copy} is lent to {member}
    means: exists(loans where copy = {copy} and member = {member} and returned on is missing)
```

Each `{KIND}` is the record that is `record of:` that kind. The
condition is checked with nothing run (it must be a condition; its
slots and fields must exist), the fact must be one the domain has,
and it is given a meaning once. In a scenario, after the body of an
operation has run, each fact it `makes true:` that has a meaning is
worked out on the records as they then are; a denial is expected not
to be so. The trace says `so: the copy is lent to the member`; a body
that leaves it otherwise is a problem of the scenario, and the run
goes on.

**4. A scenario of one operation.**

```
scenario A copy that is out cannot be lent
  of operation: lend {copy} to {member}
  from: before Tom asks
  today: 2026-12-10
  the copy: B-104
  the member: M-9
  expect:
    ends: already out
    count(loans where copy = {copy}): 1
```

It is run as an activity of one step would be, with the same
checks (guards, body, what it makes true), and ends as the
operation does. Two participants that can do the same sentence
cannot be told apart yet, and are refused.

**2. A field of each of a list.** One addition to the tree: a list
of records, held inside or pointed to, is records too.
`{job}.work done.minutes` is the list of that field; `{job}.work
done where minutes > 30` is those of the list for which the
condition holds; `sum(...)` totals a list of numbers; `count(...)`
and `exists(...)` take any of them. All are checked with nothing
run.

**Chosen in building, and open to correction.**

- The meanings stand in the data model (it is the document that
  names both the domain and the records), under `facts:`, each with
  `means:` beneath it, in the plain form (D46). The alternative was
  the system's own `facts:` block; a meaning says nothing of who does
  what, so it was kept out of the system.
- `today: DATE` in an example set is the line a scenario already has.
- Not checked: an operation with no body; a fact with two slots of
  one kind; what an activity `achieves:` at its end, which could now
  be worked out the same way and is the natural next use.

- A scenario of one operation names each slot `the SLOT`, as a step
  would, and has no line for what the operation gives.

- `sum(...)` is the one total; an average, a least and a greatest
  are not built.

**3. A slot that may be left unfilled** is built as an optional part
of a sentence in square brackets (§18, D50). With it every part of
D48 that was to be built is built.

## 18. A slot that may be left unfilled: what the step writes (asked)

*Ruled B, and built: [decisions.md](../decisions.md) D50.*

D48 approved `{phone: text, if any}`. D49 then refused two sentences
where one is the other with words added, which is the pair this slot
is meant to replace (`register {name} born {born}` beside `register
{name} born {born} with phone {phone}`). What is not settled is what
a step writes when it has no phone.

- **A. The sentence is always whole.** The step names the slot
  (`register the name born the date with phone the phone`) and the
  scenario says `the phone: missing`, or leaves the line out. Cost:
  none to build beyond the type; the step still reads "with phone"
  when there is none.
- **B. The words around the slot are optional with it.** The
  sentence marks the part: `register {name: text} born {born: date}
  [with phone {phone: text}]`, and a step writes it with or without.
  Cost: a new mark in a sentence, and the reader must show that the
  two forms of one sentence cannot be confused with any other
  (checked where declared, as D49 does for two sentences).
- **C. Both:** A now, B when a trial shows the whole sentence reads
  badly.

*Recommended:* B. The pair of sentences is what authors wrote
unprompted in two trials, and it is the step without the words that
they wanted to write; A keeps the type honest and leaves the step
saying something untrue. B's check is the one D49 already makes.

## 19. After the sixth trial: proposed next

From F56 (`usability/system-6/results.md`). None is built; each is
the maintainer's to rule.

1. **A fact wherever a condition stands.** With a meaning given, let
   the fact be written by its words in `expect:` (`the appointment
   is kept: yes`), in `WAY when:`, and let an activity's `needs:`
   and `achieves:` be worked out on the records at the start and end
   of a scenario. *Recommended:* yes, first. It is the use the
   meanings were built for, it removes the repeated condition the
   subject complained of, and it reopens the reasoning paused by D31
   on the records. Cost: a fact's words inside the plain form are a
   second reading of a line there, to be checked under D49.
2. **What a list answer is compared with.** In `expect:`, a list is
   now compared without order and cut at commas. Options: (a) a list
   in order, a set and found records without; each value in quotes
   where it has a comma; (b) as now, stated. *Recommended:* (a); the
   order of a list is part of it.
3. **Coverage, the rest.** Said now: operations no scenario ran.
   Also say: endings of an operation no scenario reached, and facts
   under `makes true:` that have no meaning and so are never
   checked. *Recommended:* yes, as open points, not problems.
4. **One form for conditions in a data model, or both everywhere.**
   Questions are in words, meanings in the plain form, in one file.
   Options: (a) leave until the grammar-to-model mapping gives both
   forms everywhere; (b) let a question be written in either form
   now; (c) give the plain form its words now. *Recommended:* (b),
   cheap since both read to one tree, and it lets the two be
   compared side by side, which is the evidence wanted for the
   mapping.
5. **The answer of a step as the user it creates** (`gives: the
   patient`, where `patient` is a user). F34 and now twice in
   trials. *Recommended:* take it with the binding of a participant
   to a thing of the domain, as its own small proposal.
6. **The trace shows values** (the name of the patient added, the
   words of the note). *Recommended:* yes; no notation in it.
7. **Kept as evidence, not acted on:** 2C made the subject quote an
   honest sentence near a fact; `of operation:` repeats the whole
   sentence and names slots by their inner names.

Order recommended: 1, 2 with 6, 3, 4; 5 apart.

## 20. Increment 7, as built so far (D51)

**1. A fact wherever a condition stands.** Where a condition is read
in a system (`WAY when:`, a scenario's `expect:`), each part between
`and` and `or` that is a fact with a meaning, or its denial as the
domain writes it, is replaced by the meaning before the condition is
read. A scenario works out what its activity `needs:` and
`achieves:` in the same way. Chosen in building:

- In `expect:` the things are named as in steps (`the copy`); with
  an operation's slots they are `{copy}`. Either is taken in either
  place.
- A part that is a fact and also reads as a condition of the plain
  form, or that is two facts, is a problem (D49).
- A fact with no meaning cannot be told from a mistake here; the
  message says where a meaning would go.
- Not yet: a fact inside a body's `where`, or inside `count(...)`.

**2. What a list answer is compared with.** In `expect:` a list is
compared in its order, records found and a set without; a value
with a comma in it is in quotes. **6. The trace shows values:** a
record added is shown with what it was given.

**3. Coverage.** After the scenarios, `check` lists the operations
no scenario ran, the endings none reached (of operations that say
when they end otherwise), and the facts made true that have no
meaning. The two examples show five such points between them, left
as they are.

**4. A question in either form.** A question of the data model, an
expectation of an example set and `vivace ask` take the plain form
as well as words; both read to the one tree. That the texts both
forms read mean the same is true by inspection of the two readers
and is not checked by the tool: a debt of the kind of H13.

Left of D51: 5 (the answer of a step as the user it creates), to be
put as its own proposal. This increment has had no trial of its own
yet.

## 21. After the seventh trial: proposed next

From F58 (`usability/system-7/results.md`). None is built; each is
the maintainer's to rule.

1. **What an unmet need does to a scenario.** Now: a problem of the
   file, and the run goes on. Options: (a) the activity does not
   start, nothing changes, and the scenario can expect that
   (`expect: refused, since the repair job is not finished`, or an
   ending of that name); a scenario that does not expect it is not
   as expected; (b) as now, but the run stops there; (c) as now.
   *Recommended:* (a). A test of "too early" is the ordinary test of
   a precondition (D33). Cost: one more thing a scenario may expect,
   and its words to settle.
2. **What `needs:` may speak of.** Now: things the activity concerns
   at its start. Options: (a) also a plain condition over the
   starting values (`needs: {minutes} > 0`), read by the one
   expression language; (b) also facts about things made on the
   way, checked where they first exist; (c) as now. *Recommended:*
   (a) only. (b) is a check inside the body, which `WAY when:`
   already says.
3. **A fact about the record at hand, inside `where`.** Now the
   condition is written out again. Options: (a) `repair jobs where
   this is finished`, the record filling the one slot of its kind;
   (b) a question named by a fact (`finished jobs: the repair jobs
   that are finished`); (c) as now. *Recommended:* (a); `this` is
   already the record at hand in the plain form, and it is one
   reading only (D49). (b) wants the words form of a fact's plural
   and should wait for the grammar-to-model mapping.
4. **A named question used in another.** `count(overdue)`, `overdue
   where ...`. *Recommended:* yes, in the plain form only, a name
   read as its records; refused where a name is also a record's
   plural (D49). And `show` says in which form each question was
   read.
5. **`achieves:` judged once.** Now "Goals not guaranteed" comes
   from carried facts (D31, paused) even where every scenario shows
   the goal reached on the records. Options: (a) where a fact has a
   meaning, the records judge and the carried-fact note is not
   given; without a meaning, as now; (b) drop the carried-fact
   note; (c) as now. *Recommended:* (a); it retires the paused
   reasoning one fact at a time rather than at a stroke.
6. **Coverage of an activity's `when` blocks**, beside operations'
   endings; and the untested list is not given when a scenario
   fails. *Recommended:* yes, as open points.
7. **A meaning that does not speak of its slots**, or is always so
   whatever the records. *Recommended:* the first as a problem (a
   fact about a bicycle whose meaning never looks at the bicycle);
   the second not attempted. And `show` lists the facts of the
   domain that have no meaning.
8. **Small, no notation:** a line number only where a line is at
   fault; `show` of a failing scenario exits non-zero.
   *Recommended:* yes.

Order recommended: 1 with 5, then 3, 4, 2, with 6 to 8 alongside.
The other course is to leave these and take the plan and fact
readers under D49 first, as planned.

## 22. Increment 8, as built (D52)

All eight proposals of §21, as ruled.

**1. An unmet need.** In a scenario, a fact under `needs:` that has
a meaning and is not so at the start ends the run at once: `refused,
since FACT is not so`, with nothing changed. `ends: refused` under
`expect:` expects it. With no `ends:` line, or another, the refusal
is the scenario's one problem.

**5. `achieves:` judged once.** A fact under `achieves:` whose form
has a meaning in the data model is not looked for among carried
facts; the records at the end of each scenario judge it.

**3. `this`.** In `RECORDS where ...`, a fact's words may have `this`
where a thing of the record's kind stands. Read by the same
expansion as a fact on slots (now in `lib/expr.ml`), which goes into
brackets and past `where`; the record at hand is bound to a slot as
each record is tried. In a data model's questions too. `this` of the
wrong kind is refused with both kinds named.

**4. A question inside a question.** Before a plain-form text is
read, a question's name standing where records are asked for is
replaced by what it was written as; further conditions join with
`and`. Words-form questions are written back in the plain form for
this, which is where F59 was found.

**2. A plain need.** A part of `needs:` in the plain form is kept
beside the facts and worked out at the start of a scenario, with the
things and plain values the scenario gives as slots.

**6 to 8.** `check` lists activities no scenario runs and `when`
blocks none went into, once every scenario is as expected. A meaning
is checked for each `{KIND}` of its fact. `show` of a data model
lists the domain's facts with no meaning and each question's form.
A missing repository carries no line number.

Not done, and said: a plain need's slots are not checked until a
scenario runs; `WHO chooses:` ways are not in the coverage; a fact
with `this` has no words form.

## 23. After the eighth trial: proposed next

From F60 (`usability/system-8/results.md`). None is built; each is
the maintainer's to rule.

1. **A record held inside, made in a body.** Options: (a) in
   brackets, where the value stands: `add member: name = {name},
   address = (street = {street}, town = {town})`; (b) by dotted
   fields: `address.street = {street}, address.town = {town}`; (c)
   as now, copy only. *Recommended:* (a). It is the shape a key of
   several parts and a list item already have, and all of a record
   is given at once, so "never missing" can be checked. (b) lets
   half an address be set.
2. **How a step with no body ends, in a scenario.** Now always its
   first ending, so the `when` blocks of the others cannot be
   tested until the operation is written. Options: (a) a scenario
   line for the step, by its sentence: `renew the loan of the copy
   ends: renewed`; (b) nothing, and such blocks stay untested. 
   *Recommended:* (a). A scenario of a model still in words is
   exactly where the reader decides how things go (as `WHO chooses:`
   already does).
3. **A `when` block no run can enter.** Options: (a) leave it
   listed: it is dead text, and the list is right; (b) let the
   author mark it, with a reason (`unreached: every title asked
   about is held by then`), which moves it to a line of its own; (c)
   work it out. *Recommended:* (a) for now. (c) is the reasoning D31
   paused; (b) invites marking instead of fixing.
4. **`needs:` and `achieves:` as conditions.** Now a list of facts.
   Let each part between commas be a condition in which facts stand,
   as after `WAY when:` and in `expect:`: `achieves: the copy is set
   aside for the member or the copy is on the shelf`. *Recommended:*
   yes; the expansion is already the same code, and it ends the
   split between a fact part and a plain part of `needs:` (D52, 2).
   Cost: the carried-fact reasoning (D31) cannot read an `or`, and
   would not be given for such a part.
5. **Which need refused.** `ends: refused` passes for any unmet
   need. *Recommended:* also read `ends: refused, since FACT`, the
   words the trace already prints, and suggest it in the message.
6. **A plain need checked with nothing run.** A `{NAME}` there must
   be a thing of `concerns:` or a value some step of the activity
   names (`the name`). *Recommended:* yes.
7. **A step's answer that is "if any"** (F60, 5), with proposal 5 of
   §19 (a step's answer as the user it creates). *Recommended:* take
   the two together as the next proposal on what a step gives, not
   now.
8. **Kept as evidence, not acted on:** the two forms of a condition
   that do not mix (third trial to say so); "refused" used of three
   things; a suggestion that polices a goal's words.

Order recommended: 4 with 5 and 6, then 1, then 2. The other course
is to stop adding to the system and data notation here and take the
plan and fact readers under D49, or the grammar-to-model mapping
that 8 keeps pointing to.

## 24. Increment 9, as built (D53)

**4. Conditions under `needs:` and `achieves:`.** Each part between
commas is one fact, read as before, or a condition, kept as text
and read by the same expansion as `WAY when:` and `expect:`. At the
start of a scenario an unmet condition refuses the activity like an
unmet fact; at the end one not so is a problem. This replaces the
"plain part" of D52 (2) and the message that `or` is not read.

**5. Which need.** `ends: refused, since FACT` matches the run's
`refused, since FACT is not so`, with or without the backticks.

**6. Names, with nothing run.** Each `{NAME}` of a condition, once
facts are given their meanings, must be a thing of `concerns:` or a
value a step names; under `achieves:` also what a step gives. A
name a step gives, used under `needs:`, is told so.

**1. A record held inside.** `FIELD = (FIELD = VALUE, ...)` in a
body. Checked with nothing run: the fields exist, fit their types,
and none that is never missing is left out. The trace prints such a
value in the same brackets, also where it was copied.

**2. How a step ends.** `STEP'S WORDS ends: WAY` in a scenario, for
a step whose words are not an operation or whose operation has no
body and no condition. The trace says the scenario decided it. The
way must be one of the step's; the words must be a step's.

Not done, and said: a record two levels inside; a step named when
its words occur twice; a `when` block shown unreachable.


## 25. What a step gives: proposed (asked)

Two points were put off to be taken together (§19 point 5, §23
point 7), and the trials added two beside them. Today a step may
name what its operation gives back (`gives: the loan`), the
operation must say `gives: a loan`, and only a single record that
is always there can be named. Nothing below is built.

**1. The answer is someone who is already taking part.** A newcomer
starts "Join the library"; the desk enrols them; the member record
that comes back *is* the newcomer. Today the two are unlinked: the
activity has a user `newcomer` and a thing `the member`, a scenario
must name both, and facts about the member say nothing of the
newcomer (F34; trials 6 and 8).

- (A) The step says who it is, in the form `concerns:` already has
  for a user who is a thing: `gives: the newcomer (a member)`. From
  that step on the newcomer is that record: facts about them are
  facts about it, and `the newcomer` may stand where a member is
  asked for. Cost: one form with two uses (in `concerns:` the
  record exists at the start; here it begins to).
- (B) The same in words: `gives: the member, who is the newcomer`.
  Reads more plainly; a second form for one idea.
- (C) Bind on the `users:` line (`newcomer (a member)`) and write
  `gives: the newcomer`. Shortest step; but it says of every
  activity what is true only once this one has run.
- (D) Leave it.

Recommended: A.

**2. An answer that may not be there.** `is {title} held` gives `a
hold, if any`. The step cannot name it, so "Bring a copy back" could
not speak of the member who waits, and its scenarios name one even
when nobody waits (F60).

- (A) The operation says with which ending it gives the record:
  `ends: held, not held` and `gives: a hold when held`. The step
  writes `gives: the hold`, and `the hold` may be used only inside
  its `when held:` block. Checked with nothing run, as endings are;
  a body that ends `held` without giving one is a problem. Cost: an
  operation with such an answer must have endings.
- (B) A branch of its own on the step: `when there is a hold:` and
  `when there is none:`. No endings needed; a second kind of branch
  beside `when WAY:`, and two ways to say one thing where the
  operation has endings as well.
- (C) Let it be named anywhere, and refuse the step that uses it
  when a run finds none. Cheapest; found only by a scenario that
  happens to go that way.

Recommended: A. It reuses what branches already are, and the reason
there is none has a name.

**3. What the given record points to.** With the hold named, the
member who waits is `the hold`'s `member`. Today a step's words
name only things of `concerns:` and what steps gave.

- (A) A step's words may reach through a field that points:
  `the hold's member`, wherever a thing is named. One step deep or
  more (`the loan's copy's title`). It is the words for
  `{hold}.member` of the plain form. Under D49 the words before
  `'s` must be a named thing and the word after a field of its
  record, or the line is refused.
- (B) Name it where it is given: `gives: the hold, the member of
  the hold`. Nothing new in a step's words; every such name is
  declared, at the cost of a line per use.
- (C) Leave it: the scenario gives the member.

Recommended: A.

**4. Answers that are not one record.** A count, a date or a text
that an operation gives cannot be named by the step; nor can a
list.

- (A) A plain value may be named (`gives: the fee`) and used by
  later steps where a value stands, as a value a user gives is.
- (B) A list may be named (`gives: the overdue loans`). It has no
  use until a step can say "for each", which D32 lists as next.

Recommended: A now; B with "for each".

Order recommended: 2 with 3 (they are one use), then 1, then 4A,
and a trial on the library's "Bring a copy back" and "Join the
library", which the eighth trial left with workarounds.
