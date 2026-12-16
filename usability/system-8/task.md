# Task

You have a command-line tool `./vivace`, two reference documents
(`system.md`, `data.md`, and `domain.md` for the domain file), and a working model of
a library: a domain (`library.domain`), a data model (`library.data`)
and a system (`library.system`) with scenarios that run. You did not
write them. Your job is to extend them.

Edit `library.system` and `library.data`. Do not edit the domain.

1. Run `./vivace check library.system` and `./vivace show
   library.data`. Say in your own words what each of the last lines
   of each tells you, and whether you could tell from the references
   alone.
2. Give a meaning in the records to the two facts of the domain that
   have none. Then write, in the data model, these questions, each
   using a fact by its words where one fits: the copies that are on
   the shelf; how many copies are on the shelf; the copies on the
   shelf that are worn. Build the last two on the first by its name.
   Expect their answers in an example set.
3. Write a scenario of "Get a title that is out" that begins where
   what the activity needs is not so (the copy is not lent to the
   borrower named). First write it expecting the activity to run to
   its end and report exactly what the tool says; then make it a
   passing test of the refusal.
4. Add an activity "Join the library": someone gives a name, an
   address and whatever else a member record requires, and becomes a
   member. It must not start when a member of that name is already
   there. Add what operations it requires. Write one scenario where
   it runs to its end and one where it is refused.
5. Add an activity "Bring a copy back": a member returns a copy lent
   to them; if another member has a hold on the title the copy is set
   aside for them, otherwise it goes back on the shelf. Say what it
   needs and achieves in facts the tool can work out on the records.
   Reuse the operations that are there where you can. Write scenarios
   that go each way.
6. Make every `when` block and every ending reached by some scenario,
   or say which you could not reach and why.
7. Make `./vivace check library.system` and `./vivace check
   library.data` report no problems, every scenario as expected, and
   no line about anything untested. Leave the "still open" points
   that were there when you began.
8. Then, in copies, make each of these one at a time and report
   exactly what the tool says:
   a. `this` in a question about records of the wrong kind for the
      fact;
   b. a question that counts another question which is itself a `how
      many`;
   c. a question that uses by name a question written below it;
   d. a meaning that leaves out one of the kinds its fact speaks of;
   e. a scenario that is refused, with no `ends:` line at all;
   f. a `needs:` condition in the plain form that names something the
      scenario does not give;
   g. a question with brackets, `(A or B) and C`, where the brackets
      matter: check by hand that the answer is right;
   h. a fact about the record at hand in a question written in words
      (`how many copies ...`).

Then answer, using `./vivace show` on your scenarios and not by
reading your file: for "Bring a copy back", what was needed and found
so, what each record changed, and what was achieved; and for the
refused scenario of "Join the library", why it did not start.

# How to work

- Read only the three references and the three given files. Do not look
  for other documentation, examples or source code anywhere else.
- Run the tool as often as you like.
- Keep a log: each command, what it said when that was not what you
  expected, and what you changed.

# Report

1. The final `library.system` and `library.data`.
2. How many runs of `check` it took, and each problem met, quoting
   the tool's message and saying whether the message was enough.
3. For task 8, the tool's exact messages, and for each whether the
   message was enough to fix it.
4. The `show` commands and their answers for the last questions.
5. Anything in the references or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; anything you had to phrase unnaturally; any place where the
   tool took something without telling you how it read it. Say in
   particular what you think of: an activity being refused and how a
   scenario expects that; `this` for the record at hand; a question
   used by name inside another; what `needs:` can and cannot say;
   the lines about what was left untested. Say also what it was like
   to extend a model you did not write. Be specific and critical:
   this tests the notation and the tool, not you.
