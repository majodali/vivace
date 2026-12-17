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

Users, components and external systems are together the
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
  traveller asks site: which places are free on my dates
  site gets from ledger: the place is free for the stay
  site sets in ledger: the stay is reserved
```

| Line | Where | Meaning |
|---|---|---|
| `domain: NAME` | the top | The metamodel whose kinds and facts the system speaks in |
| `facts:` | the top | Facts of the system's own, added to the domain's. Written as in a domain document |
| `concerns: a KIND, the ROLE` | an activity | The things the activity is about. `a KIND` is then written `the KIND`; tell two of a kind apart with a word: `an old stay, a new stay`, then `the old stay`. `the ROLE` names a user of the system who is also a thing of the domain |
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
can then say which of its repositories it keeps, and what it can be
asked to do.

```
system Library
domain: library
data: Library records

components:
  loans register: records which copy is lent to which member
    keeps: loans register
    can:
      lend {copy} to {member}
        about: Only a copy that is in can be lent.
        gives: a loan
        ends: lent, already out
        makes true: {copy} is lent to {member}
        adds: a loan
      who has {copy}
        gives: a member, if any
        reads: loans

activity Borrow a copy
  started by: member
  concerns: a copy, the member
  member tells desk staff: I would like this copy
  desk staff asks loans register: lend the copy to the member
    ends: lent, already out
    when already out:
      desk staff tells member: that copy is out
      stops
```

| Line | Where | Meaning |
|---|---|---|
| `data: NAME` | the top | The data model whose records the system keeps. `NAME` is what the file calls itself in its first line, `data NAME` |
| `keeps: REPOSITORY, REPOSITORY` | beneath a component | The repositories of the data model this component keeps. One component keeps a repository; the others ask it |
| `can:` | beneath any participant | What it can be asked to do, one sentence to a line |

**An operation is a sentence.** Write it as the step that asks for it
will read. Where a record goes, write the record's name in braces:
`lend {copy} to {member}`. A sentence may have no slot: `another
morning has come`. Beneath it, all optional:

| Line | Meaning |
|---|---|
| `about: ...` | Anything worth saying about it |
| `gives: TYPE` | What it answers with: text, a number, a date, yes or no, a record of the data model, or a list or a set of one of these; `, if any` may follow. `a loan`, `a list of copies`, `a member, if any` |
| `ends: WAY, WAY` | The ways it can end. The first is the ordinary one |
| `WAY when: ...`, `does:` | When it ends each way and what it does to the records: see "What an operation does, and scenarios" |
| `makes true: FACT, FACT` | Facts of the domain that hold once it has ended in the ordinary way, written with the operation's own slots: `{copy} is lent to {member}`. The record it `gives:` may be spoken of in braces too: `{loan} is open`, said of what the step names with `gives: the loan`. Where the data model says what the fact means in the records (`facts:` there), a scenario checks it after the body has run: the trace says `so: the copy is lent to the member`, and a body that leaves it not so is a problem |
| `adds: a RECORD` | It adds records of this type |
| `changes: a RECORD` | It changes them |
| `removes: a RECORD` | It removes them |
| `reads: RECORDS` | It only looks at them. After any of the four, a record may be written singular or plural, and several may be listed |

A record that an operation adds, changes, removes or reads must be
in a repository the component keeps.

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
do, with the steps that use each operation, or "in no step yet". A
repository no component keeps is listed under "Still open".

**Facts follow from operations.** A step that names an operation
carries what the operation `makes true:`, said of the things the step
names: `lend the copy to the member` carries `the copy is lent to the
member`. Nothing more is written on the step. The component holds
every fact its operations make true, and to keep a repository is to
hold every fact about the kinds its records are a `record of:`. So a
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

The operation must say what it gives (`gives: a loan`), and only a
single record can be named so far, not a list or a plain value.
`achieves:` may speak of it; `needs:` and the step's own `carries:`
may not, since it does not exist yet there.

## What an operation does, and scenarios

These parts are written in a **plain form**: signs and brackets
where the rest of the notation has words. The meaning is being
worked out first; words will follow. The plain form has one
language for values and conditions: the same after `where`, in
`WAY when:`, in a body and in what a scenario expects.

```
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
| `give VALUE` | What the operation answers with. Without it, an operation that adds an identified record gives that record |

**Values.**

| A value | Meaning |
|---|---|
| `{copy}` | What a slot holds: a record, or a plain value |
| `{member}.address`, `{loan}.member.address.town` | A field of a record, with a dot; and a field of that, as far as records go |
| `today` | The day the scenario says it is |
| `VALUE + 21 days`, `VALUE - 1 day` | A date moved; with two numbers, a sum or a difference |
| `count(RECORDS)`, `count(RECORDS where CONDITION)` | How many records there are |
| `count({job}.work done)` | How many there are in a list, a set, or what points here |
| `{job}.work done.minutes` | A field of each record of a list: the list of them |
| `{job}.work done where minutes > 30` | Those records of a list for which the condition holds; the fields in the condition are theirs |
| `sum({job}.work done.minutes)` | The total of a list of numbers |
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
numbers ([data.md](data.md#a-record)), may be left out; any other
must be set. A body may only touch records in the repositories its
component keeps.

**Checked with nothing run.** `vivace check` reads every condition
and body against the data model: a slot or a field that is not
there, a value of the wrong type for its field, a record of the wrong
type, a field never set, an immutable field changed, `empty` said of
one value or `missing` of a list. While any of these stands, no
scenario is run.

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
out of a step: `register {name: text} with {phone: text} [and email
{email: text}]` is written `register the name with the phone` or
`register the name with the phone and email the email`. Left out,
the part's slots have no value, so a body may write them only to a
field that is `if any`. Where the part's words stand in a step they
are that part; a value with those words in it is written in quotes.
A sentence has one such part.

A step fills such a slot with the value itself (`log 30 minutes of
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
| `from: EXAMPLE SET` | The records it begins with |
| `today: DATE` | The day, where a body speaks of `today` |
| `the THING: KEY` | Which record each thing of `concerns:` is |
| `the NAME: VALUE` | A plain value a step names |
| `WHO chooses: WAY` | The way taken at a `WHO chooses:` of the activity, one line for each choice met, in order |
| `STEP'S WORDS ends: WAY` | How a step ends where nothing is run: its words are not an operation, or the operation has no body and no `WAY when:` (`renew the loan of the copy ends: renewed`). The step's words as the activity has them; the way is one of its `ends:`. Without the line such a step ends its first way |
| `expect:` | `ends:` and how the activity ended; then lines `WHAT: ANSWER` |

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
