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

**Waiting on the maintainer:**

1. Finding F1: allow `outcome NAME` at the top of a plan, keeping
   `goal` for what the plan exists for? Recommended.
2. Acceptance of P/Ex iteration 2 as outlined below.

**Next: P/Ex iteration 2, history and state.**

| Outcome | Validated by |
|---|---|
| A plan and everything that happens to it are one history of events; the plan document is read as its first events | The Tokyo plan plus a recorded history; the same state from the document and from its events |
| Each outcome and way has a lifecycle, derived from the history | The status pinned after each event of the example |
| An event the state does not permit is refused, in the plan's words | A way started before its needs hold; a finish with no start |
| Readers can ask the plan questions (F2): what can start now, in what order, what an outcome waits on, what a fact holds up | The read trial's seven questions answered by commands, pinned |
| Fact forms carry a description (F5) | `vivace domain` output, pinned |

Open before it starts: the notation for events, and whether the
history is a file beside the plan or one file with it. A proposal
comes with the iteration's first slice.

**Outlined after that:** P/Ex iterations 3 and 4 (validation,
replanning). Before iteration 5, decide whether the constraints domain
or the software system model is interleaved first.

## 3. Done

| Date | What | Record |
|---|---|---|
| 2026-12-14 | Set-up: charter, decisions D1 to D9, the scaffold, CI, the `vivace` cloud environment, the P/Ex proposal | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iterations 0 and 1: the Trip and Website domains; a plan that can be checked; the first notation; the first agent trial (five of five tasks done; `usability/pex-1/results.md`). Changed from the proposal: both kinds of breakdown and three levels of detail for ways (D10); findings F1 to F7 and debts H1 to H3 | the branch `claude/dreamy-cerf-apf9g4` |
