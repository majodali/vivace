# Writing a data model

A data model says what records a service keeps: what each is made of,
how one is identified, and which records point to which. It is
a text file whose name ends `.data`. Beside the types you write
example records, and the tool checks them against the types.

```bash
vivace check library.data            # what is wrong, what is still open
vivace show library.data             # every record type, in words
vivace show library.data loan        # one record type, where it is used, its examples
vivace show library.data "a quiet week"   # one example set
vivace ask library.data "a quiet week" "loans where returned on is missing"
```

`check` exits with 0 when nothing is wrong, 1 when there are problems,
2 when the document could not be read. What is listed under "Still
open" does not change the exit code. `ask` exits with 2 when the
question or the example set cannot be read. Working examples are in
`examples/systems/`.

## The top of the document

```
data Library records
domain: library
about: The records a library keeps to lend copies of titles to members.
```

Only the first line is needed. `domain:` names the domain the records
are about (see [domain.md](domain.md)); it is needed only if a record
says `record of:`. A line beginning `#` is a comment.

## A record

```
a copy (copies) has:
  about: One physical book.
  record of: copy
  barcode: text
  title: a title
  condition: one of good, worn, withdrawn
  identified by: barcode
```

| Line | Meaning |
|---|---|
| `a NAME has:` | Begins a record type. The plural is the name with `s`; give another in brackets: `a copy (copies) has:` |
| `about: WORDS` | What it is, for a reader |
| `record of: KIND` | The kind of the domain this is a record of. It names the relation and derives nothing |
| `FIELD: TYPE` | A field. Names may have spaces: `lent on: date` |
| `identified by: FIELD` or `FIELD, FIELD` | What identifies one record of this type: no two have the same values. With several fields it is all of them together |
| a second `identified by:` line | Another way the same record is identified |
| `FIELD: TYPE, unique` | No two records have the same value of this one field |
| `FIELD: text, numbered from J-1` | The model gives the value when a record is added without it: the next number after the highest there is, with the same words before it (`J-1`, `J-2`; `T-08`, `T-09`). `from` says where numbering begins when there are none yet: with `J-1` to `J-5` kept, the next is `J-6`. Said of a text or a number |

`about`, `record of` and `identified by` cannot be names of fields.

**More than one way to identify.** The first `identified by:` line is
the one used wherever the record is pointed to. Further lines, and
fields marked `unique`, say what else must differ between records:

```
a notice has:
  number: text
  member: a member
  sent on: date, immutable
  identified by: number
  identified by: member, sent on

a member has:
  card number: text
  email: text, unique, if any
  identified by: card number
```

## Types

| Written | Meaning |
|---|---|
| `text`, `number`, `date`, `yes or no` | Simple values. A date is written YYYY-MM-DD |
| `one of good, worn, withdrawn` | One of these words |
| `a title` | Another record. See the next section for how it is held |
| `a private copy of a title` | The values of a record, copied into this one. See the next section |
| `a list of dates`, `a set of text`, `a list of copies`, `a list of private copies of parts` | Many of a type. A set has no value twice |
| `a map from text to number` | Values found by a key |
| `TYPE, if any` | The field may be missing |
| `TYPE, immutable` | The value is never changed once the record is written |
| `belongs to a title` | Another record, which this one cannot exist without. See "Belongs to" |
| `unknown`, `to be decided (NOTE)` | Not decided yet; listed under "Still open" |

`if any`, `unique` and `immutable` go after a field's type, in any
order: `returned on: date, if any`, `lent on: date, immutable`. On a
list `immutable` means the whole list, with nothing added, removed or
altered: `nights: a list of dates, immutable`. To say it of each one
in a list, and not of the list, write it inside: `a list of immutable
private copies of parts`. A type may be written
with or without `a`: `number`, `a number`. A word of `one of` may
have spaces: `in progress`.

## Pointed to, or held inside

A field whose type is another record is held in one of two ways, and
which one follows from the other record.

**The other record is identified** (`identified by:`). Then it is
kept in its own right, and the field *points to* it. A loan with
`copy: a copy` does not contain the copy; it names which one. If the
copy changes, the loan sees the change. In examples you write only
what identifies the copy:

```
  copy: B-104
```

**The other record is not identified.** Then it has no life of its
own and is *held inside*. An address with no `identified by:` is part
of its member; two members at one address have an address each. In
examples you write it out beneath the field:

```
  address:
    street: 1 High Street
    town: Ely
```

**A private copy** is how to hold inside a record that *is*
identified. `as booked: a private copy of a place` copies the place's
values into the stay; they then belong to the stay, and a later
change to the place does not reach them. Add `immutable` when the
copy must never change either: `a private copy of a place,
immutable`. Use it where a record must keep something as agreed: a price
as sold, an address as sent to.

A private copy holds every field of what it copies, and nothing
ties it to the record it was copied from. Two patterns:

- To keep where it came from, write a pointer beside it: `part: a
  part` and `as charged: a private copy of a part`.
- To keep only some of the values, or to add to them, write a small
  record of your own, with no `identified by:`, and hold that: `a
  part used has: name, price, quantity`.

`vivace show` says of every field which way it is held.

## The other way along a pointer

A bicycle points to its owner. To go from a customer to their
bicycles, say so on the customer:

```
a customer has:
  phone: text
  bicycles: every bicycle whose owner is this customer
  identified by: phone
```

The relationship is then two-way. `bicycles` is never written in an
example: it follows from the bicycles' `owner`, and always agrees
with it. Use it in questions as a list: `customers where bicycles is
empty`, `customers where bicycles includes WTU123`.

Whatever keeps these records must keep the two ends in step: no
pointer to a record that is not there, and no removing a record that
is pointed to. The tool checks both in every example set.

## Belongs to

Some records exist only as part of another: a copy of a title, a
line of an order that others point to, a bicycle the shop knows only
as its customer's. Say so on the field that names the other:

```
a bicycle has:
  frame: text
  owner: belongs to a customer
  identified by: frame
```

The bicycle is still kept and pointed to by its own frame number. It
differs from a plain pointer in one way: **removing the customer
removes the bicycles that belong to it**, and whatever belongs to
those. Data modellers call this composition, and such a record a weak
entity.

| Written | Meaning |
|---|---|
| `owner: belongs to a customer` | There is always an owner, and the bicycle may pass to another |
| `owner: belongs to a customer, if any` | It may have no owner for a time |
| `owner: belongs to a customer, immutable` | It never passes to another owner |

A record belongs to one identified record, not to a list of them.

## When a record that is pointed to is removed

A record cannot be removed while another points to it, unless that
other belongs to it. Nothing else can be said on a field. "When a
customer leaves, their loans are closed and their bookings cancelled"
is a rule of the business, not part of what a booking is. In an
example, state such a rule as the changes and removals it makes, one
after another:

```
examples: Tom leaves
  from: start
  change the bicycle F-1:
    lent to: missing
  remove the customer 2
```

## Examples

An example set has a name, and under it records by their type.

```
examples: a quiet week
  copies:
    | barcode | title       | condition |
    | B-104   | Middlemarch | good      |
    | B-105   | Middlemarch | worn      |
  members:
    a member:
      card number: M-7
      name: Ana Lima
      address:
        street: 1 High Street
        town: Ely
      phones: 555 0101, 555 0102
```

Two forms, and both may be used under one heading:

- **A table**, for small flat records: a row of field names, then a
  row for each record. Leave a cell empty for a field that is missing.
  The columns may be in any order.
- **A block**, for anything bigger: `a member:` and its fields beneath
  as `FIELD: VALUE`. A record held inside, or a private copy, is
  written beneath its field in the same way. Each of a list of
  records held inside begins with its record's name beneath the
  field: `an address:`, and for private copies of parts `a part:`.
  A list with nothing in it is the field's line with nothing after
  the colon and nothing beneath.

A short list of small records held inside, private copies included,
may be a table beneath its field:

```
    a notice:
      number: N-31
      lines:
        | copy  | due        |
        | B-104 | 2026-12-22 |
```

How values are written:

| Type | Written |
|---|---|
| A record pointed to | What identifies it: `B-104`. If that is two fields, both with a slash: `B-104 / 2026-12-01` |
| A list or a set of simple values or pointers | With commas on the line: `fiction, novels`; or one beneath another |
| A map | `quiz = 7, darts = 3` on the line, or `KEY: VALUE` lines beneath |

`check` reports a value that is not of its type, a field the record
does not have, a field left out that is not `if any`, two records
identified by the same values, and a pointer to a record that the
example set does not have.

## Repositories

A data model does not say where records are stored: that is a
component of a system ([system.md](system.md), "What a component
keeps and can do"), and several components may each store records of
one type. What a data model may define is a **repository**: a name,
the records it stores, and the operations that belong to it.

```
repositories:
  loans register:
    stores: loans
    operations:
      lend {copy} to {member} at {street: text} in {town: text}
        ends: lent, already out
        ...
      take {copy} back from {member}
        ...
```

| Rule | |
|---|---|
| What it is | A definition. It holds no records; a component of a system implements it (`implements: loans register`) and has its own |
| `stores:` | Records that are identified. One that is not is stored inside the record that holds it |
| `operations:` | Operations written in full, as under `operations:` at the top. Each reads and changes only the records its repository stores; `check` says so of the data model alone |
| Outside any repository | An operation may still stand under `operations:` at the top, and a component may list it by its sentence |

Whatever stores records can also add one, get one by what identifies
it, find those where a condition holds, change one, and remove one.

The older form, `NAME: keeps RECORDS`, is refused with the new form
shown.

## Operations

An operation is something that can be done to the records beyond
what whatever stores them can always do. It is defined here, with the data, so
that what keeps the data consistent and correct is said in one
place. The section is optional.

**An operation is a sentence.** Write it as whoever asks for it will say it. Where a record goes, write the record's name in braces:
`lend {copy} to {member}`. A sentence may have no slot: `another
morning has come`. Beneath it, all optional:

| Line | Meaning |
|---|---|
| `about: ...` | Anything worth saying about it |
| `gives: TYPE` | What it answers with: text, a number, a date, yes or no, a record of the data model, or a list or a set of one of these; `, if any` may follow. `a loan`, `a list of copies`, `a member, if any` |
| `ends: WAY, WAY` | The ways it can end. The first is the ordinary one |
| `gives: TYPE when WAY` | It gives its answer only when it ends that way, and nothing otherwise: `gives: a hold when it is held`. `WAY` is the ordinary ending, the first of `ends:`, since only then is what it does done. What it does must then give one: a `give` line, or an `add` of that record |
| `WAY when: ...`, `does:` | When it ends each way and what it does to the records: see below |
| `makes true: FACT, FACT` | Facts of the domain the data model names that hold once it has ended in the ordinary way, written with the operation's own slots: `{copy} is lent to {member}`. The record it `gives:` may be spoken of in braces too: `{loan} is open`. Where the data model says what the fact means in the records (`facts:`), the fact is worked out on the records after the body has run, and a body that leaves it not so is a problem |
| `adds: a RECORD` | It adds records of this type |
| `changes: a RECORD` | It changes them |
| `removes: a RECORD` | It removes them |
| `reads: RECORDS` | It only looks at them. After any of the four, a record may be written singular or plural, and several may be listed |


These parts are written in a **plain form**: signs and brackets
where the rest of the notation has words. The meaning is being
worked out first; words will follow. The plain form has one
language for values and conditions: the same after `where`, in
`WAY when:`, in a body and in what is expected of the records.

```
operations:
  lend {copy} to {member}
    gives: a loan
    ends: lent, already out
    already out when: exists(loans where copy = {copy} and returned on is missing)
    does:
      add loan: copy = {copy}, member = {member}, lent on = today, due = today + 21 days, sent to = {member}.address
    makes true: {copy} is lent to {member}
```

| Line beneath an operation | Meaning |
|---|---|
| `WAY when: CONDITION` | The operation ends this way when the condition holds. Looked at in the order written; if none holds, it ends in the ordinary way (the first of `ends:`) |
| `does:` | What it does to the records when it ends in the ordinary way, a line to each change, in order. If one is refused, none is made |

| Line beneath `does:` | Meaning |
|---|---|
| `add RECORD: FIELD = VALUE, FIELD = VALUE` | A new record. The fields may also be written one to a line beneath |
| `FIELD = (FIELD = VALUE, FIELD = VALUE)` | Where a field holds one record inside (an address of a member), the fields of that record in brackets: `address = (street = {street}, town = {town})`. All that are never missing must be there. It may also be copied whole (`sent to = {member}.address`) |
| `add RECORD to {SLOT}.FIELD: FIELD = VALUE` | A new record held inside another: added to the end of a list that record holds (`add piece of work to {repair job}.work done: ...`) |
| `change {SLOT}: FIELD = VALUE` | Change the record a slot holds |
| `change RECORD KEY: FIELD = VALUE` | Change the record identified by `KEY`, a value |
| `change every RECORDS where CONDITION: FIELD = VALUE` | Change each record found |
| `remove {SLOT}`, `remove RECORD KEY` | Remove it, and what belongs to it. Refused while anything else points to it |
| `remove every RECORDS where CONDITION` | Remove each record found |
| `give VALUE` | What the operation answers with: a value, or one record (`give first(...)`). Without it, an operation that adds an identified record gives that record |

**Values.**

| A value | Meaning |
|---|---|
| `{copy}` | What a slot holds: a record, or a plain value |
| `{member}.address`, `{loan}.member.address.town` | A field of a record, with a dot; and a field of that, as far as records go |
| `today` | The day it is when the operation is run |
| `VALUE + 21 days`, `VALUE - 1 day` | A date moved; with two numbers, a sum or a difference |
| `count(RECORDS)`, `count(RECORDS where CONDITION)` | How many records there are |
| `count({job}.work done)` | How many there are in a list, a set, or what points here |
| `{job}.work done.minutes` | A field of each record of a list: the list of them |
| `{job}.work done where minutes > 30` | Those records of a list for which the condition holds; the fields in the condition are theirs |
| `sum({job}.work done.minutes)` | The total of a list of numbers |
| `first(RECORDS where CONDITION, by FIELD)` | Of the records found, the one with the least of that field: with a date, the earliest. `first(holds where title = {title}, by placed on)`. With none found, the operation is refused |
| `2026-12-20`, `worn`, `in progress`, `12` | A value written out |
| `"Pride and Prejudice"` | A value in quotes: needed when it has `and`, `or`, `not`, `is`, `where`, `includes`, a comma, a sign or a dot between letters in it |
| `A / B` | What identifies a record by several fields: `remove hold {title} / {member}` |
| `missing` | No value: in `change`, it takes away a field that is `if any` |

**Conditions.**

| A condition | Meaning |
|---|---|
| `VALUE = VALUE`, `!=`, `<`, `<=`, `>`, `>=` | Two values compared: numbers as numbers, dates in order, text without regard to capitals |
| `VALUE is missing`, `VALUE is not missing` | Of one value that is `if any` |
| `VALUE is empty`, `VALUE is not empty` | Of a list, a set, or what points here |
| `VALUE includes VALUE` | Of a list or a set |
| `exists(RECORDS where CONDITION)` | There is at least one. `includes` finds a value or an identified record in a list; of records held inside, which nothing identifies, only `is empty` and `count(...)` can be asked |
| `A and B`, `A or B`, `not A`, `(A)` | Joined; `and` binds tighter than `or` |

After `where`, a name that is a field of the record is that field
(`copy`, `returned on`, `member.address.town`); anything else is a
value written out. `+` and `-` stand with a space each side.

The lines beneath an operation may come in any order. In `add`, a
field that is `if any`, a list, a set or a map, or one the model
numbers (see "A record"), may be left out; any other
must be set.

**Checked with nothing run.** `vivace check` reads every condition
and body against the data model: a slot or a field that is not
there, a value of the wrong type for its field, a record of the wrong
type, a field never set, an immutable field changed, `empty` said of
one value or `missing` of a list. `vivace show FILE` lists the operations in full.

**Plain values in slots.** A slot takes a record, or a plain value:
`{NAME: TYPE}` with a type of text, number, date or yes or no, or the
type alone (`{date}`) when there is one of it.

```
  register {name: text} with {phone: text}
    gives: a customer
    does:
      add customer: name = {name}, phone = {phone}
  log {minutes: number} minutes of {work: text} on {repair job}
    does:
      add piece of work to {repair job}.work done: description = {work}, minutes = {minutes}
```

**An optional part.** Words and slots in square brackets may be left
out when the operation is asked for: `register {name: text} with
{phone: text} [and email {email: text}]` is asked for with the email
or without. Left out, the part's slots have no value, so a body may
write them only to a field that is `if any`. A sentence has one such
part.

An operation says nothing of who may ask for it or when: that is
said by whatever uses the data model ([system.md](system.md)). So
far an operation is run only by a scenario of a system; an example
set cannot yet apply one.

## Questions and conditions

A question asks for the records of one type, or how many there are,
where a condition holds.

```
loans
loans where returned on is missing
how many copies where condition is not withdrawn
loans where returned on is missing and due is before 2026-12-20
copies where title's author is George Eliot and (condition is good or condition is worn)
```

| Condition | Asked of |
|---|---|
| `FIELD is VALUE`, `FIELD is not VALUE` | A simple value (a date and a number included), or a record pointed to (give what identifies it) |
| `FIELD is one of A, B`, `FIELD is not one of A, B` | The same, against several values |
| `FIELD is before DATE`, `is after`, `is on or before`, `is on or after` | A date |
| `FIELD is before today`, `FIELD is today` | A date. `today`, bare, is the day the example set says it is; in quotes it is the text |
| `FIELD is more than NUMBER`, `is less than`, `is at least`, `is at most` | A number |
| `FIELD is missing`, `FIELD is given` | A field written `if any` |
| `FIELD includes VALUE` | A list or a set |
| `FIELD is empty`, `FIELD is not empty` | A list, a set or a map |

Join conditions with `and`, `or` and `not`, with brackets where the
grouping matters; without brackets `and` binds before `or`. Reach
through a pointer, or into a record held inside, with `'s`:
`member's address's town is Ely`. Put a value in double quotes if it
contains `and`, `or`, `is`, `not` or a comma: a comma outside quotes
is refused, and `state is not done` where `not done` is one of the
states is a problem until written `is "not done"` or `is not
"done"`. Nothing is chosen between two readings. Text is compared without regard to
capitals. A record's name may be singular or plural (`loan where`,
`loans where`). A comparison with a value that is missing is false,
except `is not`, which is true.

**In the plain form.** A question may instead be written as the
system reference writes conditions ("What an operation does"):
`loans where due < today and returned on = missing`, or
`count(loans where ...)` for how many. A question is in one form or
the other, not a mix; words are tried first, and the few texts both
forms read (`loans`, `... is missing`) mean the same in each.

A question is checked against the types before it is asked: a field
the record does not have, `before` asked of a number, or a word that
is not one of a field's words is refused with the reason.

A question you will ask again has a name:

```
questions:
  still out: loans where returned on is missing
  out to Ely: count(still out where member.address.town = Ely)
  finished jobs: repair jobs where this is finished
```

In the plain form a question that finds records can stand by its
name where records are asked for: at the start, or straight after
`count(` or `exists(`, alone or followed by `where`. It stands for
the records it finds; a question above it in the file, not below. A
`how many` question is a number and cannot be asked of. A name that
is also a field is refused there, having two readings.

A fact the model gives a meaning (below) can be said of the record
at hand, in the plain form, as `this`: `repair jobs where this is
finished`. `show` says of each question in which form it was read.

`questions:`, `facts:`, records and example sets may stand in
any order, except that an example set must come after one it begins
as. `about:`, `domain:` and `record of:` are said once where they
stand; a second is a problem. Two identified records may not have
names where one begins with the other (`a note`, `a note line`): `the
note line 3` could name either. A question's name must not itself
read as a question (`loans`, `how many loans`); a name that only
looks like one (`copies on the shelf`) is taken as a name. It is used once.

Ask from the command line, of one example set, by name or in full:

```bash
vivace ask library.data "a quiet week" "still out"
vivace ask library.data "a quiet week" "how many loans where member is M-7"
```

## What a fact of the domain means in the records

A data model that names a domain may say, for a fact of that domain,
the condition on the records that makes it so:

```
facts:
  {copy} is lent to {member}
    means: exists(loans where copy = {copy} and member = {member} and returned on is missing)
  {bicycle} belongs to {customer}
    means: {bicycle}.owner = {customer}
```

| Line | Meaning |
|---|---|
| `{KIND} WORDS {KIND}` | A fact, as the domain writes it, with its kinds in braces. Each kind must have a record here that is `record of:` it |
| `means: CONDITION` | The condition, in the plain form of the system reference ("What an operation does"): each `{KIND}` is the record of that kind |

The fact is given its meaning; its denial (`{copy} is not lent to
{member}`) is then the opposite. A fact is given a meaning once, and
a fact with two slots of one kind cannot be given one yet. A meaning
must speak of each kind the fact speaks of (`{copy}` somewhere in
it); one that does not would be so of every copy alike, and is a
problem. `show` lists the facts of the domain that have no meaning
here. Where an
operation of a system says `makes true:` such a fact, a scenario
checks it against the records after the operation's body has run.
The fact can then also be written by its words where a system has a
condition, and a scenario checks what its activity needs and
achieves (the system reference, "A fact where a condition stands").

## Expecting answers

An example set may say what questions answer in it. `check` asks each
and reports any that answers otherwise, so the examples also test the
questions.

```
examples: a quiet week
  loans:
    ...
  expect:
    still out: B-104 / 2026-12-01
    how many copies where condition is not withdrawn: 3
    overdue on the 20th: none
```

The answer is a number for `how many`; otherwise what identifies each
record found, with commas between, in any order; or `none`.

## An example set that begins as another

An example set may begin as one written above it and say what was
then done. This is how to show a before and an after.

```
examples: after the return
  from: a quiet week
  change the loan B-104 / 2026-12-01:
    returned on: 2026-12-18
  remove the hold Middlemarch / M-9
  add a loan:
    copy: B-104
    member: M-9
    lent on: 2026-12-18
    due: 2027-01-08
  expect:
    still out: B-104 / 2026-12-18
```

| Line | Meaning |
|---|---|
| `from: NAME` | Begin with every record of that example set |
| `today: DATE` | What day it is there, for a question that speaks of `today`. An example set that begins as another keeps its day unless it says its own. A question that speaks of `today` where no day is said is a problem |
| `add a RECORD:` | A new record, its fields beneath |
| `change the RECORD KEY:` | The fields that change, beneath, as `FIELD: VALUE`. `FIELD: missing` takes away a field that is `if any` |
| `remove the RECORD KEY` | Take the record away |

They are done in the order written. `check` refuses what a repository
would refuse: changing an `immutable` field (moving a record that `belongs to` another, `immutable`, included); changing what identifies
a record (remove it and add it again); removing a record that another
points to; adding a record identified like one already there; a
pointer to a record that is not there.

A change is made whole or not at all. An example set that begins as
another does not take over its `expect:` lines.

**Expecting a refusal.** To show that something cannot be done, put
it under `refused:`. `check` then reports it only if it would *not*
be refused, and it is not made either way.

```
  refused:
    change the loan B-104 / 2026-12-01:
      lent on: 2026-12-02
    remove the member M-7
```

`vivace show FILE "after the return"` shows the set as it ends up,
what was done, and each expected answer.

## Not in the notation yet

Questions that take a value when asked (`overdue on DAY`); comparing
two fields; asking about each of a list held inside, or each of
what points here (`bicycles's make`), in words (the plain form has
them); adding up across records; a fact about the record at hand
in words (`how many repair jobs that are finished`); examples in a
file of their own; an example set that applies an operation and
expects what follows; an operation whose body uses another. How a
system's components keep and use these records is in
[system.md](system.md).
