*Kept as the subject wrote it. Paths under the scratchpad are those of the trial; the final files are in `written/`. What was done about it is in docs/findings.md, F56.*

# Report: usability trial, clinic (t8)

All work was done in `/tmp/claude-0/s/357536193943/scratchpad/t8`. Only the two references, the three given files and the tool were read. Originals are in `clinic.system.orig` and `clinic.data.orig`; the log is `log.md`; task 9 copies are `mistake-a.system`, `mistake-b.system`, `mistake-d.system`, `mistake-e.system`, `mistake-f.system` and the directories `mistake-c/`, `mistake-g/`, `mistake-h/` (each with its own `.data` copy plus the domain and system); other probes are under `exp/`.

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
      register {name: text} born {born: date} [with telephone {phone: text}]
        about: A new patient; the model gives the patient number.
        gives: a patient
        ends: registered
        does:
          add patient: name = {name}, born = {born}, phone = {phone}
        adds: a patient
  staff list: keeps the clinicians
    keeps: staff list
  diary: keeps the appointments and the notes written at each
    keeps: diary
    can:
      book {patient} with {clinician} on {day: date}
        about: At most two booked appointments for a clinician on a day, and one to come for a patient with a clinician.
        gives: an appointment
        ends: booked, clinician full, already has one
        clinician full when: count(appointments where clinician = {clinician} and day = {day} and state = booked) >= 2
        already has one when: exists(appointments where patient = {patient} and clinician = {clinician} and state = booked and day >= today)
        does:
          add appointment: patient = {patient}, clinician = {clinician}, day = {day}, state = booked
        makes true: {appointment} is booked for {patient}, {appointment} is with {clinician}, {appointment} is not kept, {appointment} is not cancelled
        adds: an appointment
      note {words: text} at {appointment}
        does:
          add note to {appointment}.notes: written on = today, words = {words}
        changes: an appointment
      mark {appointment} kept
        ends: kept, no note
        no note when: {appointment}.notes is empty
        does:
          change {appointment}: state = kept
        makes true: {appointment} is kept
        changes: an appointment
      cancel {appointment}
        ends: cancelled, not booked
        not booked when: {appointment}.state != booked
        does:
          change {appointment}: state = cancelled
        makes true: {appointment} is cancelled, {appointment} is not kept
        changes: an appointment

activity See a clinician
  started by: patient
  goal: a patient is seen by a clinician and what was found is written down
  concerns: a clinician
  achieves: the appointment is kept
  patient tells receptionist: I would like an appointment
  receptionist gets from staff list: which clinicians see patients on the day
  receptionist asks patient list: register the name born the birthday
    gives: the newcomer
  receptionist asks diary: book the newcomer with the clinician on the day
    gives: the appointment
    ends: booked, clinician full, already has one
    when clinician full:
      receptionist tells patient: that clinician has no room on that day
      stops
    when already has one:
      receptionist tells patient: you already have an appointment to come with that clinician
      stops
  receptionist tells patient: the day of your appointment
  patient tells receptionist: I have arrived
  clinician asks diary: note the finding at the appointment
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
  the birthday: 1999-03-14
  the day: 2026-05-12
  the finding: Sprained wrist, rest for two weeks
  expect:
    ends: done
    {appointment}.patient.name: Sam Reyes
    {appointment}.patient.phone is missing: yes
    {appointment}.state: kept
    count({appointment}.notes): 1
    {appointment}.notes.words: Sprained wrist, rest for two weeks
    count(patients): 4
    patients where name = "Sam Reyes": P-4
    still to come: A-2, A-3

scenario Booking refused, the clinician is full
  of operation: book {patient} with {clinician} on {day: date}
  from: a full Monday
  today: 2026-05-04
  the patient: P-1
  the clinician: KO
  the day: 2026-05-11
  expect:
    ends: clinician full
    count(appointments): 4

scenario Booking refused, one already to come
  of operation: book {patient} with {clinician} on {day: date}
  from: an ordinary Monday
  today: 2026-05-04
  the patient: P-2
  the clinician: KO
  the day: 2026-05-18
  expect:
    ends: already has one
    count(appointments): 3

scenario An appointment with no note cannot be kept
  of operation: mark {appointment} kept
  from: an ordinary Monday
  today: 2026-05-11
  the appointment: A-2
  expect:
    ends: no note
    {appointment}.state: booked

scenario A kept appointment cannot be cancelled
  of operation: cancel {appointment}
  from: an ordinary Monday
  today: 2026-05-11
  the appointment: A-1
  expect:
    ends: not booked
    {appointment}.state: kept

scenario Registered with a telephone number
  of operation: register {name: text} born {born: date} [with telephone {phone: text}]
  from: an ordinary Monday
  today: 2026-05-11
  the name: Ines Duarte
  the born: 1988-09-01
  the phone: 555 0177
  expect:
    ends: registered
    patients where name = "Ines Duarte": P-4
    patients where phone = "555 0177": P-4

scenario A booked appointment is cancelled
  of operation: cancel {appointment}
  from: an ordinary Monday
  today: 2026-05-04
  the appointment: A-3
  expect:
    ends: cancelled
    {appointment}.state: cancelled
    {appointment}.patient.name: Mei Chen
    still to come: A-2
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

facts:
  {appointment} is booked for {patient}
    means: {appointment}.patient = {patient}
  {appointment} is with {clinician}
    means: {appointment}.clinician = {clinician}
  {appointment} is kept
    means: {appointment}.state = kept
  {appointment} is cancelled
    means: {appointment}.state = cancelled

questions:
  still to come: appointments where state is booked
  to come from today: appointments where state is booked and day is on or after today
  with Dr Osei: appointments where clinician is KO

examples: an ordinary Monday
  today: 2026-05-11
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
    to come from today: A-2, A-3
    with Dr Osei: A-1, A-2

examples: a full Monday
  from: an ordinary Monday
  add an appointment:
    patient: P-3
    clinician: KO
    day: 2026-05-11
    state: booked
    notes:
  expect:
    how many appointments where clinician is KO and day is 2026-05-11: 2
    to come from today: A-2, A-3, A-4
```

Choices I made that the task left open, and workarounds:

- **The user `patient` and the new patient.** The newcomer is not in the example set, so the activity cannot `concerns: the patient`. I named what `register` gives `the newcomer` and wrote `book the newcomer with the clinician on the day`. This works and is checked, but the link between the user "patient" and the record "the newcomer" is said nowhere; the notation has no way to say "the user who started this is the record this step gave".
- **"Make no longer true".** There is no such line. The only way is the denial under `makes true:` (`{appointment} is not kept`). With the meanings I gave, no operation really makes any of the four facts *stop* being true (kept and cancelled are final; "booked for" is the pointer to the patient). I wrote the denials that hold (`book` makes `not kept`, `not cancelled`; `cancel` makes `not kept`). I could not say on `cancel` that the appointment is no longer booked for its patient: a fact under `makes true:` may only use the operation's slots, and `{appointment}.patient` is refused there (with a wrong message, see part 5).
- **"Already has an appointment still to come with that clinician"** is `state = booked and day >= today`; "two appointments booked on that day" counts only `state = booked`.
- **`register` needed `ends: registered`** only so that the scenario could name its ending; without `ends:` an operation ends `done`.
- **`staff list`** can do nothing in the task; so that it is not "Still open" I added one step in free words to it.
- **The second example set** `a full Monday` exists to have a clinician with two booked on one day; its new appointment is numbered A-4 by the model.
- One scenario more than asked (`A booked appointment is cancelled`), because otherwise nothing ever runs `cancel`'s body (see 9e).

## 2. Runs of `check`, and problems met

On the real files: **8 runs of `check`** (3 on the untouched originals: system, data, domain; 5 after editing: data, system, system, system, data). The state task 8 asks for was first reached on the **third run after editing** (the second run of `check clinic.system` on my draft; overall run 6). The last two runs confirmed it after I added one scenario. Final output:

```
$ ./vivace check clinic.system
Clinic (a system): 3 users, 3 components, 0 external systems, 1 activity

Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Checked of each goal: that what it achieves is carried to where it is held. Not checked: anything said only in words.
Scenarios: 7 run, 7 as expected.
$ ./vivace check clinic.data
Clinic records (a data model): 4 record types, 2 example sets

Sound: every type can be read, and every example fits its type. 5 things expected of the examples hold. Not checked: whether the examples are true to the world.
```

In copies: 11 `check` runs for task 9 (8 mistakes, 3 of them also checking the system beside the data copy) and about 20 for probes.

Problems met on the real files (only one, plus one open item):

1. `In the scenario "Registered with a telephone number", the activity was expected to end "registered", and it ended: done. [line 149]`
   I had given `register` no `ends:`. The message was enough to fix it, with two faults: it says "the activity" in a scenario of one operation, and nothing in the reference says that an operation with no `ends:` ends `done` (the reference says `ends:` under `expect:` "is the operation's own ending"; what that is when it has none is not said).
2. Still open, not a problem: `The component "staff list" takes part in no activity. [line 21]`. Clear.

The data model was clean on its first run after editing: numbering, `facts:`/`means:`, the `today` question, `today:` in the example set and the second example set were all accepted first time from the reference alone.

## 3. Task 9: the tool's exact messages

| | Found before anything ran? | Verdict |
|---|---|---|
| a | yes (declaration) | right, slightly strict; message good |
| b | yes | right; message good (but see variants) |
| c | yes (data check) | right; message very good |
| d | yes | right |
| e | **no**, only by a scenario that reaches the ordinary ending | right, but coverage is silent |
| f | yes; scenarios not run | right |
| g | yes (data check, and `ask`) | right |
| h | yes (data check) | right; wording slightly odd |

**a.** Added `cancel {appointment} for good` to diary (`mistake-a.system`):
```
Problems (1)
  - `cancel {appointment}` and `cancel {appointment} for good` are two things "diary" can do, and a step that is one can be read as the other: a slot of the shorter takes the rest of the longer. Reword one so that its own words differ, or make them one sentence. [line 55]

Not sound: 1 problem to fix.
Scenarios: 7 run, 7 as expected.
```
Found where declared, before running. Right in principle; slightly strict here, since the slot is a record and "the appointment for good" can never be a thing the activity concerns, so no real step is ambiguous. "Or make them one sentence" should mention the square brackets, which is the sanctioned way to do exactly this. Note the scenarios were still run and counted although the model is "not sound".

**b.** Last step changed to `clinician tells patient: the appointment are kept` (`mistake-b.system`):
```
Problems (1)
  - `the appointment are kept` can be read two ways: as free words, or as the fact `{appointment} is kept` with a word wrong. Neither is chosen. Write the fact as it is declared; or put the words in quotes to say they are only words. [line 81]
```
Found before running. Right, and the message says both ways out. Variants I tried: `the appointment was kept` to `staff list` gives the same message (good). `the appointment is keep` names the **wrong** fact: "as the fact `{appointment} is with {clinician}` with a word wrong". `the appointment is kept and well` is taken silently as free words, although the reference says "part fact and part not" is a problem (only the comma form `the appointment is kept, you may go home` is caught). The rule is too strict in one respect: a plain sentence that happens to be near a fact ("the appointment was kept", a perfectly good thing for a clinician to tell a patient) must be put in quotes.

**c.** `state: one of booked, kept, missed, cancelled, not booked` and question `never booked: appointments where state is not booked` (`mistake-c/mistake-c.data`):
```
Problems (1)
  - In the question "never booked": `is not booked` can be read two ways: "not booked" is one of the values of "state", and `not` is also a word of the language. Nothing is chosen between them. For the value write `is "not booked"`; for the other write `is not "booked"`. [line 54]

Not sound: 1 problem to fix.
```
and the system beside it:
```
The system could not be read (1 error).

  line 3: The data model Clinic records has problems, so a system that keeps it cannot be read. Run `vivace check ./mistake-c.data`.
```
Found before anything ran. Right: here the two readings give different answers. The message is the best of the eight. Declaring the value `not booked` alone is accepted without comment; a hint at the declaration would be cheap.

**d.** A second `about:` at the top (`mistake-d.system`):
```
Problems (1)
  - `about:` is written twice here (also on line 4). It is said once: neither line is taken over the other. [line 5]
```
Same message under an operation. Found before running. Right. ("neither line is taken over the other" reads awkwardly; "neither is used" would do.)

**e.** Body of `mark {appointment} kept` changed to `state = missed` (`mistake-e.system`):
```
Problems (2)
  - In the scenario "Sam Reyes becomes a patient and is seen", step 10: `mark {appointment} kept` says it makes true `the appointment is kept`, and after what it does that is not so in the records: `{appointment}.state = kept` is not so. [line 77]
  - In the scenario "Sam Reyes becomes a patient and is seen", "{appointment}.state" was expected to be kept, and it is: missed. [line 96]

Not sound: 2 problems to fix.
Scenarios: 7 run, 6 as expected.
```
**Not** found before running: only a scenario finds it. Refusing is right and the message is exact (it quotes the meaning that failed). But when I made the same mistake in `cancel` with no scenario reaching its ordinary ending, `check` said "Sound, and nothing is open ... Scenarios: 6 run, 6 as expected", exit 0. Nothing says that an operation's `makes true:` was never tried. That is the most serious gap I found.

**f.** `add patient: name = {phone}, born = {born}` (`mistake-f.system`):
```
Problems (1)
  - {phone} may be left out of a step, and "name" of a patient is never missing: its type does not say `if any`. [line 20]

Not sound: 1 problem to fix.
Scenarios: 7, not run while a condition or a body has a problem.
```
Found with nothing run. Right. Clear. (The other way to make this mistake, taking `, if any` off `phone` in the data model, is caught first by the example set: `This patient has no phone. A field that may be missing is written `TYPE, if any`. [line 60]`, and the system then cannot be read at all.)

**g.** Question `Mei's: appointments where patient's name is Chen, Mei` (`mistake-g/mistake-g.data`):
```
Problems (1)
  - In the question "Mei's": "Chen, Mei" has a comma in it. A value with a comma is written in quotes; for any of several values write `is one of A, B`. [line 54]
```
`./vivace ask clinic.data "an ordinary Monday" "appointments where patient's name is Chen, Mei"` says the same sentence without the first clause, exit 2. Found before running. Right, and it names both things I might have meant.

**h.** `{appointment} is missed` / `means: {appointment}.state = missed` (`mistake-h/mistake-h.data`):
```
Problems (1)
  - The clinic domain has no fact like "the appointment is missed". Run `vivace domain clinic` to see every fact it has. [line 49]
```
Found before running. Right: this is the limit that matters (a meaning cannot invent a fact). "no fact like" is vague, and it does not say the remedy, which is to add the fact to the domain or to the system's own `facts:`. It also rewrites my `{appointment}` as "the appointment", which is not what I wrote.

In c, g and h the system beside the faulty data model "could not be read" (exit 2) and points at the data file: right, and well said.

## 4. The `show` command and its answer

```
$ ./vivace show clinic.system "Sam Reyes becomes a patient and is seen"
Sam Reyes becomes a patient and is seen (a scenario of "See a clinician", from "an ordinary Monday")

What happened
  1. patient tells receptionist: I would like an appointment  (words: nothing is run)
  2. receptionist gets from staff list: which clinicians see patients on the day  (words: nothing is run)
  3. receptionist asks patient list: register the name born the birthday  -> registered
       added the patient P-4
  4. receptionist asks diary: book the newcomer with the clinician on the day  -> booked
       added the appointment A-4; so: the appointment is booked for the newcomer; so: the appointment is with the clinician; so: the appointment is not kept; so: the appointment is not cancelled
  7. receptionist tells patient: the day of your appointment  (words: nothing is run)
  8. patient tells receptionist: I have arrived  (words: nothing is run)
  9. clinician asks diary: note the finding at the appointment
       added a note to "notes" of the appointment A-4
  10. clinician asks diary: mark the appointment kept  -> kept
       changed the appointment A-4: state = kept; so: the appointment is kept
  11. clinician tells patient: what I found  (words: nothing is run)

Ended: done

Afterwards
  ends: done
  {appointment}.patient.name: Sam Reyes
  {appointment}.patient.phone is missing: yes
  {appointment}.state: kept
  count({appointment}.notes): 1
  {appointment}.notes.words: Sprained wrist, rest for two weeks
  count(patients): 4
  patients where name = "Sam Reyes": P-4
  still to come: A-2, A-3
```

Answer, from that output alone:

- Step 3: the patient **P-4** was added.
- Step 4: the appointment **A-4** was added. Found to be so: the appointment is booked for the newcomer; it is with the clinician; it is not kept; it is not cancelled.
- Step 9: a note was added to `notes` of the appointment A-4 (a change to A-4).
- Step 10: the appointment A-4 was changed, `state = kept`. Found to be so: the appointment is kept.
- Steps 1, 2, 7, 8, 11 are words; nothing ran. Steps 5 and 6 (the refusals) were not taken, hence the gap.
- The new appointment was given the reference **A-4**.

What the output does not say: with what values P-4 and A-4 were added (name, born, day, state) and what the note says; one learns those only from one's own `expect:` lines. Nor does it say what "the newcomer" or "the clinician" stand for (P-4, RS).

## 5. Criticism

Most serious first.

1. **A wrong body is found only if a scenario happens to reach it, and nothing says when none does.** `makes true:` against `means:` is the notation's strongest check, yet a body that contradicts it passes `check` with "Sound, and nothing is open" when no scenario ends that operation in its ordinary way (tried with `cancel`). `show FILE COMPONENT` says "used: in no step yet" but not "run in no scenario". `check` should list, as open, each operation ending and each `makes true:` that no scenario exercised.
2. **Quotes in `expect:` contradict the reference.** The reference says that in `expect:` text with a comma needs quotes. In fact `{appointment}.notes.words: "Sprained wrist, rest for two weeks"` fails: `was expected to be "Sprained wrist, rest for two weeks", and it is: Sprained wrist, rest for two weeks.` The unquoted form passes. So the answer side of an `expect:` line is raw to the end of the line, and the reference is wrong (or the tool is).
3. **A list answer is compared loosely, and nothing is said about how.** With two notes, "Blood pressure normal" and "Fine, thanks", the expectation `{appointment}.notes.words: Fine, thanks, Blood pressure normal` passes: the order of a *list* is ignored and a comma inside a value cannot be told from a comma between values. So "what the notes say" can be expected only weakly: I cannot say "exactly these two notes, in this order". This is a case of the tool choosing a reading without telling me, against its own rule.
4. **The reference contradicts itself about what exists.** Its "Not yet in the notation" list at the end of "What an operation does, and scenarios" still names "a field of each record in a list (`{job}.work done.minutes`), or a value worked out across one (a sum of minutes); a slot that may be left unfilled; a scenario of one operation alone", all of which the same section documents above and all of which work. It also says questions in a `.data` file are "not in the plain form" while `means:` in the same file is. I nearly avoided `of operation:` and `.notes.words` because of that list. Other faults: "as 'In the terms of a domain' below describes" points to a section that is above; links to `domain.md`, `data.md`, `system.md` and `examples/systems/...` point at files I was not given (the references are named `system-reference.md` and `data-reference.md`); "(D46)", "(D47)" mean nothing to a reader.
5. **There are two condition languages.** In the data model's questions: `state is booked`, `is on or after today`, `patient's name`, `is given`. In `means:`, bodies and `expect:`: `state = booked`, `>= today`, `.patient.name`, `is not missing`. Both stand in the one `.data` file a few lines apart (`facts:` and `questions:`). I had to keep a table in my head; `{appointment} is kept: yes` or `state is booked` in the plain form is refused (the message, "`is` is followed by `empty`, `missing` ... To compare two values write `=`", is good).
6. **A fact cannot be asked in `expect:`.** Having said what `{appointment} is kept` means, I wanted to expect `the appointment is kept: yes` (or its denial after a refusal). I had to repeat the meaning as `{appointment}.state: kept`, which defeats the point of giving the meaning once. Facts are checked only as `makes true:` of an ordinary ending; there is no way to say what holds after another ending (the reference admits this).
7. **Nothing says "no longer true", and a fact may only use the operation's own slots.** The task's phrase "make no longer true" has no line; `makes no longer true:` gives exit 2 with a list of allowed lines. The denial under `makes true:` does the work, but only for the slots: `cancel {appointment}` cannot say anything about the patient of that appointment. Trying `{appointment} is not booked for {appointment}.patient` gives a **wrong message**: "`makes true:` speaks of {appointment}, which is neither a slot of `cancel {appointment}` nor the record it gives" (it is a slot; what is unsupported is the dotted path).
8. **The trace shows no values.** `added the patient P-4`, `added a note to "notes" of the appointment A-4`: not the name, the day or the words. The trace of an operation scenario prints the sentence with the slot names (`register the name born the born with telephone the phone`), not the values, and prints the optional part **even when the scenario gave it no value** (I removed `the phone:` and the trace was unchanged; the only sign was a failed expectation). Leaving out `the phone:` in such a scenario is taken silently as "left out", which is convenient but is a reading chosen without telling me. (A misspelt `the fone:` is caught: `"the fone" is not something "register ..." concerns at its start, nor a plain value one of its steps gives an operation`, wording that fits an activity, not an operation.)
9. **The user and the thing of the domain.** See part 1: a new patient cannot be `concerns: the patient`, and the answer of a step cannot be named `the patient` in any way that ties it to the user. `gives: the newcomer` is unnatural.
10. **Near-fact rule: uneven.** Good for `the appointment are kept`. But the suggested fact can be wrong (`the appointment is keep` -> "`{appointment} is with {clinician}` with a word wrong"); `the appointment is kept and well` passes silently although the reference says part-fact is a problem; and an honest sentence in the past tense must be quoted. A misworded *operation* step (`mark the appointment as kept`) gives a misleading message: `"the appointment as" is not something this activity concerns`, plus a second problem from the scenario and a "Goals not guaranteed" flag, three reports for one slip, none saying "did you mean `mark {appointment} kept`".
11. **Scenarios run although the model is "Not sound"** in 9a, 9b, 9d ("Scenarios: 7 run, 7 as expected" under "Not sound: 1 problem to fix"), but not in 9f. Which problems stop the run is said only for bodies and conditions.
12. Small things. "the activity was expected to end" in a scenario of an operation. `show clinic.system diary` lists "an appointment is not kept" twice under Holds. The `note` step shows no `-> ending` while others do. In an operation scenario the slot's name gives `the born: 1988-09-01`, which reads badly; the natural slot name for a sentence ("born {born: date}") and for a scenario line ("the date of birth") pull apart. `{day: date}` beside a field `day` and the word `today` worked, but I was unsure it would. Numbering: nothing in the trace or in `show` says that A-4 was *given* by the model rather than written; in the data example set `show` says only "added an appointment A-4".

### The four things asked about

- **The optional part in square brackets.** Good: one sentence, the step reads naturally either way (`register the name born the birthday` / `... with telephone the phone`), and the static check that a left-out slot may only go to an `if any` field (9f) is exactly right and well worded. Limits: only one such part to a sentence; only at a place where its words are distinctive; in an operation scenario "left out" is said by omitting a line or by `the phone: missing`, silently, and the trace then misreports the step. The message of 9a should point to it.
- **Saying what a fact means in the records.** The best idea here: four short lines, accepted first time, and the trace's `so: the appointment is kept` is convincing. But: it forces a decision the domain does not make (is a cancelled appointment still "booked for" its patient? I said yes, the pointer) with no place to note that it is my decision; the meaning is usable only through `makes true:` and not in `expect:`, in questions, or in `when:` conditions (I wrote `{appointment}.state != booked` where "is not kept and is not cancelled" might have been said in facts); `missed` is a state with no fact, and 9h rightly refuses a meaning for it but does not say where the fact should go; and coverage is silent (point 1).
- **A scenario of one operation.** Easy and worth having: five of my seven scenarios are these and all worked first time bar the `ends:` name. Faults: the sentence must be repeated exactly with its slot notation (`of operation: register {name: text} born {born: date} [with telephone {phone: text}]`), which is long and breaks whenever the sentence is reworded; the slots are named by their internal names; after a refusal I can only expect that the records are unchanged by listing things myself (no "nothing changed"); and the reference lists it as not existing.
- **Nothing is chosen between two readings.** As a rule I think it is right, and 9c shows it at its best: two readings that give different answers, both spelled out with the fix for each. It is too strict where one "reading" is not a real one (9a with a record slot; a past-tense sentence near a fact), and it is not kept by the tool itself in at least three places: list answers in `expect:` (point 3), a part-fact joined by "and" (point 10), and a left-out optional slot in an operation scenario (point 8). A rule stated this absolutely makes those silent choices more surprising, not less.
