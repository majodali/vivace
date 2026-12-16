# Usability trial report: bodies of operations and scenarios (bicycle repair shop)

Files: final system is `/tmp/claude-0/s/357536193943/scratchpad/t6/shop.system` (the given one is kept as `shop.system.orig`); mistakes are `mistake-a.system` .. `mistake-d.system` in the same directory. `shop.data` was NOT changed.

Summary of what could and could not be done:

- Tasks 1, 3, 4, 5, 6: done. `./vivace check shop.system` exits 0, "Scenarios: 2 run, 2 as expected."
- Task 2: done for booking, starting, finishing, marking collected, plus `look up {customer}` (my fifth), an ending condition for `enter {bicycle} as belonging to {customer}` and a body for `cancel {repair job}` (extras). Four things had to be given up or bent, each forced by the notation (details in part 5):
  1. **The `achieves:` line had to be deleted.** Once the repair job is given by a step instead of concerned, neither `achieves:` nor `carries:` may speak of it. The activity now has no formal goal.
  2. **`the repair job is for the bicycle` is no longer said anywhere.** The `carries:` on the booking step is refused, and `makes true:` cannot name the record the operation gives.
  3. **"Nothing done" does not mean what it should.** I could find no way for a body to add a piece of work to a job's `work done` list, so `record work on ...` has no body, and `finish` ends `nothing done` when the job is not in progress, instead of when its work list is empty.
  4. **Job numbers come out as `6`, not `J-6`.** There is no way to make a new key or join text.

## 1. The final `shop.system`

```
system Repair shop
domain: bicycle repair
data: Shop records
about: A customer brings a bicycle in, the workshop repairs it, and the customer collects it.

users:
  customer: someone who owns a bicycle and wants it repaired
  mechanic: does the work of a repair job and fits the parts
  counter staff: the person at the counter, who books bicycles in and hands them back

components:
  customer book: keeps the customers and their bicycles
    keeps: customer book
    holds: customers, bicycles
    can:
      look up {customer}
        gives: a customer, if any
        ends: found, not known
        not known when: count(customers where phone is {customer}) = 0
        does:
          give {customer}
        reads: customers
      register {customer}
        gives: a customer
        adds: a customer
      enter {bicycle} as belonging to {customer}
        gives: a bicycle
        ends: registered, already registered
        already registered when: count(bicycles where frame number is {bicycle}) > 0
        adds: a bicycle
  job sheet: keeps the repair jobs and the work done in each
    keeps: job sheet
    holds: repair jobs
    can:
      book a job for {bicycle}
        gives: a repair job
        ends: booked, already in the workshop
        already in the workshop when: count(repair jobs where bicycle is {bicycle} and status is not collected and status is not done) > 0
        does:
          add repair job: job number = count(repair jobs) + 1, bicycle = {bicycle}, booked in = today, status = waiting
        adds: a repair job
      start {repair job}
        ends: started, already started
        already started when: {repair job}.status != waiting
        does:
          change repair job {repair job}: status = in progress
        changes: a repair job
      record work on {repair job} using {part}
        about: Adds a piece of work with a private copy of the part as fitted.
        changes: a repair job
      finish {repair job}
        ends: finished, nothing done
        nothing done when: {repair job}.status != in progress
        does:
          change repair job {repair job}: status = done, finished = today
        makes true: {repair job} is finished
        changes: a repair job
      mark {repair job} collected
        ends: collected, not finished
        not finished when: {repair job}.status != done
        does:
          change repair job {repair job}: status = collected
        makes true: {repair job} is collected
        changes: a repair job
      which jobs are waiting
        gives: a list of repair jobs
        reads: repair jobs
      cancel {repair job}
        does:
          remove repair job {repair job}
        removes: a repair job
  stockroom: keeps the parts the shop stocks
    keeps: stockroom
    holds: parts
    can:
      take {part}
        about: One of the part leaves the shelf.
        gives: a part
        ends: taken, out of stock
        changes: a part
      what does {part} cost
        gives: a number
        reads: parts

external systems:
  text service: sends text messages to phones
    can:
      text {customer} that {repair job} is finished
        ends: sent, not delivered

activity Get a bicycle repaired
  started by: customer
  goal: the customer has their bicycle back, repaired
  concerns: the customer, a bicycle, a part
  needs: the bicycle belongs to the customer
  customer tells counter staff: my bicycle needs repairing
  counter staff asks customer book: look up the customer
    ends: found, not known
    when not known:
      counter staff sets in customer book: register the customer
      continues
  counter staff sets in customer book: enter the bicycle as belonging to the customer
    ends: registered, already registered
    when already registered:
      continues
  counter staff sets in job sheet: book a job for the bicycle
    gives: the repair job
    ends: booked, already in the workshop
    when already in the workshop:
      counter staff tells customer: that bicycle is already here
      stops
  counter staff tells customer: your job number
  mechanic asks job sheet: which jobs are waiting
  mechanic updates job sheet: start the repair job
    ends: started, already started
    when already started:
      stops
  mechanic asks stockroom: take the part
    ends: taken, out of stock
    when out of stock:
      mechanic tells counter staff: the part is out of stock
      counter staff tells customer: the repair must wait for a part
      stops
  mechanic updates job sheet: record work on the repair job using the part
  mechanic updates job sheet: finish the repair job
    ends: finished, nothing done
    when nothing done:
      stops
  mechanic tells counter staff: the job is finished
  counter staff asks text service: text the customer that the repair job is finished
    ends: sent, not delivered
    when not delivered:
      counter staff tells customer: your bicycle is ready (by telephone)
      continues
  customer tells counter staff: I have come for my bicycle
  counter staff asks stockroom: what does the part cost
  counter staff tells customer: what there is to pay
  customer tells counter staff: the payment
  counter staff updates job sheet: mark the repair job collected
    ends: collected, not finished
    when not finished:
      counter staff tells customer: it is not ready yet
      stops
  counter staff tells customer: here is your bicycle

scenario Mei has her cargo bicycle repaired
  of: Get a bicycle repaired
  from: a week in March
  today: 2026-03-09
  the customer: 555 0103
  the bicycle: BF31007
  the part: P-002
  expect:
    ends: done
    repair jobs where bicycle is BF31007: 6
    repair jobs where status is collected: J-3, 6
    repair jobs where finished is 2026-03-09: 6
    how many repair jobs: 6
    how many customers: 4
    how many bicycles: 6

scenario Ana brings in a bicycle that is already here
  of: Get a bicycle repaired
  from: a week in March
  today: 2026-03-09
  the customer: 555 0101
  the bicycle: GX99817
  the part: P-002
  expect:
    ends: stopped, already in the workshop
    how many repair jobs: 5
    not yet finished: J-2, J-4
```

What changed against the given file:

- `concerns:` lost `a repair job`; the booking step got `gives: the repair job` (task 1).
- All three `carries:` lines were removed. Two (`finished`, `collected`) are now said by `makes true:` on the operations. The third (`the repair job is for the bicycle`) could not be kept in any form on that step (see part 2, problems 1 and 2).
- `achieves: the repair job is finished, the repair job is collected` removed (forced, see part 2, problem 2).
- `book a job for {bicycle}` got a second ending, `already in the workshop`, so that scenario 2 has a way to stop that the records decide; the step got the matching `ends:` and `when` block.
- Bodies and `WAY when:` lines as shown. `register {customer}`, the ordinary case of `enter {bicycle} ...`, `record work ...`, `take {part}`, `which jobs are waiting` and `what does {part} cost` have no body, because none could be written (part 5).
- I left the `holds:` lines alone (not asked), though they are now redundant: `vivace show shop.system "job sheet"` prints "every fact about repair jobs" twice under "Holds".

## 2. Runs of `check`, and each problem met

On `shop.system` itself: **3 runs** (the given file: sound; my first attempt: 7 problems; the final version: sound). In between, **11 more runs on throwaway copies** to find out what the notation would accept, since the reference did not say. After that, 4 runs for the mistakes of task 6 and 7 probes. About 25 in all.

First attempt, the tool's output in full:

```
Problems (7)
  - `makes true:` speaks of {repair job}, and `book a job for {bicycle}` has no such slot left. A fact here is written with the operation's own slots. [line 40]
  - "the repair job" is not something this activity concerns. Name each thing in `concerns:`, as `a repair job`, and then write `the repair job`. [line 94]
  - "the repair job" is not something this activity concerns. Name each thing in `concerns:`, as `a repair job`, and then write `the repair job`. [line 94]
  - In the scenario "Mei has her cargo bicycle repaired", the activity was expected to end "done", and it ended: stopped, nothing done. [line 153]
  - In the scenario "Mei has her cargo bicycle repaired", "repair jobs where bicycle is BF31007" was expected to be J-6, and it is: 6. [line 154]
  - In the scenario "Mei has her cargo bicycle repaired", "repair jobs where status is collected" was expected to be J-3, J-6, and it is: J-3. [line 155]
  - In the scenario "Mei has her cargo bicycle repaired", "repair jobs where finished is 2026-03-09" was expected to be J-6, and it is: none. [line 156]
```

Problem 1. I wrote `makes true: {repair job} is for {bicycle}` on `book a job for {bicycle}`.
- The message is clear about what is wrong and gives no way out. The reference's own example (`lend {copy} to {member}` / `gives: a loan`) never needs to speak of the loan in a fact, so the case is not covered.
- The phrase "has no such slot left" is odd: "left" suggests slots get used up.
- I tried `makes true: the repair job is for {bicycle}` in a copy: `Under `makes true:` a fact is written with the operation's slots, as `{copy} is lent to {member}`, not "the repair job". [line 40]`. That message quotes the library example at someone writing about bicycles.
- Outcome: there is no way for an operation to make a fact true of the record it gives. I dropped the line.

Problem 2 (line 94, printed twice). Line 94 was `achieves: the repair job is finished, the repair job is collected`.
- The message is **misleading**: its advice ("Name each thing in `concerns:`, as `a repair job`") is exactly what task 1 told me to undo, and exactly what the reference says not to do for an answer ("is not listed in `concerns:`").
- It is printed twice with the same text and line, once per fact presumably; it should name the fact, or be said once.
- It does not say the real rule, which I had to find by experiment: `achieves:` cannot speak of a thing a step gives. The reference does not say so either.
- I tried `achieves: a repair job is finished, a repair job is collected`: same message with "a repair job".
- I tried keeping `carries: the repair job is for the bicycle` on the booking step that has `gives: the repair job`: same message, at that step's line. So the given thing is not usable on the very step that gives it. The same `carries:` on the following step (`counter staff tells customer: your job number`) was accepted, but it carries the fact to a user, not to the job sheet, so I did not keep it.
- Outcome: `achieves:` deleted. Not enough message, and a real hole: making a record an answer (the natural modelling) costs the activity its formal goal.

Problem 3 (ended `stopped, nothing done`). The message was enough, and `./vivace show shop.system "Mei has her cargo bicycle repaired"` showed where: step 14 `-> nothing done`. The cause was mine and the notation's together: I had written `nothing done when: count(repair jobs where job number is {repair job} and work done is empty) > 0`, and `record work ...` has no body, so the list is always empty. Attempts to write that body, in copies:
- `add piece of work: description = fitted, minutes = 10, parts used = {part}` gave `` `record work on {repair job} using {part}` adds pieces of work, and "job sheet" does not keep the repository they are in: no repository keeps them. [line 50]`` Clear and correct (a piece of work is held inside), but no hint of how to add one inside a job.
- `add piece of work to repair job {repair job}: ...` gave `"piece of work to repair job {repair job}" does not begin with a record of Shop records. Its records: customer, bicycle, part, piece of work, repair job. [line 50]` The text does begin with "piece of work", which is in the list it prints; the message is wrong as worded.
- `change repair job {repair job}: work done = add piece of work: description = fitted, minutes = 10` gave `A repair job has no field "minutes". [line 50]` (understandable: the comma split it).
- **`change repair job {repair job}: work done = fitted` and `work done = {repair job}.work done + 1` were both accepted without complaint**, the scenario ran to `done`, and the list then counted as not empty. A list of pieces of work was set to a word. This is a hole in the tool: a `one of` field is checked (see below), a list field is not.
- Outcome: no body for `record work`, and `nothing done when: {repair job}.status != in progress`, which is not what "nothing done" means and can never happen in this activity (the job has just been started).

Problems 4 to 7 (`J-6` expected, `6` found). Messages enough. I had written `job number = count(repair jobs) + 1` for want of anything better, hoping for no particular form; it gives the text `6` beside `J-1`..`J-5`. In a copy I tried `job number = "J-" + count(repair jobs) + 1`: **no complaint**, and the job's number became the whole text, as the scenario message showed: `was expected to be J-6, and it is: "J-" + count(repair jobs) + 1.` An expression the tool cannot work out is silently taken as a value written out. I changed the expectations to `6`. (`count + 1` is also wrong as a key once a job is ever cancelled.)

Second run of the final file: sound, both scenarios as expected.

Two things that went right first time and are worth knowing: `{repair job}.status != in progress` (a two-word value, unquoted) worked; and leaving `work done` out of `add repair job:` gave an empty list (confirmed with `how many repair jobs where work done is empty: 2`), though the reference does not say a list may be left out.

## 3. Task 6: the tool's exact messages

Each is `./vivace check FILE`, exit code 1, header line `Repair shop (a system): 3 users, 3 components, 1 external system, 1 activity` omitted.

**(a) An expectation that is wrong** — `mistake-a.system`: `how many repair jobs: 7` in scenario 1.

```
Problems (1)
  - In the scenario "Mei has her cargo bicycle repaired", "how many repair jobs" was expected to be 7, and it is: 6. [line 158]

Not sound: 1 problem to fix.
Scenarios: 2 run, 1 as expected.
```

**(b) A body that sets a field the record does not have** — `mistake-b.system`: `change repair job {repair job}: status = in progress, mechanic = Tom` in `start`.

```
Problems (5)
  - A repair job has no field "mechanic". [line 46]
  - Step 9: `start {repair job}` was refused. A repair job has no field "mechanic". [line 114]
  - In the scenario "Mei has her cargo bicycle repaired", the activity was expected to end "done", and it ended: not run to its end. [line 154]
  - In the scenario "Mei has her cargo bicycle repaired", "repair jobs where status is collected" was expected to be J-3, 6, and it is: J-3. [line 156]
  - In the scenario "Mei has her cargo bicycle repaired", "repair jobs where finished is 2026-03-09" was expected to be 6, and it is: none. [line 157]

Not sound: 5 problems to fix.
Scenarios: 2 run, 1 as expected.
```

One mistake, five problems. The first is the whole story; the other four are its consequences and bury it. The second does not say which scenario "Step 9" is in. "not run to its end" is a third kind of ending the reference does not mention (it lists `done` and `stopped, WAY`).

**(c) A body that changes a record another component keeps** — `mistake-c.system`: a second line `change bicycle {repair job}.bicycle: make = Trek` in `start` of the job sheet.

```
Problems (1)
  - `start {repair job}` changes bicycles, and "job sheet" does not keep the repository they are in ("customer book"). [line 47]

Not sound: 1 problem to fix.
Scenarios: 2 run, 2 as expected.
```

Good message: names the operation, the record, the component and the right repository. Note that the scenarios are still reported "2 as expected": here the body was evidently not refused when run, whereas in (b) it was. Which static problems also stop a run is not said anywhere.

**(d) A scenario that names a record not in the example set** — `mistake-d.system`: `the bicycle: ZZ99999` in scenario 1.

```
Problems (2)
  - There is no bicycle "ZZ99999" in "a week in March". There are: WTU123, GX99817, RM55501, BF31007, TK44410, BB70022. [line 151]
  - In the scenario "Mei has her cargo bicycle repaired", the activity was expected to end "done", and it ended: not run. [line 154]

Not sound: 2 problems to fix.
Scenarios: 2 run, 1 as expected.
```

The first message is the best of the four (it lists what there is). The second is noise, and "Scenarios: 2 run" contradicts "it ended: not run".

## 4. The `show` command and its answer

Command: `./vivace show shop.system "Mei has her cargo bicycle repaired"`

```
Mei has her cargo bicycle repaired (a scenario of "Get a bicycle repaired", from "a week in March")

What happened
  1. customer tells counter staff: my bicycle needs repairing  (words: nothing is run)
  2. counter staff asks customer book: look up the customer  -> found
  4. counter staff sets in customer book: enter the bicycle as belonging to the customer  -> already registered
  5. counter staff sets in job sheet: book a job for the bicycle  -> booked
       added the repair job 6
  7. counter staff tells customer: your job number  (words: nothing is run)
  8. mechanic asks job sheet: which jobs are waiting  (no body: nothing is run)
  9. mechanic updates job sheet: start the repair job  -> started
       changed the repair job 6
  10. mechanic asks stockroom: take the part  -> taken  (no body: nothing is run)
  13. mechanic updates job sheet: record work on the repair job using the part  (no body: nothing is run)
  14. mechanic updates job sheet: finish the repair job  -> finished
       changed the repair job 6
  15. mechanic tells counter staff: the job is finished  (words: nothing is run)
  16. counter staff asks text service: text the customer that the repair job is finished  -> sent  (no body: nothing is run)
  18. customer tells counter staff: I have come for my bicycle  (words: nothing is run)
  19. counter staff asks stockroom: what does the part cost  (no body: nothing is run)
  20. counter staff tells customer: what there is to pay  (words: nothing is run)
  21. customer tells counter staff: the payment  (words: nothing is run)
  22. counter staff updates job sheet: mark the repair job collected  -> collected
       changed the repair job 6
  24. counter staff tells customer: here is your bicycle  (words: nothing is run)

Ended: done

Expected
  ends: done
  repair jobs where bicycle is BF31007: 6
  repair jobs where status is collected: J-3, 6
  repair jobs where finished is 2026-03-09: 6
  how many repair jobs: 6
  how many customers: 4
  how many bicycles: 6
```

Answer: one record was added and nothing else was touched. The repair job `6` was **added at step 5** (booking), and **changed at steps 9** (start), **14** (finish) and **22** (mark collected). No customer, bicycle or part was added or changed.

What `show` does not tell me: **which fields changed, or to what**. "changed the repair job 6" three times is all there is; that the status went waiting, in progress, done, collected and that `finished` was set on step 14 I know only from my own file and from the expectations. For a tool whose point is to show what operations do to records, this is the main gap in the output.

## 5. What was unclear, misleading, missing or wrong

### Things I wanted to say and could not

1. **A fact about the record an operation gives.** `book a job for {bicycle}` makes `{repair job} is for {bicycle}` true, and there is no way to write it: not in `makes true:` (no slot), not in `carries:` on the giving step (the thing does not exist yet there), and the task's own instruction "remove `carries:` lines ... if the operation can say the same" cannot be followed for this one. Something like `makes true: the answer is for {bicycle}` or a named answer (`gives: a repair job, {repair job}`) is needed.
2. **A goal about a given thing.** `achieves:` refuses anything not in `concerns:`. The reference says an answer "is then a thing of the activity from that step on"; `achieves:` is about the end of the activity, so it should be allowed. As it stands, tasks 1 and "keep the goal" are incompatible.
3. **Adding to a list held inside a record** (a piece of work in a job's `work done`, with a private copy of the part). Nothing in the `does:` table covers a record that is not identified, and the data reference makes such records a main feature. This blocked the one operation that is the heart of the domain.
4. **A new key.** `add repair job:` needs a `job number` and there is nothing to make one from: no "next number", no joining of text. The reference's `add loan:` example avoids the question because a loan is identified by copy and date.
5. **Values the caller supplies.** `register {customer}` and `enter {bicycle} as belonging to {customer}` cannot have a body: the name, the make and the kind come from nowhere (the reference admits "a slot for a plain value" is not there yet). Worse, in a scenario "the customer: KEY" must already be in the example set, so the `not known` and `registered` paths of this activity cannot be run at all: a scenario cannot be about someone new. This rules out the most obvious second scenario (a new customer).
6. **Stock.** `take {part}` ends `out of stock` but the part has no quantity, so no condition can be written without changing `shop.data`. (A fault of the given model, not the notation; I did not change it.)
7. **A condition on a list field of a slot.** `{repair job}.work done is empty` cannot be written, since a `when:` is `VALUE SIGN VALUE`. I had to write `count(repair jobs where job number is {repair job} and work done is empty) > 0`, asking the whole repository about a record I am holding. The same for existence: `count(customers where phone is {customer}) = 0` for "there is no such customer" is clumsy and makes me repeat the key field's name, which `{customer}` already stands for.
8. **What an operation gives when it does not end ordinarily**, and what `give` means for `look up`: I wrote `give {customer}` under `does:`, which is accepted, but `does:` is "what it does to the records", and `look up` does nothing to them. A read-only operation's answer sits awkwardly there. Nothing showed me that the `give` did anything.
9. **An ending that leaves the given thing undefined.** If booking ends `already in the workshop` and the block said `continues`, "the repair job" would be nothing. The tool did not have to face it because I wrote `stops`; the reference says nothing.

### Wrong or risky behaviour of the tool

10. **Unreadable expressions are silently taken as text.** `job number = "J-" + count(repair jobs) + 1` stored that whole string as the key. `work done = fitted` stored a word in a list of records. A missing field and a bad `one of` word are caught (`"status" is one of waiting, in progress, done, collected, not "banana".`), so the checking is uneven, and it is worst where the user is most likely to be guessing at syntax.
11. **Type errors are found only when a scenario happens to run the body.** `status = banana` is reported as `Step 9: `start {repair job}` was refused...`, with no static problem at the body's own line, while an unknown field is reported both ways. A body no scenario reaches (my `cancel`) is presumably never checked for this.
12. **One cause, many problems.** A refused step produces the refusal plus one problem for every expectation that then fails (5 problems for mistake (b), 6 for a missing `today:`). The expectations of a scenario that did not run to its end should be folded into one line.
13. **The "Sound" line overclaims.** With `achieves:` deleted it still says "Checked of each goal: that what it achieves is carried to where it is held." Nothing is achieved, so nothing was checked; and the absence of `achieves:` is not listed under "Still open" though the reference says a fuller model would have it.
14. **`needs:` is not looked at in scenarios.** Changing scenario 1 to `the customer: 555 0101` (Ana) with Mei's bicycle still passes, against `needs: the bicycle belongs to the customer`. The reference does say "Nothing is checked of `needs:` yet"; but with records present this one is checkable and a scenario that breaks it silently is misleading.
15. **`show` of a scenario prints what happened under the heading "Expected"**: on a failing run it read `ends: stopped, nothing done  (not as expected)`, which is the actual ending, under "Expected". I had to read it twice. It should print both.
16. **Step numbers skip** (1, 2, 4, 5, 7 ... 24) because steps inside `when` blocks are numbered too. Reasonable once understood, but nowhere explained, and the 3 between 2 and 4 looks like a step that went missing.
17. Messages that quote the wrong example or advise the wrong fix: the `{copy} is lent to {member}` quoted at a bicycle model; "Name each thing in `concerns:`" for a thing a step gives; "does not begin with a record" for text that does.

### The references

18. The system reference never shows an operation whose answer matters to a fact or a goal, never shows a body touching a list or a record held inside, and never shows how a new record gets its key. Those were the three places I got stuck, and each took several blind experiments.
19. `ends: stopped, WAY` in a scenario: the reference says WAY is "the ending or the way chosen". It worked with the operation's ending name; fine, but an example of a stopped scenario would have saved a guess.
20. It is not said that a `WAY when:` line alone (no `does:`) counts as a body. It does: `enter {bicycle} ...` with only `already registered when:` was run and ended `already registered`. I did not run its ordinary ending (a scenario cannot name a bicycle that is not in the set), but presumably it would then report `registered` having registered nothing, with no "(no body)" note.
21. It is not said whether fields may be left out of `add` (lists may, required simple fields may not: `The repair job 6 has no "status", which is never missing.`), nor whether `today` works inside `where` conditions, nor how to write a value with spaces in a body (unquoted `in progress` worked; the table shows only `"two words"`).
22. The order of lines under an operation (`ends`, `WAY when`, `does`, `makes true`, `adds`) is not stated to be free or fixed. I copied the example's order.
23. `adds:` / `changes:` / `removes:` beside a `does:` that already adds, changes or removes are pure repetition. The reference does not say whether they may be dropped once there is a body, and task 2 only speaks of `carries:`. I kept them out of caution.
24. The reference's links (`data.md`, `domain.md`, `../domains/system.md`, `examples/systems/`) point at files I was not given; the two references had different names from those they call each other.

### The plain form (signs and brackets)

My view: it is workable and I would not want words instead yet, but as it stands it is three small languages side by side, and that is the real cost, more than the signs themselves.

- **Two condition languages.** Inside `where` it is words (`status is not collected`, `is missing`, `is empty`, `is one of`); outside, in `WAY when:`, it is signs (`!=`, `>`) with a different and poorer vocabulary. On one line I wrote `count(repair jobs where bicycle is {bicycle} and status is not collected and status is not done) > 0`: `is not` and `>` in the same condition. And the word side has things the sign side lacks (`is empty`, `is missing`, `is one of`, `and`/`or`), which is why existence and emptiness tests have to be wrapped in `count(...) > 0`. I would let `WAY when:` take a `where`-style condition about a slot directly: `already started when: {repair job}'s status is not waiting`, `nothing done when: {repair job}'s work done is empty`, `not known when: there is no customer {customer}`.
- **Two ways to reach a field.** `{repair job}.status` in a body, `owner's email` in a condition. One should do.
- **Two spellings of a change.** In a `.data` example set it is `change the repair job J-2:` with `status: done` beneath; in a body it is `change repair job {repair job}: status = done`. Same act, different article, different sign (`:` against `=`), different layout. I wrote the first form from habit before correcting myself. The `=` in `field = value` against `=` as a comparison sign in `when:` is a further small trap.
- **The braces read well** in the sentence (`start {repair job}`) and tolerably in a body. `change repair job {repair job}: ...` says "repair job" twice, though; `change {repair job}: status = in progress` would be enough since the slot knows its type.
- **`count(...)`** is the one piece that looks like a programming language, and it does most of the work. It is fine for counting; it is the wrong tool for "is there one".
- **Unquoted values** (`status = in progress`, `finished = today`) are pleasant, but they are also why finding 10 happens: with no quotes and no declared expressions, anything the tool cannot parse is a value. If the plain form stays loose here, the tool must check every value against the field's type statically.
- Compared with the rest of the notation, the plain form is where I stopped reading the file aloud and started debugging it. That is acceptable for a part declared provisional, and it was quick to write once I knew the shapes; what slowed me was not the signs but not knowing what was expressible (lists, keys, the given record) and the tool accepting things it did not understand.

## Log of commands (abridged, in order)

1. `./vivace check shop.system` (given file): sound. `./vivace check shop.data`: sound. `./vivace show shop.system "job sheet"`; `./vivace` (usage).
2. Edited: bodies for look up, book, start, finish, collected; removed `a repair job` from `concerns:`, added `gives: the repair job`; removed three `carries:`; two scenarios. `check`: 7 problems (part 2). `show` of scenario 1.
3. Five copies (makes-true wording, carries on the giving step, `"J-" + ...`, two ways of adding a piece of work): results in part 2.
4. Six copies (`achieves: a repair job ...`, carries on the next step, three more list attempts, status-based `nothing done`): results in part 2. `show` of three of them.
5. Edited: removed `makes true` on book and `achieves:`; `nothing done when` by status; `already registered when`; body for `cancel`; expectations `6` for `J-6`. `check`: sound, 2 of 2. `show` of both scenarios.
6. Four mistake copies and seven probes (`status = banana`; no `today:`; no `the part:`; wrong owner; change of immutable `booked in`; extra expectations; `add` without `status`). Messages not quoted above:
   - `Step 5: `book a job for {bicycle}` was refused. This speaks of `today`, and the scenario does not say what day it is. Add `today: YYYY-MM-DD` to the scenario. [line 106]` (good)
   - `Step 10: the scenario does not say which record "the part" is. Add `the part: KEY`. [line 118]` (good, though it is raised at a step with no body, and only when reached)
   - `Step 22: `mark {repair job} collected` was refused. "booked in" of a repair job is immutable: it is never changed once written. [line 139]` (good)
7. `./vivace show shop.system "Get a bicycle repaired"`: "Where it can finish" lists the last step and stops at steps 5, 9, 10, 14, 22, as intended.

---

*Note added with D47.* `written/shop.system` is kept as the subject
wrote it, in the plain form of increment 4. That form was replaced by
one expression language (D47), so the file no longer passes `check`:
`where phone is {customer}` is now `where phone = {customer}`, and
`job number = count(repair jobs) + 1` is refused as a number written
to a text field. `examples/systems/repairs.system` is the same shop
in the present notation.
