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

A repository is where records are kept. Every record that is
identified is kept in one.

```
repositories:
  catalogue: keeps titles, copies
  loans register: keeps loans, holds
```

Every repository can do the same five things: add a record, get one
by what identifies it, find those where a condition holds, change
one, and remove one. A record that is not identified is not kept on
its own; it is kept inside the record that holds it. The section is
optional; once it is there, `check` lists any identified record that
nothing keeps.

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

`repositories:`, `questions:`, `facts:`, records and example sets may stand in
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
them); adding up across records; in a system's operation, making a
record held inside from values (it can only be copied whole from
another record); a fact about the record at hand
in words (`how many repair jobs that are finished`); examples in a
file of their own. How a
system's components keep and use these records is in
[system.md](system.md).
