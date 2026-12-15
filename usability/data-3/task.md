# Task

You have a command-line tool `vivace` and one reference document.
Write a data model for a small **bicycle repair shop**, as a file
`shop.data`, and get `vivace check shop.data` to report it sound.

What the shop keeps:

- Customers: a name, a phone number, and optionally an email. Phone
  numbers are unique.
- Bicycles: each belongs to one customer; has a frame number (unique),
  a make, and a kind (road, mountain, city or cargo).
- Repair jobs: each is for one bicycle, has a job number, the date it
  was booked in, the date it was finished (not known until it is), a
  status (waiting, in progress, done, collected), and a list of the
  work done. Each piece of work has a description, the minutes it
  took, and the parts used.
- Parts: a part number, a name and a price. The price of a part
  changes over time, but a finished job must go on showing each part
  at the price it was charged at.
- A job's booked-in date must never change after it is recorded.

Also write one example set with at least two customers, three
bicycles, three parts and two jobs, one of them finished.

Then answer, from the tool's output and not from your own file:
(a) which fields of a repair job point to other records, and which
hold their values inside; (b) what would have to be written in an
example where a job uses a part.

# How to work

- Read only `reference.md`. Do not look for other documentation or
  source code.
- Run the tool as often as you like.
- Keep a log: every command you ran, what it said when it was not
  what you expected, and what you changed.

# Report

1. The final `shop.data`.
2. How many runs of `check` it took, and each problem met, quoting
   the tool's message and saying whether the message was enough to
   fix it.
3. Your answers to (a) and (b), with the output you took them from.
4. Anything in the reference or the tool's wording that was unclear,
   misleading, missing or wrong. Anything you wanted to say and could
   not. Be specific and critical; this is a usability test of the
   notation and the tool, not of you.
