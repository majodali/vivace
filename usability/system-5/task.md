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
   - register a new patient from a name, a date of birth and
     (if you can) an optional telephone number;
   - book an appointment for a patient with a clinician on a day;
     it is refused when that clinician already has two appointments
     booked on that day, and when the patient already has an
     appointment still to come with that clinician;
   - write a note at an appointment;
   - mark an appointment kept; it cannot be kept if no note was
     written at it;
   - cancel an appointment; only one that is still booked.
3. Rewrite the activity so that its steps name these operations: a
   new patient is registered, books, arrives, a note is written and
   the appointment is marked kept. State a goal the tool can check
   (`achieves:`), if you can.
4. Write a scenario in which someone who is not in the example set
   becomes a patient and is seen; say what you expect of the records
   afterwards, including something about the new patient's
   appointment found by following from the appointment to the
   patient, and the number of notes or their content if you can.
5. Write a second scenario in which the activity does not reach its
   end because booking is refused.
6. Make `./vivace check clinic.system` report no problems, with both
   scenarios as expected.
7. Then, in copies, make each of these mistakes one at a time and
   report exactly what the tool says: a condition that compares a
   date field with a word; a condition that asks whether a list is
   missing; a body that sets a number where the field is a date; a
   condition that names a field the record does not have; a body
   that forgets a field that is never missing; a scenario that leaves
   out one of the values a step needs.

Then answer, using `./vivace show` on your first scenario and not by
reading your file: which records were added or changed, at which
steps, and what reference was the new appointment given?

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
3. For task 7, the tool's exact messages, and for each whether it
   was found before anything ran.
4. The `show` command and its answer for the last question.
5. Anything in the references or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; anything you had to phrase unnaturally. Say in particular
   what you think of: the one language for values and conditions;
   slots that take plain values and how a step and a scenario fill
   them; and whether anything about the plain form would be clearer
   in words. Be specific and critical: this tests the notation and
   the tool, not you.
