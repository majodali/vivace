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

**Waiting on the maintainer:** two questions from the third trial.

1. Should a choice recorded with `chose` survive a change of plan
   (finding F17)? Recommended: yes. A choice is state; a new version
   keeps the chosen way expected unless it removes that way or the
   history chooses again.
2. What should the exit code of `status` and `check` say about a
   problem in the past that nothing can fix? Recommended: 0. A past
   problem stays in every report; the exit code says whether there is
   something to do. Today `check` exits 0 and `status` exits 1.

Open to correction without blocking: the notation of `rules:` (D15),
the three choices behind "in doubt"
([domains/pex.md §12.1](domains/pex.md#121-in-doubt-as-built)).

**Next, outlined: one state, read by every view** (finding F18). Three
trials found views that disagree, each time for a new kind of
standing. Before any new P/Ex feature:

| Outcome | Validated by |
|---|---|
| The waits-on analysis reads the derived state directly; the re-encoding of state as a plan is gone | Every pinned output unchanged, and the disagreements of trials 2 and 3 pinned as agreeing |
| A new kind of standing is added in one place | Adding a trial standing in a test build touches one function |

**After that, to be decided with the maintainer:** a first iteration
of the data model domain (facts with values: F10, F14) before P/Ex
iteration 5; or the software system model.

## 3. Done

| Date | What | Record |
|---|---|---|
| 2026-12-14 | Set-up: charter, decisions D1 to D9, the scaffold, CI, the `vivace` cloud environment, the P/Ex proposal | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iterations 0 and 1: the Trip and Website domains; a plan that can be checked; the first notation; the first agent trial (five of five tasks done; `usability/pex-1/results.md`). Changed from the proposal: both kinds of breakdown and three levels of detail for ways (D10); findings F1 to F7 and debts H1 to H3 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iteration 2: a history of events beside the plan; state worked out from it; `status`, `next`, `order`, `waits`, `holds`, `--as-of`; retries, `tries:` and `ruled out`; fact descriptions; the second agent trial (four of four tasks done; `usability/pex-2/results.md`). Changed from the plan: the plan document is not yet read as events (moved to iteration 4); `vivace log` dropped. Decisions D12, D13; findings F8 to F13; debt H4 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iterations 3 and 4: `check:` with `confirmed` and `rejected`; facts shown as given, observed, checked or only claimed; the rules `strict` and `independent`; `story`; work finished on a lost fact is in doubt; a change to the plan as an event naming its version; `propose`; the third agent trial (two of two tasks done; `usability/pex-3/results.md`). Not built: a proposal for one outcome alone; marking work only started on a lost fact. Decisions D14 to D16; findings F14 to F18; debts H5, H6 | the branch `claude/dreamy-cerf-apf9g4` |
