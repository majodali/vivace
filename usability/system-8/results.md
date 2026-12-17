# Eighth system trial: the subject's report

As the subject wrote it. What it led to is F60 in `docs/findings.md`.

# Report: trial t11 (library)

Outcome in one paragraph: tasks 1-3, 5 and 8 were done as asked. Task 4 was done
only in part: the tool has no way for an operation to write a member's address
(a record held inside) from values given, so the data model was weakened
(`address: an address, if any`) and the address is taken in words only. Task 6
and so task 7 were not fully reached: three `when` blocks of the given activity
"Get a title that is out" cannot be reached by any scenario, and the "untested"
line naming them remains. One "Still open" point that was there at the start
(no component keeps "membership") is gone, necessarily, because task 4 needs a
component that keeps it.

Last lines of the final checks:

```
$ ./vivace check library.system
...
Sound so far: 2 things are still open.
Scenarios: 12 run, 12 as expected.
`when` blocks no scenario went into: `when renewed:` of "Get a title that is out" (line 115); `when it is not:` of "Get a title that is out" (line 122); `when already out:` of "Get a title that is out" (line 138).
[exit 0]

$ ./vivace check library.data
Library records (a data model): 8 record types, 3 example sets

Sound: every type can be read, and every example fits its type. 17 things expected of the examples hold. Not checked: whether the examples are true to the world.
[exit 0]
```

## 1. The final files

### library.system

```
# An activity is built around something of value to whoever starts it,
# not around one exchange. Here a hold is followed from the search that
# finds the title out, to the copy lent to the member who waited or the
# hold lapsing. A step whose words are a fact of the domain is read as
# that fact; the rest are words.

system Library
domain: library
data: Library records
about: A library lends copies of titles to members, and lets a member wait for a title that is out.

facts:
  {member} has been reminded that {copy} is waiting
    about: The library's own record, so that nobody is reminded twice in a day.
    not so: {member} has not been reminded that {copy} is waiting

to be decided:
  the renewal rule: can a held title be renewed at all? the rule belongs to the domain

users:
  newcomer: someone who is not a member yet and wants to be one
  member: wants a title and will wait for it
  borrower: a member who has a copy of that title out
  desk staff: lend books and take them back at the desk

components:
  catalogue: shows which copies are in, and keeps the holds
    keeps: catalogue
    can:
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
        gives: a hold, if any
        ends: it is held, it is not
        it is not when: not exists(holds where title = {title})
        reads: holds
      set {copy} aside for {member}
        does:
          change every holds where member = {member} and set aside is missing: set aside = {copy}
        makes true: {copy} is set aside for {member}
        changes: a hold, a copy
      put {copy} back on the shelf
        does:
          change every holds where set aside = {copy}: set aside = missing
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
  loans register: records which copy is lent to which member
    keeps: loans register
    can:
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
  member register: keeps who the members are and where they live
    keeps: membership
    can:
      enrol {name: text} with card {card number: text}
        about: The address cannot be written here: a body cannot make a record held inside from plain values. It is left missing.
        gives: a member
        ends: enrolled, card in use
        card in use when: exists(members where card number = {card number})
        does:
          add member: card number = {card number}, name = {name}
        adds: a member
  hold clock: fires each morning for every copy set aside; set up where the catalogue runs

external systems:
  email service: run by the council; sends email to members

activity Get a title that is out
  started by: member
  goal: a member who wants a title whose copies are all out gets the next copy that comes back
  concerns: a title, a copy, the member, the borrower (a member)
  needs: the copy is a copy of the title, the copy is lent to the borrower
  achieves: the copy is lent to the member
  member repeats until the title is found:
    member asks catalogue: is a copy of the title in
  member tells catalogue: place a hold for the member on the title
    ends: placed, already held
    when already held:
      stops
  borrower asks loans register: renew the loan of the copy
    ends: refused, renewed
    when renewed:
      goes to: the renewal rule
  borrower tells desk staff: I am returning this copy
  desk staff updates loans register: take the copy back from the borrower
  desk staff asks catalogue: is the title held
    when it is held:
      desk staff updates catalogue: set the copy aside for the member
    when it is not:
      desk staff updates catalogue: put the copy back on the shelf
      stops
  catalogue calls email service: tell the member a copy is waiting
  email service tells member: a copy of your title is waiting at the desk
  hold clock repeats until the copy is collected or seven days have passed:
    hold clock tells catalogue: another morning has come
    catalogue calls email service: remind the member
    email service tells member: your copy is still waiting
    email service tells catalogue: note that the member has been reminded that the copy is waiting
  member chooses:
    to collect it:
      member tells desk staff: I have come for my held copy
      in any order:
        desk staff sets in loans register: lend the copy to the member
          ends: lent, already out
          when already out:
            stops
        desk staff updates catalogue: close the hold of the member on the title
    to let it lapse:
      desk staff asks catalogue: which held copies have waited seven days
      desk staff updates catalogue: put the copy back on the shelf
      desk staff updates catalogue: close the hold of the member on the title
      stops

activity Join the library
  started by: newcomer
  goal: someone who was not on the library's books is, and can borrow and wait for titles
  about: The address is given in words only; the notation has no way to put it in the member's record, so the record is made without one.
  needs: count(members where name = {name}) = 0
  newcomer tells desk staff: I would like to join, and here are my name and address
  desk staff sets in member register: enrol the name with card the card number
    ends: enrolled, card in use
    when card in use:
      desk staff tells newcomer: that card is taken, we will try another
      stops
  desk staff tells newcomer: here is your card

# The member is whoever waits for the title, if anyone does: an activity
# cannot yet take the member from the hold it finds.
activity Bring a copy back
  started by: borrower
  goal: the borrower is rid of the copy, and it waits at the desk for the member who holds the title, or is back on the shelf
  concerns: a copy, a title, the borrower (a member), the member
  needs: the copy is a copy of the title, the copy is lent to the borrower
  about: It also achieves that the copy is set aside for the member or is on the shelf; `achieves:` cannot say "or", so the scenarios expect it.
  achieves: the copy is not lent to the borrower
  borrower tells desk staff: I am returning this copy
  desk staff updates loans register: take the copy back from the borrower
  desk staff asks catalogue: is the title held
    when it is held:
      desk staff updates catalogue: set the copy aside for the member
      catalogue calls email service: tell the member a copy is waiting
      email service tells member: a copy of your title is waiting at the desk
    when it is not:
      desk staff updates catalogue: put the copy back on the shelf

# A scenario runs the activity against an example set of the data model.
# Tom (M-9) waits for Middlemarch; Ana (M-7) brings copy B-104 back.

scenario Tom gets the copy Ana brings back
  of: Get a title that is out
  from: before Tom asks
  today: 2026-12-10
  the title: Middlemarch
  the copy: B-104
  the member: M-9
  the borrower: M-7
  member chooses: to collect it
  expect:
    ends: done
    still out: B-104 / 2026-12-10
    loans where member = {member}: B-104 / 2026-12-10
    count(holds): 0
    the copy is lent to the member: yes
    the copy is lent to the borrower or the member has a hold on the title: no

scenario Tom lets it lapse
  of: Get a title that is out
  from: before Tom asks
  today: 2026-12-10
  the title: Middlemarch
  the copy: B-104
  the member: M-9
  the borrower: M-7
  member chooses: to let it lapse
  expect:
    ends: stopped
    still out: none
    count(holds): 0

scenario Tom asks twice
  of: Get a title that is out
  from: a quiet week
  today: 2026-12-10
  the title: Middlemarch
  the copy: B-104
  the member: M-9
  the borrower: M-7
  expect:
    ends: stopped, already held
    count(holds where member = {member}): 1

# One operation, tried alone: an ending no activity above reaches.
scenario A copy that is out cannot be lent
  of operation: lend {copy} to {member}
  from: before Tom asks
  today: 2026-12-10
  the copy: B-104
  the member: M-9
  expect:
    ends: already out
    count(loans where copy = {copy}): 1

scenario A copy on the shelf is lent
  of operation: lend {copy} to {member}
  from: before Tom asks
  today: 2026-12-10
  the copy: B-220
  the member: M-9
  expect:
    ends: lent
    loans where member = {member}: B-220 / 2026-12-10


# Task 3: what the activity needs is not so: B-105 is not lent to Ana.
scenario Tom waits for a copy nobody has out
  of: Get a title that is out
  from: before Tom asks
  today: 2026-12-10
  the title: Middlemarch
  the copy: B-105
  the member: M-9
  the borrower: M-7
  member chooses: to collect it
  expect:
    ends: refused
    count(holds): 0
    the copy is lent to the borrower: no
    the copy is on the shelf: yes

# Task 4: joining.
scenario Kit joins
  of: Join the library
  from: before Tom asks
  today: 2026-12-10
  the name: Kit Wu
  the card number: M-12
  expect:
    ends: done
    count(members): 3
    members where name = "Kit Wu": M-12
    members where address.town = Ely: M-7, M-9
    members where address is missing: M-12

scenario Ana cannot join twice
  of: Join the library
  from: before Tom asks
  today: 2026-12-10
  the name: Ana Lima
  the card number: M-12
  expect:
    ends: refused
    count(members): 2

scenario Kit is offered a card that is in use
  of: Join the library
  from: before Tom asks
  today: 2026-12-10
  the name: Kit Wu
  the card number: M-7
  expect:
    ends: stopped, card in use
    count(members): 2

# Task 5: bringing a copy back, each way.
scenario Ana brings back the copy Tom waits for
  of: Bring a copy back
  from: a quiet week
  today: 2026-12-18
  the copy: B-104
  the title: Middlemarch
  the borrower: M-7
  the member: M-9
  expect:
    ends: done
    still out: none
    the copy is set aside for the member: yes
    the copy is on the shelf: no
    copies on the shelf: B-105, B-220
    {copy}.title: Middlemarch

scenario Ana brings back a copy nobody waits for
  of: Bring a copy back
  from: before Tom asks
  today: 2026-12-18
  the copy: B-104
  the title: Middlemarch
  the borrower: M-7
  the member: M-9
  expect:
    ends: done
    still out: none
    the copy is on the shelf: yes
    the copy is set aside for the member: no
    count(copies on the shelf): 3

scenario Tom cannot bring back what Ana has
  of: Bring a copy back
  from: a quiet week
  today: 2026-12-18
  the copy: B-104
  the title: Middlemarch
  the borrower: M-9
  the member: M-7
  expect:
    ends: refused
    still out: B-104 / 2026-12-01
```

### library.data

```
# What a library's loan service keeps. The records are written by hand;
# some say which kind of the library domain they are a record of.

data Library records
domain: library
about: The records a library keeps to lend copies of titles to members.

a title has:
  about: A work the library has, in one or more copies.
  record of: title
  name: text
  author: text
  subjects: a set of text
  copies: every copy whose title is this title
  identified by: name

a copy (copies) has:
  about: One physical book.
  record of: copy
  barcode: text
  title: belongs to a title
  condition: one of good, worn, withdrawn
  identified by: barcode

a member has:
  record of: member
  card number: text
  name: text
  email: text, unique, if any
  address: an address, if any
  phones: a list of text, if any
  loans: every loan whose member is this member
  identified by: card number

an address (addresses) has:
  about: Where a member lives. It has no life apart from its member.
  street: text
  town: text

a loan has:
  about: One lending of one copy to one member.
  copy: a copy
  member: a member
  lent on: date, immutable
  due: date
  returned on: date, if any
  sent to: an address
  identified by: copy, lent on

a notice has:
  about: A letter sent to a member, with the lines it carried.
  number: text
  member: a member
  sent on: date, immutable
  lines: a list of notice lines
  identified by: number
  identified by: member, sent on

a notice line has:
  copy: a copy
  due: date

a hold has:
  title: a title
  member: a member
  placed on: date
  set aside: a copy, if any
  identified by: title, member

repositories:
  catalogue: keeps titles, copies, holds
  membership: keeps members
  loans register: keeps loans
  post book: keeps notices

# What facts of the library domain mean in these records. Where an
# operation of a system says `makes true:` one of them, a scenario
# checks it after the operation's body has run.
facts:
  {copy} is lent to {member}
    means: exists(loans where copy = {copy} and member = {member} and returned on is missing)
  {member} has a hold on {title}
    means: exists(holds where title = {title} and member = {member})
  {copy} is set aside for {member}
    means: exists(holds where member = {member} and set aside = {copy})
  {copy} is a copy of {title}
    means: {copy}.title = {title}
  {copy} is on the shelf
    means: {copy}.condition != withdrawn and not exists(loans where copy = {copy} and returned on is missing) and not exists(holds where set aside = {copy})

questions:
  still out: loans where returned on is missing
  overdue on the 20th: loans where returned on is missing and due is before 2026-12-20
  worn copies of novels: copies where condition is worn and title's subjects includes novels
  loans to Ely: loans where member's address's town is Ely
  members with nothing out: members where loans is empty
  copies on the shelf: copies where this is on the shelf
  how many copies on the shelf: count(copies on the shelf)
  worn copies on the shelf: copies on the shelf where condition = worn

examples: a quiet week
  titles:
    | name        | author       | subjects        |
    | Middlemarch | George Eliot | fiction, novels |
    | Walden      | H. D. Thoreau | essays         |
  copies:
    | barcode | title       | condition |
    | B-104   | Middlemarch | good      |
    | B-105   | Middlemarch | worn      |
    | B-220   | Walden      | good      |
  members:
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
  loans:
    a loan:
      copy: B-104
      member: M-7
      lent on: 2026-12-01
      due: 2026-12-22
      sent to:
        street: 1 High Street
        town: Ely
  notices:
    a notice:
      number: N-31
      member: M-7
      sent on: 2026-12-15
      lines:
        | copy  | due        |
        | B-104 | 2026-12-22 |
  holds:
    | title       | member | placed on  |
    | Middlemarch | M-9    | 2026-12-05 |
  expect:
    still out: B-104 / 2026-12-01
    overdue on the 20th: none
    worn copies of novels: B-105
    how many copies where condition is not withdrawn: 3
    members with nothing out: M-9
    titles where copies includes B-220: Walden
    copies on the shelf: B-105, B-220
    how many copies on the shelf: 2
    worn copies on the shelf: B-105

# The same week after Ana brings the book back and Tom borrows it. An
# example set may begin as another and say what was then done.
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
    sent to:
      street: 4 Mill Lane
      town: Ely
  refused:
    change the loan B-104 / 2026-12-01:
      lent on: 2026-12-02
    remove the member M-7
  expect:
    still out: B-104 / 2026-12-18
    how many loans: 2
    how many holds: 0
    members with nothing out: none
    loans to Ely: B-104 / 2026-12-01, B-104 / 2026-12-18

# The week before Tom asked for Middlemarch: the scenarios of the
# library system begin here.
examples: before Tom asks
  from: a quiet week
  remove the hold Middlemarch / M-9
  expect:
    how many holds: 0

```

`library.domain` was not edited.

## Task 1: the last lines at the start

`check library.system` ended:

```
Sound so far: 3 things are still open.
Scenarios: 5 run, 5 as expected.
`when` blocks no scenario went into: `when renewed:` of "Get a title that is out" (line 101); `when it is not:` of "Get a title that is out" (line 108); `when already out:` of "Get a title that is out" (line 124).
Endings no scenario reached: "it is not" of `is {title} held`.
```

- "Sound so far: 3 things are still open": nothing said is contradictory; three places are
  unfilled (two repositories nobody keeps, one decision not made). Clear from the reference
  ("Unfinished is allowed").
- "Scenarios: 5 run, 5 as expected": each scenario was run on its example set and every
  `expect:` line held. Clear from the reference.
- "`when` blocks no scenario went into": three branches of the activity were never taken by
  any run, so what they do is untested. The reference says this ("After the count of
  scenarios, `check` says what they left untested"). What the reference does not say is
  that a block can be unreachable in principle, nor what to do then.
- "Endings no scenario reached": the operation `is {title} held` never ended "it is not"
  in any run. Clear. Not clear from the reference: that an ending counts as reached when
  any scenario of any activity or `of operation:` reaches it, while a `when` block counts
  only for its own activity (I learned this by seeing the "endings" line vanish and the
  "`when` blocks" line stay).

`show library.data` ended:

```
Facts of the domain with no meaning here, so never checked on the records
  {copy} is a copy of {title}
  {copy} is on the shelf
```

Two of the five domain facts have no `means:`; anything said with them (`needs:`,
`makes true:`) is taken on trust. The reference says `show` lists these. It could not be
told from the reference that `check library.data` says nothing about them at all (it
ends "Sound: ...") and that `check library.system` did not mention them either at the
start, although `put {copy} back on the shelf` "makes true" one of them: the reference
promises a line for "facts an operation makes true that have no meaning in the data model
and so were not checked", and no such line appeared (presumably because that operation
had no body; see criticism 3).

## 2. Check runs and problems met

36 runs of `check` in all: 16 on the working files (12 of `library.system`, 4 of
`library.data`), 8 on throw-away copies while guessing notation for tasks 4-6, and 12 in
the task 8 copies. Runs of the working files that reported a problem: 5.

Problems met, in order:

1. Task 3, expecting `ends: done` where the need is not so (intended):

   ```
   - In the scenario "Tom waits for a copy nobody has out", the activity was expected to end "done", and it ended: refused, since `the copy is lent to the borrower` is not so. [line 212]
   ```
   and `show` of the scenario:
   ```
   What happened
       needed, and so: the copy is a copy of the title
       needed, and NOT so: the copy is lent to the borrower  (so not started)

   Ended: refused, since `the copy is lent to the borrower` is not so

   Afterwards
     ends: refused, since `the copy is lent to the borrower` is not so  (expected: done)
   ```
   Enough. Changing to `ends: refused` passed at once.

2. Task 4, `add member: ..., address = {street} / {town}`:

   ```
   - In the scenario "Kit joins", step 2: `enrol {name: text} of {street: text} in {town: text} with card {card number: text}` was refused. "address" of a member holds an address inside, and it was given a single value. [line 151]
   ```
   Not enough: it says what is wrong and not how a record held inside is written in a
   body. It was also reported only when a scenario ran, though the reference says a
   "value of the wrong type for its field" is found with nothing run.

3. Guesses that followed (none works):

   `address.street = {street}, address.town = {town}`:
   ```
   - A member has no field "address.street". Its fields: card number, name, email, address, phones, loans. [line 93]
   - A member has no field "address.town". Its fields: card number, name, email, address, phones, loans. [line 93]
   - `add member` does not set "address", which is never missing. [line 93]
   ```
   a nested block `address:` / `street = {street}` beneath `add member:`:
   ```
   - "address:" does not set a field. Write `FIELD = VALUE`. [line 93]
   ```
   `address = (street = {street}, town = {town})`:
   ```
   - I can't read "(street = {street}, town = {town})". A bracket is not closed. [line 93]
   ```
   (wrong: the bracket is closed.)
   `address = address: street = {street}, town = {town}`:
   ```
   - "address: street = {street}" is a condition, yes or no, and "address" of a member is an address, held inside. [line 93]
   - A member has no field "town". Its fields: card number, name, email, address, phones, loans. [line 93]
   ```
   `address = {street}, {town}`:
   ```
   - "{town}" does not set a field. Write `FIELD = VALUE`. [line 93]
   ```
   with `address: an address, if any` in the data model and a second operation
   `add address to {member}.address: street = {street}, town = {town}`:
   ```
   - "{member}.address" is an address, held inside, not a list of addresses, so an address cannot be added to it. [line 97]
   - "address" is several records, and `.town` is asked of one. [line 261]
   ```
   (the second of these, about the expectation `members where address.town = March`, I
   could not reproduce afterwards and do not understand.)

   None of these messages says the thing cannot be done. The only way I found to fill a
   record held inside is to copy one from another record (`sent to = {member}.address`,
   in the given file). **So "someone gives ... an address" cannot be put in the record.**
   Declared workaround: `address: an address, if any` in `library.data`; `enrol` leaves it
   out; the address is in a step of free words; an `about:` says so. Consequence: the given
   `lend {copy} to {member}` (`sent to = {member}.address`) would be refused for such a
   member, and `check` does not warn of it with nothing run.

4. Task 4, a suggestion, not a problem:
   ```
   - The goal of "Join the library" speaks of "member", who takes no part in its steps. If something reaches them, a step should say so. [line 146]
   ```
   The goal said "someone who was not a member is one". I reworded it to "was not on the
   library's books" to make the suggestion go away. The message is clear; the rewording is
   unnatural (criticism 9).

5. Task 5, first attempt, taking the waiting member from the hold found:
   ```
   - `is {title} held` gives a hold, if any; only a single record can be named and used in later steps so far. [line 169]
   - "the hold's member" is not something this activity concerns (it concerns the copy, the title, the borrower). Name each thing in `concerns:`, as `a member`, and then write `the member`. [line 171]
   ```
   Enough to see it cannot be done. So the scenario has to say who the waiting member is
   (`the member: M-9`), even in the scenario where nobody waits.

6. Task 5, `achieves: the copy is not lent to the borrower, the copy is set aside for the member or the copy is on the shelf`:
   ```
   - "the copy is set aside for the member or the copy" is not something this activity concerns (it concerns the copy). Name each thing in `concerns:`, as `a copy`, and then write `the copy`. [line 167]
   ```
   Not enough and misleading: the tool read the whole of "the copy is set aside for the
   member or the copy" as the name of a copy in `{copy} is on the shelf`. It should say
   that `achieves:` takes facts joined by commas only. On the same run, with "Not sound: 1
   problem to fix", it still printed "Scenarios: 12 run, 12 as expected" and the untested
   lines.

7. Task 6 experiment (copy): giving `renew the loan of {copy}` a `renewed when:` condition
   made the run go into `when renewed:`; the scenario then "Ended: goes to the renewal
   rule". So the block is reachable only by writing a rule for when a renewal is granted,
   which is the decision the model leaves open.

Things that passed first time: both meanings, the three questions and their expectations
(task 2); the refusal scenarios; the body I gave `put {copy} back on the shelf`.

### Task 6: what is reached and what is not

Reached by the new scenarios: the ending "it is not" of `is {title} held` and both `when`
blocks of "Bring a copy back"; both endings of `enrol`, and `when card in use:`.

Not reached, all in the given "Get a title that is out":

- `when renewed:` (line 115). `renew the loan of {copy}` has no body and no `renewed when:`,
  so it always ends the ordinary way, which is "refused". A scenario cannot say how a step
  ends. Reaching it means deciding the renewal rule, which is listed "to be decided" and
  which I was told to leave.
- `when it is not:` (line 122). Step 2 places the member's hold on the title or stops
  ("already held"), so when step 6 asks "is the title held" there is always a hold.
  Unreachable by construction.
- `when already out:` (line 138). Step 5 closes every open loan of the copy before step
  16 lends it. Unreachable by construction. (The operation's ending "already out" is
  reached by the given `of operation:` scenario, which silences the "endings" line but not
  this one.)

There is no way to tell the tool a block is known to be unreachable, so the line cannot be
removed without rewriting the given activity.

## 3. Task 8

Each in its own copy under `t8/`.

**a. `this` of the wrong kind** (`loans on the shelf: loans where this is on the shelf`)
```
- In the question "loans on the shelf": In "this is on the shelf", `this` is a loan, the record at hand, and the fact `{copy} is on the shelf` does not speak of one there. [line 98]
```
Enough.

**b. counting a `how many`** (`count of the count: count(how many copies on the shelf)`)
```
- In the question "count of the count": The question "how many copies on the shelf" is a number (`how many`), not records, so nothing can be asked of it. [line 100]
```
Enough.

**c. a question used above where it is written** (`good copies on the shelf: copies on the shelf where condition = good`, one line above `copies on the shelf`)
```
- In the question "good copies on the shelf": "copies on the shelf" names no records. Its records: titles, copies, members, addresses, loans, notices, notice lines, holds. [line 97]
```
Not enough. It does not say that a question of that name exists lower down, which is the
whole cause. I would have looked for a spelling mistake.

**d. a meaning that leaves out a kind** (`{copy} is a copy of {title}` / `means: {copy}.condition != withdrawn`)
```
- The meaning of "{copy} is a copy of {title}" does not speak of {title}: it would be so, or not so, of every title alike. Say it with {title} in it. [line 87]
```
Enough, and good.

**e. a refused scenario with no `ends:` line**
```
- In the scenario "Tom cannot bring back what Ana has", "Bring a copy back" was refused, since `the copy is lent to the borrower` is not so, so it did not start and nothing changed. If that is what the scenario is for, expect it: `ends: refused` beneath `expect:`. [line 329]
```
Enough, and it gives the fix. (The other expectation of the scenario held and was not
mentioned.)

**f. a plain `needs:` condition naming something the scenario does not give.**
f1, the scenario "Kit joins" without its `the name:` line:
```
- In the scenario "Kit joins", of what "Join the library" needs: {name} is not a slot here. The slots: {card number}. [line 151]
```
f2, `needs:` with a second condition `count(members where email = {email}) = 0`, nothing giving an email:
```
- In the scenario "Kit is offered a card that is in use", of what "Join the library" needs: {email} is not a slot here. The slots: {name}, {card number}. [line 151]
- In the scenario "Kit joins", of what "Join the library" needs: {email} is not a slot here. The slots: {name}, {card number}. [line 151]
```
Enough to fix, with reservations: "slot" is not the word a scenario author uses (the
scenario writes `the name: Kit Wu`), and the line given is the activity's, not the
scenario's. The third scenario ("Ana cannot join twice") was not reported, because its
first need already refused it. And with every scenario of the activity removed (f3),
`check` reported no problem at all for `{email}`: a `needs:` condition is read only when
a scenario runs, where every other condition is read "with nothing run".

**g. brackets that matter.** In "a quiet week" (B-104 Middlemarch good, B-105 Middlemarch
worn, B-220 Walden good):
```
with brackets: copies where (title is Walden or title is Middlemarch) and condition is worn  (read in words)
without brackets: copies where title is Walden or title is Middlemarch and condition is worn  (read in words)
with brackets plain: copies where (title = Walden or title = Middlemarch) and condition = worn  (read in the plain form)
```
expected `B-105`, `B-105, B-220`, `B-105`; `check` said "Sound ... 20 things expected of
the examples hold". By hand: with brackets, worn copies of either title = B-105; without,
Walden copies (B-220) or worn Middlemarch (B-105). Right in both forms.

**h. a fact about the record at hand in words** (`shelf count in words: how many copies that are on the shelf`)
```
- In the question "shelf count in words": A question asks for records of one type: `titles`, `titles where CONDITION`, `how many titles`. "copies that are on the shelf" is not a record of this model. Its records: titles, copies, members, addresses, loans, notices, notice lines, holds. [line 100]
```
Not enough: it does not point to the plain form. The mixed attempt
`how many copies where this is on the shelf` gets the helpful one:
```
- In the question "shelf count mixed": A copy has no field "this". Its fields: barcode, title, condition. A fact about the record at hand (`this is ...`) stands in the plain form: `RECORDS where this ...`, `count(RECORDS where this ...)`. [line 100]
```
(`ask` gives the same text with exit 2; `ask ... "count(copies where this is on the shelf)"` answers `2, of 3 copies`.)

## 4. The last questions, from `show`

`./vivace show library.system "Ana brings back the copy Tom waits for"`

```
Ana brings back the copy Tom waits for (a scenario of "Bring a copy back", from "a quiet week")

What happened
    needed, and so: the copy is a copy of the title
    needed, and so: the copy is lent to the borrower
  1. borrower tells desk staff: I am returning this copy  (words: nothing is run)
  2. desk staff updates loans register: take the copy back from the borrower
       changed the loan B-104 / 2026-12-01: returned on = 2026-12-18; so: the copy is not lent to the borrower
  3. desk staff asks catalogue: is the title held  -> it is held
  4. desk staff updates catalogue: set the copy aside for the member
       changed the hold Middlemarch / M-9: set aside = B-104; so: the copy is set aside for the member
  5. catalogue calls email service: tell the member a copy is waiting  (words: nothing is run)
  6. email service tells member: a copy of your title is waiting at the desk  (words: nothing is run)
    achieved, and so: the copy is not lent to the borrower

Ended: done

Afterwards
  ends: done
  still out: none
  the copy is set aside for the member: yes
  the copy is on the shelf: no
  copies on the shelf: B-105, B-220
  {copy}.title: Middlemarch
```

`./vivace show library.system "Ana brings back a copy nobody waits for"`

```
Ana brings back a copy nobody waits for (a scenario of "Bring a copy back", from "before Tom asks")

What happened
    needed, and so: the copy is a copy of the title
    needed, and so: the copy is lent to the borrower
  1. borrower tells desk staff: I am returning this copy  (words: nothing is run)
  2. desk staff updates loans register: take the copy back from the borrower
       changed the loan B-104 / 2026-12-01: returned on = 2026-12-18; so: the copy is not lent to the borrower
  3. desk staff asks catalogue: is the title held  -> it is not
  7. desk staff updates catalogue: put the copy back on the shelf
       so: the copy is on the shelf
    achieved, and so: the copy is not lent to the borrower

Ended: done

Afterwards
  ends: done
  still out: none
  the copy is on the shelf: yes
  the copy is set aside for the member: no
  count(copies on the shelf): 3
```

Answers. Needed and found so, both ways: the copy is a copy of the title; the copy is
lent to the borrower. Records changed: where Tom waits, the loan B-104 / 2026-12-01 got
`returned on = 2026-12-18` and the hold Middlemarch / M-9 got `set aside = B-104`; where
nobody waits, only the loan changed (step 7 changed no record and the fact was found so).
Achieved: the copy is not lent to the borrower. That the copy is set aside for the
member, or on the shelf, is shown only under "Afterwards", because I could not say it in
`achieves:`.

`./vivace show library.system "Ana cannot join twice"`

```
Ana cannot join twice (a scenario of "Join the library", from "before Tom asks")

What happened
    needed, and NOT so: count(members where name = {name}) = 0  (so not started)

Ended: refused, since `count(members where name = {name}) = 0` is not so

Afterwards
  ends: refused, since `count(members where name = {name}) = 0` is not so
  count(members): 2
```

It did not start because the need `count(members where name = {name}) = 0` was not so:
there is already a member of the name given. The trace does not say which name, nor what
the count was; I know it is "Ana Lima" only from my file.

## 5. Criticisms, most serious first

1. **An operation cannot make a record held inside from values it is given.** "Join the
   library" with an address cannot be written. The reference's table for `add` is silent on
   it; six guesses got six different messages, none saying "not possible", one of them
   wrong ("A bracket is not closed"). The data model had to be weakened to get on. The
   reference's "Not yet in the notation" lists should name this.

2. **The "untested" lines cannot be satisfied for a block that is unreachable, and
   nothing says a block is unreachable.** Two of the three remaining `when` blocks can
   never be entered given the steps before them; the tool keeps reporting them as untested
   for ever. Either the tool should notice, or the author needs a way to say "known,
   because ...". Related: an ending is counted as reached from any scenario, including `of
   operation:`, but a `when` block for that same ending is not; the reference offers `of
   operation:` "for endings no activity reaches" and does not say the `when` line will
   stay. A scenario also cannot say how a step with no body ends, so `when renewed:` is
   untestable until a rule is written.

3. **`makes true:` on an operation with no body is silently not checked, even when the
   fact has a meaning.** After I gave `{copy} is on the shelf` a meaning, step 19 of "Tom
   lets it lapse" (`put the copy back on the shelf`, "no body: nothing is run") made true a
   fact that was false on the records at that moment (the hold still set the copy aside),
   and neither `check` nor the trace said so. The untested lines list "operations with a
   body that no scenario ran" and "facts ... that have no meaning"; this case, a meaning but
   no body, falls between and is listed nowhere. At the start the promised line about
   facts made true with no meaning did not appear either.

4. **`achieves:` (and `needs:` for facts) cannot say "or".** The natural statement of
   "Bring a copy back" is "set aside for whoever waits, otherwise on the shelf". It had to
   go into `about:` and into each scenario's `expect:`. The message for the attempt
   misreads the sentence rather than saying `or` is not taken there. The reference says
   "Facts join with `and`, `or` and `not`" two paragraphs from `achieves:`, which invites
   the attempt. `needs:` likewise cannot say "no member of that name" as a fact; it needs
   `count(members where name = {name}) = 0`, signs in the middle of an otherwise worded
   activity.

5. **An activity cannot use what a step finds unless it is a single certain record.**
   `is {title} held` gives "a hold, if any", so "the member who holds it" cannot be named;
   the scenario must say in advance who the waiting member is, even when nobody waits
   (`the member: M-9` in "a copy nobody waits for" is noise). If the title were held by
   someone else, the run would fail on `makes true:` rather than do the right thing. There
   is also no way to pick the earliest of several holds. So "if another member has a hold"
   is only approximated.

6. **A plain condition under `needs:` is read only when a scenario runs.** With no
   scenario, `{email}` naming nothing was accepted without a word (task 8f). The message,
   when it comes, speaks of "slots" and points at the activity's line.

7. **Refusal.** The mechanism is easy to use and the messages for it are the best in the
   tool (8e in particular). Criticisms: (i) `ends: refused` collides in wording with an
   operation ending also called "refused" (`renew` ends "refused, renewed") and with a body
   being "refused" (which gives "not run to its end"): three meanings of one word. (ii)
   The trace of a refusal on a plain condition shows `{name}` unfilled and no count, so
   `show` alone does not say why in terms of the records. (iii) The
   reference gives no way for a scenario to expect *which* need refused it; `ends: refused`
   passes whatever the reason, so a scenario can pass for the wrong reason (I did not try
   other spellings).

8. **`this`.** Works, and the wrong-kind message is good. But it exists only in the
   plain form, so the one question that most wants words ("copies that are on the shelf")
   must be written `copies where this is on the shelf`, which is neither English nor
   obviously code; and in words the failure message (8h) does not point to it. `this is on
   the shelf` reads as though "this" were a name. The data reference introduces it in two
   sentences, after the example that uses it.

9. **A question used by name.** Works well once written, and `show` says how each was
   read. But: names that are themselves shaped like questions (`copies on the shelf`, `how
   many copies on the shelf`) were accepted silently although the reference says "A
   question's name is not itself written as a question is"; `ask ... "how many copies on
   the shelf"` was then read as the name. Use-before-definition gives "names no records"
   (8c) with no hint. Names work only in the plain form, so building on a worded question
   forces the builder into signs (`where condition = worn` beside `where condition is worn`
   three lines up). Two forms for one kind of condition, not mixable, is the largest
   standing cost of the notation: I had to check for each line which form I was in.

10. **Suggestions that push towards odd wording.** "The goal ... speaks of "member", who
    takes no part in its steps" fired because the goal of joining used the ordinary word
    "member" for what the newcomer becomes. I reworded the goal to avoid a word.

11. **Summary lines printed with problems outstanding.** With "Not sound: 1 problem to
    fix" (a static problem in `achieves:`) the tool still printed "Scenarios: 12 run, 12 as
    expected" and the untested lines; in other failing runs it printed "What the scenarios
    leave untested is said once each is as expected". The rule for which appears is not
    evident.

12. **Things taken without saying how they were read.** `{copy}.condition != withdrawn`
    in a meaning: accepted, and I cannot tell from `show` whether `withdrawn` was read as
    the word of the field or as text. A step that "makes true" a fact with no change (step
    7 where nobody waits) prints only "so: the copy is on the shelf", fine, but
    indistinguishable from a body that did nothing by mistake. `set {copy} aside for
    {member}` in the given file changes every hold of the member that has nothing set
    aside, whatever its title; nothing flags that the operation does not mention the
    title.

13. **References.** `system.md` and `data.md` each point to the other for the plain form;
    the list of what a body can do is in the system reference, and what a held-inside
    record is in the data reference, and neither joins them. Both refer to
    `examples/systems/` files that a reader may not have. `domain.md` is about plans and
    says nothing about how a system or data model uses a domain. "Still open" versus
    "untested" versus "suggestion" versus "problem": four grades, and only the reference's
    last section tells them apart.

**Extending a model I did not write.** Reading the three files was quick; `show` on an
activity and on a scenario was the fastest way to learn what the given model does, better
than the file. What was hard: the given model's own loose ends became my problems as soon
as I gave the two facts a meaning (the lapse scenario was quietly wrong about the shelf,
and I only found it because I went to look at a bodiless step); the given activity has
branches no run can enter and I was asked to silence a line about them; and one given
"still open" point could not be left, since the new activity needs the very component it
asks for. Extending also meant inheriting names: `the member` in the given activity is
the one who waits, so in "Bring a copy back" the one returning had to be `the borrower`,
against the task's own wording ("a member returns a copy").

The log of commands is in `log.txt`; the task
8 copies are under `t8/`.
