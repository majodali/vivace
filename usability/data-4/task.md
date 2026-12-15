# Task

You have a command-line tool `vivace`, one reference document
(`reference.md`) and a data model someone else wrote for a bicycle
repair shop, `shop.data`. It has record types and one example set and
is sound.

Do these in order, editing `shop.data`.

1. Say where the shop's records are kept: customers and bicycles in
   one place, jobs in another, parts in a third.
2. Add at least five more example records so that the questions below
   have interesting answers (some records that match and some that do
   not).
3. Write these as named questions, and for each say in the example
   set what you expect its answer to be, so the tool checks it:
   a. jobs not yet finished;
   b. jobs booked in before 5 March 2026 that are done or collected;
   c. cargo bicycles belonging to a customer who has no email;
   d. how many parts cost more than 10;
   e. jobs on bicycles made by Trek.
4. Write a second example set that begins as the first and shows what
   the records look like after: job J-2 is finished on 2026-03-09 and
   marked done; the price of part P-001 rises to 14; a new customer
   brings in a new bicycle and a job is booked for it; and one
   customer who has no bicycles is removed. Say what you expect
   questions (a) and (d) to answer afterwards.
5. Try to do each of these in a third example set and report exactly
   what the tool says: change the booked-in date of a job; remove a
   customer who still has a bicycle; change a part's part number.

Then answer, using `vivace ask` and not by reading your file: in the
second example set, which jobs are for bicycles owned by the customer
with phone 555 0101?

# How to work

- Read only `reference.md` and `shop.data`. Do not look for other
  documentation or source code.
- Run the tool as often as you like.
- Keep a log: each command, what it said when that was not what you
  expected, and what you changed.

# Report

1. The final `shop.data`.
2. How many runs of `check` it took, and each problem met, quoting
   the tool's message and saying whether the message was enough.
3. For task 5, the tool's exact messages.
4. The `ask` command you used for the last question and its output.
5. Anything in the reference or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; any question you had to phrase unnaturally. Be specific and
   critical: this tests the notation and the tool, not you.
