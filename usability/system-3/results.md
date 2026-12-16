# Report: shop.system trial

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
        reads: customers
      register {customer}
        gives: a customer
        adds: a customer
      enter {bicycle} as belonging to {customer}
        gives: a bicycle
        ends: registered, already registered
        adds: a bicycle
  job sheet: keeps the repair jobs and the work done in each
    keeps: job sheet
    holds: repair jobs
    can:
      book a job for {bicycle}
        gives: a repair job
        adds: a repair job
      start {repair job}
        ends: started, already started
        changes: a repair job
      record work on {repair job} using {part}
        about: Adds a piece of work with a private copy of the part as fitted.
        changes: a repair job
      finish {repair job}
        ends: finished, nothing done
        changes: a repair job
      mark {repair job} collected
        ends: collected, not finished
        changes: a repair job
      which jobs are waiting
        gives: a list of repair jobs
        reads: repair jobs
      cancel {repair job}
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
  concerns: the customer, a bicycle, a repair job, a part
  needs: the bicycle belongs to the customer
  achieves: the repair job is finished, the repair job is collected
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
    carries: the repair job is for the bicycle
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
    carries: the repair job is finished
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
    carries: the repair job is collected
    ends: collected, not finished
    when not finished:
      counter staff tells customer: it is not ready yet
      stops
  counter staff tells customer: here is your bicycle
```

## 2. Runs of `check`, and each problem met

Three runs of `./vivace check shop.system` to reach the final file (the file was sound after the second; the third followed my acting on "Still open"). I changed neither `shop.data` nor `bicycle repair.domain`.

**Run 1** (first draft). Exit 1.

```
Repair shop (a system): 3 users, 3 components, 1 external system, 1 activity

Problems (1)
  - "the bicycle of the customer" is not something this activity concerns (it concerns the customer, the bicycle, the repair job, the part). Name each thing in `concerns:`, as `a customer`, and then write `the customer`. [line 85]

Still open (4)
  - No step asks "customer book" to `register {bicycle} of {customer}` yet. [line 23]
  - No step asks "customer book" to `which bicycles has {customer}` yet. [line 27]
  - No step asks "job sheet" to `cancel {repair job}` yet. [line 52]
  - No step asks "stockroom" to `what does {part} cost` yet. [line 63]

Not sound: 1 problem to fix.
```

Cause: the customer book had two sentences, `register {customer}` and `register {bicycle} of {customer}`. The step `counter staff sets in customer book: register the bicycle of the customer` was matched to the first, with the whole of "the bicycle of the customer" poured into `{customer}`.

Was the message enough? **No, it was misleading.** It reports a wrong thing in `concerns:` and advises me to add to `concerns:`, when both things were already concerned and the real trouble was that two of the component's sentences overlap. I worked it out only because the "Still open" line below said no step used `register {bicycle} of {customer}`. What I would have wanted: (a) the message to name the sentence it matched the step against (`matched as register {customer}`), (b) the matcher to prefer a sentence in which every slot is filled by a concerned thing over one in which a slot is not, and (c) a problem or suggestion at the `can:` itself when two sentences of one participant can match the same words. The reference says nothing about how a step is matched when sentences share a beginning.

Change made: renamed the operation to `enter {bicycle} as belonging to {customer}` and the step to match. This is a wording I chose to get round the tool, not the one I wanted.

**Run 2.** Exit 0.

```
Repair shop (a system): 3 users, 3 components, 1 external system, 1 activity

Still open (3)
  - No step asks "customer book" to `which bicycles has {customer}` yet. [line 27]
  - No step asks "job sheet" to `cancel {repair job}` yet. [line 52]
  - No step asks "stockroom" to `what does {part} cost` yet. [line 63]

Sound so far: 3 things are still open.
```

Messages clear and enough. No suggestions were given. What I did with the three open items:

- `which bicycles has {customer}`: removed. Nothing in the activity needs it and I had added it speculatively.
- `what does {part} cost`: used. Added three steps before collection (counter staff asks the stockroom the cost, tells the customer what there is to pay, the customer pays), since the domain says "collected" means taken away *and paid*.
- `cancel {repair job}`: kept on purpose and left open. A job sheet plainly can cancel a job; no activity asked for here uses it. (The task says "at least what the activities need".)

**Run 3.** Exit 0, final.

```
Repair shop (a system): 3 users, 3 components, 1 external system, 1 activity

Still open (1)
  - No step asks "job sheet" to `cancel {repair job}` yet. [line 49]

Sound so far: 1 thing is still open.
```

A small complaint about wording: "No step asks "job sheet" to `cancel {repair job}` yet" reads as a to-do. For a component's operation there is no way to say "this is deliberately available and unused here", so a complete model of a component will always show as open.

## 3. Task 5: the deliberate mistakes

Each is a copy of the final file with one change. All four exit 1. The header line `Repair shop (a system): 3 users, 3 components, 1 external system, 1 activity` and the closing `Not sound: 1 problem to fix.` were printed each time; the rest is quoted in full.

**(a) A step asking a component for something it cannot do** (`mistake1.system`: step changed to `mechanic asks stockroom: order the part from the supplier`)

```
Problems (1)
  - "order the part from the supplier" is not something "stockroom" can do. It can: `take {part}`; `what does {part} cost`. Write the step in one of those sentences, or add this one under its `can:`. [line 94]

Still open (2)
  - No step asks "job sheet" to `cancel {repair job}` yet. [line 49]
  - No step asks "stockroom" to `take {part}` yet. [line 55]
```

Good: says what is wrong, lists what it can do, gives both remedies.

**(b) A step that gives an operation the wrong kind of thing** (`mistake2.system`: `mechanic asks stockroom: take the bicycle`)

```
Problems (1)
  - `take {part}` takes a part where this step gives it "the bicycle", which is a bicycle. [line 94]

Still open (1)
  - No step asks "job sheet" to `cancel {repair job}` yet. [line 49]
```

Good and exact. (Note that here the operation is *not* then listed as unused under "Still open", whereas in (a) it is; consistent enough, but worth knowing.)

**(c) An operation that changes a record its component does not keep** (`mistake3.system`: under the stockroom's `take {part}`, `changes: a part` became `changes: a repair job`)

```
Problems (1)
  - Repair jobs are kept in the repository "job sheet", which this participant does not keep. Add it to its `keeps:`, or leave the repair job to whoever keeps it. [line 59]

Still open (1)
  - No step asks "job sheet" to `cancel {repair job}` yet. [line 49]
```

Understandable, with faults: it says "this participant" where it could say "stockroom", and it does not name the operation (`take {part}`) or the line's verb (`changes:`); only the line number ties it down. "Add it to its `keeps:`" is advice that would produce a second fault the reference forbids ("One component keeps a repository"), since the component `job sheet` already keeps it; the tool could see that and offer only the second remedy. The same message, word for word, is given for `reads: repair jobs`.

**(d) A step naming an ending the operation does not have** (`mistake4.system`: under `mechanic asks stockroom: take the part`, `ends: taken, on order` and `when on order:`)

```
Problems (1)
  - `take {part}` does not end "on order". It ends: taken, out of stock. [line 94]

Still open (1)
  - No step asks "job sheet" to `cancel {repair job}` yet. [line 49]
```

Good. Two things noticed: the operation's real ending "out of stock" is now unhandled by the step and nothing says so (the one problem hides it, reasonably); and the line given is the step's (94), not the `ends:` line (95) where the wrong word is.

Variants I also tried, for the author's interest:

- Keeping the step's `ends: taken, out of stock` and adding a third block `when damaged:` gives a different message: `` `when damaged:` names an ending that `ends:` does not list (taken, out of stock). [line 100] ``
- Shortening the step's list to `ends: taken` while keeping `when out of stock:` gives `` `when out of stock:` names an ending that `ends:` does not list (taken). [line 96] `` — it does not notice that the operation does have that ending and that the step's `ends:` list is merely short. Nothing in the reference says whether a step's `ends:` must repeat all of the operation's endings or may be left out and taken from the operation; having to write the same list twice (once under `can:`, once under each step) felt redundant.
- Leaving out `ends:` and the `when` block altogether: exit 0, with `Suggestions (1)  - `take {part}` can also end "out of stock", and this step does not say what happens then. Add `ends:` and a `when` block for each. [line 94]`. Clear.
- `mechanic gets from stockroom: take the part`: `` `gets from` only reads, and `take {part}` changes a part. Write `asks` or `tells`, or `updates`. `` Clear.
- `mechanic sets in job sheet: which jobs are waiting`: `` `sets in` changes what is kept, and `which jobs are waiting` only reads. Write `asks` or `gets from`. `` Clear.

## 4. The last question, by `show`

**Which steps use the stockroom?** Command: `./vivace show shop.system stockroom`

```
stockroom (a component of Repair shop): keeps the parts the shop stocks

Keeps
  - stockroom

Can
  - take {part}: One of the part leaves the shelf.
      gives: a part
      ends: taken, out of stock
      changes: a part
      used: by mechanic in Get a bicycle repaired, step 9
  - what does {part} cost
      gives: number
      reads: a part
      used: by counter staff in Get a bicycle repaired, step 18

Holds
  - every fact about parts

Is asked
  - by mechanic: take the part  [Get a bicycle repaired, step 9]
  - by counter staff: what does the part cost  [Get a bicycle repaired, step 18]

In this model it begins no step.
```

Answer: two steps of "Get a bicycle repaired": step 9 (the mechanic asks it to take the part) and step 18 (the counter staff asks what the part costs).

**What can the job sheet do that no step uses?** Command: `./vivace show shop.system "job sheet"`. The relevant part of the answer:

```
  - cancel {repair job}
      removes: a repair job
      used: in no step yet
```

Answer: `cancel {repair job}`. The other six (`book a job for {bicycle}`, `start {repair job}`, `record work on {repair job} using {part}`, `finish {repair job}`, `mark {repair job} collected`, `which jobs are waiting`) each show a `used:` line with a step (5, 8, 12, 13, 21, 7).

I also ran `./vivace show shop.system` and `./vivace show shop.system "Get a bicycle repaired"` to get the step numbers and to see which steps were marked `[operation]`.

Remarks on `show`: both questions were answered at once and the `used:` line under each operation is exactly right. Minor: I wrote `gives: a number` and `reads: parts`, and `show` prints `gives: number` and `reads: a part`; I wrote `reads: repair jobs` and it prints `reads: a repair job`, which for "which jobs are waiting" reads as though it looks at one. The same use appears twice in the page (under "Can / used:" and under "Is asked"), which is slightly redundant but harmless.

## 5. What was unclear, misleading, missing or wrong

**Matching of sentences (the one real obstacle).**

1. Two sentences of one participant that begin alike (`register {customer}`, `register {bicycle} of {customer}`) are matched greedily and wrongly, and the message blames `concerns:`. See part 2. The reference does not say how a step is matched to a sentence, whether a slot may swallow several words, or that sentences of one participant must not overlap.
2. Because a step must reproduce a sentence word for word, the steps addressed to components read as commands in the tool's voice ("enter the bicycle as belonging to the customer", "mark the repair job collected") while steps to people stay natural. I could not write what the person actually says and separately say which operation it is. `carries:` does this for facts; there is nothing like it for operations (e.g. a step in free words with `does: take the part` beneath).

**Things I wanted to say and could not.**

3. **The answer of one step used in a later one.** The reference admits this is missing, but it bites hard here: `book a job for {bicycle}` *gives* a repair job, yet "the repair job" has to be in `concerns:` from the start as if it existed before the activity; nothing connects it to the answer of step 5. Similarly "which jobs are waiting" gives a list from which the mechanic picks the job, and I could not say that the job of step 8 is one of that list.
4. **Plain values in slots.** Also admitted as missing. The text service really needs a phone number and a message; I had to write `text {customer} that {repair job} is finished`, giving an external SMS gateway slots for the shop's customer and repair-job records, which it knows nothing about. Trying `{date}` in an operation gives: `A slot names a record of the data model, and "date" is not one. Its records: customer, bicycle, part, piece of work, repair job.` — clear, but note the domain reference *does* allow `{date}`, `{number}`, `{text}` slots in facts, so the two notations disagree about what braces may hold.
5. **More than one of a kind, and zero.** A job may use several parts or none. I wrote one `a part`. A `repeats until` block could loop it, but there is no way to say "for each part" or that the part is optional. Step 18 ("what does the part cost") is therefore an unnatural stand-in for "what do the parts fitted cost".
6. **Stock.** The domain has the fact `{part} is in stock` and the task speaks of a part being out of stock, but the data model's `part` record has no quantity. So `take {part}` says `changes: a part` though there is no field it could change, and the tool cannot notice. I was told not to change `shop.data` unless forced; I was not forced, because nothing checks an operation against fields. Either the data model has a gap or the notation needs "changes: FIELD of a RECORD".
7. **What an ending means for the records.** An operation's `adds:`/`changes:` apply to the operation as a whole. I could not say "when it ends *out of stock* nothing is changed" or "when it ends *already registered* nothing is added". Likewise I could not tie an ending to a fact: that `take {part}` ending "out of stock" is the domain fact `the part is out of stock`.
8. **Which field or state an operation changes.** `start`, `finish` and `mark collected` all say only `changes: a repair job`; the status values `waiting, in progress, done, collected` in the data model are invisible from the system. `record work on {repair job} using {part}` in truth adds a *piece of work* inside the repair job; trying `adds: a piece of work` gives `No repository of Shop records keeps pieces of work, so nothing can add one. A record with nothing to identify it is kept inside the record that holds it: name that record.` — a good message, but the result is that adding a held-inside record can only be said as "changes" its holder, and the private copy of the part cannot be mentioned at all except in `about:`.
9. **An external system's `can:` with records.** The reference says `can:` may stand under an external system, but not whether `adds:/changes:/reads:` mean anything there; I left them out.
10. **Deliberately unused operations** always show under "Still open" (part 2).
11. **`gives:` when the operation ends badly.** `take {part}` `gives: a part` and can end "out of stock"; whether it gives anything then cannot be said (I could write `a part, if any`, but that does not link it to the ending).

**Things the tool accepted that it might have questioned.**

12. **The mechanic is never told about the job.** Steps 1–6 are between customer, counter staff and components; step 7 begins with the mechanic, and `./vivace show shop.system mechanic` ends "In this model no step is addressed to it." The reference says `check` suggests when a participant begins a step inside a `when` block or a way of a choice without having been reached; the same gap in the main line draws nothing. (In my model the mechanic finds the job by asking the job sheet, which is a fair answer, but the tool cannot know I meant that.)
13. **An accidental fact.** Step 10, `mechanic tells counter staff: the part is out of stock`, was marked `[fact]` in `show` because my free words happened to be the domain's denial of `{part} is in stock`. Convenient here, but I had not meant it, and only `show` reveals it; `check` says nothing about which steps were taken as facts.
14. **`asks` for an operation that changes.** `mechanic asks stockroom: take the part` passed. That agrees with the reference (only `gets from` is refused), but it means the six verbs give only a weak guarantee, and I was unsure throughout whether to prefer `asks` (an answer is expected: taken or out of stock) or `updates` (it changes a record). The reference says the four low-level verbs are "for low-level ones, where it matters"; with `can:` operations every step to a component is arguably such a step, and the reference gives no rule for choosing. I used `sets in` for adds, `updates` for changes and `asks` for reads and for `take`, without confidence.
15. **`sets in` for "register the customer" inside a `when` block** whose operation has only one ending: fine. But I repeated `ends: registered, already registered` under the step only because the operation has it; see the redundancy noted in part 3.
16. **`needs:`** is written but, as the reference says, nothing is checked of it. My `needs: the bicycle belongs to the customer` sits oddly with the activity itself registering the bicycle to the customer; nothing remarked on it.
17. **Goals.** With `achieves: the repair job is finished, the repair job is collected` and `carries:` on steps 13 and 21, nothing was flagged. Removing the `carries:` from step 21 gives: `"Get a bicycle repaired" achieves "the repair job is collected", and nothing guarantees it: no step carries it (`carries:` beneath a step). [line 70]` — clear. But this means the operation `mark {repair job} collected` and the fact `{repair job} is collected` are joined only by my writing the same thing twice; an operation cannot say which fact it makes true (the reference's "needs and achievements of single steps" is listed as missing, and it is the most felt gap after item 3). The step-level `carries:` plus `holds: repair jobs` plus `keeps: job sheet` plus `changes: a repair job` is four statements of roughly one idea.
18. **`holds:` and `keeps:`** overlap confusingly. I wrote both under every component (`keeps: job sheet` and `holds: repair jobs`). The reference introduces them in separate sections and never says how they relate, whether `keeps:` implies `holds:` for records that are a `record of:` a kind, or whether I needed both. I did not test dropping `holds:`.

**The references.**

19. A component and the repository it keeps naturally share a name (`job sheet` keeps `job sheet`), as in the reference's own library example. It works, but messages such as `Repair jobs are kept in the repository "job sheet", which this participant does not keep` then become hard to read: is "job sheet" the component or the repository?
20. The system reference's section order is odd: "Unfinished is allowed" says "as far as 'In the terms of a domain' below describes", but that section is above it.
21. The table for an operation's `gives:` lists examples (`a loan`, `a list of copies`, `yes or no`, `a member, if any`) and not the rule. The tool has one: an unknown type gives `"job ticket" is not a type. What an operation gives is text, number, date, yes or no, a record of Shop records (customer, bicycle, part, piece of work, repair job), or a list or a set of one of these; `, if any` may follow.` That sentence belongs in the reference. It also means an operation cannot give something that is not in the data model (a receipt, a total with a breakdown).
22. The reference says of `reads:` "It only looks at them" and writes it with a plural (`reads: loans`), and the others with `a RECORD`; both forms seem accepted, and `show` normalises to the singular. Say so.
23. The reference does not say whether a step's `ends:` list must equal the operation's, be a subset, or may be omitted when `when` blocks are given (the "several outcomes" form). I did not try the `when`-only form against an operation.
24. The domain reference is written wholly for *plans* (`pex.md`, goals, outcomes, `known:`), which this task does not use; for a system author about a quarter of it is relevant (kinds, facts, `not so:`). The data reference likewise is mostly about examples and questions, none of which a system can refer to ("any link from a system" is listed as not in the notation, which contradicts the system reference's `data:` line; that list is stale).
25. The references link to `../domains/system.md`, `data.md`, `domain.md`, `pex.md` and `examples/systems/library.system`, none of which were available to me; the library example in particular is cited as the model of what an activity is.
26. The name: the task says "the person at the counter". A participant name with spaces works (`counter staff`), and `the` may precede it, but I avoided calling the user "the person at the counter" for fear of how "the ... at the ..." would parse in steps. The reference does not say what characters or words a participant's name may have.

**Overall.** Getting to a sound file was quick (two runs), and the messages for the four set mistakes are good, (a), (b) and (d) especially. The weak points are the sentence matcher when sentences overlap, with its misleading message, and the amount that has to be said twice or cannot be said: the operation's endings repeated in each step, facts joined to operations only by `carries:`, the answer of a step not usable later, and no plain values in slots.
