# P/Ex iteration 1: the first agent trial

Run 2026-12-14. Five fresh agents, one task each, one attempt each.
Every agent was given a folder holding the reference
(`docs/reference/pex.md` as it then was), the task, the `vivace`
binary, and the task's input file where it had one. The tasks are the
files beside this one.

## Results

| Task | Subject | Outcome | Checks run | Notes |
|---|---|---|---|---|
| Write (`write.md`) | default model | Success: sound on the first check | 1 | Open items were the ones the description leaves open |
| Write (`write.md`) | smaller model | Success: sound on the first check | 2 | Revised once on its own reading, not on a message |
| Repair, notation (`repair-notation.md`) | default model | Success: five reading errors fixed in one edit | 2 | Told to use the tool's messages alone; never opened the reference |
| Repair, meaning (`repair-meaning.md`) | default model | Success: four problems fixed in one edit | 2 | Never opened the reference; chose which need of the cycle to drop by judgment |
| Read (`read.md`) | default model | Seven of seven answers correct | 1 | Two answers hedged on points the reference did not settle |

## Limits of this trial

- One attempt per task. It shows that the tasks can be done, not how
  often.
- The subjects were told to stay in their folder. Nothing enforced it.
- The write task's description maps closely onto the domain's facts. A
  description further from them would test more.
- Whether a written plan "says what the description says" was judged by
  reading it. Both did, apart from the points under friction below.
- The repair subjects had the rest of the file as a model of the
  notation, which helps a repair more than it would help a first
  writing.

## Friction reported, and what was done

Acted on at once (commit of this record):

| Reported | Change |
|---|---|
| A need with no way was reported twice, once for the outcome and once for each way waiting on it | One item per outcome, listing what waits on it |
| The same unmet need was reported once per way that had it | One item per need, naming every way |
| The cycle message named the outcomes and no reasons; its arrow was undefined | It says "waits on", gives the need behind each link, and says one must go |
| No line numbers on check messages | `[line N]` where a message is about one place |
| "not one of this plan's travellers" gave no remedy | It says to correct the name or add it to the `travellers:` line |
| "has no way yet" did not show how to add one | It says to add `by NAME` |
| "the steps do not make that true" missed the common cause, a step whose `done when:` is too narrow | The message names that fix |
| `vivace` with no arguments exited 2; exit codes were undocumented | Exits 0 and prints the codes |
| The reference did not say that a way's needs hold back its steps, that names may be several words, how a known-false fact is written, or what leaving out `or others` means | Added to the reference |

Recorded as findings F1 to F7 in `docs/findings.md`, for decision or
for a later iteration.
