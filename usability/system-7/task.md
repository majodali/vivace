# Task

You have a command-line tool `./vivace`, two reference documents
(`system-reference.md`, `data-reference.md`), and a working model of
a bicycle repair shop: a domain (`bicycle repair.domain`), a data
model (`repairs.data`) and a system (`repairs.system`) with scenarios
that run. You did not write them. Your job is to extend them.

Edit `repairs.system` and `repairs.data`.

1. Run `./vivace check repairs.system`. Say in your own words what
   each of its last lines tells you, and whether you could tell from
   the references alone.
2. Close every point those lines raise: give a meaning in the records
   to each fact of the domain that an operation makes true (and to
   the others if you can), and write scenarios that reach each ending
   no scenario reaches. Leave the one "still open" point about the
   stockroom alone.
3. Where an operation's `WAY when:` condition says in the plain form
   what a fact of the domain already says, rewrite it with the fact
   by its words. Do this for at least two conditions.
4. State what the activity "Bring a first bicycle in" needs and
   achieves, in facts the tool can work out on the records, and show
   from a scenario's trace that it did.
5. Add an activity "Collect a bicycle": the customer comes for a
   bicycle whose repair job is finished, and the job is marked
   collected. It needs the job to be finished. Add what operations
   it requires. Write one scenario where it runs to its end, and one
   that begins with a job that is not finished; report exactly what
   the tool says of the second.
6. Add to the data model: a question for the jobs finished today,
   written in the plain form; the same question written in words;
   and a question in the plain form for how many jobs are waiting.
   Expect their answers in an example set.
7. In the scenario "Kit brings a first bicycle in", have the mechanic
   log two pieces of work, one of whose descriptions has a comma in
   it. Expect the descriptions, the minutes, and the total of the
   minutes.
8. Make `./vivace check repairs.system` and `./vivace check
   repairs.data` report no problems, every scenario as expected, and
   no line about anything untested.
9. Then, in copies, make each of these one at a time and report
   exactly what the tool says:
   a. the two descriptions expected in the wrong order;
   b. the description with a comma expected without quotes;
   c. in `expect:`, a fact of the domain that has no meaning in the
      data model;
   d. a question in the plain form that names a field the record
      does not have;
   e. a question that begins in words and ends in the plain form
      (`... is before today and status = waiting`, or the like);
   f. a meaning that is not a condition;
   g. an `achieves:` that the scenario's run does not bring about.

Then answer, using `./vivace show` on "Kit brings a first bicycle in"
and not by reading your file: what was each record added given, which
facts were found so and when, and what did the activity need and
achieve?

# How to work

- Read only the two references and the three given files. Do not look
  for other documentation, examples or source code anywhere else.
- Run the tool as often as you like.
- Keep a log: each command, what it said when that was not what you
  expected, and what you changed.

# Report

1. The final `repairs.system` and `repairs.data`.
2. How many runs of `check` it took, and each problem met, quoting
   the tool's message and saying whether the message was enough.
3. For task 9, the tool's exact messages, and for each whether the
   message was enough to fix it.
4. The `show` command and its answer for the last question.
5. Anything in the references or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; anything you had to phrase unnaturally; any place where the
   tool took something without telling you how it read it. Say in
   particular what you think of: a fact written by its words where a
   condition stands; the lines about what was left untested; a
   question in either of two written forms in one file; and how list
   answers are expected. Say also what it was like to extend a model
   you did not write. Be specific and critical: this tests the
   notation and the tool, not you.
