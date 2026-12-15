A data model is a document: record types with fields, and example
records checked against them (D35, D36).

  $ vivace check ../examples/data/library.data
  Library records (a data model): 6 record types, 1 example set
  
  Sound: every type can be read, and every example fits its type. Not checked: whether the examples are true to the world.
  $ vivace show ../examples/data/library.data
  Library records (a data model): 6 record types, 1 example set
    The records a library keeps to lend copies of titles to members.
    domain: library
  
  A title (titles), told apart by name
    A work the library has, in one or more copies.
    a record of the domain's kind: title
    name: text
    author: text
    subjects: a set of text
  
  A copy (copies), told apart by barcode
    One physical book.
    a record of the domain's kind: copy
    barcode: text
    title: points to a title, by its name
    condition: one of good, worn, withdrawn
  
  A member (members), told apart by card number
    a record of the domain's kind: member
    card number: text
    name: text
    address: an address, held inside
    phones: a list of text, if any
  
  An address (addresses), not told apart: it lives inside the record that holds it
    Where a member lives. It has no life apart from its member.
    street: text
    town: text
  
  A loan (loans), told apart by copy and lent on
    One lending of one copy to one member.
    copy: points to a copy, by its barcode
    member: points to a member, by its card number
    lent on: a date; never changed once written
    due: a date
    returned on: a date, if any
    sent to: an address, held inside
  
  A hold (holds), told apart by title and member
    title: points to a title, by its name
    member: points to a member, by its card number
    placed on: a date
    set aside: points to a copy, by its barcode, if any
  
  Example sets
    a quiet week: 2 titles, 3 copies, 2 members, 1 loan, 1 hold
  $ vivace show ../examples/data/library.data loan
  A loan (loans), told apart by copy and lent on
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
  A copy (copies), told apart by barcode
    One physical book.
    a record of the domain's kind: copy
    barcode: text
    title: points to a title, by its name
    condition: one of good, worn, withdrawn
  
  Where it is used
    - "copy" of a loan: points to a copy, by its barcode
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
  A stay (stays), told apart by reference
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
  Library records (a data model): 6 record types, 1 example set
  
  Problems (6)
    - "condition" is one of good, worn, withdrawn, not "torn". Did you mean "worn"? [line 62]
    - "title" points to the title "Middlemarsh", and "a quiet week" has no such title. It has: Middlemarch, Walden. Did you mean "Middlemarch"? [line 62]
    - This loan has no member. A field that may be missing is written `TYPE, if any`. [line 80]
    - A loan has no field "borrower". Its fields: copy, member, lent on, due, returned on, sent to. [line 82]
    - "due" is a date, written YYYY-MM-DD, and "22 Dec" is not one. [line 84]
    - Two holds in "a quiet week" are both "Middlemarch / M-9". What a record is told apart by must differ. [line 91]
  
  Not sound: 6 problems to fix.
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
  >   told apart by: number, till, note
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
    - A sale is told apart by "note", which may be missing (`if any`). What tells records apart must always be there. [line 9]
    - A sale is told apart by "till", which is not one of its fields. [line 9]
    - The key of the map "prices" must be a simple value or a record that is told apart. [line 11]
    - A line always holds a line inside itself, directly or through its fields, so none could be written out. Make a field `if any`, or tell the inner record apart so that it is pointed to. [line 13]
    - `record of:` names a kind of the domain, and this document names no domain. Add `domain: NAME` near the top. [line 16]
    - A bundle always holds a bundle inside itself, directly or through its fields, so none could be written out. Make a field `if any`, or tell the inner record apart so that it is pointed to. [line 18]
    - `one of` needs its words: `one of good, worn`. [line 22]
  
  Still open (2)
    - To be decided: the type of "when" in a sale: a date, or a date and time? [line 8]
    - A nothing has no fields yet. [line 24]
  
  Suggestions (1)
    - Nothing tells one loose end from another and no record holds one. Say what it is told apart by (`told apart by: FIELD`), or use it as a field of another record. [line 21]
  
  Not sound: 9 problems to fix.
  [1]

What the first trial wrote, in the form it first tried: a list of
immutable private copies.

  $ vivace check ../usability/data-3/written/shop.data
  Bicycle repair shop records (a data model): 5 record types, 1 example set
  
  Sound: every type can be read, and every example fits its type. Not checked: whether the examples are true to the world.
  $ vivace show ../usability/data-3/written/shop.data "piece of work"
  A piece of work (pieces of work), not told apart: it lives inside the record that holds it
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
  >   told apart by: card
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
    - "friend" points to a member kept elsewhere, since a member is told apart by card. Write only that on the line (`friend: VALUE`), and the member itself under `members:`. To keep its values here, make the field `a private copy of a member`. [line 23]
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
  A stay (stays), told apart by reference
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
