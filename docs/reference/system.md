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
| `WHO asks WHOM: WHAT` | A step in which an answer is expected: a question, a request, a call |
| `WHO tells WHOM: WHAT` | A step in which none is: a notice, a message, something handed over |

The steps happen in the order they are written. There are two verbs,
`asks` and `tells`, and no others yet. A participant may be written
with `the` before it: `site tells the host: ...`. Names are matched
without regard to capitals. What is after the colon is free text, on
one line.

The answer to an `asks` is part of that step and is not written as a
step of its own; write a later `tells` only for something new, such as
a confirmation. A step may be between any two participants, an
external system and a user included. What a participant does alone is
not a step: for now it belongs in `about:`, with anything else the
notation cannot yet say, and `check` does not read it.

Not yet in the notation: how a step can end, branches, steps that
need no order, and what is inside a component.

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
filled. It does not mean the steps reach the goal: that is not checked
yet.

## Asking

```bash
vivace check stays.system            # problems, what is open, suggestions
vivace show stays.system             # participants, who exchanges with whom, activities
vivace show stays.system site        # what is asked of the site and told to it, what it asks and tells
vivace show stays.system "Reserve a stay"   # the steps of one activity, numbered
```

`check` exits with 0 when nothing is wrong (things may be open), 1
when there are problems, 2 when the document could not be read.

The examples are in `examples/systems/`.
