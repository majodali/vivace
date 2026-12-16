*Kept as the subject wrote it. Paths under the scratchpad are those of the trial; the final files are in `written/`. What was done about it is in docs/findings.md, F58.*

# Trial report: extending the bicycle repair model

Working directory: /tmp/claude-0/s/357536193943/scratchpad/t10. Full command log: `log.txt` there
(every run made through `c.sh`, a wrapper that appends command, output and exit code).
Originals kept as `repairs.system.orig`, `repairs.data.orig`.

## 1. The final files

### repairs.system

```
# A repair shop, to show operations that take plain values, a record
# numbered by the model, and adding to a list held inside a record.
# The bodies and the conditions are in the plain form.

system Repair shop
domain: bicycle repair
data: Shop records
about: A customer brings a bicycle in, the workshop repairs it, and the customer collects it.

users:
  customer: someone who owns a bicycle and wants it repaired
  mechanic: does the work of a repair job
  counter staff: books bicycles in and hands them back

components:
  customer book: keeps the customers and their bicycles
    keeps: customer book
    can:
      is {phone: text} known
        ends: not known, known
        known when: exists(customers where phone = {phone})
        reads: customers
      register {name: text} with {phone: text} [and email {email: text}]
        gives: a customer
        does:
          add customer: name = {name}, phone = {phone}, email = {email}
        adds: a customer
      enter {customer}'s bicycle {frame number: text}, make {make: text}, kind {kind: text}
        gives: a bicycle
        does:
          add bicycle: frame number = {frame number}, owner = {customer}, make = {make}, kind = {kind}
        makes true: {bicycle} belongs to {customer}
        adds: a bicycle
  job sheet: keeps the repair jobs and the work done in each
    keeps: job sheet
    can:
      book a job for {bicycle}
        gives: a repair job
        ends: booked, already in the workshop
        already in the workshop when: exists(repair jobs where bicycle = {bicycle} and (status = waiting or status = in progress))
        does:
          add repair job: bicycle = {bicycle}, booked in = today, status = waiting
        makes true: {repair job} is for {bicycle}
        adds: a repair job
      start {repair job}
        ends: started, already started
        already started when: {repair job}.status != waiting
        does:
          change {repair job}: status = in progress
        changes: a repair job
      log {minutes: number} minutes of {work: text} on {repair job}
        does:
          add piece of work to {repair job}.work done: description = {work}, minutes = {minutes}
        changes: a repair job
      finish {repair job}
        ends: finished, nothing done, already finished
        already finished when: {repair job} is finished
        nothing done when: {repair job}.work done is empty
        does:
          change {repair job}: status = done, finished = today
        makes true: {repair job} is finished
        changes: a repair job
      hand back {repair job}
        about: Only a job that is finished and not yet collected can be handed back.
        ends: handed back, not finished, already collected
        not finished when: {repair job} is not finished
        already collected when: {repair job} is collected
        does:
          change {repair job}: status = collected
        makes true: {repair job} is collected
        changes: a repair job

activity Bring a first bicycle in
  started by: customer
  goal: a customer the shop has not seen before has a bicycle repaired
  achieves: the bicycle belongs to the customer, the repair job is for the bicycle, the repair job is finished
  customer tells counter staff: my bicycle needs repairing
  counter staff asks customer book: is the phone known
    ends: not known, known
    when known:
      counter staff tells customer: welcome back
      stops
  counter staff sets in customer book: register the name with the phone
    gives: the customer
  counter staff sets in customer book: enter the customer's bicycle the frame number, make the make, kind the kind
    gives: the bicycle
  counter staff sets in job sheet: book a job for the bicycle
    gives: the repair job
    ends: booked, already in the workshop
    when already in the workshop:
      stops
  mechanic updates job sheet: start the repair job
    ends: started, already started
    when already started:
      stops
  mechanic updates job sheet: log 30 minutes of the work on the repair job
  mechanic updates job sheet: log 15 minutes of "Oil the chain, then test" on the repair job
  mechanic updates job sheet: finish the repair job
    ends: finished, nothing done, already finished
    when nothing done:
      stops
    when already finished:
      stops
  mechanic tells counter staff: the job is finished

activity Collect a bicycle
  started by: customer
  goal: the customer has taken away a bicycle whose repair job is finished, and the job is marked collected
  concerns: the customer, a bicycle, a repair job
  needs: the bicycle belongs to the customer, the repair job is for the bicycle, the repair job is finished, the repair job is not collected
  achieves: the repair job is collected
  customer tells counter staff: I have come for my bicycle
  counter staff updates job sheet: hand back the repair job
    ends: handed back, not finished, already collected
    when not finished:
      counter staff tells customer: your bicycle is not ready yet
      stops
    when already collected:
      counter staff tells customer: that bicycle has been collected already
      stops
  counter staff tells customer: here is your bicycle

# Kit Wu has never been to the shop: nothing of Kit is in the example
# set, so the scenario gives plain values and the steps make the records.

scenario Kit brings a first bicycle in
  of: Bring a first bicycle in
  from: a week in March
  today: 2026-03-09
  the name: Kit Wu
  the phone: 555 0199
  the frame number: KW70001
  the make: Brompton
  the kind: city
  the work: Fit a new chain
  expect:
    ends: done
    customers where name = "Kit Wu": 555 0199
    {repair job}.job number: J-6
    {repair job}.status: done
    {repair job}.bicycle.owner.name: Kit Wu
    count(repair jobs where finished = today): 1
    not yet finished: J-2, J-4
    {repair job}.work done.description: Fit a new chain, "Oil the chain, then test"
    {repair job}.work done.minutes: 30, 15
    sum({repair job}.work done.minutes): 45
    count({repair job}.work done where minutes >= 30): 1
    the bicycle belongs to the customer: yes
    the repair job is finished and not the repair job is collected: yes

scenario Ana is known already
  of: Bring a first bicycle in
  from: a week in March
  today: 2026-03-09
  the name: Ana Lima
  the phone: 555 0101
  the frame number: KW70001
  the make: Brompton
  the kind: city
  the work: Fit a new chain
  expect:
    ends: stopped, known
    count(customers): 4

scenario A customer with an email
  of operation: register {name: text} with {phone: text} [and email {email: text}]
  from: a week in March
  the name: Bo Li
  the phone: 555 0142
  the email: bo@example.org
  expect:
    customers where name = "Bo Li": 555 0142
    count(customers where email = "bo@example.org"): 1

scenario A customer without one
  of operation: register {name: text} with {phone: text} [and email {email: text}]
  from: a week in March
  the name: Bo Li
  the phone: 555 0142
  expect:
    count(customers where email is missing and name = "Bo Li"): 1


scenario Ana collects her Trek
  of: Collect a bicycle
  from: a week in March
  today: 2026-03-09
  the customer: 555 0101
  the bicycle: WTU123
  the repair job: J-5
  expect:
    ends: done
    {repair job}.status: collected
    the repair job is collected: yes
    the repair job is finished: yes

# A scenario of "Collect a bicycle" that begins with a job that is not
# finished cannot be kept here: the unmet `needs:` is a problem whatever
# is expected. It is in collect-unfinished.system. The ending itself is
# reached by "A job handed back too early" below.

scenario A bicycle already in the workshop
  of operation: book a job for {bicycle}
  from: a week in March
  today: 2026-03-09
  the bicycle: RM55501
  expect:
    ends: already in the workshop
    count(repair jobs): 5

scenario A job already started
  of operation: start {repair job}
  from: a week in March
  the repair job: J-2
  expect:
    ends: already started
    {repair job}.status: in progress

scenario Nothing done on a job
  of operation: finish {repair job}
  from: a week in March
  today: 2026-03-09
  the repair job: J-4
  expect:
    ends: nothing done
    the repair job is finished: no

scenario A job finished twice
  of operation: finish {repair job}
  from: a week in March
  today: 2026-03-09
  the repair job: J-1
  expect:
    ends: already finished
    {repair job}.finished: 2026-03-04

scenario A job collected twice
  of operation: hand back {repair job}
  from: a week in March
  the repair job: J-3
  expect:
    ends: already collected

scenario A job handed back too early
  of operation: hand back {repair job}
  from: a week in March
  the repair job: J-2
  expect:
    ends: not finished
    {repair job}.status: in progress
```

### repairs.data

```
# What a bicycle repair shop keeps. A repair job is numbered by the
# model: `numbered from J-1`.

data Shop records
domain: bicycle repair
about: The records a bicycle repair shop keeps of customers, their bicycles, repair jobs and parts.

a customer has:
  record of: customer
  about: Someone who brings bicycles in for repair.
  name: text
  phone: text
  email: text, if any
  identified by: phone

a bicycle has:
  record of: bicycle
  about: One bicycle belonging to a customer.
  owner: a customer
  frame number: text
  make: text
  kind: one of road, mountain, city, cargo
  identified by: frame number

a part has:
  record of: part
  about: A part the shop stocks and fits. Its price changes over time.
  part number: text
  name: text
  price: number
  identified by: part number

a piece of work (pieces of work) has:
  about: One thing done to a bicycle during a repair job.
  description: text
  minutes: number
  parts used: a list of immutable private copies of parts

a repair job has:
  record of: repair job
  about: One visit of a bicycle to the workshop.
  job number: text, numbered from J-1
  bicycle: a bicycle
  booked in: date, immutable
  finished: date, if any
  status: one of waiting, in progress, done, collected
  work done: a list of pieces of work
  identified by: job number

repositories:
  customer book: keeps customers, bicycles
  job sheet: keeps repair jobs
  stockroom: keeps parts

# What facts of the domain mean in these records.
facts:
  {bicycle} belongs to {customer}
    means: {bicycle}.owner = {customer}
  {repair job} is for {bicycle}
    means: {repair job}.bicycle = {bicycle}
  {repair job} is finished
    means: {repair job}.finished is not missing
  {repair job} is collected
    means: {repair job}.status = collected

questions:
  not yet finished: repair jobs where status is waiting or status is in progress
  early and done: repair jobs where booked in is before 2026-03-05 and (status is done or status is collected)
  cargo without email: bicycles where kind is cargo and owner's email is missing
  dear parts: how many parts where price is more than 10
  on a Trek: repair jobs where bicycle's make is Trek
  finished today: repair jobs where finished = today
  finished today in words: repair jobs where finished is today
  number waiting: count(repair jobs where status = waiting)

examples: a week in March
  today: 2026-03-07
  customers:
    | name       | phone    | email            |
    | Ana Lima   | 555 0101 | ana@example.org  |
    | Tom Okafor | 555 0102 |                  |
    | Mei Chen   | 555 0103 |                  |
    | Sam Reid   | 555 0104 | sam@example.org  |
  bicycles:
    | frame number | owner    | make    | kind     |
    | WTU123       | 555 0101 | Trek    | road     |
    | GX99817      | 555 0101 | Gazelle | city     |
    | RM55501      | 555 0102 | Urban Arrow | cargo |
    | BF31007      | 555 0103 | Bakfiets | cargo    |
    | TK44410      | 555 0103 | Trek    | mountain |
    | BB70022      | 555 0101 | Babboe  | cargo    |
  parts:
    | part number | name        | price |
    | P-001       | Brake pad   | 12.50 |
    | P-002       | Chain       | 24    |
    | P-003       | Inner tube  | 6     |
    | P-004       | Bell        | 8     |
    | P-005       | Tyre        | 31    |
  repair jobs:
    a repair job:
      job number: J-1
      bicycle: WTU123
      booked in: 2026-03-02
      finished: 2026-03-04
      status: done
      work done:
        a piece of work:
          description: Replace chain
          minutes: 30
          parts used:
            a part:
              part number: P-002
              name: Chain
              price: 22
        a piece of work:
          description: Fix front puncture
          minutes: 15
          parts used:
            a part:
              part number: P-003
              name: Inner tube
              price: 6
    a repair job:
      job number: J-2
      bicycle: RM55501
      booked in: 2026-03-05
      status: in progress
      work done:
        a piece of work:
          description: Replace rear brake pads
          minutes: 20
          parts used:
            a part:
              part number: P-001
              name: Brake pad
              price: 12.50
            a part:
              part number: P-001
              name: Brake pad
              price: 12.50
        a piece of work:
          description: True the rear wheel
          minutes: 25
          parts used:

    a repair job:
      job number: J-3
      bicycle: TK44410
      booked in: 2026-03-03
      finished: 2026-03-06
      status: collected
      work done:
        a piece of work:
          description: Fit new rear tyre
          minutes: 20
          parts used:
            | part number | name | price |
            | P-005       | Tyre | 29    |
    a repair job:
      job number: J-4
      bicycle: GX99817
      booked in: 2026-03-06
      status: waiting
      work done:
    a repair job:
      job number: J-5
      bicycle: WTU123
      booked in: 2026-03-06
      finished: 2026-03-07
      status: done
      work done:
        a piece of work:
          description: Adjust gears
          minutes: 10
          parts used:
  expect:
    not yet finished: J-2, J-4
    early and done: J-1, J-3
    cargo without email: RM55501, BF31007
    dear parts: 3
    on a Trek: J-1, J-3, J-5
    finished today: J-5
    finished today in words: J-5
    number waiting: 1

examples: the week after
  from: a week in March
  change the repair job J-2:
    finished: 2026-03-09
    status: done
  change the part P-001:
    price: 14
  add a customer:
    name: Ravi Patel
    phone: 555 0105
    email: ravi@example.org
  add a bicycle:
    frame number: SP20031
    owner: 555 0105
    make: Specialized
    kind: road
  add a repair job:
    bicycle: SP20031
    booked in: 2026-03-10
    status: waiting
    work done:
  remove the customer 555 0104
  expect:
    not yet finished: J-4, J-6
    dear parts: 3

examples: things a repository refuses
  from: a week in March
  refused:
    change the repair job J-1:
      booked in: 2026-03-01
    remove the customer 555 0102
    change the part P-003:
      part number: P-300
```

### Task 1: what the last lines of the first check said

```
Still open (1)
  - No component keeps the repository "stockroom" of Shop records yet (`keeps: stockroom` beneath a component). [line 1]
Sound so far: 1 thing is still open.
Scenarios: 4 run, 4 as expected.
Endings no scenario reached: "already in the workshop" of `book a job for {bicycle}`; "already started" of `start {repair job}`; "nothing done" of `finish {repair job}`.
Made true with no meaning in the data model, so not checked: `{repair job} is for {bicycle}` of `book a job for {bicycle}`; `{repair job} is finished` of `finish {repair job}`.
```

- "Sound so far": nothing contradictory; one place the notation has is unfilled (stockroom). Clear from the system reference ("Unfinished is allowed").
- "Scenarios: 4 run, 4 as expected": every `expect:` line held. Clear.
- "Endings no scenario reached": three non-ordinary endings of operations were never produced by any run, so their `WAY when:` conditions are untested. Clear from the reference ("After the count of scenarios..."), which also points at `of operation:` as the remedy.
- "Made true with no meaning...": two `makes true:` facts have no `means:` in the data model, so nothing compared them with the records. Clear from both references.
- Not tellable from the references: "[line 1]" on the stockroom point (line 1 of the system file is a comment; the system line is 5, `data:` is 7); and that the "untested" lines count only operation endings, not the `when` blocks of an activity's steps (see part 5).

### What was done for each task, and what could not be said

- Task 2. Meanings given to `is for`, `is finished`, `is collected`. **`{part} is in stock` cannot be given a true meaning**: a part record has no quantity, and the stockroom was to be left alone. (I first tried a vacuous one, `exists(parts where part number = {part}.part number)`; the tool took it without remark, and I removed it.) I chose "finished" = `finished is not missing` rather than `status = done`, so that a collected job stays finished; nothing in the tool or the domain helps make or check that choice against the `status` field, and the two can disagree in an example set unnoticed. Three `of operation:` scenarios reach the three endings.
- Task 3. **No `WAY when:` of the given file says what a fact says**, so nothing could be rewritten as asked. `already in the workshop when: exists(repair jobs where bicycle = {bicycle} and (status = waiting or status = in progress))` is "some repair job is for the bicycle and is not finished", but a fact can only be said of a slot, not of the record at hand inside `where`; my attempt was refused (part 2). `already started` and `nothing done` and `known` correspond to no fact. What I did instead: wrote three new conditions by facts: `already finished when: {repair job} is finished` (a new ending of `finish`), and on the new `hand back`, `not finished when: {repair job} is not finished`, `already collected when: {repair job} is collected`.
- Task 4. `achieves:` is now three facts and the trace shows `achieved, and so:` for each (part 4). **`needs:` could not be stated at all.** Everything this activity is about (customer, bicycle, job) is made by its steps, and `needs:` may not speak of what a step gives; what it really needs ("no customer has this phone") is about a plain value and there is no fact for it. Both attempts were refused (part 2).
- Task 5. Activity "Collect a bicycle" with operation `hand back {repair job}`. Scenario "Ana collects her Trek" runs to its end. **The scenario that begins with an unfinished job cannot live in the final file**: an unmet `needs:` is a problem whatever the scenario expects, so tasks 5 and 8 conflict. It is in `collect-unfinished.system`; the tool says of it:

```
Problems (1)
  - In the scenario "Ana comes too early for her Gazelle", "Collect a bicycle" needs `the repair job is finished`, and in the records it begins with that is not so. [line 197]
Not sound: 1 problem to fix.
Scenarios: 12 run, 11 as expected.
```

and `show collect-unfinished.system "Ana comes too early for her Gazelle"` (exit code 0, although it lists a problem):

```
Ana comes too early for her Gazelle (a scenario of "Collect a bicycle", from "a week in March")

What happened
    needed, and so: the bicycle belongs to the customer
    needed, and so: the repair job is for the bicycle
    needed, and NOT so: the repair job is finished
    needed, and so: the repair job is not collected
  1. customer tells counter staff: I have come for my bicycle  (words: nothing is run)
  2. counter staff updates job sheet: hand back the repair job  -> not finished
  3. counter staff tells customer: your bicycle is not ready yet  (words: nothing is run)

Ended: stopped, not finished

Afterwards
  ends: stopped, not finished
  {repair job}.status: waiting

Problems
  - In the scenario "Ana comes too early for her Gazelle", "Collect a bicycle" needs `the repair job is finished`, and in the records it begins with that is not so. [line 197]
```

  The run went on past the unmet need and ended exactly as expected (`stopped, not finished`), yet counts as failed. The ending is covered in the final file by the operation scenario "A job handed back too early".
- Task 6. Three questions; `today: 2026-03-07` added to "a week in March" so they have a day; answers expected there (J-5, J-5, 1).
- Task 7. Second step `log 15 minutes of "Oil the chain, then test" on the repair job`; descriptions, minutes (`30, 15`) and sum (45) expected.

## 2. Runs of `check`, and each problem met

To reach task 8: **10 runs of `check` on the two files** (6 on `repairs.system`, 4 on `repairs.data`), of which the first of each was before any edit. So 5 system and 3 data runs after starting to edit; three system runs reported problems. Afterwards 17 more check runs on copies (task 9 and probes).

1. Data, run 2: clean at once. Surprise: the vacuous meaning for `{part} is in stock` was accepted silently.
2. System, run 3 (first with my edits), two problems:
   - `"the bicycle" is not something this activity concerns. Name each thing in `concerns:`, as `a bicycle`, and then write `the bicycle`. [line 76]` — for `needs: the bicycle does not belong to the customer` where the bicycle is given by a later step. **Not enough, and misleading**: the advice (add to `concerns:`) leads straight to the next error. The reference does say `needs:` may not speak of what a step gives; the message should.
   - `I can't read "exists(repair jobs where {repair job} is for {bicycle} and {repair job} is not finished)". `is` is followed by `empty`, `missing`, `not empty` or `not missing`. To compare two values write `=` or `!=`. A fact of the domain can stand here by its words once the data model says what it means (`facts:` there). [line 40]` — **misleading**: both facts do have meanings. The real reason (a fact cannot be said of the record at hand inside `where`, `{repair job}` is not a slot of this operation) is not given.
   - Also a flag: `"Bring a first bicycle in" achieves "the repair job is not collected", and nothing guarantees it: no step carries it (`carries:` beneath a step).` Enough. I dropped it from `achieves:` and kept it as an `expect:` line; that a new job is not collected cannot be "achieved" unless some operation says `makes true:` a denial.
3. System, run 4 (tried `concerns: the customer, a bicycle` on the first activity):
   - `"the customer" is already a thing of this activity. What a step gives is new from that step on: take it out of `concerns:`, or give it another name.` (and the same for the bicycle). Enough, and it confirms needs cannot be said here.
   - `In the scenario "Kit brings a first bicycle in", step 5: the scenario does not say which record "the customer" is. Add `the customer: KEY`.` A consequence of the same thing; noise.
   - The needs problem of the unfinished-job scenario, quoted above. The message is exact and enough; what was not foreseeable from the references is that it cannot be expected.
   - This run also printed `Run by no scenario, so what they do is not tested: ...` and `Endings no scenario reached: "booked" ...; "started" ...; "finished" ...` for five operations, only because one scenario failed to start. Those lines vanished with the fix. Alarming for a moment, but correct.
4. System, run 5: only the needs problem left. Run 6: clean, 11 scenarios as expected, no untested line. Data runs 3 and 4: clean.

## 3. Task 9

All messages exact. Files: `mistake-a.system`, `mistake-b.system`, `mistake-c.system`, `mistake-g.system`, `mistake-g2.system`; subdirectories `mc/`, `md/`, `me/`, `mf/`, `mf2/` for data-model mistakes.

**a. Two descriptions in the wrong order**
```
In the scenario "Kit brings a first bicycle in", "{repair job}.work done.description" was expected to be "Oil the chain, then test", Fit a new chain, and it is: Fit a new chain, "Oil the chain, then test". [line 144]
```
Enough to fix. It does not say that a list is compared in its order, which is the actual cause; a reader who thinks of it as a set sees the same two values on both sides.

**b. The comma description without quotes**
```
In the scenario "Kit brings a first bicycle in", "{repair job}.work done.description" was expected to be Fit a new chain, Oil the chain, then test, and it is: Fit a new chain, "Oil the chain, then test". [line 144]
```
Enough, just: the quotes in "it is" show the fix. But it never says "you expected three values and there are two", which is what went wrong.

**c. A fact with no meaning in `expect:`**
With the only meaningless fact of the domain (`the part is in stock: yes`, `mistake-c.system`):
```
I can't read "the part is in stock". `is` is followed by `empty`, `missing`, `not empty` or `not missing`. To compare two values write `=` or `!=`. A fact of the domain can stand here by its words once the data model says what it means (`facts:` there). [line 149]
```
With the meaning of `is collected` removed from a copy of the data model (`mc/`); the data model still checks clean, the system says:
```
I can't read "{repair job} is collected". `is` is followed by ... (same text) [line 67]
I can't read "the repair job is collected". `is` is followed by ... (same text) [line 149]
Scenarios: 11, not run while a condition or a body has a problem.
```
Enough only if you read to the last sentence. The tool knows these words are a fact of the domain with no `means:`; it should say that first instead of a syntax lecture about `is`. In the first variant it also does not say that the scenario's activity concerns no part.

**d. A plain-form question naming a field the record lacks** (`red ones: repair jobs where colour = red`)
```
In the question "red ones": A repair job has no field "colour". Its fields: job number, bicycle, booked in, finished, status, work done. [line 74]
```
Enough; the best message of the set. The system beside it then says `line 7: The data model Shop records has problems, so a system that keeps it cannot be read. Run `vivace check md/repairs.data`.` (exit 2), also enough.

**e. A question beginning in words and ending in the plain form** (`repair jobs where booked in is before today and status = waiting`)
```
In the question "late and waiting": I can't read "repair jobs where booked in is before today and status = waiting". `is` is followed by `empty`, `missing`, `not empty` or `not missing`. To compare two values write `=` or `!=`. [line 74]
```
**Not enough.** It says nothing of two forms or that they were mixed, and its advice is wrong for this writer: `is before today` is a correct condition in words. The same message comes for the reverse order via `ask` (`status = waiting and booked in is before today`). One must already know the reference's sentence "a question is in one form or the other, not a mix".

**f. A meaning that is not a condition** (`means: {repair job}.status`, and `means: the customer has taken it away`)
```
"{repair job}.status" is not a condition, and a fact is so or not so. [line 64]
"the customer has taken it away" is not a condition, and a fact is so or not so. [line 64]
```
Enough for the first. For the second it gives no hint of the form expected (plain form, slots in braces).

**g. An `achieves:` the run does not bring about** (`the repair job is collected` added to "Bring a first bicycle in")
```
Problems (1)
  - In the scenario "Kit brings a first bicycle in", "Bring a first bicycle in" achieves `the repair job is collected`, and in the records at its end that is not so. [line 126]
Goals not guaranteed (1)
  - "Bring a first bicycle in" achieves "the repair job is collected", and nothing guarantees it: no step carries it (`carries:` beneath a step). [line 73]
Flagged: 1 thing said to be achieved does not follow from the model. It is valid all the same.
```
Enough. "It is valid all the same" two lines under "Not sound: 1 problem to fix" reads oddly. Second variant (`mistake-g2.system`, body of `hand back` sets `status = done`): four problems for one cause, the first being the useful one: `step 2: `hand back {repair job}` says it makes true `the repair job is collected`, and after what it does that is not so in the records: `{repair job}.status = collected` is not so. [line 113]`. Very good message; the three that follow are repeats.

## 4. The last question

Command: `./vivace show repairs.system "Kit brings a first bicycle in"`

```
Kit brings a first bicycle in (a scenario of "Bring a first bicycle in", from "a week in March")

What happened
  1. customer tells counter staff: my bicycle needs repairing  (words: nothing is run)
  2. counter staff asks customer book: is the phone known  -> not known
  4. counter staff sets in customer book: register the name with the phone
       added the customer 555 0199: name = Kit Wu, phone = 555 0199, email = missing
  5. counter staff sets in customer book: enter the customer's bicycle the frame number, make the make, kind the kind
       added the bicycle KW70001: frame number = KW70001, owner = 555 0199, make = Brompton, kind = city; so: the bicycle belongs to the customer
  6. counter staff sets in job sheet: book a job for the bicycle  -> booked
       added the repair job J-6: bicycle = KW70001, booked in = 2026-03-09, status = waiting; so: the repair job is for the bicycle
  7. mechanic updates job sheet: start the repair job  -> started
       changed the repair job J-6: status = in progress
  8. mechanic updates job sheet: log 30 minutes of the work on the repair job
       added a piece of work to "work done" of the repair job J-6: description = Fit a new chain, minutes = 30
  9. mechanic updates job sheet: log 15 minutes of "Oil the chain, then test" on the repair job
       added a piece of work to "work done" of the repair job J-6: description = Oil the chain, then test, minutes = 15
  10. mechanic updates job sheet: finish the repair job  -> finished
       changed the repair job J-6: status = done, finished = 2026-03-09; so: the repair job is finished
  11. mechanic tells counter staff: the job is finished  (words: nothing is run)
    achieved, and so: the bicycle belongs to the customer
    achieved, and so: the repair job is for the bicycle
    achieved, and so: the repair job is finished

Ended: done

Afterwards
  ends: done
  customers where name = "Kit Wu": 555 0199
  {repair job}.job number: J-6
  {repair job}.status: done
  {repair job}.bicycle.owner.name: Kit Wu
  count(repair jobs where finished = today): 1
  not yet finished: J-2, J-4
  {repair job}.work done.description: Fit a new chain, "Oil the chain, then test"
  {repair job}.work done.minutes: 30, 15
  sum({repair job}.work done.minutes): 45
  count({repair job}.work done where minutes >= 30): 1
  the bicycle belongs to the customer: yes
  the repair job is finished and not the repair job is collected: yes
```

Read from that output alone:
- Records added and what each was given: customer 555 0199 (name = Kit Wu, phone = 555 0199, email = missing); bicycle KW70001 (frame number = KW70001, owner = 555 0199, make = Brompton, kind = city); repair job J-6 (bicycle = KW70001, booked in = 2026-03-09, status = waiting); two pieces of work added to "work done" of J-6 (description = Fit a new chain, minutes = 30; description = Oil the chain, then test, minutes = 15). J-6 was then changed twice (status = in progress; status = done, finished = 2026-03-09).
- Facts found so, and when: `the bicycle belongs to the customer` after step 5; `the repair job is for the bicycle` after step 6; `the repair job is finished` after step 10.
- Needed: nothing (no `needed` line appears; the trace does not say "needs nothing", it is simply silent). Achieved, and so, at the end: the bicycle belongs to the customer; the repair job is for the bicycle; the repair job is finished.

## 5. Criticisms

Most serious first.

1. **An activity's `needs:` cannot be tested for failure.** A scenario starting where a need is not met is a problem regardless of `expect:`. There is no way to write "expect: not startable" or the like, so the defensive ending in the step (`when not finished: ... stops`) can never be reached by an activity scenario in a clean file, and the task's own item 5 cannot coexist with item 8. Worse, the run is carried on past the unmet need and its results shown as if meaningful.
2. **`needs:` is unusable for an activity that creates its own things**, which is the commonest kind ("first visit", "register", "open an account"). There is no fact about a plain value (a phone not yet known) and no way to say "there is no such record".
3. **A fact where a condition stands works only for slots, not inside `where`.** So the one condition of the given model that really restates a fact ("already in the workshop" = a job is for this bicycle and is not finished) cannot use the facts, and the meaning of "finished" is then written twice in two notations (`finished is not missing` in the data model, `status = waiting or status = in progress` in the operation) with nothing keeping them in step. This is exactly the duplication the feature exists to remove. Where it does work (`not finished when: {repair job} is not finished`) it reads very well, better than the plain form, and denial and `and`/`not` work as hoped. But `not the repair job is collected` is unnatural beside `the repair job is not collected`; I used the first in `expect:` and the second in `needs:`; nothing says they are the same.
4. **The catch-all message "I can't read ... `is` is followed by `empty`, `missing`..."** is given for four different mistakes (fact without meaning, fact inside `where`, mixed question, thing not concerned) and is wrong advice in three. The tool has the domain's facts and both grammars at hand; it should say "this is the fact X of the domain, which has no `means:`", "a question is in words or in the plain form, not both: `is before` is words, `=` is plain", and so on.
5. **Two written forms of a question in one file.** Having written both, I see no gain and some cost: `finished = today` and `finished is today` differ by one token, `show repairs.data` lists them side by side without saying which form each was read in, the mixing rule is enforced with a message that does not mention it, and there is no way to say "how many" of a named question, so the condition for "waiting" has to be repeated inside `count(...)`. The data reference still says under "Not in the notation yet" that counting is not possible, while the plain form does it. The word form also cannot say `count`, only `how many`. I would want one form, or at least for the tool to tell me which it took.
6. **Meanings are accepted unexamined.** A tautology was taken as the meaning of `in stock`. Nothing checks that two facts' meanings are compatible with each other or with a `one of` status (e.g. a job with `status: done` and no `finished` date is "not finished" under my meaning and nothing notices). `show repairs.data` lists the facts with meanings but not the domain facts still without one.
7. **How list answers are expected.** The rule (commas between, quotes around a value with a comma, lists in order, records and sets not) is workable and the mismatch messages print the right form. But: the trace itself prints `description = Oil the chain, then test, minutes = 15` with no quotes, so the tool's own output is ambiguous exactly where it asks me to be careful; a mismatch never says "order differs" or "3 values against 2"; and the same text needs quotes in a step and in `expect:` but not in a scenario's `the NAME: VALUE` line or a data example, four contexts with two rules. A reader cannot tell from `X: a, b` whether order matters without knowing whether X is a list or records found.
8. **The lines about what was left untested** are useful and made me write five scenarios I would not have. But they cover operations only: in the final file the `when already in the workshop / already started / nothing done / already finished / already collected` blocks of the two activities are run by no scenario and nothing says so, and "no line about anything untested" overstates the coverage. They also balloon when a single scenario fails for an unrelated reason. And a fact made true only on an ordinary ending means the non-ordinary endings are checked for nothing (admitted under "not yet").
9. **`achieves:` can only hold what some step `makes true:`.** "The new job is not collected" is true and checkable on the records, but is flagged "nothing guarantees it" because no operation says so. The flag and the scenario check ("achieved, and so") answer different questions and the wording does not help tell them apart.
10. Small things. `[line 1]` for the stockroom point is no use. `show` of a failing scenario exits 0. `ask` prints one answer as a table and the next as blocks. The reference says "Nothing is checked of `needs:` yet" in one section and that scenarios check it in another. The references point to `domain.md`, `data.md`, `system.md` and `examples/` that were not given. A step filling a text slot with a literal (`log 15 minutes of "..." on the repair job`) puts scenario data into the activity; the alternative `the second work` plus a scenario line works (I tried it in `probe-names.system`), but then every scenario of the activity must supply it. "Log two pieces of work" really wants a repeat, and `repeats until` runs once.

**Extending a model I did not write.** Easier than expected for reading: `show` of the activity, of a component and of a scenario's trace told me what each line was taken as, and the sentences read as prose. Harder for deciding: the given model encodes "finished" three ways (the `finished` date, `status`, the question "not yet finished") and I had to pick one as the fact's meaning without knowing the author's intent; the tool cannot tell me whether my meaning agrees with the conditions already there. Adding an ending to an existing operation (`already finished`) meant editing the step that uses it as well; I did both at once from the reference, so I did not see what the tool says when the step is left behind. The numbering `J-6` in an existing expectation depends on the example set and would break silently in meaning (not in the check) if someone added a job upstream.
