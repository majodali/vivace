# System model trial 1: writing a system and reading one

2026-12-15. Two fresh agents, each given the reference
(`docs/reference/system.md`), the tool and a task. One run each. What
the first wrote is in `written/`.

## Result

**A, writing** (`task-a.md`): success. A parcel-locker service of
three users, two components, three external systems and five
activities was written from a paragraph of prose and passed `check` at
the first attempt, with nothing open. Four runs of the tool, no
failure. So the error messages were not tested on a reader.

**B, reading** (`task-b.md`): success. Four questions about the clinic
model were answered from `check` and `show` alone, without opening the
document, in about fifteen runs. The answers were right, and went
beyond the model in marked places ("what I cannot tell").

## What worked

- The two verbs and the three headings were used correctly without a
  mistake. Neither subject asked for another verb.
- `show FILE NAME` answered "what must this component be able to do"
  and "who relies on this component" directly.
- Reading found real gaps in a model its author thought finished: a
  goal about a patient whom no step reached; an `about:` promising
  "change" with no activity for it.

## What was wrong, and what was done

| # | Fault | Done |
|---|---|---|
| 1 | `check` said "Sound and complete" of a model that hid three branches in prose | Now "nothing is open at this level", with what is not checked |
| 2 | A goal spoke of a participant no step reached, and nothing said so | A suggestion; the shipped clinic example had three, now mended |
| 3 | `show NAME` left out empty sections, and absence was the answer | It now says "is told nothing, tells nobody" |
| 4 | "Who exchanges with whom" was in order of first appearance, one line per pair | One line per participant |
| 5 | "a external system" | Fixed |
| 6 | `--help` spoke only of plans | Fixed |
| 7 | The reference did not say whether an answer is a step, whether names mind capitals, or that a step may join any two participants | Said |
| 8 | `show` with an unknown name exits with 2, "could not be read" | Left: the exit codes have no value for "no such thing" |

## What could not be said

In order of how much was lost, from both reports:

1. **How a step ends, and what happens then.** No free compartment; a
   wrong code. Written into `about:`, where nothing reads it. Already
   the second increment.
2. **What a participant does alone.** "Works out which parcels have
   sat too long"; "the old code stops working".
3. **What sets an activity going other than a wish.** "Every night";
   "after seven days".
4. **Whether a step changes something or only asks.** `asks` covers a
   question and a request to change. The reader had to tell them apart
   from the words.
5. **By what means a step happens.** Through the system, or by voice.
6. **The things spoken of.** Parcel, compartment and code are in
   nearly every line and declared nowhere. The fourth increment.
7. **"Not decided".** The prose did not say who tells the depot. The
   writer chose the back office and the model shows it as settled.
8. **One per item**, and **one activity using another**.

## What a reader wanted to ask

- The way from one participant to another, and where it stops.
- Who relies on a participant through others.
- What a participant holds.

## Read

Top-level writing is easy enough that it shows nothing about error
messages. The notation's limit was reached within one paragraph of
ordinary prose, and what lay beyond it went into `about:` silently.
Findings F26 to F28.
