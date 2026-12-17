# Task: a plan, a domain and a history from a brief

You have a tool, `./vivace`, and two reference documents: `pex.md`
(how to write a plan and a history) and `domain.md` (how to write a
domain). Use only those two documents and the tool's own output.

## The brief

A neighbourhood group is opening a community garden this spring.
Write what follows as you naturally would on reading the references;
do not design around what you guess the tool dislikes.

- There are three beds, which people call North Bed, South Bed and
  the Herb Spiral, and two people, Ana and Ben. Each bed has a size
  (small, medium or large), a length in metres, a day it was sown,
  and a label (free words painted on a sign, such as "Tomatoes &
  beans" or "Bed #3, herbs").
- The garden is open when every bed is dug over and sown and the
  water is connected. Someone other than whoever did the work should
  check that the garden is open, by looking at ticket #12 on the
  group's board.
- A bed can be dug over by hand or with a hired rotavator. The
  rotavator may fail twice before it is given up on.
- The water connection costs money: the plumber's quote must be at
  most 1,200.
- The North Bed has to be sown at least 14 days before the opening
  day, and the opening day should be on or before 2027-05-01.
- It is already known that the South Bed is large, the Herb Spiral is
  small and 2.5 metres long, and that the water is not connected.
- One step the group talks about as "Beds are ready" (all three dug
  over); another they simply call "Water is sorted".

## What to do

1. Write `garden.domain` and `garden.plan` saying the above. Make
   `./vivace check garden.domain` and `./vivace check garden.plan`
   report no problems (open points and suggestions may remain; say
   which).
2. Write `garden.history`, with dates of your choosing, in which: Ana
   starts digging the North Bed by hand; Ben starts on the same bed
   with the rotavator; Ana finishes; the plumber's quote of 1,150 is
   recorded; the opening day is set; the beds are sown over several
   days (by ana, written in lower case at least once, as people do);
   the water is connected; and Ana, then Ben, confirm the garden is
   open. Run `status`, `next` and `check` on it. Say what the tool
   tells you, whether it is right, and whether the group would know
   from it what to do about Ben's rotavator.
3. Then, in copies, make each of these one at a time and report
   exactly what the tool says and whether that was enough to put it
   right without the references:
   a. a second bed called `north bed` on the beds line;
   b. a person with the same name as a bed;
   c. `done when:` twice under one outcome;
   d. under `known:`, a fact and, some lines later, its denial;
   e. an outcome named `East Bed is sown` (no such bed is declared);
   f. `due: 1.5 days after` a date;
   g. a size added to the domain called `sown`, where the domain
      also has a fact that a bed is sown;
   h. a size called `not large`;
   i. a check that reads `see ticket #12` without quotes;
   j. an event dated 2027-02-30;
   k. a second `plan:` line in the history;
   l. the length of a bed given as `2.50` in one place and `2.5` in
      another: does the tool treat them as one?
   m. a label compared as `"bed #3, herbs"` when it was recorded as
      `"Bed #3, herbs"`.

# How to work

- Read only the two references. Do not look for other documentation,
  examples or source code anywhere.
- Run the tool as often as you like.
- Keep a log: each command, what it said when that was not what you
  expected, and what you changed.

# Report

1. The final `garden.domain`, `garden.plan` and `garden.history`.
2. How many runs of `check` it took, and each refusal or problem met
   while writing naturally: quote the message, say whether it was
   enough, and whether the refusal seemed right or a nuisance.
3. For task 3, the exact messages and whether each was enough.
4. What `status` and `next` said about the history, and your
   judgment of it.
5. Anything in the references or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; anything you had to phrase unnaturally; any place where the
   tool took something without telling you how it read it. Say in
   particular what you think of: quotes for names and free words; a
   text with two readings being refused rather than resolved; lines
   that may be said once and lines that add up; how numbers, days and
   text are compared; `#` and comments. Be specific and critical:
   this tests the notation and the tool, not you.
