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

D17 settled the two questions of the
third trial, and both are built. Open to correction without blocking:
the notation of `rules:` (D15), the three choices behind "in doubt"
([domains/pex.md §12.1](domains/pex.md#121-in-doubt-as-built)).

D29: what an activity is and where facts come from; built as two
rules, a suggestion, guidance in the reference and a new example.

D30: a fact said once. Built: a step's words read as a fact, `holds:`
by kind, a system's own `facts:`, a user bound to a thing in
`concerns:`. Not yet tried on a reader; the next trial should be on
this.

D31: `to be decided:` and `does:` are built. Reasoning about single
facts (`holds:`, "Goals not guaranteed") stops where it is and waits
for the data and logic metamodels; nothing more is built on it.
Open to correction: `concerns:` (D28); the default for
`when` blocks and `goes to:` (D27); `gets from`, `sets in`, the words
for an open place (D25); the notation's word `domain`. From D23:
whether `due:` should read `must be done by:`.

**Backlog for the system model**, from the maintainer's notes of
2026-12-15 ([domains/system.md §10](domains/system.md#10-direction-for-discussion-2026-12-15)):
activities as an imperative language; capabilities on components;
inner components and private activities; undecomposed components as
functions and state, with a library of repositories; modules; other
words for elements (organization unit, subsystem).

D35, D36: data model iteration 1 is built and tried.

D38: data model increment 2 is built and tried.

D39, D40: two-way relationships and declared removal are built; no
synonyms or shorthand for now. D41: lifecycle rules are not a type's to state.

D42: `belongs to` is built, the removal phrases are withdrawn and
`immutable` goes after the type.

D43: data model increment 3 is built and tried: a system names a data
model, components keep repositories and say what they can do, and
steps are checked against that. D44: the notation stands, and an
operation says what it makes true.

D45: the four recommendations for increment 4 are approved.

D46: the model's engine stands apart from the reader, the new parts
are in a plain form, and increment 4 is built: the answer of a step,
operation bodies, scenarios.

D47: the five proposals after the trial of increment 4 are approved
and built: one expression language for the plain form, bodies
checked with nothing run, numbered keys, adding to a list held
inside, plain values in slots
([domains/data-record.md R15](domains/data-record.md#r15-increment-5-built-the-model-of-an-expression)).
Tried in the fifth system trial.

D48: the proposals after the fifth trial are approved, in the order
1, 5, 3 and 4, 2 of
[domains/data-record.md R16](domains/data-record.md#r16-asked-after-the-fifth-trial-questions-on-the-same-model-a-facts-meaning-optional-slots-a-scenario-of-one-operation-ruled-d48).
Of 1, questions are worked out on the one tree; their checks and
`today` are next. The audit of texts with more than one reading is
[ambiguity.md](ambiguity.md).

D49: a text with more than one reading is refused, not resolved.
Built for the system, data and expression readers
([ambiguity.md §6](ambiguity.md#6-after-the-ruling-d49)); the plan
and fact readers follow in the next P/Ex iteration, with F23. Held
for later: the comparison with "take the declared reading and say
so", once the metamodel is formally defined.

**In hand:** D48. Built: 1 (questions on the one tree, `today` in a
question) and 5 (a fact's meaning in the records, checked after an
operation's body runs;
[domains/data-record.md R17](domains/data-record.md#r17-increment-6-built-one-model-for-every-condition-what-a-fact-means-in-the-records)).
Also built: 4 (a scenario of one operation), 2 (a field of each of
a list, `where` over a list, a sum) and 3 (an optional part of a
sentence, D50). The sixth trial closed the increment (F56): clean on
the third run, the new parts usable at once, and four faults fixed.

D51: the proposals after the sixth trial, built in the order ruled:
a fact wherever a condition stands (and `needs:`, `achieves:` worked
out in a scenario); a list answer compared in order, and values in
the trace; what the scenarios left untested; a question in either
written form
([domains/data-record.md R20](domains/data-record.md#r20-increment-7-built-facts-in-conditions-needs-and-achieves-worked-out-what-no-scenario-tested)).
The seventh trial closed the increment (F58): sound after ten check
runs, every planted mistake reported, plain faults fixed.

D52: the eight proposals after the seventh trial, approved and built
([domains/data-record.md R22](domains/data-record.md#r22-increment-8-built-an-activity-refused-achieves-judged-on-the-records)):
an unmet need refuses the activity and can be expected; `achieves:`
judged on the records; a fact about the record at hand (`this`); a
named question inside another; a plain condition under `needs:`;
coverage of `when` blocks. Found on the way and fixed: F59. The
eighth trial closed the increment (F60): the new parts were used
correctly from the reference, plain faults fixed, and proposals put
([domains/data-record.md R23](domains/data-record.md#r23-asked-after-the-eighth-trial-records-held-inside-how-a-step-ends-conditions-under-needs-ruled-d53)),
ruled (D53).

D53: the proposals after the eighth trial, approved and built
([domains/data-record.md R24](domains/data-record.md#r24-increment-9-built-conditions-under-needs-and-achieves-a-scenario-decides-how-a-step-ends)):
conditions under `needs:` and `achieves:`, which need refused, names
checked with nothing run, a record held inside made in a body, how
a step with nothing to run ends. Not yet trialled.

The plan and fact readers under D49 (P1 to P44) are built, with
the report of F23 as D23 ruled (`test/ambiguity.t`, finding F61).
Trialled (`usability/pex-5`, finding F62): eight faults fixed,
eight points put to the maintainer in its `results.md`.

D54 rules on them; its built points are pinned in the same test.

D67: a position on persistence and relationships, ruled and built
([domains/system.md §14](domains/system.md#14-persistence-and-relationships-what-a-participant-knows)):
what each participant knows is worked out step by step; a field
that points gives an object, whole or known by what identifies it;
an answer is a copy; a scenario asks one store at a time. D68:
at the start only whoever starts an activity knows what it
concerns, and `(with WHO)` says who else has a thing. Finding F65.
Not yet trialled.

**Owed:** whether a limit that cannot yet be told should block a
start (D54 point 2); the maintainer's view of what was chosen in building D63, D65 and D66 (listed in domains/system.md §13.2 to §13.4);
the maintainer's view of what was chosen in building D67 and D68 and of the open points (domains/system.md §14.4, §14.6; decisions D68);
what a step passes beyond what identifies a record, and a list of what cannot be checked (D67, not built);
an example set that applies an operation (D56, not built);
a trial of increment 9 and of operations written in the data model. Standing evidence, three trials long:
the two written forms of a condition that do not mix, which the
grammar-to-model mapping (D46) would remove.

**Next (D32):** the data model domain (types, collections, what a component
keeps) and with it opening up components; the logic side of the fact
notation (rules, "every");
"for each".

## 3. Done

| Date | What | Record |
|---|---|---|
| 2026-12-14 | Set-up: charter, decisions D1 to D9, the scaffold, CI, the `vivace` cloud environment, the P/Ex proposal | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iterations 0 and 1: the Trip and Website domains; a plan that can be checked; the first notation; the first agent trial (five of five tasks done; `usability/pex-1/results.md`). Changed from the proposal: both kinds of breakdown and three levels of detail for ways (D10); findings F1 to F7 and debts H1 to H3 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iteration 2: a history of events beside the plan; state worked out from it; `status`, `next`, `order`, `waits`, `holds`, `--as-of`; retries, `tries:` and `ruled out`; fact descriptions; the second agent trial (four of four tasks done; `usability/pex-2/results.md`). Changed from the plan: the plan document is not yet read as events (moved to iteration 4); `vivace log` dropped. Decisions D12, D13; findings F8 to F13; debt H4 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iterations 3 and 4: `check:` with `confirmed` and `rejected`; facts shown as given, observed, checked or only claimed; the rules `strict` and `independent`; `story`; work finished on a lost fact is in doubt; a change to the plan as an event naming its version; `propose`; the third agent trial (two of two tasks done; `usability/pex-3/results.md`). Not built: a proposal for one outcome alone; marking work only started on a lost fact. Decisions D14 to D16; findings F14 to F18; debts H5, H6 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | D17 built: a choice holds across a change of plan; exit codes report only what can be fixed. One state read by every view (F18): `relied_on` and `reading` in `lib/pex.ml`; every pinned output unchanged, and the agreement of `status`, `waits` and `order` pinned with and without `strict`. Not done: adding a kind of standing still touches the standing and the analysis separately | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | Data model iteration 1: a domain is a document (`domains/`, `lib/model.ml`), checked by `vivace check`; Trip and Website ported with every pinned output unchanged; a domain beside its plan; lookup by a list of resolvers; the first trial (a domain and plan right at the first attempt). Not tested: the failure messages on a reader. D18; findings F19, F20; debt H1 paid | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | Data model iteration 2: facts that carry values (date, number, text, one of a list of words); `at most one`, on values and on things; named values, `is known` and comparisons; a new value replaces the old and unsettles work finished on it; Trip extended; the second trial (task done at the first attempt; seven faults found and fixed). Not fixed: doubt depends on how the history was written; nothing looks forward from a changed value; numbers written two ways. D19, D20; findings F21, F22; debt H7 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-14 | P/Ex iteration 5: `must:` and `should:` on an outcome or the plan; `due:` with a date, a named date, or days before or after; late, held up, done late, due; rules and limits scoped in one place; the fourth trial (three of five wishes said as meant; five faults, three fixed). Not fixed: work under way hidden on a stopped or done outcome; a deadline judged on the record's date; no soft deadline; differences between versions ignore limits. D21, D22; findings F23 to F25 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D23 built: days before and after in date comparisons; `should be done by:`. System model iteration 1: a system as a document (`lib/system.ml`), users, components, external systems, activities as steps with `asks` and `tells`; `check` with what is open; `show` for the system, a participant, an activity; three examples; the first trial (both tasks done at the first attempt; eight faults, seven fixed). Not tried: the mapping to plans; error messages on a reader. D23, D24; findings F26 to F28; debt H8 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D25 built: `calls`, `gets from`, `sets in`, `updates`; any place `unknown` or `to be decided` with a note; a fourth example, Lockers, as one long workflow with a declared timer. Recorded and not built: the domain model behind a system; incremental development as a facet of any model. D25; findings F29, F30 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D26 built: `WHO chooses:`, `WHO repeats until WORDS:`, `in any order:`; a participant who acts in a way of a choice without being told is pointed out. Terms recorded. Not built: how a step ends | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D27 built: `ends:`, `when WAY:` blocks ending `stops`, `continues` or `goes to: ACTIVITY`; where an activity can finish; the check of who knows a branch extended to endings. `docs/domains/data.md` renamed `metamodel.md`. Recorded: gaps belong in a facet metamodel (debt H9) | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | System model increment 3 (D28): `domain:`, `concerns:`, `needs:`, `achieves:`, `carries:`, `holds:`; each fact achieved must be carried to a component that holds it on every way through, or it is flagged; `lodging.domain` beside the Stays example. Not built: anything checked of `needs:`; following `goes to:` | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | The second system trial: a library service written with a domain, failures and choices, right at the first attempt; ten faults, seven fixed. Findings F31, F32 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D29: a user holds nothing and a fact carried to a user has reached them; a one-step activity draws a suggestion; guidance in the reference; the hold written as one activity (`examples/systems/library.system`). Findings F33, F34 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D30 built: a step's words are read as a fact when they are one (`[fact]` in `show`); `holds:` by kind; a system's own `facts:`; `concerns: the ROLE (a KIND)`. Library and Stays rewritten without `carries:`. Not done: a trial on a reader; any check of the binding. Debt H10 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D31 built: a named open question under `to be decided:`, listed once with the lines that wait on it; `does: ACTIVITY`. Reasoning about single facts paused | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | Data model domain, iteration 1 (D35, D36): `NAME.data` documents (`lib/data.ml`): records, fields, lists, sets and maps, `told apart by:`, pointing or holding inside by rule, `a private copy of X`, `immutable`, `record of: KIND`; example sets as tables and blocks, checked; `check` and `show`; Library and Stays; the first trial (sound at the third check; eight faults, seven fixed). Not built: examples in files of their own; any use of `immutable` | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | D37 built: `identified by:` (compound, and several lines for secondary keys), `unique` on a field, each checked across an example set; a table beneath a field | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-15 | Data model increment 2 (D38): `repositories:`; questions with conditions, named and asked with `vivace ask`; example sets that begin as another and are changed; `expect:` and `refused:`, both checked; `immutable`, identity and pointers enforced on changes; the second trial (accepted at the first check; eight faults, all addressed) | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | D39 built: the other way along a pointer, declared on the record pointed to (`every bicycle whose owner is this customer`), usable in questions | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | D40 built: what a removal does to a record that points, said on the field (`removed with the RECORD`, `cleared when the RECORD is removed`); refusal otherwise | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | D42 built: `belongs to` (removed with its owner); the removal phrases of D40 withdrawn; `immutable` after the type | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | Data model increment 3 (D43): `data:` on a system; `keeps:` and `can:` beneath a component; operations as sentences with record slots, with `gives:`, `ends:`, `adds:`, `changes:`, `removes:`, `reads:`; steps checked against them; examples gathered in `examples/systems/` | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | The third system trial (`usability/system-3`): a repair shop's system with operations, sound at the second check; overlapping sentences, two messages and `show` fixed after it (F41 to F44) | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | D44 built: `makes true:` beneath an operation; a step naming the operation carries those facts; a component holds what its operations make true and every fact about the kinds it keeps | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | Data model increment 4 (D45, D46): the engine (`Data.add`, `change`, `remove`) apart from the reader; `gives: the NAME` beneath a step; operation bodies in a plain form (`WAY when:`, `does:`); `scenario NAME` run by `check` against an example set, shown step by step (`lib/run.ml`) | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | The fourth system trial (`usability/system-4`): bodies and two scenarios written and passing; after it, values that cannot be worked out are refused, goals and `makes true:` may speak of a step's answer, a broken run is one problem (F45 to F48) | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | Data model increment 5 (D47): one expression language for the plain form (`lib/expr.ml`), read once, checked with nothing run, worked out on the engine; `numbered from` on a field; `add RECORD to {SLOT}.FIELD`; plain values in slots, given by a step or a scenario; the repair shop as a second example with scenarios | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-16 | The fifth system trial (`usability/system-5`): a clinic's operations, activity and two scenarios, clean at the fifth check; five of six planted mistakes found with nothing run. After it: the longer of two fitting sentences is taken, a plain value may be `missing`, a list held inside is counted and shown, nothing is run while a body has a problem (F49 to F52) | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-17 | D49 for the plan and fact readers (P1 to P44): two readings refused in facts, names, values, lines said twice, comments, domain lookup and histories; work under way reported apart from standing (D23 item 3, F23). One example line changed. Not trialled. Finding F61 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-17 | The ninth trial (`usability/pex-5`): a garden's domain, plan and history, sound in 13 checks; eight of thirteen planted mistakes reported well. Fixed after it: limits worked out from recorded values, names with no value of the domain, a fact-named outcome with more conditions, four messages. Finding F62 | the branch `claude/dreamy-cerf-apf9g4` |
| 2026-12-17 | D54 built: one name in two kinds refused; a limit that keeps its own outcome from starting is a problem; every refused `#` line in one run; `check:` shown in `status`; remarks for texts that differ in capitals and for a second way started | the branch `claude/dreamy-cerf-apf9g4` |
