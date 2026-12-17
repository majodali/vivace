# Writing a plan: reference

A plan says what must become true and how. `vivace check FILE` reads a
plan and reports what is wrong with it and what is still open.

## The shape of a plan

```
plan A website for the bakery
domain: website

pages: Home

known:
  the domain name is registered

goal The site is launched
  done when: the site is live, Home is published

  by Build it and switch it on
    needs: the brief is agreed

    outcome Home is published
      by Write and publish it
        needs: hosting is set up

    outcome the site is live
      by Point the domain at the host
        needs: Home is published, the domain name is registered

outcome hosting is set up
  by Use a static host
    needs: nothing
  or by Rent a server
    note: only if we outgrow the static host
  or others

outcome the brief is agreed
```

Indentation shows what belongs to what. Use spaces. `#` starts a
comment when it begins the line or follows a space. Inside double quotes `#` is a
character like any other. A `#` with a word straight after it in
the middle of a line (`ticket #12`) is refused: put a space after
it for a comment, or put the words in quotes. A trailing colon
after a name is allowed.

**One reading only.** A text that can be read in more than one way
is refused, and the message says what the readings are; nothing is
chosen between them.

- One name stands for one thing: a name declared in two kinds is
  refused.
- Names of things, outcomes, ways and people are matched without
  regard to capitals or to how many spaces stand between words:
  `north` and `North` are one bed, `ana` and `Ana` one person. A
  thing is declared once.
- Double quotes mark words that are only a name or only free words:
  `outcome "Travel is booked"`, `by "Plan #2"`, `check: "see ticket
  #12"`. Nothing inside quotes is read. An outcome's name that has
  the words of a fact about something the plan does not declare, or
  a comma with a fact beside it, must be in quotes or be made the
  fact.
- A line that is said once (`plan`, `domain:`, `rules:` at the top;
  `done when:`, `check:`, `note:`, `rules:`, `due:`, `should be done
  by:` on an outcome; `needs:`, `also gives:`, `tries:`, `note:` on
  a way) is a problem when it stands twice. Lines that add to a list
  (`known:`, `must:`, `should:`, a kind's things) may repeat; a fact
  beside its denial, or the same fact twice, in one list is a
  problem.
- A number is its value: `1`, `1.0` and `01` are the same number. It
  is written without a comma (`1000`). Days are whole and counted
  forward: `3 days before`, never `2.5 days` or `-3 days`. A date is
  a day that exists. Text in quotes is compared as written, capitals
  included.
- `domain:` and `history of` are read at the top of the file only;
  a history begins with `history of`.

## The top of a plan

| Line | Meaning |
|---|---|
| `plan NAME` | The plan's name. Required |
| `domain: NAME` | The domain the plan is about. Required. `vivace domains` lists those shipped with the tool; [a domain of your own](domain.md) is a file `NAME.domain` beside the plan |
| `pages: Home, Menu` | The things of one kind that this plan is about. The kinds come from the domain |
| `known:` | Facts that are already true, or already false, before anything is done |
| `rules: strict` | Rules for the whole plan. See "Rules" |
| `goal NAME` | What the plan exists for. At least one, and usually only one |
| `outcome NAME` | An outcome that serves the goals without being part of one of them |

## Facts

A fact is a sentence the domain defines, with the plan's things in it:
`Home is published`, `Rosa has reviewed Menu`. Each fact has a denying
form: `Home is not published`. `vivace domain NAME` lists every fact of
a domain and the kinds of thing it has.

A fact may carry a value: `the trip leaves on 2027-04-03`,
`Ryokan costs 120 a night`. Where the domain gives the value a name, a
plan can need the value without knowing it yet, or compare it:

```
done when: the departure is known
needs: the nightly rate of Ryokan is at most 150
needs: the expiry of Ana's passport is after the return
```

A comparison is not known until the values it reads are. An outcome
that is done when a value is known settles the comparisons on that
value, so what needs them waits for it. In a history, values are
observed like any fact: `observed: the trip leaves on 2027-04-03`.
Where the domain allows one value at a time, a new value replaces the
old.

Comparisons and `is known` may stand in `done when:` as in `needs:`.
They are worked out from the values and never claimed: finishing a way
does not make a value known, so record the value with `observed:`.
When a value changes, each comparison is worked out again. Work that
was *finished* (recorded with `started` and `finished`) on a need that
a value `is known` is put in doubt by a new value; work that rested on
a comparison is in doubt only if the comparison no longer holds. What
was only `observed:` is never put in doubt. See
[Writing a domain](domain.md) for how values are declared.

A thing must be declared at the top before a fact can name it. A name
may be several words (`journeys: the flight out, the flight home`) and
is written in facts as declared; capitals and spacing do not matter.
If two declared names fit the same words of a sentence in different
ways, the sentence is refused and one of them must be renamed.

Under `known:`, the denying form records something known to be false:
`Tom has no valid passport`. A plan can then include an outcome that
makes it true.

Several facts are written on one line with commas between them, or one
to a line, indented under the key:

```
done when: the site is live, Home is published
done when:
  the site is live
  Home is published
```

All of them must hold. There is no "or" between facts yet.

## Outcomes

An outcome is something that must become true. A `goal` is an outcome
the plan exists for; keep goals few. Every other outcome is written
`outcome NAME`, at the top of the plan or inside another outcome. Every
outcome's name is unique in the plan.

**An outcome can be named after its fact.** When the name is itself a
fact of the domain, that fact is when the outcome is done, and no
`done when:` line is needed:

```
outcome hosting is set up
  by Use a static host
    needs: nothing
```

Give an outcome a name of its own, and a `done when:` line, when it
stands for several facts or when a name reads better.

| Inside an outcome | Meaning |
|---|---|
| `done when: FACTS` | The facts that hold when the outcome is achieved. Left out when the name is the fact |
| `note: TEXT` | A remark for readers. Checked by nothing |
| `outcome NAME` | A part. The outcome is achieved when its parts are |
| `by NAME` | The expected way to achieve it |
| `or by NAME` | Another way, kept in reserve |
| `or others` | Says more ways exist that nobody has written down |

An outcome has either parts or ways, not both. It may have neither yet:
that is reported as open, and is not an error.

An outcome with parts may leave out `done when:`; it is then done when
its parts are. If it states `done when:`, its parts must make every
one of those facts true.

## Checking that an outcome is really done

Finishing a way only *claims* its outcome's facts. An outcome can say
how someone is to check it:

```
outcome Somewhere to stay
  done when: Hotel in Shinjuku is reserved
  check: the confirmation names both travellers and the agreed dates
```

With `check:`, the outcome stands as `to check` after its way is
finished, until someone records `confirmed` or `rejected` in the
history, or observes its facts. Without `check:`, it is done on the
claim, and reports list its facts as checked by nobody. Give every
goal a `check:`.

## Limits and due dates

A need belongs to one way. A limit belongs to an outcome, or to the
whole plan, and holds whichever way is taken.

```
outcome Ryokan is reserved
  must: the nightly rate of Ryokan is at most 150
  should: Ryokan is paid for
  due: 60 days before the departure
  by Reserve online
    needs: the departure is known
  or by Ask an agent
```

| Line | Meaning |
|---|---|
| `must: FACTS` | No way of the outcome, or of anything inside it, can start until these hold. If one stops holding after the outcome is done, the outcome is no longer done, what needs it waits, and the reports say what broke it |
| `should: FACTS` | Wanted. Blocks nothing. While it does not hold, `check` lists it under "Suggestions" and `status` under "Wanted" |
| `due: WHEN` | When the outcome has to be done by: a date (`2027-05-01`), a date the domain names (`the departure`), or `N days before` or `N days after` either. Past it, the outcome is late, which is a problem |
| `should be done by: WHEN` | The same, wanted only. Past it, `check` lists it under "Suggestions" and `status` under "Wanted"; nothing is late |

`must:` and `should:` take what `needs:` takes. At the top of a plan
they hold for every goal. A `must:` that cannot yet be told blocks
like one that fails, so put it on the smallest outcome it concerns. It
never blocks the work that settles it: the outcome that makes it true
or finds out a value it reads. So a `must:` over a value that only work under its own
outcome finds out, or that nothing in the plan finds out, would keep
that outcome from ever starting: `vivace check` reports it as a
problem. Such a limit belongs in the `done when:` of the outcome it
is about.

These lines may stand in any order among an outcome's lines.

Lateness is judged as of the date the report is for (the last event,
or `--as-of`), and an outcome counts as done on the date of the event
that made it so: the date at the start of the history's line, not a
date written inside a fact. For a deadline about a date in a fact,
write a `must:` or a need that compares the two dates: `the notice day
of the flat is on or before 28 days before the moving day`. An outcome not done after its due date is **late**; one
that waits on it is listed with it; one finished after its due date is
**done late**, kept as part of the record. `next` lists what is due,
soonest first. Nothing is forecast: the notation has no durations.

An outcome whose work is finished while a `must:` on it fails, or
cannot yet be told, is not done. One that was done in time and is
undone by a limit is not counted late.

A broken `must:` and a late outcome are problems to act on: `check`
lists them under "Problems", and `check` and `status` exit with 1.
`next` always exits with 0.

## Rules

By default, work may start on a claim, and whoever finished some work
may also confirm it. A line `rules:` changes that, for the whole plan
when it stands at the top, or for one outcome and everything inside it.

| Rule | Meaning |
|---|---|
| `strict` | What needs an outcome that has a `check:` waits until it is confirmed or its facts observed |
| `independent` | Whoever finished the work may not be the one who checks it |
| `not strict`, `not independent` | Lifts the rule for this outcome and what is inside it |

```
rules: strict, independent
```

## Ways

A way is how an outcome gets achieved. Carrying out the way makes the
outcome's `done when:` facts true.

| Inside a way | Meaning |
|---|---|
| `needs: FACTS` | What must be true before the way can start. `needs: nothing` when nothing |
| `also gives: FACTS` | Facts the way makes true beyond its outcome's `done when:` |
| `tries: N` | How many times the way may fail before it is ruled out. Leave it out when there is no limit |
| `note: TEXT` | A remark |
| `outcome NAME` | A step: an outcome achieved as part of this way |

A way's needs hold for the whole way: none of its steps starts before
they are met, so a step does not repeat them.

A way with none of `needs:`, `also gives:` or steps is an *outline*: a
name and perhaps a note. An outlined reserve way is normal. An outlined
expected way is reported as open: nobody has yet said what it takes.

Leaving out `or others` claims nothing. It does not say the ways
written are the only ones.

When a way has steps and its outcome states `done when:`, the steps
(with `also gives:`) must make every one of those facts true.

## What makes a need true

A fact that a way needs must come from somewhere:

- it is listed as true under `known:`, or
- some outcome elsewhere in the plan is `done when:` it holds, or some
  expected way states it under `also gives:`.

The order of work is never written. It follows from this: a way that
needs a fact waits for the outcome that makes it true.

## What `vivace check` reports

| Section | Meaning | Exit code |
|---|---|---|
| The plan could not be read | Mistakes in the notation, each with its line | 2 |
| Problems | The plan cannot work as written: a need nothing meets, parts or steps that do not add up, outcomes that wait on each other | 1 |
| Still open | Not wrong, not finished: an outcome with no way, an expected way only outlined. A plan with open parts is sound | 0 |
| Alternatives not detailed | Reserve ways left as outlines, by design | 0 |
| Suggestions | Advice. Nothing here makes the plan wrong, and you may leave it: a line that says nothing new, an outcome nothing needs, a thing no fact mentions | 0 |

A message ends with the line it is about, as `[line 12]`, where it is
about one place.

## What has happened: the history

A history is a file of its own beside the plan. It names the plan and
then lists events, one to a line, in the order they happened: the date
it happened, who, a colon, what. A remark may be indented under an
event as `note:`.

```
history of Two weeks in Tokyo
plan: tokyo.plan

2027-01-04 Ana: started "Ask her manager"
2027-01-06 Ana: finished "Ask her manager"
2027-01-06 Ben: started "Renew by post"
2027-01-20 Ben: failed "Renew by post"
  note: the form came back, photo rejected
2027-01-21 Ana: observed: the dates are agreed
2027-01-21 Ben: chose "Renew in person" for "Ben has a valid passport"
```

| Event | Meaning |
|---|---|
| `started "WAY"` | Work on the way began |
| `finished "WAY"` | It ended well. The facts its outcome is done when, and its `also gives:`, are now *claimed* |
| `failed "WAY"` | It was tried and did not work. It may be started again, unless the plan's `tries:` for it are used up |
| `cancelled "WAY"` | It was stopped by choice. It may be started again; this does not count against `tries:` |
| `ruled out "WAY"` | The way is closed for good, whether or not it was ever tried. Say why in a `note:` |
| `observed: FACT, FACT` | Someone saw that these hold. Write a denial (`Ben has no valid passport`) for what was seen not to hold |
| `chose "WAY" for "OUTCOME"` | A reserve way becomes the expected one |
| `changed the plan to FILE` | A new version of the plan is in force from here on. FILE is beside the history. Say why in a `note:` |
| `confirmed "OUTCOME"` | Someone checked the outcome and found it done. Say what they saw in a `note:` |
| `rejected "OUTCOME"` | Someone checked the outcome and found it not done. Its facts are then false |

"Who" is any name; it need not be declared in the plan.

`confirmed` and `rejected` name an outcome. Every other event that
takes a name takes a way's, the name after `by`. Where two
ways share a name, add the outcome: `started "Pay by card" for
"Flights paid"`.

An outcome is done when its facts hold, whether a way was finished or
the facts were observed.

Trying again is written as another `started`; attempts are counted for
you. When the expected way has failed, or is ruled out, its outcome
needs a decision: start the way again if that is still allowed, or
`chose` a reserve way. When no way is left, the outcome needs a new one
in the plan.

The date on an event is the day it happened, even if you write it down
later. Put a late entry where it belongs in the order.

An event that cannot have happened makes the history unreadable: a
finish with no start, a start of what is already under way, a way the
plan does not have, a date earlier than the line above. An event that
breaks the plan's rules and can have happened, such as a way started
before its needs held, is kept and reported as a problem.

An outcome is `in doubt` when it was done on the strength of a fact
that has since stopped holding, directly or through other work. Its
facts still hold; nobody knows whether they should. It is settled by
looking again and recording `confirmed` or `rejected`, by observing its
facts, or by redoing the work. Under `strict`, what needs it waits
until then.

## Changing the plan

Never edit a plan that has a history: the history was written against
it. Copy it, edit the copy, and try it:

```
vivace propose tokyo.history tokyo-2.plan
```

When it reads well, record the change in the history. The new version
is in force from that line on.

```
2027-01-22 Ben: changed the plan to tokyo-2.plan
  note: the post is no use; an appointment is booked
```

What is true stays true across a change. An outcome is done or not by
the new version's `done when:`. Work under way on a way the new
version no longer has is reported until you end it with `cancelled`
or `failed`.

What each state means:

| State | Meaning |
|---|---|
| `done` | Its facts hold, and nothing asks for more |
| `to check` | Its facts are claimed, and it has a `check:` nobody has yet made |
| `in doubt` | Its facts hold, on ground that has since gone |
| `under way` | Its way has been started; or, for a whole, some of its parts or steps are done or under way |
| `ready` | Its way can start: everything it needs is met |
| `waiting` | Its way needs something not yet met |
| `stopped` | Its way failed, was cancelled or ruled out, or was finished and then overturned. It needs a decision: start again, or choose another way |
| `no way yet` | Nothing says how to achieve it |
| `not started` | A whole none of whose parts or steps has begun |

`confirmed` and `rejected` can be recorded for any outcome that has
facts, with or without a `check:`. A reserve way may be started without
`chose`; `chose` is what makes it the expected one. A choice holds
across a change of plan: the chosen way stays the expected one under
the new version, whatever order that version writes the ways in, until
the way is removed or another is chosen.

## Asking questions

Each command takes a plan, or a history. Given a history it answers
for the plan as it stands after the events.

| Command | Answers |
|---|---|
| `vivace status FILE` | Where each outcome stands (`done`, `to check`, `in doubt`, `under way`, `ready`, `waiting`, `stopped`, `no way yet`, `not started`) and why; every fact, and whether it is known from the plan, observed or claimed; problems in what happened |
| `vivace next FILE` | What can start now, what is under way, what is to be checked, what needs a decision, what needs a way |
| `vivace order FILE` | The work in stages. Work in one stage can go on at the same time |
| `vivace story FILE "OUTCOME"` | What has happened for the outcome and everything inside it, in order, with the notes |
| `vivace propose HISTORY PLAN` | What a new version of the plan would change: what differs, what it does to the work so far, and whether the plan would then be sound. Records nothing |
| `vivace waits FILE "OUTCOME"` | What the outcome waits on, with the reason for each |
| `vivace holds FILE "OUTCOME"` | What the outcome holds up, with the reason for each |
| `vivace check FILE` | As above; for a history, problems in what happened are included |

No command reads the clock: "now" is the date of the last event. Add
`--as-of YYYY-MM-DD` to any command to have the answer as things stood
on that date, that day's events included; the first line of every
report says which date it used.

`check` and `status` exit with 1 when there is a problem that can be
fixed: in the plan, or work under way on a way the plan no longer has.
A problem in what happened cannot be fixed; it stays in every report
and does not change the exit code. Every command exits with 2 when a
file could not be read.
