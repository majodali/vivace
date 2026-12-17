A data model is a document: record types with fields, and example
records checked against them (D35, D36).

  $ vivace check ../examples/systems/library.data
  Library records (a data model): 8 record types, 3 example sets
  
  Sound: every type can be read, and every example fits its type. 14 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace show ../examples/systems/library.data
  Library records (a data model): 8 record types, 3 example sets
    The records a library keeps to lend copies of titles to members.
    domain: library
  
  A title (titles), identified by name
    A work the library has, in one or more copies.
    kept in: catalogue
    a record of the domain's kind: title
    name: text
    author: text
    subjects: a set of text
    copies: every copy whose title is this one; not written here, it follows from the copies
  
  A copy (copies), identified by barcode
    One physical book.
    kept in: catalogue
    a record of the domain's kind: copy
    barcode: text
    title: belongs to a title, by its name; removed when that record is
    condition: one of good, worn, withdrawn
  
  A member (members), identified by card number; also by email
    kept in: membership
    a record of the domain's kind: member
    card number: text
    name: text
    email: text, unique, if any
    address: an address, held inside
    phones: a list of text, if any
    loans: every loan whose member is this one; not written here, it follows from the loans
  
  An address (addresses), not identified: it lives inside the record that holds it
    Where a member lives. It has no life apart from its member.
    street: text
    town: text
  
  A loan (loans), identified by copy and lent on
    One lending of one copy to one member.
    kept in: loans register
    copy: points to a copy, by its barcode
    member: points to a member, by its card number
    lent on: a date; never changed once written
    due: a date
    returned on: a date, if any
    sent to: an address, held inside
  
  A notice (notices), identified by number; also by member and sent on
    A letter sent to a member, with the lines it carried.
    kept in: post book
    number: text
    member: points to a member, by its card number
    sent on: a date; never changed once written
    lines: a list; each a notice line, held inside
  
  A notice line (notice lines), not identified: it lives inside the record that holds it
    copy: points to a copy, by its barcode
    due: a date
  
  A hold (holds), identified by title and member
    kept in: catalogue
    title: points to a title, by its name
    member: points to a member, by its card number
    placed on: a date
    set aside: points to a copy, by its barcode, if any
  
  Repositories
    catalogue: keeps titles, copies and holds
    membership: keeps members
    loans register: keeps loans
    post book: keeps notices
    Each can add a record, get one by what identifies it, find those where a condition holds, change one, and remove one.
  
  Questions
    still out: loans where returned on is missing  (read in words)
    overdue on the 20th: loans where returned on is missing and due is before 2026-12-20  (read in words)
    worn copies of novels: copies where condition is worn and title's subjects includes novels  (read in words)
    loans to Ely: loans where member's address's town is Ely  (read in words)
    members with nothing out: members where loans is empty  (read in words)
  
  What facts of the domain mean in these records
    {copy} is lent to {member}
        means: exists(loans where copy = {copy} and member = {member} and returned on is missing)
    {member} has a hold on {title}
        means: exists(holds where title = {title} and member = {member})
    {copy} is set aside for {member}
        means: exists(holds where member = {member} and set aside = {copy})
  
  Operations
    is a copy of {title} in
      gives: yes or no
      reads: copies
    place a hold for {member} on {title}
      ends: placed, already held
      already held when: exists(holds where title = {title} and member = {member})
      does:
        add hold: title = {title}, member = {member}, placed on = today
      makes true: {member} has a hold on {title}
      adds: a hold
    is {title} held
      about: The hold that has waited longest, when there is one.
      gives: a hold when it is held
      ends: it is held, it is not
      it is not when: not exists(holds where title = {title})
      does:
        give first(holds where title = {title}, by placed on)
      reads: holds
    set {copy} aside for {member}
      does:
        change every holds where member = {member} and set aside is missing: set aside = {copy}
      makes true: {copy} is set aside for {member}
      changes: a hold, a copy
    put {copy} back on the shelf
      makes true: {copy} is on the shelf
      changes: a copy
    close the hold of {member} on {title}
      does:
        remove hold {title} / {member}
      makes true: {member} has no hold on {title}
      removes: a hold
    which held copies have waited seven days
      gives: a list of copies
      reads: holds
    another morning has come
    note that {member} has been reminded that {copy} is waiting
      makes true: {member} has been reminded that {copy} is waiting
    lend {copy} to {member}
      gives: a loan
      ends: lent, already out
      already out when: exists(loans where copy = {copy} and returned on is missing)
      does:
        add loan: copy = {copy}, member = {member}, lent on = today, due = today + 21 days, sent to = {member}.address
      makes true: {copy} is lent to {member}
      adds: a loan
    take {copy} back from {member}
      does:
        change every loans where copy = {copy} and returned on is missing: returned on = today
      makes true: {copy} is not lent to {member}
      changes: a loan
    renew the loan of {copy}
      ends: refused, renewed
      changes: a loan
    enrol {name: text} of {street: text} in {town: text} with card {card number: text}
      gives: a member
      ends: enrolled, card in use
      card in use when: exists(members where card number = {card number})
      does:
        add member: card number = {card number}, name = {name}, address = (street = {street}, town = {town})
      adds: a member
  
  Example sets
    a quiet week: 2 titles, 3 copies, 2 members, 1 loan, 1 notice, 1 hold
    after the return: 2 titles, 3 copies, 2 members, 2 loans, 1 notice
    before Tom asks: 2 titles, 3 copies, 2 members, 1 loan, 1 notice
  
  Facts of the domain with no meaning here, so never checked on the records
    {copy} is a copy of {title}
    {copy} is on the shelf
    {member} has been reminded that {copy} is waiting
  $ vivace show ../examples/systems/library.data loan
  A loan (loans), identified by copy and lent on
    One lending of one copy to one member.
    kept in: loans register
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
  
  In the examples "after the return"
    loans (2)
      a loan:
        copy: B-104
        member: M-7
        lent on: 2026-12-01
        due: 2026-12-22
        returned on: 2026-12-18
        sent to:
          street: 1 High Street
          town: Ely
      a loan:
        copy: B-104
        member: M-9
        lent on: 2026-12-18
        due: 2027-01-08
        sent to:
          street: 4 Mill Lane
          town: Ely
  
  In the examples "before Tom asks"
    loans (1)
      a loan:
        copy: B-104
        member: M-7
        lent on: 2026-12-01
        due: 2026-12-22
        sent to:
          street: 1 High Street
          town: Ely
  $ vivace show ../examples/systems/library.data copy
  A copy (copies), identified by barcode
    One physical book.
    kept in: catalogue
    a record of the domain's kind: copy
    barcode: text
    title: belongs to a title, by its name; removed when that record is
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
  
  In the examples "after the return"
    copies (3)
      | barcode | title       | condition |
      | B-104   | Middlemarch | good      |
      | B-105   | Middlemarch | worn      |
      | B-220   | Walden      | good      |
  
  In the examples "before Tom asks"
    copies (3)
      | barcode | title       | condition |
      | B-104   | Middlemarch | good      |
      | B-105   | Middlemarch | worn      |
      | B-220   | Walden      | good      |
  $ vivace show ../examples/systems/library.data "a quiet week"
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
  
  Expected
    still out: B-104 / 2026-12-01
    overdue on the 20th: none
    worn copies of novels: B-105
    how many copies where condition is not withdrawn: 3
    members with nothing out: M-9
    titles where copies includes B-220: Walden

A record that is told apart is pointed to; one that is not is held
inside. A private copy holds the values of a record that is told apart,
and `immutable` says a value is never changed once written.

  $ vivace check ../examples/systems/stays.data
  Stays records (a data model): 3 record types, 1 example set
  
  Sound: every type can be read, and every example fits its type. Not checked: whether the examples are true to the world.
  $ vivace show ../examples/systems/stays.data stay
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

  $ cp ../examples/systems/library.domain .
  $ sed -e 's/| B-105   | Middlemarch | worn /| B-105   | Middlemarsh | torn /' -e 's/      due: 2026-12-22/      due: 22 Dec/' -e 's/      member: M-7/      borrower: M-7/' -e 's/    | Middlemarch | M-9    | 2026-12-05 |/    | Middlemarch | M-9    | 2026-12-05 |\n    | Middlemarch | M-9    | 2026-12-06 |/' -e 's/      phones: 555 0101, 555 0102/      phones:\n        street: x/' ../examples/systems/library.data > bad.data
  $ vivace check bad.data
  Library records (a data model): 8 record types, 3 example sets
  
  Problems (15)
    - "condition" is one of good, worn, withdrawn, not "torn". Did you mean "worn"? [line 164]
    - "title" points to the title "Middlemarsh", and "a quiet week" has no such title. It has: Middlemarch, Walden. Did you mean "Middlemarch"? [line 164]
    - This loan has no member. A field that may be missing is written `TYPE, if any`. [line 183]
    - A loan has no field "borrower". Its fields: copy, member, lent on, due, returned on, sent to. [line 185]
    - "due" is a date, written YYYY-MM-DD, and "22 Dec" is not one. [line 187]
    - This notice has no member. A field that may be missing is written `TYPE, if any`. [line 192]
    - A notice has no field "borrower". Its fields: number, member, sent on, lines. [line 194]
    - Two holds in "a quiet week" have the same title and member: "Middlemarch / M-9". What a record is identified by must differ. [line 202]
    - In "a quiet week", "worn copies of novels" was expected to be B-105, and it is: none. [line 206]
    - In "a quiet week", "members with nothing out" was expected to be M-9, and it is: M-7, M-9. [line 208]
    - In "after the return", `remove the member M-7` was expected to be refused, and nothing refuses it. [line 229]
    - In "after the return", "how many holds" was expected to be 0, and it is: 1. [line 233]
    - In "after the return", "members with nothing out" was expected to be none, and it is: M-7. [line 234]
    - In "after the return", "loans to Ely" was expected to be B-104 / 2026-12-01, B-104 / 2026-12-18, and it is: B-104 / 2026-12-18. [line 235]
    - In "before Tom asks", "how many holds" was expected to be 0, and it is: 1. [line 243]
  
  Not sound: 15 problems to fix.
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
    - "product" is not a type. A type is text, number, date, yes or no, one of WORDS, a record written in this document (sale, line, bundle, loose end, nothing), a private copy of one of those records, or a list of, a set of or a map from any of these. After a type may stand `, if any`, `, unique` and `, immutable`. [line 5]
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

  $ vivace show ../examples/systems/library.data notice
  A notice (notices), identified by number; also by member and sent on
    A letter sent to a member, with the lines it carried.
    kept in: post book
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
  
  In the examples "after the return"
    notices (1)
      a notice:
        number: N-31
        member: M-7
        sent on: 2026-12-15
        lines:
          a notice line:
            copy: B-104
            due: 2026-12-22
  
  In the examples "before Tom asks"
    notices (1)
      a notice:
        number: N-31
        member: M-7
        sent on: 2026-12-15
        lines:
          a notice line:
            copy: B-104
            due: 2026-12-22
  $ vivace show ../examples/systems/library.data member | sed -n 1,8p
  A member (members), identified by card number; also by email
    kept in: membership
    a record of the domain's kind: member
    card number: text
    name: text
    email: text, unique, if any
    address: an address, held inside
    phones: a list of text, if any
  $ sed -e 's/      name: Tom Reyes/      name: Tom Reyes\n      email: ana@example.org/' -e 's/      sent on: 2026-12-15/      sent on: 2026-12-15\n    a notice:\n      number: N-32\n      member: M-7\n      sent on: 2026-12-15\n      lines:/' -e 's/        | B-104 | 2026-12-22 |/        | B-104 | 2026-12-22 |\n        | B-999 | soon |/' ../examples/systems/library.data > keys.data
  $ vivace check keys.data
  Library records (a data model): 8 record types, 3 example sets
  
  Problems (5)
    - Two members in "a quiet week" have the same email: "ana@example.org". What a record is identified by must differ. [line 175]
    - This notice has no lines. A field that may be missing is written `TYPE, if any`. [line 192]
    - Two notices in "a quiet week" have the same member and sent on: "M-7 / 2026-12-15". What a record is identified by must differ. [line 196]
    - "copy" points to the copy "B-999", and "a quiet week" has no such copy. It has: B-104, B-105, B-220. [line 204]
    - "due" is a date, written YYYY-MM-DD, and "soon" is not one. [line 204]
  
  Not sound: 5 problems to fix.
  [1]
  $ sed 's/identified by: number/told apart by: number/' ../examples/systems/library.data > old.data
  $ vivace check old.data
  The data model could not be read (1 error).
  
    line 56: `told apart by:` is now written `identified by:`.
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

  $ vivace status ../examples/systems/stays.data
  This file is a data model. `vivace check` checks it, and `vivace show FILE [NAME]` shows it or one of its records or example sets; the other commands are asked of a plan or a history.
  [2]
  $ vivace show ../examples/systems/stays.data stays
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
  $ vivace show ../examples/systems/stays.data guest
  Stays records has no record or example set named "guest". It has: place, traveller, stay, one booking.
  [2]

Records are kept in repositories; questions have names and conditions;
an example set may begin as another and be changed; and what a question
answers in an example set may be expected and is then checked.

  $ vivace show ../examples/systems/library.data | sed -n '/^Repositories/,$p'
  Repositories
    catalogue: keeps titles, copies and holds
    membership: keeps members
    loans register: keeps loans
    post book: keeps notices
    Each can add a record, get one by what identifies it, find those where a condition holds, change one, and remove one.
  
  Questions
    still out: loans where returned on is missing  (read in words)
    overdue on the 20th: loans where returned on is missing and due is before 2026-12-20  (read in words)
    worn copies of novels: copies where condition is worn and title's subjects includes novels  (read in words)
    loans to Ely: loans where member's address's town is Ely  (read in words)
    members with nothing out: members where loans is empty  (read in words)
  
  What facts of the domain mean in these records
    {copy} is lent to {member}
        means: exists(loans where copy = {copy} and member = {member} and returned on is missing)
    {member} has a hold on {title}
        means: exists(holds where title = {title} and member = {member})
    {copy} is set aside for {member}
        means: exists(holds where member = {member} and set aside = {copy})
  
  Operations
    is a copy of {title} in
      gives: yes or no
      reads: copies
    place a hold for {member} on {title}
      ends: placed, already held
      already held when: exists(holds where title = {title} and member = {member})
      does:
        add hold: title = {title}, member = {member}, placed on = today
      makes true: {member} has a hold on {title}
      adds: a hold
    is {title} held
      about: The hold that has waited longest, when there is one.
      gives: a hold when it is held
      ends: it is held, it is not
      it is not when: not exists(holds where title = {title})
      does:
        give first(holds where title = {title}, by placed on)
      reads: holds
    set {copy} aside for {member}
      does:
        change every holds where member = {member} and set aside is missing: set aside = {copy}
      makes true: {copy} is set aside for {member}
      changes: a hold, a copy
    put {copy} back on the shelf
      makes true: {copy} is on the shelf
      changes: a copy
    close the hold of {member} on {title}
      does:
        remove hold {title} / {member}
      makes true: {member} has no hold on {title}
      removes: a hold
    which held copies have waited seven days
      gives: a list of copies
      reads: holds
    another morning has come
    note that {member} has been reminded that {copy} is waiting
      makes true: {member} has been reminded that {copy} is waiting
    lend {copy} to {member}
      gives: a loan
      ends: lent, already out
      already out when: exists(loans where copy = {copy} and returned on is missing)
      does:
        add loan: copy = {copy}, member = {member}, lent on = today, due = today + 21 days, sent to = {member}.address
      makes true: {copy} is lent to {member}
      adds: a loan
    take {copy} back from {member}
      does:
        change every loans where copy = {copy} and returned on is missing: returned on = today
      makes true: {copy} is not lent to {member}
      changes: a loan
    renew the loan of {copy}
      ends: refused, renewed
      changes: a loan
    enrol {name: text} of {street: text} in {town: text} with card {card number: text}
      gives: a member
      ends: enrolled, card in use
      card in use when: exists(members where card number = {card number})
      does:
        add member: card number = {card number}, name = {name}, address = (street = {street}, town = {town})
      adds: a member
  
  Example sets
    a quiet week: 2 titles, 3 copies, 2 members, 1 loan, 1 notice, 1 hold
    after the return: 2 titles, 3 copies, 2 members, 2 loans, 1 notice
    before Tom asks: 2 titles, 3 copies, 2 members, 1 loan, 1 notice
  
  Facts of the domain with no meaning here, so never checked on the records
    {copy} is a copy of {title}
    {copy} is on the shelf
    {member} has been reminded that {copy} is waiting
  $ vivace show ../examples/systems/library.data "after the return" | sed -n '1,4p;/^loans/,/^notices/p;/^Expected/,$p'
  after the return (an example set of Library records)
    begins as "a quiet week"
    then: changed the loan B-104 / 2026-12-01; removed the hold Middlemarch / M-9; added a loan B-104 / 2026-12-18
  
  loans (2)
    a loan:
      copy: B-104
      member: M-7
      lent on: 2026-12-01
      due: 2026-12-22
      returned on: 2026-12-18
      sent to:
        street: 1 High Street
        town: Ely
    a loan:
      copy: B-104
      member: M-9
      lent on: 2026-12-18
      due: 2027-01-08
      sent to:
        street: 4 Mill Lane
        town: Ely
  
  notices (1)
  Expected
    still out: B-104 / 2026-12-18
    how many loans: 2
    how many holds: 0
    members with nothing out: none
    loans to Ely: B-104 / 2026-12-01, B-104 / 2026-12-18
  $ vivace ask ../examples/systems/library.data "a quiet week" "still out"
  still out (loans where returned on is missing), in "a quiet week"
  
  B-104 / 2026-12-01
  
  loans (1)
    a loan:
      copy: B-104
      member: M-7
      lent on: 2026-12-01
      due: 2026-12-22
      sent to:
        street: 1 High Street
        town: Ely
  
  1 of 1 loan
  $ vivace ask ../examples/systems/library.data "after the return" "copies where title's author is George Eliot and (condition is good or condition is worn)"
  copies where title's author is George Eliot and (condition is good or condition is worn), in "after the return"
  
  B-104, B-105
  
  copies (2)
    | barcode | title       | condition |
    | B-104   | Middlemarch | good      |
    | B-105   | Middlemarch | worn      |
  
  2 of 3 copies
  $ vivace ask ../examples/systems/library.data "a quiet week" "how many members where phones is empty"
  how many members where phones is empty, in "a quiet week"
  
  1, of 2 members
  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where due is on or before 2026-12-22 and not member is M-9"
  loans where due is on or before 2026-12-22 and not member is M-9, in "a quiet week"
  
  B-104 / 2026-12-01
  
  loans (1)
    a loan:
      copy: B-104
      member: M-7
      lent on: 2026-12-01
      due: 2026-12-22
      sent to:
        street: 1 High Street
        town: Ely
  
  1 of 1 loan
  $ vivace ask ../examples/systems/library.data "a quiet week" "holds where set aside is missing"
  holds where set aside is missing, in "a quiet week"
  
  Middlemarch / M-9
  
  holds (1)
    | title       | member | placed on  |
    | Middlemarch | M-9    | 2026-12-05 |
  
  1 of 1 hold

A question that does not fit the types is refused, with why.

  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where due is soon"
  "due" is a date, written YYYY-MM-DD, and "soon" is not one. A date is compared with `is before`, `is after`, `is on or before`, `is on or after`.
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where member's name's length is 3"
  "name" is text, so there is nothing of its own to ask about (`name's length`).
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where due is missing"
  "due" is never missing: its type does not say `if any`.
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where borrower is M-7"
  A loan has no field "borrower". Its fields: copy, member, lent on, due, returned on, sent to.
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where copy's condition is torn"
  "copy's condition" is one of good, worn, withdrawn, not "torn". Did you mean "worn"?
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where member is more than 3"
  "member" points to a member, by its card number; `more than` and `less than` are asked of a number.
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet week" "books"
  A question asks for records of one type: `titles`, `titles where CONDITION`, `how many titles`. "books" is not a record of this model. Its records: titles, copies, members, addresses, loans, notices, notice lines, holds.
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet weak" "loans"
  Library records has no example set named "a quiet weak". Did you mean "a quiet week"? It has: a quiet week, after the return, before Tom asks.
  [2]
  $ vivace ask ../examples/systems/library.data "a quiet week" "loans where overdue"
  I can't read "overdue" as a condition. Write `FIELD is VALUE`, `FIELD is before DATE`, `FIELD is more than NUMBER`, `FIELD is missing`, `FIELD includes VALUE`; join with `and`, `or`, `not`, and brackets.
  [2]

A change that cannot be made is a problem: an immutable field, what
identifies a record, a record that is pointed to, a record that is not
there. An expectation that is not met is a problem.

  $ cat > changes.data <<END
  > data Desk records
  > 
  > a member has:
  >   card: text
  >   name: text
  >   joined: date, immutable
  >   email: text, if any
  >   identified by: card
  > 
  > a loan has:
  >   number: text
  >   member: a member
  >   out: yes or no
  >   identified by: number
  > 
  > a note has:
  >   words: text
  > 
  > repositories:
  >   desk drawer: keeps members, notes
  >   second drawer: keeps members
  >   shelf: keeps books
  > 
  > questions:
  >   out now: loans where out is yes
  >   badly put: loans where out is maybe
  > 
  > examples: start
  >   members:
  >     | card | name | joined     | email         |
  >     | M-1  | Ana  | 2026-01-05 | ana@example.org |
  >     | M-2  | Tom  | 2026-02-01 |               |
  >   loans:
  >     | number | member | out |
  >     | L-1    | M-1    | yes |
  >   expect:
  >     out now: L-1
  >     how many members: 3
  > 
  > examples: later
  >   from: start
  >   change the member M-1:
  >     joined: 2026-01-06
  >     card: M-9
  >     email: missing
  >     name: missing
  >     shoe size: 9
  >   change the member M-7:
  >     name: Bo
  >   remove the member M-1
  >   remove the member M-2
  >   remove the note first
  >   add a loan:
  >     number: L-2
  >     member: M-2
  >     out: no
  >   add a book:
  >   expect:
  >     out now: L-2
  >     notes: none
  > 
  > examples: adrift
  >   from: nowhere
  > END
  $ vivace check changes.data
  Desk records (a data model): 3 record types, 3 example sets
  
  Problems (17)
    - Members are kept in "desk drawer" and "second drawer". A record is kept in one place; if two places keep the same kind of record for different purposes, make them two records. [line 20]
    - The repository "desk drawer" cannot keep notes: a note is not identified by anything, so it lives inside the record that holds it and is kept with that. [line 20]
    - The repository "shelf" keeps "books", which is not a record of this model. [line 22]
    - In the question "badly put": "out" is yes or no, not "maybe". [line 26]
    - In "start", "how many members" was expected to be 3, and it is: 2. [line 38]
    - "joined" of a member is immutable: it is never changed once written. [line 43]
    - "card" is what identifies a member, and other records may point to it by that. Remove the member and add it again under its new card. [line 44]
    - "name" is never missing: its type does not say `if any`. [line 46]
    - A member has no field "shoe size". [line 47]
    - There is no member "M-7" here. There are: M-1, M-2. Did you mean "M-1"? [line 48]
    - The member "M-1" cannot be removed: it is pointed to by "member" of the loan L-1. Remove or change those first. [line 50]
    - A note is not identified by anything, so one cannot be named; change the record that holds it. [line 52]
    - "member" points to the member "M-2", and "later" has no such member. It has: M-1. Did you mean "M-1"? [line 55]
    - To add a record write `add a RECORD:` with its fields beneath, as `add a loan:`. [line 57]
    - In "later", "out now" was expected to be L-2, and it is: L-1. [line 59]
    - Notes are not identified by anything, so an answer cannot name them. Expect `how many ...` instead. [line 60]
    - `from:` names an example set written above this one, and "nowhere" is not one. [line 63]
  
  Still open (1)
    - No repository keeps loans. [line 10]
  
  Suggestions (1)
    - Nothing tells one note from another and no record holds one. Say what it is identified by (`identified by: FIELD`), or use it as a field of another record. [line 16]
  
  Not sound: 17 problems to fix.
  [1]
  $ vivace show changes.data later
  later (an example set of Desk records)
    begins as "start"
    then: removed the member M-2; added a loan L-2
  
  members (1)
    | card | name | joined     | email           |
    | M-1  | Ana  | 2026-01-05 | ana@example.org |
  
  loans (2)
    | number | member | out |
    | L-1    | M-1    | yes |
    | L-2    | M-2    | no  |
  
  Expected
    out now: L-1  (not what was expected)

A change is made whole or not at all, and one that must be refused can
be written as such: it is then checked to be refused, and not made.
What the second trial wrote is kept, with its refusals put that way.

  $ vivace check ../usability/data-4/written/shop.data
  Bicycle repair shop records (a data model): 5 record types, 3 example sets
  
  Sound: every type can be read, and every example fits its type. 10 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace show ../usability/data-4/written/shop.data "things a repository refuses" | sed -n '1,3p;/^Refused/,$p'
  things a repository refuses (an example set of Bicycle repair shop records)
    begins as "a week in March"
  
  Refused, as expected
    change the repair job J-1
      "booked in" of a repair job is immutable: it is never changed once written.
    remove the customer 555 0102
      The customer "555 0102" cannot be removed: it is pointed to by "owner" of the bicycle RM55501. Remove or change those first.
    change the part P-003
      "part number" is what identifies a part, and other records may point to it by that. Remove the part and add it again under its new part number.
  $ vivace show ../examples/systems/library.data "after the return" | sed -n '/^Refused/,$p'
  Refused, as expected
    change the loan B-104 / 2026-12-01
      "lent on" of a loan is immutable: it is never changed once written.
    remove the member M-7
      The member "M-7" cannot be removed: it is pointed to by "member" of the loan B-104 / 2026-12-01 and "member" of the notice N-31. Remove or change those first.
  
  Expected
    still out: B-104 / 2026-12-18
    how many loans: 2
    how many holds: 0
    members with nothing out: none
    loans to Ely: B-104 / 2026-12-01, B-104 / 2026-12-18
  $ vivace ask ../usability/data-4/written/shop.data "the week after" "repair jobs where bicycle's make is trek and status is one of done, collected" | head -3
  repair jobs where bicycle's make is trek and status is one of done, collected, in "the week after"
  
  J-1, J-3, J-5
  $ vivace ask ../usability/data-4/written/shop.data "the week after" "how many repair jobs where status is not one of done, collected"
  how many repair jobs where status is not one of done, collected, in "the week after"
  
  2, of 6 repair jobs
  $ vivace ask ../usability/data-4/written/shop.data "the week after" "parts where price is over 10"
  "price" is a number, and "over 10" is not one. A number is compared with `is more than`, `is less than`, `is at least`, `is at most`.
  [2]
  $ vivace ask ../usability/data-4/written/shop.data "the week after" "jobs"
  A question asks for records of one type: `customers`, `customers where CONDITION`, `how many customers`. "jobs" is not a record of this model. Its records: customers, bicycles, parts, pieces of work, repair jobs.
  [2]
  $ cat > refused.data <<END
  > data Desk records
  > a member has:
  >   card: text
  >   name: text
  >   identified by: card
  > examples: start
  >   members:
  >     | card | name |
  >     | M-1  | Ana  |
  >   refused:
  >     change the member M-1:
  >       name: Anna
  > END
  $ vivace check refused.data
  Desk records (a data model): 1 record type, 1 example set
  
  Problems (1)
    - In "start", `change the member M-1` was expected to be refused, and nothing refuses it. [line 11]
  
  Not sound: 1 problem to fix.
  [1]

A pointer may be followed the other way, when the record pointed to
says so. It is not written in examples; it follows (D39).

  $ vivace show ../examples/systems/library.data member | sed -n 1,12p
  A member (members), identified by card number; also by email
    kept in: membership
    a record of the domain's kind: member
    card number: text
    name: text
    email: text, unique, if any
    address: an address, held inside
    phones: a list of text, if any
    loans: every loan whose member is this one; not written here, it follows from the loans
  
  Where it is used
    - "member" of a loan: points to a member, by its card number
  $ vivace ask ../examples/systems/library.data "a quiet week" "members with nothing out"
  members with nothing out (members where loans is empty), in "a quiet week"
  
  M-9
  
  members (1)
    a member:
      card number: M-9
      name: Tom Reyes
      address:
        street: 4 Mill Lane
        town: Ely
  
  1 of 2 members
  $ vivace ask ../examples/systems/library.data "after the return" "how many members where loans is not empty"
  how many members where loans is not empty, in "after the return"
  
  2, of 2 members
  $ vivace ask ../examples/systems/library.data "a quiet week" "titles where copies includes B-220" | head -3
  titles where copies includes B-220, in "a quiet week"
  
  Walden
  $ cat > back.data <<END
  > data Shop records
  > a customer has:
  >   phone: text
  >   bicycles: every bicycle whose owner is this customer
  >   jobs: every job whose customer is this customer
  >   frames: every bicycle whose frame is this customer
  >   others: every bicycle whose owner is this bicycle
  >   sheds: every shed whose owner is this customer
  >   identified by: phone
  > a bicycle has:
  >   frame: text
  >   owner: a customer
  >   identified by: frame
  > examples: one
  >   customers:
  >     | phone | bicycles |
  >     | 555   | F-1      |
  >   bicycles:
  >     | frame | owner |
  >     | F-1   | 555   |
  > END
  $ vivace check back.data
  Shop records (a data model): 2 record types, 1 example set
  
  Problems (5)
    - There is no record "job" here. [line 5]
    - "frame" of a bicycle is text; it does not point to a customer, so there is nothing to follow back. [line 6]
    - "others" is a field of a customer, so it ends `is this customer`, not `this bicycle`. [line 7]
    - There is no record "shed" here. [line 8]
    - "bicycles" is not written: it follows from "owner" of the bicycles. Write the pointer there. [line 17]
  
  Not sound: 5 problems to fix.
  [1]

A record that exists only while another does `belongs to` it, and is
removed with it. Any other removal of a record that is pointed to is
refused: what else should happen is a rule of the business, stated
step by step (D41, D42). `immutable` after `belongs to` says it is
never transferred.

  $ cat > gone.data <<END
  > data Shop records
  > 
  > a customer has:
  >   phone: text
  >   name: text
  >   identified by: phone
  > 
  > a bicycle has:
  >   frame: text
  >   owner: belongs to a customer, immutable
  >   lent to: a customer, if any
  >   identified by: frame
  > 
  > a job has:
  >   number: text
  >   bicycle: belongs to a bicycle
  >   helpers: a set of customers
  >   booked by: a customer
  >   identified by: number
  > 
  > a note has:
  >   number: text
  >   job: a job, if any, cleared when the job is removed
  >   size: belongs to number
  >   readers: belongs to a set of customers
  >   written: an immutable date
  >   identified by: number
  > 
  > examples: start
  >   customers:
  >     | phone | name |
  >     | 1     | Ana  |
  >     | 2     | Tom  |
  >     | 3     | Mei  |
  >   bicycles:
  >     | frame | owner | lent to |
  >     | F-1   | 1     | 2       |
  >     | F-2   | 2     |         |
  >   jobs:
  >     | number | bicycle | helpers | booked by |
  >     | J-1    | F-1     | 2, 3    | 3         |
  > 
  > examples: Tom goes
  >   from: start
  >   change the bicycle F-1:
  >     lent to: missing
  >   change the job J-1:
  >     helpers: 3
  >   remove the customer 2
  >   expect:
  >     how many bicycles: 1
  >     bicycles where lent to is missing: F-1
  >     jobs where helpers includes 3: J-1
  > 
  > examples: Ana goes
  >   from: start
  >   remove the customer 1
  >   expect:
  >     how many jobs: 0
  >     how many bicycles: 1
  > 
  > examples: Mei stays
  >   from: start
  >   refused:
  >     remove the customer 3
  >     remove the customer 2
  >     change the bicycle F-2:
  >       owner: 3
  > END
  $ vivace check gone.data
  Shop records (a data model): 4 record types, 4 example sets
  
  Problems (4)
    - What happens to other records when one is removed is no longer said on a field. A record that exists only while another does `belongs to` it (`owner: belongs to a customer`) and is removed with it; anything else is a rule of the business, and an example states the removals one after another. [line 23]
    - "size" cannot belong to that: a record belongs to one record that is identified, as `owner: belongs to a customer`. [line 24]
    - "readers" cannot belong to that: a record belongs to one record that is identified, as `owner: belongs to a customer`. [line 25]
    - `immutable` is written after the type: `written: a date, immutable`. [line 26]
  
  Not sound: 4 problems to fix.
  [1]
  $ grep -v "  job: a job, if any, cleared\|  size: belongs\|  readers: belongs\|  written: an immutable" gone.data > gone2.data
  $ vivace check gone2.data
  Shop records (a data model): 4 record types, 4 example sets
  
  Sound: every type can be read, and every example fits its type. 8 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace show gone2.data bicycle | sed -n 1,5p
  A bicycle (bicycles), identified by frame
    frame: text
    owner: belongs to a customer, by its phone; removed when that record is; never transferred to another
    lent to: points to a customer, by its phone, if any
  
  $ vivace show gone2.data "Tom goes" | sed -n 1,3p
  Tom goes (an example set of Shop records)
    begins as "start"
    then: changed the bicycle F-1; changed the job J-1; removed the customer 2 (and so removed the bicycle F-2)
  $ vivace show gone2.data "Ana goes" | sed -n 1,3p
  Ana goes (an example set of Shop records)
    begins as "start"
    then: removed the customer 1 (and so removed the bicycle F-1 and removed the job J-1)
  $ vivace show gone2.data "Mei stays" | sed -n '/^Refused/,$p'
  Refused, as expected
    remove the customer 3
      The customer "3" cannot be removed: it is pointed to by "helpers" of the job J-1 and "booked by" of the job J-1. Remove or change those first.
    remove the customer 2
      The customer "2" cannot be removed: it is pointed to by "lent to" of the bicycle F-1 and "helpers" of the job J-1. Remove or change those first.
    change the bicycle F-2
      "owner" of a bicycle is immutable: it is never changed once written.

A record's key may be numbered by the model (D47): `numbered from J-1`.
A record added without it is given the next number.

  $ cat > numbered.data <<END
  > data Tickets
  > about: Tickets, numbered as they come.
  > 
  > a ticket has:
  >   number: text, numbered from T-08
  >   about what: text
  >   raised on: date, numbered from 1
  >   colour: text, numbered from red
  >   identified by: number
  > 
  > repositories:
  >   desk: keeps tickets
  > 
  > examples: two
  >   tickets:
  >     | number | about what | raised on  | colour |
  >     | T-09   | a leak     | 2026-01-05 | red    |
  >     |        | a draught  | 2026-01-06 | red    |
  >   expect:
  >     tickets where about what is a draught: T-10
  > 
  > examples: three
  >   from: two
  >   add a ticket:
  >     about what: a squeak
  >     raised on: 2026-01-07
  >     colour: blue
  >   expect:
  >     tickets where about what is a squeak: T-11
  > END
  $ vivace check numbered.data
  Tickets (a data model): 1 record type, 2 example sets
  
  Problems (2)
    - `numbered from` is said of a text or a number, and "raised on" is neither. [line 7]
    - `numbered from` gives the first value, which ends in a number, as `numbered from J-1`; "red" does not. [line 8]
  
  Not sound: 2 problems to fix.
  [1]
  $ sed 's/date, numbered from 1/date/; s/text, numbered from red/text/' numbered.data > good.data
  $ vivace check good.data
  Tickets (a data model): 1 record type, 2 example sets
  
  Sound: every type can be read, and every example fits its type. 2 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace show good.data three | sed -n '/tickets/,$p'
  tickets (3)
    | number | about what | raised on  | colour |
    | T-09   | a leak     | 2026-01-05 | red    |
    | T-10   | a draught  | 2026-01-06 | red    |
    | T-11   | a squeak   | 2026-01-07 | blue   |
  
  Expected
    tickets where about what is a squeak: T-11

Two records cannot share a name or a plural (D48).

  $ cat > plural.data <<END
  > data Fleet
  > about: Buses.
  > 
  > a bus has:
  >   plate: text
  >   identified by: plate
  > 
  > a bu has:
  >   plate: text
  >   identified by: plate
  > END
  $ vivace check plural.data | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - A bu (bus) and a bus (buss) share a name, so a text that says it could mean either. Give one another plural in brackets: `a NAME (PLURAL) has:`. [line 8]
  


Nothing is chosen between two readings (D49): two identified records
where one name begins with the other; `is not X` where `not X` is a
value; a comma in a value; a question's name that is itself a question;
a name used twice. A line said once is a problem when it stands twice.

  $ cat > jobs.data <<END
  > data Jobs
  > about: Jobs in a workshop.
  > 
  > a job has:
  >   number: text
  >   state: one of open, done, not done
  >   note: text
  >   identified by: number
  > 
  > a job card has:
  >   number: text
  >   identified by: number
  > 
  > repositories:
  >   book: keeps jobs, job cards
  > 
  > questions:
  >   unfinished: jobs where state is not done
  >   noted: jobs where note is a, b
  >   jobs where state is open: jobs where state is done
  >   unfinished: jobs where state is open
  > END
  $ vivace check jobs.data | sed -n '/^Problems/,/^$/p'
  Problems (5)
    - A job and a job card are both identified, and the name of one begins with the name of the other: `the job card ...` could name either. Rename one. [line 10]
    - In the question "unfinished": `is not done` can be read two ways: "not done" is one of the values of "state", and `not` is also a word of the language. Nothing is chosen between them. For the value write `is "not done"`; for the other write `is not "done"`. [line 18]
    - In the question "noted": "a, b" has a comma in it. A value with a comma is written in quotes; for any of several values write `is one of A, B`. [line 19]
    - The name "jobs where state is open" is itself a question (records, `RECORDS where ...`, `how many RECORDS`), so where it is asked it could mean either. Give it another name. [line 20]
    - The question "unfinished" is named twice. [line 21]
  
  $ sed 's/^about: /about: Other.\nabout: /' good.data > twice.data
  $ vivace check twice.data | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - `about:` is written twice here (also on line 2). It is said once: neither line is taken over the other. [line 3]
  

`today` in a question (D48, 1): bare, it is the day the example set
says it is (`today: DATE`), and is asked of a date. An example set
that begins as another keeps its day unless it says its own.

  $ cat > due.data <<END
  > data Loans
  > about: Loans of a library.
  > 
  > a loan has:
  >   number: text
  >   due: date
  >   note: text
  >   when: one of today, later
  >   identified by: number
  > 
  > repositories:
  >   register: keeps loans
  > 
  > questions:
  >   overdue: loans where due is before today
  >   due now: loans where due is today
  >   odd: loans where note is today
  >   said: loans where note is "today"
  >   clash: loans where when is today
  > 
  > examples: a Monday
  >   today: 2026-03-09
  >   loans:
  >     | number | due | note | when |
  >     | L-1 | 2026-03-01 | today | later |
  >     | L-2 | 2026-03-09 | x | today |
  >     | L-3 | 2026-03-20 | y | later |
  >   expect:
  >     overdue: L-1
  >     due now: L-2
  >     said: L-1
  >     loans where due is on or after today: L-2, L-3
  > 
  > examples: the day after
  >   from: a Monday
  >   today: 2026-03-10
  >   expect:
  >     overdue: L-1, L-2
  > 
  > examples: no day
  >   loans:
  >     | number | due | note | when |
  >     | L-1 | 2026-03-01 | a | later |
  >   expect:
  >     overdue: L-1
  > 
  > examples: a bad day
  >   today: 2026-02-30
  >   today: tomorrow
  > END
  $ vivace check due.data | sed -n '/^Problems/,/^$/p'
  Problems (6)
    - In the question "odd": `today` is the day it is, a date, and "note" is text. For the text, write "today". [line 17]
    - In the question "clash": `today` can be read two ways here: it is the day, a word of the language, and one of the values of "when". Nothing is chosen between them. For the value write "today". [line 19]
    - "overdue" speaks of `today`, and this example set does not say what day it is. Add `today: YYYY-MM-DD` beneath `examples: no day`. [line 45]
    - `today:` is a date, written YYYY-MM-DD, and "2026-02-30" is not one. [line 48]
    - `today:` is a date, written YYYY-MM-DD, and "tomorrow" is not one. [line 49]
    - `today:` is written twice here (also on line 48). It is said once: neither line is taken over the other. [line 49]
  
  $ vivace ask due.data "a Monday" "how many loans where due is before today"
  how many loans where due is before today, in "a Monday"
  
  1, of 3 loans
  $ vivace ask due.data "the day after" overdue
  overdue (loans where due is before today), in "the day after"
  
  L-1, L-2
  
  loans (2)
    | number | due        | note  | when  |
    | L-1    | 2026-03-01 | today | later |
    | L-2    | 2026-03-09 | x     | today |
  
  2 of 3 loans
  $ vivace ask due.data "no day" overdue
  This speaks of `today`, and the example set "no day" does not say what day it is. Add `today: YYYY-MM-DD` beneath it.
  [2]
  $ vivace show due.data "the day after" | sed -n 1,4p
  the day after (an example set of Loans)
    begins as "a Monday"
    today is 2026-03-10
  

A question in either written form (D51, 4): in words, or in the plain
form, each checked against the types before it is asked.

  $ cat > q.data <<END
  > data Loans
  > about: Loans of a library.
  > 
  > a loan has:
  >   number: text
  >   due: date
  >   back: date, if any
  >   identified by: number
  > 
  > repositories:
  >   register: keeps loans
  > 
  > questions:
  >   overdue: loans where due is before today and back is missing
  >   overdue plainly: loans where due < today and back = missing
  >   how many out: count(loans where back is missing)
  >   wrong field: loans where dew < today
  >   wrong shape: count(loans) > 1
  >   neither: loans whose due has passed
  > 
  > examples: a Monday
  >   today: 2026-03-09
  >   loans:
  >     | number | due | back |
  >     | L-1 | 2026-03-01 | |
  >     | L-2 | 2026-03-09 | |
  >     | L-3 | 2026-03-02 | 2026-03-03 |
  >   expect:
  >     overdue: L-1
  >     overdue plainly: L-1
  >     how many out: 2
  >     loans where due >= today: L-2
  > END
  $ vivace check q.data | sed -n '/^Problems/,/^$/p'
  Problems (3)
    - In the question "wrong field": A loan has no field "dew". Did you mean "due"? Its fields: number, due, back. [line 17]
    - In the question "wrong shape": A question in the plain form asks for records: `RECORDS where CONDITION`, or `count(RECORDS where CONDITION)`. [line 18]
    - In the question "neither": A question asks for records of one type: `loans`, `loans where CONDITION`, `how many loans`. "loans whose due has passed" is not a record of this model. Its records: loans. [line 19]
  
  $ vivace ask q.data "a Monday" "overdue plainly"
  overdue plainly (loans where due < today and back = missing), in "a Monday"
  
  L-1
  
  loans (1)
    | number | due        |
    | L-1    | 2026-03-01 |
  
  1 of 3 loans
  $ vivace ask q.data "a Monday" "count(loans where due <= today)"
  count(loans where due <= today), in "a Monday"
  
  3, of 3 loans
