*Kept as the subject wrote it. Paths under the scratchpad are those of the trial; the files are in `written/`. What was fixed afterwards is in docs/findings.md, F49 to F52.*

# Trial report: clinic (t7)

All files are in /tmp/claude-0/s/357536193943/scratchpad/t7. Originals kept as
clinic.system.orig and clinic.data.orig. Mistake copies: mistake1.system ...
mistake6.system. probe.system is an extra experiment (see part 5).

## 1. The final files

### clinic.system

```
system Clinic
domain: clinic
data: Clinic records
about: A patient books an appointment with a clinician, comes, and is seen.

users:
  patient: someone who wants to see a clinician
  receptionist: answers the telephone and keeps the diary
  clinician: sees patients and writes notes

components:
  patient list: keeps the patients
    keeps: patient list
    can:
      register {name: text} born {born: date} with phone {phone: text}
        gives: a patient
        does:
          add patient: name = {name}, born = {born}, phone = {phone}
      register {name: text} born {born: date}
        about: A new patient with no telephone number.
        gives: a patient
        does:
          add patient: name = {name}, born = {born}
  staff list: keeps the clinicians
    keeps: staff list
  diary: keeps the appointments and the notes written at each
    keeps: diary
    can:
      book {patient} with {clinician} on {day: date}
        gives: an appointment
        ends: booked, clinician full, already booked
        clinician full when: count(appointments where clinician = {clinician} and day = {day} and state = booked) >= 2
        already booked when: exists(appointments where patient = {patient} and clinician = {clinician} and state = booked)
        does:
          add appointment: patient = {patient}, clinician = {clinician}, day = {day}, state = booked
        makes true: {appointment} is booked for {patient}, {appointment} is with {clinician}
      write {words: text} at {appointment}
        does:
          add note to {appointment}.notes: written on = today, words = {words}
      mark {appointment} kept
        ends: kept, no note
        no note when: {appointment}.notes is empty
        does:
          change {appointment}: state = kept
        makes true: {appointment} is kept
      cancel {appointment}
        ends: cancelled, not booked
        not booked when: {appointment}.state != booked
        does:
          change {appointment}: state = cancelled
        makes true: {appointment} is cancelled

activity See a clinician
  started by: patient
  goal: a patient is seen by a clinician and what was found is written down
  concerns: a clinician
  achieves: the appointment is booked for the patient, the appointment is with the clinician, the appointment is kept
  patient tells receptionist: I would like an appointment
  receptionist asks patient list: register the name born the date of birth with phone the phone
    gives: the patient
  receptionist asks diary: book the patient with the clinician on the day
    gives: the appointment
    ends: booked, clinician full, already booked
    when clinician full:
      receptionist tells patient: that clinician has no time that day
      stops
    when already booked:
      receptionist tells patient: you already have an appointment with that clinician
      stops
  receptionist tells patient: the day of your appointment
  patient tells receptionist: I have arrived
  clinician asks diary: write the words at the appointment
  clinician asks diary: mark the appointment kept
    ends: kept, no note
    when no note:
      stops
  clinician tells patient: what I found

scenario Sam Reyes becomes a patient and is seen
  of: See a clinician
  from: an ordinary Monday
  today: 2026-05-12
  the clinician: RS
  the name: Sam Reyes
  the date of birth: 1999-03-14
  the phone: 555 0177
  the day: 2026-05-12
  the words: "Sore throat, rest and fluids"
  expect:
    ends: done
    patients where name = "Sam Reyes": P-4
    {appointment}.patient.name: Sam Reyes
    {appointment}.patient.phone: 555 0177
    {appointment}.state: kept
    {appointment}.reference: A-4
    {appointment}.notes is not empty: yes
    count(appointments): 4
    still to come: A-2, A-3

scenario Dr Osei is full on the day asked for
  of: See a clinician
  from: Dr Osei has a full Monday
  today: 2026-05-08
  the clinician: KO
  the name: Sam Reyes
  the date of birth: 1999-03-14
  the phone: 555 0177
  the day: 2026-05-11
  the words: "never written"
  expect:
    ends: stopped, clinician full
    patients where name = "Sam Reyes": P-4
    count(appointments): 4
    count(appointments where patient = P-4): 0
```

### clinic.data

```
data Clinic records
domain: clinic
about: The records a small clinic keeps of patients, clinicians and appointments.

a patient has:
  record of: patient
  patient number: text, numbered from P-1
  name: text
  born: date
  phone: text, if any
  appointments: every appointment whose patient is this patient
  identified by: patient number

a clinician has:
  record of: clinician
  initials: text
  name: text
  identified by: initials

a note has:
  about: Something a clinician wrote down at an appointment.
  written on: date
  words: text

an appointment has:
  record of: appointment
  reference: text, numbered from A-1
  patient: a patient
  clinician: a clinician
  day: date
  state: one of booked, kept, missed, cancelled
  notes: a list of notes
  identified by: reference

repositories:
  patient list: keeps patients
  staff list: keeps clinicians
  diary: keeps appointments

questions:
  still to come: appointments where state is booked
  with Dr Osei: appointments where clinician is KO

examples: an ordinary Monday
  patients:
    | patient number | name        | born       | phone    |
    | P-1            | Ana Lima    | 1984-02-11 | 555 0101 |
    | P-2            | Tom Okafor  | 1990-07-30 |          |
    | P-3            | Mei Chen    | 1975-11-02 | 555 0103 |
  clinicians:
    | initials | name          |
    | KO       | Kwame Osei    |
    | RS       | Ruth Silva    |
  appointments:
    an appointment:
      reference: A-1
      patient: P-1
      clinician: KO
      day: 2026-05-04
      state: kept
      notes:
        | written on | words                 |
        | 2026-05-04 | Blood pressure normal |
    an appointment:
      reference: A-2
      patient: P-2
      clinician: KO
      day: 2026-05-11
      state: booked
      notes:
    an appointment:
      reference: A-3
      patient: P-3
      clinician: RS
      day: 2026-05-11
      state: booked
      notes:
  expect:
    still to come: A-2, A-3
    with Dr Osei: A-1, A-2

examples: Dr Osei has a full Monday
  from: an ordinary Monday
  add an appointment:
    patient: P-1
    clinician: KO
    day: 2026-05-11
    state: booked
    notes:
  expect:
    still to come: A-2, A-3, A-4
```

Changes to the data model: `numbered from P-1` on `patient number`,
`numbered from A-1` on `reference`, and a second example set "Dr Osei has a
full Monday" (begins as the first, adds one appointment with no reference, which
the model numbered A-4) so that the refusal scenario has something to be refused by.

Final result of `./vivace check clinic.system`:

```
Clinic (a system): 3 users, 3 components, 0 external systems, 1 activity

Still open (1)
  - The component "staff list" takes part in no activity. [line 24]

Sound so far: 1 thing is still open.
Scenarios: 2 run, 2 as expected.
```

(exit 0). "staff list" is left open on purpose: none of the five operations
asked for belongs to it, and a step in free words added only to silence the
line would say nothing.

## 2. Runs of check, and each problem met

`check clinic.system`: 1 baseline run on the given file, then 5 runs on my
version; the 5th was clean (a 6th confirmed it at the end). `check clinic.data`:
2 runs (given, edited), both clean first time. Besides these: one `check` on each
of the six mistake copies, and four on throwaway probes.

Run 1 (first full draft). Four problems, all the same kind:

```
  - "the date of birth" is not something "See a clinician" concerns at its start (it concerns the clinician), nor a plain value one of its steps gives an operation. [line 85]
  - "the phone" is not something "See a clinician" concerns at its start (it concerns the clinician), nor a plain value one of its steps gives an operation. [line 86]
```

(and the same two for the second scenario, lines 106 and 107).
NOT enough, and misleading. The real cause was in the component, not the
scenario: I had two sentences, `register {name: text} born {born: date}` and
`register {name: text} born {born: date} with phone {phone: text}`, and the step
`register the name born the date of birth with phone the phone` was silently
matched to the SHORTER one, the slot `{born}` swallowing the whole of "the date
of birth with phone the phone". The message points at the scenario lines and
says nothing about which sentence was taken. I only found it with
`./vivace show clinic.system "patient list"`, which listed the long sentence as
"used: in no step yet". Fix: I swapped the two sentences so the longer is written
first. So matching depends on the order the sentences are written in; the
reference only says "Sentences of one participant are best begun differently" and
that ambiguity is settled by "the one whose slots all hold things the activity
concerns", which does not cover plain values.

Run 2:

```
  - I can't read "count({appointment}.notes)". `count(...)` and `exists(...)` take records: `count(loans)`, `exists(loans where member = {member})`. [line 96]
```

Enough to see it is not allowed; it does not say what to write instead (there is
nothing). The task asks for "the number of notes", and it cannot be said.

Run 3 (tried `{appointment}.notes: 1` and `{appointment}.notes is not empty: yes`):

```
  - In the scenario "Sam Reyes becomes a patient and is seen", "{appointment}.notes" was expected to be 1, and it is: .... [line 97]
```

Not enough. The value of a list held inside is printed as "..." , so I cannot
learn what to expect, and no expected answer can ever match it.

Run 4 (tried the content):

```
  - "{appointment}.notes" is a list; each a note, held inside, so it has no field of its own (`.words`). [line 97]
  - In the scenario "Sam Reyes becomes a patient and is seen", "{appointment}.notes includes "Sore throat, rest and fluids"" was expected to be yes, and it is: no. [line 98]
```

The first is clear (though the grammar "is a list; each a note, held inside, so
it has no field" is hard to parse). The second is accepted and silently answers
"no": `includes` of a list of records with a text was not refused by the type
check, though it can never be true.

Run 5: removed those lines, kept `{appointment}.notes is not empty: yes`. Clean.
So of the notes I could only say "there is at least one"; neither their number
nor their words.

## 3. Task 7: the six mistakes

Each was made alone in a copy of the final clinic.system. "Before anything ran"
= reported by reading the body/condition against the data model, not by a scenario.

1. A date field compared with a word (mistake1.system, line 32: `day = soon`):

```
Problems (4)
  - "day" is a date, written YYYY-MM-DD, and "soon" is not one. [line 32]
  - In the scenario "Dr Osei is full on the day asked for", the activity was expected to end "stopped, clinician full", and it ended: done. [line 111]
  - In the scenario "Dr Osei is full on the day asked for", "count(appointments)" was expected to be 4, and it is: 5. [line 113]
  - In the scenario "Dr Osei is full on the day asked for", "count(appointments where patient = P-4)" was expected to be 0, and it is: 1. [line 114]
```

Found before anything ran (first line). But the scenarios were run all the same,
with the unreadable condition taken as false, giving three follow-on problems that
are only noise. Scenarios should not be run on an operation that failed the check
(or the follow-ons should be marked as such).

2. A list asked whether it is missing (mistake2.system, line 42):

```
  - "{appointment}.notes" is a list; each a note, held inside, which is never missing: with nothing in it, it is empty. Write `{appointment}.notes is empty`. [line 42]
```

Found before anything ran; the best message of the six (says what to write).
Both scenarios still ran "as expected" (2 of 2), so the bad condition was again
quietly taken as something.

3. A number set where the field is a date (mistake3.system, line 39: `written on = 12`):

```
Problems (1)
  - "written on" is a date, written YYYY-MM-DD, and "12" is not one. [line 39]
...
Not sound: 1 problem to fix.
Scenarios: 2 run, 1 as expected.
```

Found before anything ran. Inconsistent, though: the summary says one scenario did
not go as expected, yet no problem is listed for it (in mistake 5 the scenario's
refusal IS listed). `show` on the scenario has it: `8. ... !! \`write {words: text} at {appointment}\` was refused. "written on" is a date, written YYYY-MM-DD, and "12" is not one.` and "Ended: not run to its end".

4. A field the record does not have (mistake4.system, line 48: `{appointment}.status`):

```
  - An appointment has no field "status". Did you mean "state"? Its fields: reference, patient, clinician, day, state, notes. [line 48]
```

Found before anything ran. Clear and helpful.

5. A body that forgets a field that is never missing (mistake5.system, line 35, `state` left out of `add appointment`):

```
Problems (2)
  - `add appointment` does not set "state", which is never missing. [line 35]
  - In the scenario "Sam Reyes becomes a patient and is seen", step 3: `book {patient} with {clinician} on {day: date}` was refused. The appointment A-4 has no "state", which is never missing. [line 61]
```

Found before anything ran (first line), and again when run (second).

6. A scenario that leaves out a value a step needs (mistake6.system, `the day:` removed from the first scenario):

```
  - In the scenario "Sam Reyes becomes a patient and is seen", step 3: the scenario does not say what "the day" is. Add `the day: VALUE`. [line 61]
```

NOT found before anything ran: it is found at step 3, after step 2 had already
been run (`show` says "added the patient P-4" and "Ended: not run to its end").
The line number is the step's (61), not the scenario's. It could have been found
without running: the plain values a scenario must give are known from the steps.

## 4. The last question, from show

Command: `./vivace show clinic.system "Sam Reyes becomes a patient and is seen"`

```
Sam Reyes becomes a patient and is seen (a scenario of "See a clinician", from "an ordinary Monday")

What happened
  1. patient tells receptionist: I would like an appointment  (words: nothing is run)
  2. receptionist asks patient list: register the name born the date of birth with phone the phone
       added the patient P-4
  3. receptionist asks diary: book the patient with the clinician on the day  -> booked
       added the appointment A-4
  6. receptionist tells patient: the day of your appointment  (words: nothing is run)
  7. patient tells receptionist: I have arrived  (words: nothing is run)
  8. clinician asks diary: write the words at the appointment
       added a note to "notes" of the appointment A-4
  9. clinician asks diary: mark the appointment kept  -> kept
       changed the appointment A-4: state = kept
  10. clinician tells patient: what I found  (words: nothing is run)

Ended: done

Afterwards
  ends: done
  patients where name = "Sam Reyes": P-4
  {appointment}.patient.name: Sam Reyes
  {appointment}.patient.phone: 555 0177
  {appointment}.state: kept
  {appointment}.reference: A-4
  {appointment}.notes is not empty: yes
  count(appointments): 4
  still to come: A-2, A-3
```

Answer: step 2 added the patient P-4; step 3 added the appointment A-4; step 8
added a note to the notes of A-4; step 9 changed A-4 (state = kept). The new
appointment was given the reference A-4. (show does not print the values of an
added record or of the added note, so what was written in them cannot be read
from it; only the change at step 9 shows its value.)

## 5. What was unclear, misleading, missing or wrong

Wrong or dangerous

- Sentence matching depends on the order of the sentences. With `register {name}
  born {born}` written before `register {name} born {born} with phone {phone}`,
  a step meant for the second is taken as the first and a plain slot swallows
  the rest of the line ("the date of birth with phone the phone" as one name).
  No warning; the eventual message is about the scenario. A plain-value name
  containing the fixed words of a sibling sentence should at least be suggested
  against, and `check` should say when a step's words fit two sentences.
- `the phone: missing` in a scenario is accepted and stores the TEXT "missing":
  afterwards `{appointment}.patient.phone is missing` answers "no" and
  `{appointment}.patient.phone` prints "missing". The reference lists `missing`
  as a value, so this is a trap. There is no way to leave an `if any` plain slot
  unfilled, and a slot cannot be typed `{phone: text, if any}` (the reference
  gives only text, number, date, yes or no).
- A value that is a list of records held inside prints as "..." both in `show`
  and in the "it is: ...." of a failed expectation. One cannot see it or expect it.
- `{appointment}.notes includes "words"` passes the type check and answers "no";
  it should be refused like `.notes.words` is.
- After a statically wrong condition or body, scenarios are still run (mistake 1:
  three follow-on problems; mistake 2: "2 as expected" on a condition that cannot
  be read). In mistake 3 the count says a scenario failed but no problem is
  listed for it.

Could not say

- The number of notes (`count({appointment}.notes)` refused) and their content
  (no way into a list held inside). Both are asked for by the task. The
  reference's "Not yet in the notation" lists sums across a list and changing one
  record in a list, but not counting or reading one, so I found out by trying.
- An optional telephone number in one activity. I needed two sentences; the
  activity can use only one of them. I tried `patient chooses:` with two ways,
  each registering and each with `gives: the patient` (probe.system). The tool said:
  `"the patient" is already a thing of this activity. What a step gives is new from that step on: take it out of \`concerns:\`, or give it another name. [line 65]`
  — misleading (it is not in `concerns:`), and it means two ways of a choice cannot
  give the same thing, so the activity cannot go on after the choice. The
  scenario then failed with `the scenario does not say which record "the patient" is. Add \`the patient: KEY\`.`
  So the short `register` sentence is declared but "in no step yet", and `check`
  does not list an operation no step uses as open.
- "Still to come". I wrote `state = booked`; I would rather have said "booked and
  on or after today", and could have (`day >= today`), but the data model's own
  question `still to come` cannot (questions are in words and have no `today`),
  so the two would disagree. One meaning written in two languages.
- What a refused booking leaves behind. In the second scenario the patient P-4 is
  registered and stays registered although the activity stopped. I can state it
  in `expect:` but there is no way to say an activity undoes anything.
- `already booked` and `no note` and `cancel` are never exercised: a scenario can
  only run an activity, not a single operation, so to test "cannot be kept with
  no note" I would have to write another activity. A scenario of one operation
  (like `refused:` in example sets) is missing.
- "It is refused when..." has two reasons; `ends:` needs a name for each. Fine,
  but the names are free words repeated in three places (operation `ends:`,
  `WAY when:`, step `ends:` and `when WAY:`); a typo is caught, but it is a lot
  of repetition.

Unclear in the references

- Whether a `the NAME` in a step must be the slot's name. It need not (`the date
  of birth` filled `{born: date}`), and the scenario uses the step's name. The
  reference's only example uses identical names. Positional filling by any words
  is exactly what made the wrong-sentence match invisible.
- `gives: the patient` where `patient` is also a user, and `concerns: a
  clinician` where `clinician` is also a user: accepted without remark. Whether
  "the patient" in step 3 is the user who started the activity or the record made
  in step 2 is not said anywhere; the reference describes `concerns: the ROLE`
  for a user who exists at the start, but here the person becomes a record midway.
  I could not say "the record just made is this user".
- `makes true:` on `book`: I wrote `{appointment} is booked for {patient}`
  using the record it gives. It worked, and `achieves:` was accepted with no
  "Goals not guaranteed", but nothing ties `makes true` to `does:` — I tried it in a
  probe: adding `{appointment} is kept` to the `makes true:` of `book` (whose body
  sets state = booked) is accepted with no remark.
  The domain's "is cancelled"/"is kept" and the field `state` are two statements
  of one thing with no link.
- "numbered from A-1" when records A-1..A-3 exist: the reference says "the next
  number after the highest there is", which is what happened (A-4), but "from
  A-1" reads as if it restarts. Whether a hand-written reference in an example
  may collide is not said.
- The reference says a scenario's `the THING: KEY` and `the NAME: VALUE`; text
  with a comma needed quotes in my scenario ("Sore throat, rest and fluids") by
  analogy with the value table — I quoted it without being told whether a scenario
  line follows the same rule. A probe showed it does not: the same line without
  quotes is accepted and the scenario still passes. So quoting rules differ
  between a scenario's header (free to the end of the line), a body and an
  `expect:` line, and nothing says so.
- The system reference points to `data.md`, `domain.md`, `domains/system.md`,
  `examples/systems/...`, D46, D47 — none available to the reader; "This page is
  all that is needed" is not quite true (the plain form's limits had to be found
  by trial).
- Step numbers skip (3 then 6) in the scenario show. It is explained in the
  reference, but in the output itself nothing says steps 4-5 belong to branches
  not taken.

On the three points asked

- One language for values and conditions: good where it holds. The same
  `appointments where ... and state = booked` worked in `when:`, and in `expect:`,
  and typing is strict in a useful way (mistakes 1-5). But it is not one
  language yet: the data model's questions use `is`, `is before`, `'s`, while the
  plain form uses `=`, `<`, `.`; I wrote `state is booked` habits in one file and
  `state = booked` in the other, with `is missing`/`is empty` straddling both. And
  inside the plain form, values that are lists are second-class (no count, no
  print, no reach inside). `count(RECORDS)` taking only repository records and
  not a list field is the sharpest edge.
- Plain-value slots: declaring `{day: date}` is clear. Filling is the weak part:
  a step fills by position with any `the WORDS`, the scenario then must repeat
  those words exactly, there is no check that the words chosen have anything to
  do with the slot, a missing value is only found when the step runs, and an
  optional value cannot be given or withheld. The scenario mixes `the clinician:
  RS` (a key of a record) and `the day: 2026-05-12` (a value) in one form, which
  reads well, but the unknown-name message ("is not something ... concerns at its
  start ..., nor a plain value one of its steps gives an operation") is hard to
  read: "gives an operation" clashes with `gives:` meaning the answer.
- Would words be clearer than the plain form? For `WAY when:` yes: "clinician
  full when: the clinician has 2 or more appointments booked on the day" is what
  I was translating from; `count(appointments where clinician = {clinician} and
  day = {day} and state = booked) >= 2` is exact but reads as code, and `day =
  {day}` (field = slot of the same name) is confusing to a lay reader. For
  `does:` the plain form is fine and I would not want it wordier, except `add
  note to {appointment}.notes:`, where "to the notes of the appointment" would
  read better than the dot. For `expect:` the `{appointment}.patient.name`
  path was natural enough; braces there for "the appointment" are odd when the
  step and the scenario header both say `the appointment`/`the clinician` in words.

Smaller things

- `check` on a `.system` does not say that the `.data` beside it was read or is
  sound; I ran `check clinic.data` separately to be sure.
- `show` of a scenario reports "added the patient P-4" but not the field values,
  so a wrongly filled record (e.g. phone = "missing") is not visible there.
- The "Still open" line for `staff list` cannot be closed honestly in this task;
  "report no problems" in the task and "Sound so far: 1 thing is still open" are
  compatible but it takes a reading of the reference to be sure.
