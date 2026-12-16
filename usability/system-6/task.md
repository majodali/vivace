# Task

You have a command-line tool `./vivace`, two reference documents
(`system-reference.md`, `data-reference.md`), a domain
(`clinic.domain`), a data model (`clinic.data`) and a system
(`clinic.system`) for a small clinic. All three can be read. The
system's components keep repositories but can do nothing yet, and its
one activity is written in free words, so nothing can be run.

Edit `clinic.system` and `clinic.data`.

1. In the data model, have the model itself give each new appointment
   its reference (A-4, A-5, ...) and each new patient their number.
2. Give the components operations, with what each does to the
   records and when it ends in each of its ways:
   - register a new patient from a name, a date of birth and,
     only where there is one, a telephone number: one sentence, which
     a step can write with or without the telephone number;
   - book an appointment for a patient with a clinician on a day;
     it is refused when that clinician already has two appointments
     booked on that day, and when the patient already has an
     appointment still to come with that clinician;
   - write a note at an appointment;
   - mark an appointment kept; it cannot be kept if no note was
     written at it;
   - cancel an appointment; only one that is still booked.
3. In the data model, say what each of the domain's four facts means
   in the records. Have the operations say which of those facts they
   make true or make no longer true.
4. Add to the data model a question that speaks of today (the
   appointments still to come), and expect its answer in an example
   set.
5. Rewrite the activity so that its steps name these operations: a
   new patient with no telephone is registered, books, arrives, a
   note is written and the appointment is marked kept.
6. Write a scenario of the activity in which someone who is not in
   the example set becomes a patient and is seen. Say what you expect
   of the records afterwards, including: something about the new
   appointment found by following from it to the patient; and the
   notes written at it (how many, and what they say).
7. Write scenarios of single operations for the endings the activity
   does not reach: booking refused for each of its two reasons, an
   appointment that cannot be kept, a cancellation refused, and a
   patient registered with a telephone number.
8. Make `./vivace check clinic.system` and `./vivace check
   clinic.data` report no problems, with every scenario as expected.
9. Then, in copies, make each of these one at a time and report
   exactly what the tool says:
   a. a second sentence for the same component that is an existing
      one with words added at the end;
   b. a step to a participant that can do nothing, whose words are a
      fact of the domain with one word wrong;
   c. a field `one of` whose values include `not booked`, and a
      question `... is not booked`;
   d. `about:` twice in one place;
   e. a body changed so that it no longer makes true what the
      operation says it does;
   f. the optional telephone number written to a field that is never
      missing;
   g. a value with a comma in it in a question, without quotes;
   h. a meaning given to something that is not a fact of the domain.

Then answer, using `./vivace show` on your scenario of the activity
and not by reading your file: which records were added or changed, at
which steps, which facts were found to be so, and what reference was
the new appointment given?

# How to work

- Read only the two references and the three given files. Do not look
  for other documentation, examples or source code anywhere else.
- Run the tool as often as you like.
- Keep a log: each command, what it said when that was not what you
  expected, and what you changed.

# Report

1. The final `clinic.system` and `clinic.data`.
2. How many runs of `check` it took, and each problem met, quoting
   the tool's message and saying whether the message was enough.
3. For task 9, the tool's exact messages; for each, whether it was
   found before anything ran, and whether you think refusing was
   right or too strict.
4. The `show` command and its answer for the last question.
5. Anything in the references or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; anything you had to phrase unnaturally; any place where the
   tool refused something you think it should have taken, or took
   something without telling you how it read it. Say in particular
   what you think of: the optional part of a sentence in square
   brackets; saying what a fact means in the records; a scenario of
   one operation; and the rule that nothing is chosen between two
   readings. Be specific and critical: this tests the notation and
   the tool, not you.
