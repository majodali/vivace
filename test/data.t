A data model is a document: record types with fields, and example
records checked against them (D35, D36).

  $ vivace check ../examples/data/library.data
  Library records (a data model): 8 record types, 1 example set
  
  Sound: every type can be read, and every example fits its type. Not checked: whether the examples are true to the world.
  $ vivace show ../examples/data/library.data
  Library records (a data model): 8 record types, 1 example set
    The records a library keeps to lend copies of titles to members.
    domain: library
  
  A title (titles), identified by name
    A work the library has, in one or more copies.
    a record of the domain's kind: title
    name: text
    author: text
    subjects: a set of text
  
  A copy (copies), identified by barcode
    One physical book.
    a record of the domain's kind: copy
    barcode: text
    title: points to a title, by its name
    condition: one of good, worn, withdrawn
  
  A member (members), identified by card number; also by email
    a record of the domain's kind: member
    card number: text
    name: text
    email: text, unique, if any
    address: an address, held inside
    phones: a list of text, if any
  
  An address (addresses), not identified: it lives inside the record that holds it
    Where a member lives. It has no life apart from its member.
    street: text
    town: text
  
  A loan (loans), identified by copy and lent on
    One lending of one copy to one member.
    copy: points to a copy, by its barcode
    member: points to a member, by its card number
    lent on: a date; never changed once written
    due: a date
    returned on: a date, if any
    sent to: an address, held inside
  
  A notice (notices), identified by number; also by member and sent on
    A letter sent to a member, with the lines it carried.
    number: text
    member: points to a member, by its card number
    sent on: a date; never changed once written
    lines: a list; each a notice line, held inside
  
  A notice line (notice lines), not identified: it lives inside the record that holds it
    copy: points to a copy, by its barcode
    due: a date
  
  A hold (holds), identified by title and member
    title: points to a title, by its name
    member: points to a member, by its card number
    placed on: a date
    set aside: points to a copy, by its barcode, if any
  
  Example sets
    a quiet week: 2 titles, 3 copies, 2 members, 1 loan, 1 notice, 1 hold
  $ vivace show ../examples/data/library.data loan
  A loan (loans), identified by copy and lent on
    One lending of one copy to one member.
    copy: points to a copy, by its barcode
    member: points to a member, by its card number
    lent on: a date; never changed once written
    due: a date
    returned on: a date, if any
    sent to: an address, held inside
  
  No other record points to it or holds it.
  
  In the examples "a quiet week"
    loans (1)
      a loan:
        copy: B-104
        member: M-7
        lent on: 2026-12-01
        due: 2026-12-22
        sent to:
          street: 1 High Street
          town: Ely
  $ vivace show ../examples/data/library.data copy
  A copy (copies), identified by barcode
    One physical book.
    a record of the domain's kind: copy
    barcode: text
    title: points to a title, by its name
    condition: one of good, worn, withdrawn
  
  Where it is used
    - "copy" of a loan: points to a copy, by its barcode
    - "copy" of a notice line: points to a copy, by its barcode
    - "set aside" of a hold: points to a copy, by its barcode
  
  In the examples "a quiet week"
    copies (3)
      | barcode | title       | condition |
      | B-104   | Middlemarch | good      |
      | B-105   | Middlemarch | worn      |
      | B-220   | Walden      | good      |
  $ vivace show ../examples/data/library.data "a quiet week"
  a quiet week (an example set of Library records)
  
  titles (2)
    | name        | author        | subjects        |
    | Middlemarch | George Eliot  | fiction, novels |
    | Walden      | H. D. Thoreau | essays          |
  
  copies (3)
    | barcode | title       | condition |
    | B-104   | Middlemarch | good      |
    | B-105   | Middlemarch | worn      |
    | B-220   | Walden      | good      |
  
  members (2)
    a member:
      card number: M-7
      name: Ana Lima
      email: ana@example.org
      address:
        street: 1 High Street
        town: Ely
      phones: 555 0101, 555 0102
    a member:
      card number: M-9
      name: Tom Reyes
      address:
        street: 4 Mill Lane
        town: Ely
  
  loans (1)
    a loan:
      copy: B-104
      member: M-7
      lent on: 2026-12-01
      due: 2026-12-22
      sent to:
        street: 1 High Street
        town: Ely
  
  notices (1)
    a notice:
      number: N-31
      member: M-7
      sent on: 2026-12-15
      lines:
        a notice line:
          copy: B-104
          due: 2026-12-22
  
  holds (1)
    | title       | member | placed on  |
    | Middlemarch | M-9    | 2026-12-05 |

A record that is told apart is pointed to; one that is not is held
inside. A private copy holds the values of a record that is told apart,
and `immutable` says a value is never changed once written.

  $ vivace check ../examples/data/stays.data
  Stays records (a data model): 3 record types, 1 example set
  
  Sound: every type can be read, and every example fits its type. Not checked: whether the examples are true to the world.
  $ vivace show ../examples/data/stays.data stay
  A stay (stays), identified by reference
    a record of the domain's kind: stay
    reference: text; never changed once written
    traveller: points to a traveller, by its email
    place: points to a place, by its code
    as booked: a private copy of a place, held inside; never changed once written
    nights: a list of dates
    paid: yes or no
    how: one of card, on arrival
  
  No other record points to it or holds it.
  
  In the examples "one booking"
    stays (1)
      a stay:
        reference: S-1001
        traveller: kai@example.org
        place: P-1
        as booked:
          code: P-1
          name: Harbour Loft
          town: Porto
          price per night: 80
          sleeps: 2
        nights: 2026-12-20, 2026-12-21
        paid: yes
        how: card

What does not fit its type is a problem, each said once.

  $ cp ../examples/data/library.domain .
  $ sed -e 's/| B-105   | Middlemarch | worn /| B-105   | Middlemarsh | torn /' -e 's/      due: 2026-12-22/      due: 22 Dec/' -e 's/      member: M-7/      borrower: M-7/' -e 's/    | Middlemarch | M-9    | 2026-12-05 |/    | Middlemarch | M-9    | 2026-12-05 |\n    | Middlemarch | M-9    | 2026-12-06 |/' -e 's/      phones: 555 0101, 555 0102/      phones:\n        street: x/' ../examples/data/library.data > bad.data
  $ vivace check bad.data
  Library records (a data model): 8 record types, 1 example set
  
  Problems (8)
    - "condition" is one of good, worn, withdrawn, not "torn". Did you mean "worn"? [line 76]
    - "title" points to the title "Middlemarsh", and "a quiet week" has no such title. It has: Middlemarch, Walden. Did you mean "Middlemarch"? [line 76]
    - This loan has no member. A field that may be missing is written `TYPE, if any`. [line 95]
    - A loan has no field "borrower". Its fields: copy, member, lent on, due, returned on, sent to. [line 97]
    - "due" is a date, written YYYY-MM-DD, and "22 Dec" is not one. [line 99]
    - This notice has no member. A field that may be missing is written `TYPE, if any`. [line 104]
    - A notice has no field "borrower". Its fields: number, member, sent on, lines. [line 106]
    - Two holds in "a quiet week" have the same title and member: "Middlemarch / M-9". What a record is identified by must differ. [line 114]
  
  Not sound: 8 problems to fix.
  [1]

Faults in the types themselves.

  $ cat > types.data <<END
  > data Shop records
  > 
  > a sale has:
  >   number: text
  >   item: a product
  >   item sold: a private copy of a prodct
  >   lines: a list of lines
  >   when: unknown (a date, or a date and time?)
  >   notes
  >   identified by: number, till, note
  >   note: text, if any
  >   prices: a map from a line to number
  > 
  > a line has:
  >   quantity: number
  >   part of: a bundle
  >   record of: order line
  > 
  > a bundle has:
  >   first: a line
  > 
  > a loose end has:
  >   colour: one of
  > 
  > a nothing has:
  > END
  $ vivace check types.data
  The data model could not be read (1 error).
  
    line 9: A field is written `NAME: TYPE`, and "notes" has no colon.
  [2]
  $ grep -v "notes$" types.data > types2.data
  $ vivace check types2.data
  Shop records (a data model): 5 record types, 0 example sets
  
  Problems (9)
    - "product" is not a type. A type is text, number, date, yes or no, one of WORDS, a record written in this document (sale, line, bundle, loose end, nothing), a private copy of one of those records, or a list of, a set of or a map from any of these. Before a type may stand `immutable`, and after it `, if any`. [line 5]
    - A private copy is of a record, and there is no record "prodct" here. [line 6]
    - A sale is identified by "note", which may be missing (`if any`). What identifies a record must always be there. [line 9]
    - A sale is identified by "till", which is not one of its fields. [line 9]
    - The key of the map "prices" must be a simple value or a record that is identified. [line 11]
    - A line always holds a line inside itself, directly or through its fields, so none could be written out. Make a field `if any`, or say what the inner record is identified by, so that it is pointed to. [line 13]
    - `record of:` names a kind of the domain, and this document names no domain. Add `domain: NAME` near the top. [line 16]
    - A bundle always holds a bundle inside itself, directly or through its fields, so none could be written out. Make a field `if any`, or say what the inner record is identified by, so that it is pointed to. [line 18]
    - `one of` needs its words: `one of good, worn`. [line 22]
  
  Still open (2)
    - To be decided: the type of "when" in a sale: a date, or a date and time? [line 8]
    - A nothing has no fields yet. [line 24]
  
  Suggestions (1)
    - Nothing tells one loose end from another and no record holds one. Say what it is identified by (`identified by: FIELD`), or use it as a field of another record. [line 21]
  
  Not sound: 9 problems to fix.
  [1]

What the first trial wrote, in the form it first tried: a list of
immutable private copies.

  $ vivace check ../usability/data-3/written/shop.data
  Bicycle repair shop records (a data model): 5 record types, 1 example set
  
  Sound: every type can be read, and every example fits its type. Not checked: whether the examples are true to the world.
  $ vivace show ../usability/data-3/written/shop.data "piece of work"
  A piece of work (pieces of work), not identified: it lives inside the record that holds it
    One thing done to a bicycle during a repair job.
    description: text
    minutes: a number
    parts used: a list; each a private copy of a part, held inside, never changed once written
  
  Where it is used
    - "work done" of a repair job: a list; each a piece of work, held inside
  $ vivace show ../usability/data-3/written/shop.data "repair job" | tail -12
              a part:
                part number: P-001
                name: Brake pad
                price: 12.50
              a part:
                part number: P-001
                name: Brake pad
                price: 12.50
          a piece of work:
            description: True the rear wheel
            minutes: 25
            parts used: 

A record may be identified in more than one way, and a field may be
unique; each must differ between records. A short list of small
records held inside may be a table beneath its field (D37).

  $ vivace show ../examples/data/library.data notice
  A notice (notices), identified by number; also by member and sent on
    A letter sent to a member, with the lines it carried.
    number: text
    member: points to a member, by its card number
    sent on: a date; never changed once written
    lines: a list; each a notice line, held inside
  
  No other record points to it or holds it.
  
  In the examples "a quiet week"
    notices (1)
      a notice:
        number: N-31
        member: M-7
        sent on: 2026-12-15
        lines:
          a notice line:
            copy: B-104
            due: 2026-12-22
  $ vivace show ../examples/data/library.data member | sed -n 1,8p
  A member (members), identified by card number; also by email
    a record of the domain's kind: member
    card number: text
    name: text
    email: text, unique, if any
    address: an address, held inside
    phones: a list of text, if any
  
  $ sed -e 's/      name: Tom Reyes/      name: Tom Reyes\n      email: ana@example.org/' -e 's/      sent on: 2026-12-15/      sent on: 2026-12-15\n    a notice:\n      number: N-32\n      member: M-7\n      sent on: 2026-12-15\n      lines:/' -e 's/        | B-104 | 2026-12-22 |/        | B-104 | 2026-12-22 |\n        | B-999 | soon |/' ../examples/data/library.data > keys.data
  $ vivace check keys.data
  Library records (a data model): 8 record types, 1 example set
  
  Problems (5)
    - Two members in "a quiet week" have the same email: "ana@example.org". What a record is identified by must differ. [line 87]
    - This notice has no lines. A field that may be missing is written `TYPE, if any`. [line 104]
    - Two notices in "a quiet week" have the same member and sent on: "M-7 / 2026-12-15". What a record is identified by must differ. [line 108]
    - "copy" points to the copy "B-999", and "a quiet week" has no such copy. It has: B-104, B-105, B-220. [line 116]
    - "due" is a date, written YYYY-MM-DD, and "soon" is not one. [line 116]
  
  Not sound: 5 problems to fix.
  [1]
  $ sed 's/identified by: number/told apart by: number/' ../examples/data/library.data > old.data
  $ vivace check old.data
  The data model could not be read (1 error).
  
    line 54: `told apart by:` is now written `identified by:`.
  [2]

A record placed in a cell, a pointer written as a block, and a set
with one thing twice.

  $ cat > cells.data <<END
  > data Desk records
  > 
  > a member has:
  >   card: text
  >   address: an address
  >   tags: a set of text
  >   friend: a member, if any
  >   scores: a map from text to number, if any
  >   identified by: card
  > 
  > an address (addresses) has:
  >   town: text
  > 
  > examples: two members
  >   members:
  >     | card | address | tags       |
  >     | M-1  | Ely     | new, new   |
  >     a member:
  >       card: M-2
  >       address:
  >         town: Ely
  >       tags: old
  >       friend:
  >         card: M-1
  >       scores: quiz = 7, darts = many
  >   books:
  >     | title |
  > END
  $ vivace check cells.data
  Desk records (a data model): 2 record types, 1 example set
  
  Problems (5)
    - "address" is an address, held inside, which does not fit on one line. Write the record as a block, with the fields of the address indented beneath `address:`. [line 17]
    - "tags" is a set, and "new" is in it twice. [line 17]
    - "friend" points to a member kept elsewhere, since a member is identified by card. Write only that on the line (`friend: VALUE`), and the member itself under `members:`. To keep its values here, make the field `a private copy of a member`. [line 23]
    - "scores" is a number, and "many" is not one. [line 25]
    - An example set lists records under the name of their type, as `members:`. "books" is not one. [line 26]
  
  Not sound: 5 problems to fix.
  [1]

The other commands are not asked of a data model, and a name that is
not there is said.

  $ vivace status ../examples/data/stays.data
  This file is a data model. `vivace check` checks it, and `vivace show FILE [NAME]` shows it or one of its records or example sets; the other commands are asked of a plan or a history.
  [2]
  $ vivace show ../examples/data/stays.data stays
  A stay (stays), identified by reference
    a record of the domain's kind: stay
    reference: text; never changed once written
    traveller: points to a traveller, by its email
    place: points to a place, by its code
    as booked: a private copy of a place, held inside; never changed once written
    nights: a list of dates
    paid: yes or no
    how: one of card, on arrival
  
  No other record points to it or holds it.
  
  In the examples "one booking"
    stays (1)
      a stay:
        reference: S-1001
        traveller: kai@example.org
        place: P-1
        as booked:
          code: P-1
          name: Harbour Loft
          town: Porto
          price per night: 80
          sleeps: 2
        nights: 2026-12-20, 2026-12-21
        paid: yes
        how: card
  $ vivace show ../examples/data/stays.data guest
  Stays records has no record or example set named "guest". It has: place, traveller, stay, one booking.
  [2]
