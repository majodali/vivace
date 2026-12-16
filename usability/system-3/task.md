# Task

You have a command-line tool `./vivace`, three reference documents
(`system-reference.md`, `data-reference.md`, `domain-reference.md`),
a domain (`bicycle repair.domain`) and a data model (`shop.data`) for
a bicycle repair shop. Both are sound; do not change them unless a
task below cannot be done otherwise, and say so if you do.

Write `shop.system`: the system of the repair shop.

1. Users: a customer, a mechanic, the person at the counter.
   Components: one for each repository of the data model, keeping it.
   An external system that sends text messages.
2. For each component, say what it can be asked to do: at least what
   the activities below need, with what each gives back, how it can
   end, and what it does to the records.
3. Activity "Get a bicycle repaired": from the customer bringing a
   bicycle in, through booking a job, the mechanic doing the work and
   using a part (which may be out of stock), the job being finished,
   the customer being told by text message, to the customer
   collecting the bicycle. Handle at least one operation that can end
   in more than one way.
4. Make `./vivace check shop.system` pass with no problems. Look at
   what is still open and at the suggestions, and act on those you
   think right.
5. Then make each of these mistakes in a copy, one at a time, and
   report exactly what the tool says: a step asking a component for
   something it cannot do; a step that gives an operation the wrong
   kind of thing; an operation that changes a record its component
   does not keep; a step naming an ending the operation does not
   have.

Then answer, using `./vivace show` and not by reading your file:
which steps use the stockroom, and what can the job sheet do that no
step uses?

# How to work

- Read only the three references and the two given files. Do not look
  for other documentation or source code.
- Run the tool as often as you like.
- Keep a log: each command, what it said when that was not what you
  expected, and what you changed.

# Report

1. The final `shop.system`.
2. How many runs of `check` it took, and each problem met, quoting
   the tool's message and saying whether the message was enough.
3. For task 5, the tool's exact messages.
4. The `show` commands used for the last question and their answers.
5. Anything in the references or the tool's wording that was unclear,
   misleading, missing or wrong; anything you wanted to say and could
   not; anything you had to phrase unnaturally. Be specific and
   critical: this tests the notation and the tool, not you.
