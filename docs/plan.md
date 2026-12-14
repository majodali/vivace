# Plan

How this project plans its work, and the plan itself. It is written in
the shape of the Planning/Execution model ([domains/pex.md](domains/pex.md)),
so that moving it into P/Ex (iteration 7 there) is a transcription.

## 1. The discipline

**Three levels.**

| Level | What it is | Where it lives | Who decides it |
|---|---|---|---|
| Vision | What a domain's model is meant to become | The domain's specification, §1 | The maintainer |
| Iteration | A set of outcomes that together show one capability, in one domain | The domain's specification, and §2 below while it is current | Proposed by whoever does the work; accepted by the maintainer |
| Slice | One change that builds and passes, toward one outcome | A commit or a pull request | Whoever does the work |

**Rules.**

1. **Outcomes, not tasks.** An iteration is stated as what will be
   true when it ends. How to get there is chosen during the work.
2. **Every outcome names its validation.** An example with pinned
   output, a test, an agent trial with its measure, or the maintainer's
   review. An outcome with no validation is not planned yet.
3. **Detail only what is next.** The current iteration is planned in
   full. The next is outlined. Later ones are a line each, and are
   expected to change.
4. **One iteration in progress at a time**, across all domains.
   Iterations of different domains are interleaved by dependency and
   priority, never run together.
5. **A dependency on another domain is stated, and stood in for.** When
   an iteration needs something a later domain will provide, the plan
   says what stands in until then, and the stand-in is listed as a debt
   in [findings.md](findings.md).
6. **Decisions come before the build.** An iteration's open questions
   of semantics and notation are put to the maintainer with the
   iteration's proposal. It starts when they are answered.
7. **An iteration closes with a review.** Its validations are run and
   their results recorded. Findings are written. The specification is
   brought into line with what was built. The next iteration is
   replanned from what was learned, and the maintainer is told, in this
   order: what is asked of them, what now works, what was learned, and
   what the plan is now.
8. **The plan records what happened.** A closed iteration stays in §3
   with its date, its pull requests and what changed from its proposal.
   A plan that was wrong is corrected by a new entry, never by
   rewriting the old one.
9. **Scope is cut before quality.** When an iteration runs long, an
   outcome is moved to a later one. A validation is never dropped to
   finish.

**Each domain** has a vision for a mature and generally useful model,
is delivered in increments, need not be finished within this project,
and takes on a representative set of its harder features, so that no
model here is a toy (D8).

## 2. Now

**Waiting on the maintainer:** how the history comes to know that the
plan changed
([domains/pex.md §12.2](domains/pex.md#122-a-change-to-the-plan-proposed)),
which blocks the rest of iteration 4. Open to correction without
blocking: the three choices behind "in doubt" (§12.1) and the notation
of `rules:` (D15).

**Built: P/Ex iteration 3, validation** (approved D14; questions ruled
D15). Its trial runs with iteration 4's.

| Outcome | Validated by | State |
|---|---|---|
| Every command reads one derived state (F13) | The disagreeing outputs of trial 2, pinned as agreeing (`test/history.t`) | Done |
| The story of an outcome can be asked for (F12) | What was tried for Ben's passport, pinned | Done |
| An outcome can state how it is validated; a verdict is recorded with its author | A hotel reservation claimed, then confirmed in one history and rejected in another, pinned | Done for ad hoc; formal is observation only (F14) |
| Every report separates claimed from checked, and lists what nobody has checked | The status, pinned | Done |
| A plan or a node can be strict, and can ask for an independent check | Pinned in `test/history.t`: both rules on the plan, on one outcome, lifted, and broken | Done |
| The notation is usable by someone who did not design it | An agent trial | With iteration 4's (D15) |

**In progress: P/Ex iteration 4, replanning**, shaped by F11.

| Outcome | Validated by |
|---|---|
| A fact that stops holding puts in doubt whatever was finished on it | Ben's leave withdrawn: the dates and the hotel shown as in doubt, with the chain of reasons; settled by a later look. Pinned in `test/history.t`. **Done**, except work only *started* on the lost fact, which is not yet marked |
| A change to the plan is an event, worked out by comparing the edited plan with the history | The Tokyo plan edited mid-way; the same state from the edited document and from its events |
| A proposal for an open outcome is checked before it is accepted | A cancelled flight repaired; an agent trial of the propose kind |

**Before iteration 5:** a first iteration of the data model domain.
Constraints (F10) and formal validation (F14) both need facts with
values.

## 3. Done

| Date | What | Record |
|---|---|---|
| 2026-12-14 | Set-up: charter, decisions D1 to D9, the scaffold, CI, the `vivace` cloud environment, the P/Ex proposal | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iterations 0 and 1: the Trip and Website domains; a plan that can be checked; the first notation; the first agent trial (five of five tasks done; `usability/pex-1/results.md`). Changed from the proposal: both kinds of breakdown and three levels of detail for ways (D10); findings F1 to F7 and debts H1 to H3 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iteration 2: a history of events beside the plan; state worked out from it; `status`, `next`, `order`, `waits`, `holds`, `--as-of`; retries, `tries:` and `ruled out`; fact descriptions; the second agent trial (four of four tasks done; `usability/pex-2/results.md`). Changed from the plan: the plan document is not yet read as events (moved to iteration 4); `vivace log` dropped. Decisions D12, D13; findings F8 to F13; debt H4 | the branch `claude/dreamy-cerf-apf9g4` |
