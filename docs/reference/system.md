# Writing a system

A system document says who and what takes part in a system and what
they do together. It is a text file, by convention `NAME.system`. This
page is all that is needed to write one. The model behind it is in
[domains/system.md](../domains/system.md).

```
system Stays
about: Travellers find and reserve places to stay; hosts offer them.

users:
  traveller: someone planning a trip who needs a place to stay
  host: someone who offers a place and wants it filled

components:
  site: where travellers search and reserve, and hosts list places
  ledger: keeps which place is reserved for which nights

external systems:
  card service: takes card payments

activity Reserve a stay
  started by: traveller
  goal: the traveller holds a paid reservation for the nights they asked for
  traveller asks site: which places are free on my dates
  site asks ledger: which places are free on these dates
  traveller tells site: the place I want
  site asks card service: take the payment
  site tells ledger: the place is reserved for these nights
  site tells host: a stay was reserved
  site tells traveller: the reservation is confirmed
```

## The top of the document

| Line | Meaning |
|---|---|
| `system NAME` | The system's name. One system to a file |
| `about: ...` | What the system is for, in a sentence |
| `users:` | The roles people or agents act in when they use the system |
| `components:` | What the system is made of |
| `external systems:` | What the system uses and does not own |
| `entities:` | Record types of the data model whose records take part as themselves (see "A record that takes part") |

Users, components, external systems and entities are together the
**participants**. Each is a name, and a description after a colon,
one to a line beneath its heading. Names alone may be listed on the
heading's line: `users: traveller, host`. No two participants share a
name, whatever their sort. Indent with spaces. A `#` after a space
starts a comment.

## An activity

`activity NAME` begins an activity: exchanges between participants
toward a goal. Beneath it:

| Line | Meaning |
|---|---|
| `started by: WHO` | The participant whose wish sets it going. A component may start one, such as a nightly job |
| `goal: ...` | What the starter wants to be true at the end, in words |
| `about: ...` | Anything else worth saying about it |
| `WHO asks WHOM: WHAT` | A step in which an answer is expected: a question, a request |
| `WHO tells WHOM: WHAT` | A step in which none is: a notice, a message, something handed over |
| `WHO calls WHOM: WHAT` | A call of a function or a service |
| `WHO gets from WHOM: WHAT` | Reading what a component holds |
| `WHO sets in WHOM: WHAT` | Storing something in a component |
| `WHO updates WHOM: WHAT` | Changing what a component holds |

The steps happen in the order they are written. `asks` and `tells` do
for most exchanges; the other four are for low-level ones, where it
matters that a step is a call, a read or a write. A participant may be written
with `the` before it: `site tells the host: ...`. Names are matched
without regard to capitals. What is after the colon is free text, on
one line.

The answer to an `asks` is part of that step and is not written as a
step of its own; write a later `tells` only for something new, such as
a confirmation. A step may be between any two participants, an
external system and a user included.

Nothing is done alone: every step is between two participants. If a
component "works something out", say what it reads or calls to do so,
naming what holds the data as a component of its own (`back office
gets from parcel records: ...`). Something that sets an activity going
by itself, such as a timer, is a component too, and is declared:
`started by: nightly timer`.

**What makes an activity.** An activity has a goal that is worth
something to whoever starts it, in the light of what the system is
for. A single exchange is almost never one: nobody's goal is to
receive a notice. "A member can wait for a title that is out" is an
activity, and it runs from the search that finds the title out,
through the hold, the copy coming back and the notice, to the member
borrowing it or the hold lapsing (`examples/systems/library.system`).
`check` suggests so when an activity is a single step.

What the notation cannot yet say belongs in `about:`, and `check`
does not read it.

## Not decided yet

Any place may be written `unknown` or `to be decided`, with a note in
brackets: a participant in a step, who starts an activity, a goal, a
description, what a step carries.

```
  unknown (the locker bank or the back office) tells depot tracking: the parcel was delivered
  goal: to be decided (collected after seven days, by whom?)
```

`check` lists each under "Still open" with its note. It is the way to
say that a decision has not been made, where leaving the place out
would say nothing and filling it would say too much.

**One open question, said once.** Where several places wait on the
same decision, name it at the top and use the name in each place:

```
to be decided:
  the keeper: the catalogue or the desk staff; whoever sets a copy aside

  desk staff tells the keeper: set this copy aside
  the keeper tells member: your copy is ready
```

`check` lists it once, with the lines that wait on it. The name may be
used wherever `unknown` may.

## Using another activity

```
  member tells desk staff: I would like this book
  does: Check a member
  desk staff sets in loans register: the copy is lent to the member
```

`does: ACTIVITY`, on a line of its own among the steps, means the
whole of that activity happens here and this one then goes on.
(`goes to: ACTIVITY` hands over and does not come back.) An activity
used this way may be short.

## Choices, repeats and steps in any order

```
  traveller repeats until a place suits:
    traveller asks site: which places are free on my dates
  traveller chooses:
    pay now:
      traveller tells site: I will pay now, with this card
      site calls card service: take the payment
    pay on arrival:
      traveller tells site: I will pay when I arrive
  in any order:
    site sets in ledger: the place is reserved
    site tells host: a stay was reserved
```

| Line | Meaning |
|---|---|
| `WHO chooses:` | One participant picks one of the ways beneath. Each way is a name ending in a colon, with its steps under it |
| `WHO repeats until WORDS:` | The steps beneath happen again and again; the named participant decides when it is over |
| `in any order:` | The steps beneath may happen in any order, or together |

After any of these the activity goes on with the next line. They may
sit inside one another.

Only the one who chooses knows the way chosen. If another participant
begins a step inside a way, something earlier in that way should have
reached it; `check` suggests so when nothing has.

## How a step ends

A step may end in more than one way. There are two ways to write
that.

**Something can go wrong.** List the ways the step can end under it
with `ends:`. The first is the ordinary one, and the lines after the
step are what happens then. For another, a `when` block says what
happens, and its last line says where that leaves the activity:

```
  site calls card service: take the payment
    ends: paid, declined, no answer
    when declined:
      site tells traveller: the payment failed
      stops
    when no answer:
      goes to: Tell the traveller to try later
  site sets in ledger: the place is reserved
```

| Last line of a block | Meaning |
|---|---|
| `stops` | The activity is over, short of its goal |
| `continues` | The activity goes on with the line after the step |
| `goes to: ACTIVITY` | The activity is over here, and the named activity takes up from this point |

A block that says none of these is listed under "Still open", and so
is an ending in `ends:` (other than the first) with no `when` block.

**The step simply has several outcomes.** Leave `ends:` out and give
every outcome its own `when` block. After whichever block applies the
activity goes on with the line after the step, unless the block says
`stops` or `goes to:`. A block with nothing to add is just
`continues`.

```
  courier asks locker bank: a compartment for this parcel
    when one opens:
      locker bank tells back office: this parcel is in this compartment
    when none is free:
      courier tells dispatch system: the parcel goes back to the depot
      stops
```

A way of a choice may also end with `stops` or `goes to:`. Only the
two participants of a step know how it ended: if another begins a
step in a `when` block, something earlier in the block should have
reached it, and `check` suggests so when nothing has.

`vivace show FILE ACTIVITY` lists under "Where it can finish" every
place the activity can stop or hand over.

## In the terms of a domain

A system may name the metamodel of its domain, a document written as
[domain.md](domain.md) describes, found beside the system or shipped
with the tool. What the system says can then be said in the domain's
facts as well as in words.

```
system Stays
domain: lodging

components:
  ledger: keeps which place is reserved for which nights
    holds: places, stays

activity Reserve a stay
  started by: traveller
  goal: the traveller holds a reservation for the nights they asked for
  concerns: the traveller, a place, a stay
  needs: the place is listed
  achieves: the stay is reserved
  traveller asks site: can I have the place for the stay
  site gets from ledger: the place is free for the stay
  site sets in ledger: the stay is reserved
```

| Line | Where | Meaning |
|---|---|---|
| `domain: NAME` | the top | The metamodel whose kinds and facts the system speaks in |
| `facts:` | the top | Facts of the system's own, added to the domain's. Written as in a domain document |
| `concerns: a KIND, the ROLE` | an activity | The things the activity is about. `a KIND` is then written `the KIND`; tell two of a kind apart with a word: `an old stay, a new stay`, then `the old stay`. `the ROLE` names a user of the system who is also a thing of the domain |
| `a KIND (with WHO)` in `concerns:` | an activity | Who has the thing when the activity starts, where that is not whoever starts it: `a copy (with the borrower)`. Several are joined by `and`; the starter is named too where it also has it ("Who knows what") |
| `needs: FACT, CONDITION` | an activity | What holds before it starts, with commas between and each to hold. A part is one fact of the domain about the things of `concerns:`, or a condition: facts joined by `or`, a fact with `not` in front, or anything of the plain form (`count(customers where phone = {phone}) = 0`). In a condition each `{NAME}` is a thing of `concerns:` or a value a step names (`the phone`) |
| `achieves: FACT, FACT` | an activity | What holds once it reaches its last step: the goal, said formally. `goal:` stays, in words |
| `holds: KINDS, FACT` | beneath a component or an external system | What it keeps. A kind in the plural (`stays`) is every fact about stays. One fact is written of any thing of its kind: `a stay is reserved`. Not beneath a user |
| `carries: FACT, FACT` | beneath a step | Facts the step carries beyond its words. A value may be named alone: `the price of the stay` |

**A step's words are a fact when they read as one.** In `site sets in
ledger: the stay is reserved` the words are a fact of the domain, and
the step carries it; nothing more is written. Several facts may be
joined with commas. Words that are not all facts stay words: `which
places are free on my dates` carries nothing. `vivace show` marks
each step that was read as a fact with `[fact]`, so you can see which
way each was taken; if a step you meant as a fact has no mark, its
words do not match the domain. Use `carries:` only when you want the
words and a fact both.

**A user who is a thing of the domain.** `concerns: the traveller`
says that the user `traveller` is, in this activity, one thing of the
domain's kind `traveller`, written `the traveller` in facts. Where
the role's name is not a kind, say the kind: `the borrower (a
member)`, `the guest (a traveller)`.

**Facts of the system's own.** A few facts belong to the solution and
not to the world it serves: a record the system keeps for its own
working. Write them at the top, as in a domain document:

```
facts:
  {member} has been reminded that {copy} is waiting
    about: The library's own record, so that nobody is reminded twice.
    not so: {member} has not been reminded that {copy} is waiting
```

They use the domain's kinds, and `vivace show` counts them. They
should be few.

Every one of these lines is optional. A fact may be written as its
denial (`the copy is out`, where that is the `not so:` of `{copy} is
on the shelf`), and a component that holds a fact holds its denial
too. With nothing run, nothing is checked of `needs:`; a scenario works
it out on the records where the data model gives the fact a meaning
("A fact where a condition stands").

A fact the domain does not have, or a thing the activity does not
concern, is a problem. `vivace domain NAME` lists a domain's facts.

**Which facts to write.** Most of the facts a system speaks in are
the domain's: they describe the world the system serves, whatever the
solution. Do not make a fact of a message. A user who receives a
message has received it; that needs no fact, no `carries:` and no
`holds:`. If most of a system's facts are about its own messages and
records, the solution is outweighing the problem.

**What `check` works out.** For each fact an activity `achieves:`, on
every way through to its last step some step must carry that fact to a
component or external system that `holds:` that fact or a kind it is
about (for `gets from`, the one who gets), or to a user. If not, it is listed under "Goals not guaranteed", with why: no
step carries it, nothing holds it where it is carried, or the way on
which it is missed. This is a flag. The model is still valid, and the
exit code is not changed by it.

A way that stops, or goes to another activity, does not reach the
goal and is not counted. With `ends:`, a step's facts count only for
its ordinary ending.

Not yet in the notation: what is inside a component; needs and
achievements of single steps; what a component must always keep true.

## What a component keeps and can do

A system may name a data model, written as [data.md](data.md)
describes: a file ending in `.data` beside the system. A component
can then say which of its records it stores, and what it can be
asked to do. A component that stores records is a *repository*: a
system of record, a second store, a cache.

```
system Library
domain: library
data: Library records

components:
  loans register: records which copy is lent to which member
    keeps: loans register
    can:
      lend {copy} to {member}
      who has {copy}

activity Borrow a copy
  started by: member
  concerns: a copy, the member
  member tells desk staff: I would like the copy
  desk staff asks loans register: lend the copy to the member
    ends: lent, already out
    when already out:
      desk staff tells member: that copy is out
      stops
```

| Line | Where | Meaning |
|---|---|---|
| `data: NAME` | the top | The data model whose records the system keeps. `NAME` is what the file calls itself in its first line, `data NAME` |
| `keeps: RECORDS, RECORDS` | beneath a component | The records of the data model this component stores: `keeps: loans, holds`. Each component's are its own. Two components may store one type; neither is the type's home |
| `data: NAME` | beneath a component | A data model of its own, in place of the system's. What the component implements, stores and can do is read there, and its records are apart. A thing of the activity is known to it as its own record of that kind, by what identifies it |
| `implements: REPOSITORY, REPOSITORY` | beneath a component | The repositories of the data model it implements ([data.md](data.md#repositories)): it stores what each stores and offers the operations of each, as if `keeps:` and `can:` said so. `keeps:` and `can:` may stand beside it, for what no repository groups |
| `can:` | beneath a component | The operations of the data model it offers, one sentence to a line, written as the data model writes it (capitals and spacing aside). Nothing is written beneath a sentence |
| `can:` | beneath a user or an external system | What it can be asked to do. It keeps none of the system's data, so its sentences are not operations of the data model: each is written here, with `about:`, `gives:`, `ends:` and `makes true:` beneath it as an operation has them |

**An operation is defined in the data model**, under `operations:`
([data.md](data.md#operations)): its sentence, what it gives, how it
ends, what it does and what it makes true. A component offers it by
its sentence. A definition written beneath `can:`, a sentence the
data model does not define, a sentence listed twice, and a component's
`can:` in a system that names no data model are problems. What cannot be
defined within one data model, as when it takes more than one
component, is written as an activity.

**An operation works on what the component asked stores.** A record
it adds, changes, removes or reads, by name after `where` or through
a field that points to one, must be of a type that component stores.
A slot may still hold a record stored elsewhere: it is then known
only by what identifies it, and its fields are not read. What an
operation needs of such a record the activity passes in as plain
values.

**A step addressed to a participant that says what it can do is one
of its sentences.** In the step, each slot is a thing the activity
concerns: `lend the copy to the member`, with `concerns: a copy, the
member`. `check` then looks at each such step:

- its words are one of the receiver's sentences;
- each slot holds a thing of the right kind (a record stands for the
  kind of the domain it is a `record of:`);
- an ending the step names is one the operation has, and if the
  operation has more than one ending and the step names none, `check`
  suggests saying what happens then;
- `gets from` is not used for an operation that adds, changes or
  removes, and `sets in` and `updates` are not used for one that
  only reads.

A step's words are matched to a sentence by the words around the
slots, and a slot takes whatever stands there. Where a step's words
fit two sentences (`register {customer}` and `register {bicycle} of
{customer}`), the one whose slots all hold things the activity
concerns is taken. Sentences of one participant are best begun
differently.

A step's `ends:` and `when` blocks are written as for any step (see
"How a step ends"); they name endings the operation has.

`vivace show FILE ACTIVITY` marks each such step `[operation]`, and
`vivace show FILE COMPONENT` lists what the component keeps and can
do, with the steps that use each operation, or "in no step yet". Once
some component stores records, the records no component stores are
listed under "Still open".

**Facts follow from operations.** A step that names an operation
carries what the operation `makes true:`, said of the things the step
names: `lend the copy to the member` carries `the copy is lent to the
member`. Nothing more is written on the step. The component holds
every fact its operations make true, and to store records is to
hold every fact about the kinds they are a `record of:`. So a
component with `keeps:` and `can:` seldom needs `holds:`, and its
steps seldom need `carries:`; both remain for what operations do not
say.

## The answer of a step

A step that names an operation may name what the operation gives
back. It is then a thing of the activity from that step on, and is
not listed in `concerns:`, which holds what exists at the start.

```
  concerns: a copy, the member
  member asks register: lend the copy to the member
    gives: the loan
  member asks register: extend the loan by a week
```

The operation must say what it gives (`gives: a loan`). `achieves:`
may speak of the answer; `needs:` and the step's own `carries:` may
not, since it does not exist yet there. Where the name may be used
follows from what the operation says it gives:

| The operation gives | The step's name |
|---|---|
| A record (`gives: a loan`) | Is a thing of the activity from that step on |
| A record with one ending (`gives: a hold when it is held`) | Is a thing only inside the step's `when it is held:` block. Used anywhere else it is a problem, found with nothing run |
| A plain value (`gives: a number`) | Stands in later steps where a value stands: `log the time minutes of the work on the repair job` |
| A record that may not be there (`a hold, if any`), a list or a set | Cannot be named. For the first, say under the operation with which ending it gives one |

```
  concerns: a copy, a title, the borrower (a member)
  desk staff asks catalogue: is the copy's title held
    gives: the hold
    when it is held:
      desk staff updates catalogue: set the copy aside for the hold's member
    when it is not:
      desk staff updates catalogue: put the copy back on the shelf
```

**What a thing points to** is reached with `'s`: `the hold's member`
is the member the hold's field `member` points to, and may stand in a
step wherever a thing is named; `the loan's member's address` goes
further. What stands before `'s` must be a thing of the activity at
that step, and what follows a field of its record that is one other
record and is never missing; anything else is a problem. `show`
gives, beneath the step, what the name was given: `the hold:
Middlemarch / M-9`.

**The answer is who a participant is.** Where the record given is
someone taking part, the step says so: `gives: the newcomer (a
member)`. From that step on the participant `newcomer` is that
record.

## Who knows what

Each component's records are its own, and a participant knows only
what it stores and what a step has passed to it. `check` works this
out for every step, with nothing run.

| Rule | |
|---|---|
| At the start | Whoever starts the activity knows which things it `concerns:`. A participant that is a thing knows itself. Another has a thing only where `concerns:` says so: `a copy (with the borrower)` |
| A plain value the scenario supplies | Brought by whoever names it first (`the street`), and passed from there like anything else |
| A step passes what its words name | The one who begins it must know each thing and value named, and whom it addresses where that is a thing. The one addressed knows them afterwards, and who spoke where that is a thing |
| Words that are not an operation | A thing's name in the words is passed: `remind the member that the copy is waiting` passes the member and the copy |
| An answer (`gives:`) | Known to the one who asked and the one who gave it. It is a copy: what is read of it later is as it was when given |
| After a choice, or a step with several endings | What is known is what every way that goes on has in common. A repeat's steps are taken to happen at least once; each step of `in any order:` is checked against what was known before the block |
| Not checked | A role, a participant not yet decided, and what an activity used with `does:` was told before it |

A step that names what its beginner was never given is a problem:

```
  counter staff sets in job sheet: book a job for the bicycle
    gives: the repair job
  mechanic updates job sheet: start the repair job
```

The mechanic was never given the repair job. Add a step that passes
it: `counter staff tells mechanic: the repair job is ready to start`.

**Whole, or known by what identifies it.** Of a thing one has
either its record, as far as its source stores it, or only what
identifies it. What is known of a thing of `concerns:` at the start
is what identifies it; a field of it (`the copy's title`) is read by
the component addressed, where that stores the record. An answer is whole as far as the giver's store
reaches: `the hold` from a catalogue that stores titles and holds
has its title whole, and its member only by what identifies them.
That is enough to name the member (`email service tells the hold's
member: ...`), to pass them on, and to compare. It is not enough to
read their fields: `the hold's member's address` is a problem,
unless the one addressed stores members and so reads it itself.

`vivace show FILE COMPONENT` lists the fields that point to records
the component does not store. Nothing guarantees such a record is
there: a step that asks again, an operation that refuses, or a
notice handled elsewhere is the model's way to deal with it.

## A record that takes part

A participant is named once for the system and stands for whoever
fills that place. Where each one of a sort is a record of the data
model, say so on its line:

```
users:
  member (each a member): wants a title and will wait for it
components:
  job (each a job): one piece of work
    can:
      close {job}
```

A thing of that type may then stand in a step where the participant
would, and the step is with that one:

```
  email service tells the hold's member: a copy of your title is waiting
  clerk asks the job: close the job
  the first member tells the second member: this one is worth reading
```

| Rule | |
|---|---|
| Which thing | Any thing the activity has at that step: from `concerns:`, from a step's `gives:`, or reached with `'s` |
| Several of one type | Told apart by their names. In `concerns:` a word before the kind makes two: `a first member, a second member` |
| The bare name | `member`, with no `the`, is as before: the one thing of that name the activity concerns |
| An operation asked of one | Has a slot of that record's type, and the one addressed stands in it: `clerk asks the job: close the job`, not `close the old job` |
| What it keeps | A component that is each a record stores those records; it needs no `keeps:` line |
| A field of a thing (`the hold's member`) | May be named wherever the thing is known. Where the thing's source does not store the record pointed to, it is known only by what identifies it ("Who knows what") |
| A thing two participants are each of | Refused: which it takes part as is not chosen |
| A thing no participant is each of | Cannot take part: `check` says to add `(each a KIND)` to a participant's line, or to name the record under `entities:` |

A record type that takes part and is not a user, a component or an
external system is an **entity**, named under `entities:`:

```
entities:
  job: one piece of work
    can:
      close {job}
```

| Rule | |
|---|---|
| The name | The record's own name in the data model. `(each ...)` is not written here |
| What it keeps | It is its own record, and stores no other. `keeps:` is not written beneath it. Where a component also stores that record, a step of the activity tells it |
| `can:` | Sentences of the data model's operations, as beneath a component |
| In a step | As any participant that is each a record: `clerk asks the job: close the job` |
| `is:` | An entity may belong to a role |
| Needs | A data model: `data: NAME` at the top |

Whether to model something as a record that takes part or as a
component that stores it is the designer's choice.

## Roles

A role is what a participant does, apart from which participant does
it. Declare it, say who belongs, and write steps with it:

```
roles:
  checker: decides whether a member may borrow

users:
  desk staff: lend books and take them back at the desk
    is: checker
components:
  rules engine: applies the lending rules
    is: checker, notifier

activity Ask to borrow
  started by: member
  member asks checker: may I borrow
  checker tells member: you may
```

| Line | Where | Meaning |
|---|---|---|
| `roles:` | the top | The roles, a line each: `NAME: what one does`. Nothing is written beneath a role |
| `is: ROLE, ROLE` | beneath a user, a component or an external system | It belongs to each. One may belong to several, and those of different sorts to one |

A role stands in a step wherever a participant does. A participant
that belongs takes part wherever its role does. `check` lists a
role nobody belongs to under "Still open"; `is:` naming what is not
a role is a problem. `vivace show FILE` lists, for each role, those
that belong. A step to a role runs nothing in a scenario so far.

## What an operation does, and scenarios

What an operation does is written with it in the data model
([data.md](data.md#operations)). What follows is how a step uses an
operation, and how a scenario runs one.

**A step and an optional part.** Where an operation's sentence has a
part in square brackets (`register {name: text} with {phone: text}
[and email {email: text}]`), a step is written with it or without:
`register the name with the phone` or `register the name with the
phone and email the email`. Where the part's words stand in a step
they are that part; a value with those words in it is written in
quotes.

**A plain value in a step.** A step fills a slot that takes a plain
value with the value itself (`log 30 minutes of
"a new chain" on the repair job`; text in quotes), or with a name
beginning `the` (`register the name with the phone`), which a
scenario then gives a value. The name is the step's own: it need not
be the slot's (`register the caller with the number` fills the same
slots), and the scenario uses the step's words (`the caller: Kit
Wu`). `the phone: missing` gives no value, for a field that is `if
any`. In a scenario's `the NAME: VALUE` line the value runs to the
end of the line and needs no quotes; in a step, a body or `expect:`,
text with a comma or one of the words of the language in it does.

**Nothing is chosen between two readings.** Two sentences of one
participant where a step that is one could be read as the other
(`lend {copy} to {member}` beside `lend {copy} to {member} to read`)
are a problem where they are declared: reword one so that its own
words differ. So is a sentence with two slots of one name. A step
whose slots could be cut in more than one place is a problem that
lists the readings; quotes around a value settle it. To a
participant with no `can:`, words that are one word away from a fact
of the domain, or part fact and part not, are a problem: write the
fact as declared, or put the whole in quotes (`site tells host: "the
place are listed"`) to say they are only words. A value that is also
a word of the language or a field (`state = today` where `today` is
one of the states) is a problem until it is in quotes; `this.FIELD`
says the field of the record at hand outright.

**Said once.** `about:`, `data:`, `domain:`, `started by:`, `goal:`,
and under a sentence or a step `does:`, `ends:`, `gives:`, stand
once where they stand; a second is a problem, and neither is taken.
A fact and its denial under one `needs:` or `achieves:` is a problem.
Under both, the parts stand with commas between and each must hold.
A part may be a condition, as under `needs:` above: `achieves: the
copy is set aside for the member or the copy is on the shelf`. Under
`achieves:` a condition may also name what a step gives. A condition
is worked out on the records in a scenario; it is not looked for
among carried facts.

**A fact where a condition stands.** Once the data model says what
a fact of the domain means in the records (`facts:` there, see the
data reference), the fact can be written by its words wherever a
condition stands in this section: after `WAY when:` with the
operation's slots (`already out when: {copy} is lent to {member}`),
and in a scenario's `expect:` with the things by name (`the copy is
lent to the member: yes`). Facts join with `and`, `or` and `not`, and
with conditions of the plain form. A scenario also works out, on the
records, what its activity `needs:` at the start and `achieves:` at
the end, for each such fact that has a meaning; the trace says
`needed, and so:` and `achieved, and so:`.

What is achieved and not so at the end is a problem. What is needed
and not so at the start **refuses** the activity: it does not start,
nothing changes, and the scenario ends `refused`. A scenario written
to show that expects it (`ends: refused` under `expect:`, or `ends:
refused, since FACT` to say which need, in the words of `needs:`); one that
does not is not as expected, and that is then its one problem. A
condition of the plain form under `needs:` is worked out the same
way. Where a fact under `achieves:` has a meaning, the records at
the end of each scenario judge it, and it is not also reported under
"Goals not guaranteed".

After `where`, a fact can speak of the record at hand as `this`:
`repair jobs where this is finished`, `count(repair jobs where not
this is finished)`. `this` must be a record of the kind the fact
speaks of.

**A scenario** is one run of an activity against an example set of
the data model, with what is expected afterwards:

```
scenario Kit brings a first bicycle in
  of: Bring a first bicycle in
  from: a week in March
  today: 2026-03-09
  the name: Kit Wu
  the phone: 555 0199
  expect:
    ends: done
    customers where name = "Kit Wu": 555 0199
    {repair job}.status: done
    count(repair jobs where finished = today): 1
    not yet finished: J-2, J-4
```

| Line | Meaning |
|---|---|
| `of: ACTIVITY` | The activity to run |
| `of operation: SENTENCE` | Instead of `of:`, one thing a participant can do, tried alone: the sentence as it stands under `can:`, slots and all (`of operation: lend {copy} to {member}`). Each slot is then `the SLOT: KEY` for a record or `the SLOT: VALUE` for a plain value, and `ends:` under `expect:` is the operation's own ending (`ends: already out`). For endings no activity reaches |
| `from: EXAMPLE SET` | The records it begins with: each component takes from the set the records of the types it stores |
| `from:` and beneath it `COMPONENT: EXAMPLE SET` | What each component begins with, said of each. A component not named begins empty |
| `today: DATE` | The day, where a body speaks of `today` |
| `the THING: KEY` | Which record each thing of `concerns:` is |
| `the NAME: VALUE` | A plain value a step names |
| `WHO chooses: WAY` | The way taken at a `WHO chooses:` of the activity, one line for each choice met, in order |
| `STEP'S WORDS ends: WAY` | How a step ends where nothing is run: its words are not an operation, or the operation has no body and no `WAY when:` (`renew the loan of the copy ends: renewed`). The step's words as the activity has them; the way is one of its `ends:`. Without the line such a step ends its first way |
| `expect:` | `ends:` and how the activity ended; then lines `WHAT: ANSWER` |
| `in COMPONENT:` beneath `expect:` | The lines under it are asked of what that component stores. Needed where a type is stored by more than one: a line that does not say whose records it means is refused |

**What is expected is asked of one component's records.** A line
outside `in COMPONENT:` is asked of the one component that stores
every record type it reads. Parts joined with `and`, `or` and `not`
are each asked so, and may be of different components: `the copy is
lent to the borrower or the member has a hold on the title`. A
single part that follows a field from one component's records into
another's (`{repair job}.bicycle.owner.name`, where one stores the
jobs and another the bicycles) is refused: ask each of its own, as
`{repair job}.bicycle: KW70001` and `{bicycle}.owner.name: Kit Wu`.
The same holds of what an activity `needs:` and `achieves:`.

What is expected is a question of the data model by its name (`not
yet finished`, and inside the plain form `count(not yet finished)`),
or anything of the plain form: records (`loans where
member = {member}`, answered by what identifies each, or `none`), a
value (`{repair job}.status`, `count(holds)`), or a condition
(answered `yes` or `no`). Each thing of the activity is a slot
there, under its name without `the`: the things of `concerns:`, the
plain values, and what steps were given (`gives: the repair job`).

After the count of scenarios, `check` says what they left untested:
activities no scenario runs, `when` blocks beneath a step that no
scenario went into, operations with a body that no scenario ran,
endings no scenario reached, and facts an operation makes true that
have no meaning in the data model and so were not checked, and
facts that have a meaning but are made true by an operation with no
body, which is taken on its word. These are open points, not
problems, and are said once nothing is a problem and every scenario
is as expected. A `when` block counts as gone into only when a
scenario of its activity goes into it; an `of operation:` scenario
reaches the ending, not the block. `show FILE SCENARIO` of a scenario that is not as expected
exits with 1.

An answer that is several values is written with commas between
them, and a value with a comma in it in quotes (`{repair job}.work
done.description: Fit a new chain, "Oil, then test"`). A list is
compared in its order; records found, and a set, without regard to
order. The trace says of each record added what it was given.

The steps are run in order. A step that names an operation with a
body is run: its conditions decide how it ends, its `does:` changes
the records, and the step's `when` block for that ending is followed.
A step in free words, or naming an operation with no body, is passed
over and ends in its ordinary way. A `repeats until` block is run
once. The activity ends `done` at its last step, or `stopped, WAY`
where a block stops, WAY being the ending or the way chosen; `ends:
stopped` alone is satisfied by any stop. A run in which a body is
refused, or a choice is not said, ends `not run to its end`: that is
the one problem reported, whatever was expected. Steps keep the
numbers `show FILE ACTIVITY` gives them, so the steps of a `when`
block that was not taken leave a gap.

`vivace check` runs every scenario and counts those that went as
expected; one that did not is a problem. `vivace show FILE SCENARIO`
shows what happened, step by step. The examples are
`examples/systems/library.system` and `repairs.system`.

Not yet in the notation: a step given a list or a plain value as its
answer; text joined to text; changing or removing one record held
inside a list; an average, a least or a greatest across a list;
more than one optional part in a sentence;
undoing what earlier steps did when an activity stops;
what a user answers in a scenario; repeating more than once; what an
operation makes true when it does not end in the ordinary way; the
steps inside a component that carry an operation out. Questions and example sets in a `.data`
file are written in words ([data.md](data.md#questions-and-conditions));
what a fact `means:` there, like everything on this page, is in the
plain form. The two are two written forms of one kind of condition.

## Unfinished is allowed

A system with a name and nothing else is valid. `vivace check` lists
under "Still open" what a fuller model would say: a participant with
no description or in no activity, an activity with no starter, goal or
steps, a step that does not say what. None of these is a problem.

A **problem** is something said that cannot be so: a step or a
`started by:` naming someone who is not a participant, a name used
twice, a participant asking or telling itself.

A **suggestion** is something that looks unmeant: a goal that speaks
of a participant no step reaches, or an activity whose first step is
begun by someone other than its starter.

When nothing is open, that means every place the notation has is
filled. Whether the steps reach the goal is checked only as far as
"In the terms of a domain" above describes.

## Asking

```bash
vivace check stays.system            # problems, what is open, suggestions
vivace show stays.system             # participants, who exchanges with whom, activities
vivace show stays.system site        # what it holds, what is asked of it and told to it, what it asks and tells
vivace show stays.system "Reserve a stay"   # the steps of one activity, numbered
```

`check` exits with 0 when nothing is wrong (things may be open), 1
when there are problems, 2 when the document could not be read.

The examples are in `examples/systems/`.
