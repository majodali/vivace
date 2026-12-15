# Writing a data model

A data model says what records a service keeps: what each is made of,
how one is told from another, and which records point to which. It is
a text file whose name ends `.data`. Beside the types you write
example records, and the tool checks them against the types.

```bash
vivace check library.data            # what is wrong, what is still open
vivace show library.data             # every record type, in words
vivace show library.data loan        # one record type, where it is used, its examples
vivace show library.data "a quiet week"   # one example set
```

`check` exits with 0 when nothing is wrong, 1 when there are problems,
2 when the document could not be read. Working examples are in
`examples/data/`.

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

`about`, `record of` and `identified by` cannot be names of fields.

**More than one way to identify.** The first `identified by:` line is
the one used wherever the record is pointed to. Further lines, and
fields marked `unique`, say what else must differ between records:

```
a notice has:
  number: text
  member: a member
  sent on: an immutable date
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
| `an immutable TYPE` | The value is never changed once the record is written |
| `unknown`, `to be decided (NOTE)` | Not decided yet; listed under "Still open" |

`if any` goes after any field's type: `returned on: date, if any`.
`immutable` goes before any type, a type inside a list included. On
a list it means the whole list, with nothing added, removed or
altered; inside it means each one: `an immutable list of dates`, `a
list of immutable private copies of parts`. A type may be written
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

**A private copy** is how to hold inside a record that *is* told
apart. `as booked: a private copy of a place` copies the place's
values into the stay; they then belong to the stay, and a later
change to the place does not reach them. Add `immutable` when the
copy must never change either: `an immutable private copy of a
place`. Use it where a record must keep something as agreed: a price
as sold, an address as sent to.

A private copy holds every field of what it copies, and nothing
ties it to the record it was copied from. Two patterns:

- To keep where it came from, write a pointer beside it: `part: a
  part` and `as charged: a private copy of a part`.
- To keep only some of the values, or to add to them, write a small
  record of your own, with no `identified by:`, and hold that: `a
  part used has: name, price, quantity`.

`vivace show` says of every field which way it is held.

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

A short list of small records held inside may be a table beneath its
field:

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

## Not in the notation yet

What is kept where and the operations on it; conditions and
questions asked of the examples; any link from a system; examples in
a file of their own.
