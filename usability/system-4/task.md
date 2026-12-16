# Task

You have a command-line tool `./vivace`, two reference documents
(`system-reference.md`, `data-reference.md`), a domain (`bicycle
repair.domain`), a data model (`shop.data`) and a system
(`shop.system`) for a bicycle repair shop. All three are sound.
Someone else wrote the system; its components say what they can do,
but nothing says what those operations do to the records, so nothing
can be run.

Edit `shop.system` (and `shop.data` only if you must; say so).

1. Make the repair job something the activity is given when the job
   is booked, not something it concerns from the start.
2. Say what these operations do to the records, and when they end in
   each of their ways: booking a job; starting a job; finishing a job;
   marking a job collected; and one more of your choice. Remove
   `carries:` lines that are no longer needed, if the operation can
   say the same.
3. Write a scenario in which a customer who is already in the
   customer book, with a bicycle already known, gets it repaired and
   collects it; say what you expect of the records afterwards.
4. Write a second scenario in which the activity does not reach its
   end, because an operation ends in another way.
5. Make `./vivace check shop.system` report no problems, with both
   scenarios as expected.
6. Then, in a copy, make each of these mistakes one at a time and
   report exactly what the tool says: an expectation that is wrong;
   a body that sets a field the record does not have; a body that
   changes a record another component keeps; a scenario that names a
   record that is not in the example set.

Then answer, using `./vivace show` on your first scenario and not by
reading your file: which records were added or changed, and at which
steps?

# How to work

- Read only the two references and the three given files. Do not look
  for other documentation or source code anywhere else.
- Run the tool as often as you like.
- Keep a log: each command, what it said when that was not what you
  expected, and what you changed.

# Report

1. The final `shop.system` (and `shop.data` if changed).
2. How many runs of `check` it took, and each problem met, quoting
   the tool's message and saying whether the message was enough.
3. For task 6, the tool's exact messages.
4. The `show` command and its answer for the last question.
5. Anything in the references or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; anything you had to phrase unnaturally. Say in particular
   what you think of the plain form used for what operations do
   (signs and brackets where the rest has words). Be specific and
   critical: this tests the notation and the tool, not you.
