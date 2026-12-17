# Texts with more than one reading

An audit of every place where a reader of the prototype takes one of
several readings of a text, made on 2026-12-16 at the maintainer's
request after the rule "of two sentences a step's words fit, the one
with more words of its own is taken" was added without being put
first. Each case below was reproduced by running the tool, except
those marked *(from the code)*, which were read and not run; what
the tool said is quoted or summarised. The tables in §1 to §4 are the
state found; the ruling asked for in §5 was given as
[decisions.md](decisions.md) D49, and §6 says where each case stands
after it.

A case is one of three kinds.

- **Reported**: the author is told, as a problem or a suggestion.
- **Stated**: resolved by a rule the reference gives, and not told.
- **Silent**: resolved by a rule nobody stated: first match, longest
  match, order of writing, a fallback.

## 1. Steps and sentences (`lib/system.ml`)

| # | Text | The readings | What the tool does | Kind |
|---|---|---|---|---|
| S1 | A step's words fit two sentences of a participant: `lend {copy} to {member}` and `lend {copy} to {member} to read` | Either operation; in the first, the slot `{member}` swallows "the member to read" | Took the first written until this week; then the one with more words of its own. Said nothing unless a slot then held the wrong kind | Was silent. **Now reported** as a suggestion naming both sentences (interim, see §5) |
| S2 | Within one sentence, a slot can end in more than one place: `note {words: text} for {reason: text}` with `note "one for all" for "all for one"` | Four ways to cut at a `for` | Cut at the first `for`, inside the quotes; the error that followed spoke of `"one` not being text | Was silent and wrong. **Fixed**: words in quotes are never the sentence's own. Without quotes the first cut is still taken in silence |
| S3 | A step to a participant with no `can:`, whose words are nearly a fact: `the copy is lend to the member` | A fact misspelt; or free words | Free words. Only the absence of `[fact]` in `show` tells | **Silent** |
| S4 | A step to a participant with `can:`, whose words fit no sentence | A sentence misspelt; or free words | A problem: "is not something X can do" | Reported |
| S5 | A record where a plain value is taken: `tag {copy} as {member: text}` filled with `the member` | The member's record; or a text named "the member" | Took the record's key as the text, unchecked | Was silent. **Fixed**: a problem |
| S6 | Two slots of one record: `swap {copy} with {copy}`; in the body, `{copy}` | The first; the second | The first. The second cannot be named at all | **Silent**, and a gap |
| S7 | A name given by a step that is already a thing (`gives: the copy`) | The old thing; the new | A problem | Reported |
| S8 | *(from the code and the fifth trial)* A thing of `concerns:` named as a user is (`the patient`, with a user `patient`) | The person; the record | The record wherever a slot is filled; the user wherever a step begins. Never said | **Silent** (F34 raised it) |
| S9 | Several `WAY when:` conditions hold at once | Any of the ways | The first written | Stated |
| S10 | `WHO VERB WHOM: WHAT` with participants `desk` and `desk staff` | Where WHOM ends | The whole name before the colon; no clash found | Not ambiguous |

## 2. Values and conditions, plain form (`lib/expr.ml`, `lib/run.ml`)

| # | Text | The readings | What the tool does | Kind |
|---|---|---|---|---|
| E1 | After `where`, a word that is both a field of the record and a possible value: `notes where state = done` when the record also has a field `done` | The field; the value | The field. In quotes, the value | Stated; nothing is said when both readings were possible. **Silent in effect** |
| E2 | `and`, `or`, `not`, `is`, `where`, `includes` inside a value: `name = Ana and Lima` | One value; two conditions | Two conditions; the second, "Lima", is then refused as not a condition | Reported, by its consequence |
| E3 | `today`, `missing`, `3 days` meant as text | The word; the day, no value, a span | The day, no value, a span. Refused where the field's type is known and differs; `phone = missing` on an optional text field takes the value away | Stated; **silent** for `missing` into an optional field |
| E4 | `B-104 / 2026` | One value with a slash in it; a key of two parts | A key of two parts | Stated |
| E5 | `1.0 = 1`, `m-7 = M-7` | Equal or not | Equal: numbers as numbers, text without capitals | Stated |
| E6 | *(from the code)* In `expect:`, a line that is both the name of a question of the data model and an expression | The question; the expression | The question | **Silent** (unlikely: a question would have to be named `loans`) |
| E7 | *(from the code)* In a scenario, `the NAME:` that is both a thing of `concerns:` and a plain value some step names | The record; the value | The record | **Silent** |
| E8 | *(from the code; D6 is the same choice, and was run)* `change note line 3` with records `note` and `note line` | The note "line 3"; the note line "3" | The longer record name | **Silent** |

## 3. The data model in words (`lib/data.ml`, `lib/registry.ml`)

| # | Text | The readings | What the tool does | Kind |
|---|---|---|---|---|
| D1 | `state is not done` where `not done` is one of the field's values | Is not "done"; is "not done" | Is not "done". In quotes, the value | **Silent** |
| D2 | `tags includes a, b`; a cell `a, b` in a set of text | One value with a comma; two values | Two values in a cell; one in a question | **Silent**, and the two disagree |
| D3 | `state is before lunch` where `before lunch` is a value | The value; a date comparison | A date comparison, refused because the field is not a date | Reported, by its consequence |
| D4 | Two records with one name or plural: `a bus` and `a bu`, both `buss` | Either record | The first written | Was silent. **Fixed**: a problem |
| D5 | Two `.data` files beside a system that both begin `data Library records` | Either file | The first by file name | Was silent. **Fixed**: an error naming both |
| D6 | `remove the note line 3` with records `note` and `note line` | As E8 | The longer record name | **Silent** |
| D7 | `done is done` where `done` is a field and a value | Field against field; field against value | Left a field, right a value, always | Stated (a question compares a field with a value) |

## 4. Plans and facts (`lib/pex.ml`, `lib/model.ml`, `lib/domain.ml`, `lib/registry.ml`)

Audited by a second pass, every case run; three were run again by
hand (P13, P11, P4) and agreed. 44 cases: 33 silent, 7 reported, 4
stated. The inputs are in `docs/ambiguity-inputs/pex/`. The silent
ones that change what a plan means are in bold.

**Reading a fact sentence**

| # | Text | What the tool does | Kind |
|---|---|---|---|
| P1 | **One name in two kinds, with a form of fact for each** (`X is dug over`, X a bed and a crop) | The form declared first; the domain check says "no two read alike" | Silent |
| P2 | **A value word that is also another form's own words** (`X is sown`; `sown` a size) | The form declared first | Silent |
| P3 | **A value beginning `not `** against a denial (`X is not small`) | The statement of "not small", not the denial of "small" | Silent |
| P4 | Names and words in a fact match without regard to capitals or spaces; the reference says "exactly as declared" | Accepted | Silent, and against the reference |
| P5 | **A fact written by hand that reads as a comparison of a named value** (`the length of X is at least 3`) | The hand-written fact; the comparison is never made | Silent |
| P6 | **A value word `known`** against `NAME is known` | "Some value is stated" | Silent |
| P7 | A slot that could end in two places (things `A`, `B`, `A is next to B`) | The longest declared name first | Silent |
| P8 | A thing declared twice, or in two spellings | The first | Silent |
| P9 | **`1`, `1.0`, `03`** | Different facts, equal in comparisons | Silent |
| P10 | **Text in quotes** | Capitals ignored in comparisons, kept in facts | Silent |
| P11 | `2.9 days before`; `-5 days before` | 2 days; 5 days after | Silent |
| P12 | `0x10 days after`, `tries: 0b11` | Read as 16 and 3 | Silent |
| P13 | A sentence that is no fact: which form is blamed | The first that fits loosely, sometimes the wrong one | Reported, misleadingly |
| P14 | A comma inside quotes or a number (`"a, b"`, `1,000`) | Splits the line into two facts | Reported, misleadingly |
| P15 | `#` after a space, inside a name, a check or quotes | A comment begins: `by Plan #2` is the way "Plan" | Silent |
| P16 | `needs: nothing` when the domain has a fact `nothing` | The keyword | Stated; the clash is not |
| P17 | `and`, `or` between facts | Refused | Reported, stated |

**The structure of a plan**

| # | Text | What the tool does | Kind |
|---|---|---|---|
| P18 | An outcome named as a fact | The fact is its `done when` | Stated |
| P19 | An outcome named as nearly a fact (`Z is dug over`, Z not declared) | A free name; only "does not say when it is done" | Reported, weakly |
| P20 | **A name that is a fact, and a `done when:` that says another** | The name's fact is dropped | Silent |
| P21 | Two outcomes named by one fact in two spellings | Both kept | Silent |
| P22 | **A line given twice** (`done when:`, `needs:`, `check:`, `due:`...) | The last wins for some, others add up | Silent |
| P23 | Two `plan` lines; two `domain:` lines | The last; the first | Silent |
| P24 | **`rules: strict, not strict`** | The later word | Silent |
| P25 | **`known:` with a fact and its denial** | The first listed | Silent |
| P26 | **A kind whose plural begins `goal `, `plan `, `outcome `** | The line is read both as things and as a goal or title | Silent |
| P27 | A kind whose plural is `must` or `should` | The domain is sound; the things can never be declared | Silent |
| P28 | Two plurals that differ in capitals | The first kind | Silent |
| P29 | A kind named `date`, `number` or `text` | The built-in value wins | Silent |

**The domain document, and finding files**

| # | Text | What the tool does | Kind |
|---|---|---|---|
| P30 | `not so:`, `about:`, `called:`, `domain:` given twice | The last | Silent |
| P31 | A value kind given twice | The first list is used, both are shown | Silent |
| P32 | Brackets in a kind (`a(b)(c)`, `person (people) of note`) | Taken whole, or cut at the first `(` | Silent |
| P33 | Keywords and event verbs in any capitals, and unlisted spellings (`canceled`) | Accepted | Silent, harmless |
| P34 | Two sentences that read alike, a kind given twice, a kind that is also a value | Refused by the domain check | Reported |
| P35 | A domain file beside the plan with the name of a shipped one | The one beside | Stated; not said which was used |
| P36 | `domain: Garden` | Sound as a domain; not found by a plan (lookup is in lower case) | Silent |
| P37 | A line beginning `domain:` anywhere, at any depth | The first is the plan's domain | Silent |
| P38 | Any line beginning `history of ` | The file is taken for a history | Reported, as an unrelated error |
| P39 | A history with two `plan:` lines | The first | Silent |

**A history**

| # | Text | What the tool does | Kind |
|---|---|---|---|
| P40 | Two ways of one name; a way and an outcome of one name | "Say which"; told apart by the verb | Reported; stated |
| P41 | **Two ways of one name that the plan no longer has** | The first is ended, the other stays | Silent |
| P42 | **`ana` and `Ana` as who did it** | Two people, which gets round `independent` | Silent |
| P43 | `2027-02-31` as an event's date | Accepted; refused in a fact | Silent |
| P44 | A way's name with `"` in it | Cannot be named in a history | Reported |

The plan and fact readers are the oldest code and have the most
silent cases. The groups of §5 cover them: P1, P2, P5, P6, P8, P21,
P26 to P29, P41 are between two things declared (a); P3, P19, P20
are between something declared and free text (b); P14, P15, P32,
P44 are where a value ends (c). Two further groups appear only
here:

**(d) A thing said twice** (P22 to P25, P30, P31, P39).
*Recommended:* a line that may stand once is a problem when it
stands twice; a fact and its denial under `known:`, or a rule and
its opposite, is a problem. No "last wins".

**(e) One value written several ways** (P4, P9 to P12, P42, P43).
*Recommended:* one rule for each kind of value, in one place, used
by every reader: names without regard to capitals or spacing
everywhere (and the reference corrected to say so), people's names
included; a number is its value, so `1` and `1.0` are one fact; a
date must exist; whole days only.

## 5. What is asked of the maintainer

The cases fall into three groups, and the recommendation differs by
group.

**(a) Between two things the author declared**: two sentences, two
slots, two records, two files, a thing and a user of one name (S1,
S6, S8, E7, E8, D4, D5, D6). The author wrote both and can rename
either.

- Option 1: refuse. Two declarations that some text could mean both
  are a problem *where they are declared*, before any text does.
- Option 2: a stated order (longest, first), reported as a
  suggestion each time it is used.
- Option 3: a stated order, unreported.

*Recommended:* option 1. It is found once, at the declaration, with
both named; nothing downstream needs a tie-break; and it is the rule
a generated grammar will need anyway (a grammar-to-model mapping
whose two rules match one text is a fault of the mapping). Cost: the
paired sentences of the fifth trial (`register ... born ...` and
`... with phone ...`) are refused until one is reworded, or until a
slot may be left unfilled (data-record.md R16.3, approved), which removes
the need for the pair.

**(b) Between something declared and free text**: a word that is a
field or a value (E1, D7), a keyword or a value (E3, D1, D3), a fact
or free words (S3).

- Option 1: the declared reading always wins, by a stated rule, and
  quotes always give the other. Nothing is said.
- Option 2: as 1, and when the other reading was *also possible
  here* (the word is one of the field's own values; the words are
  one edit from a fact) the tool says so, as a suggestion.
- Option 3: refuse whenever both are possible; quotes or a marker
  required.

*Recommended:* option 2. Option 1 is what there is now and it is how
`state is not done` reads wrong without a word; option 3 makes
ordinary text heavy for cases that are rare. For S3, a step whose
words are close to a fact is pointed out; a step is free words only
when it is far from every fact.

**(c) Where a value ends**: a comma, a slash, a colon, the cut of a
slot (S2, E2, E4, D2).

*Recommended:* one rule everywhere: a value containing a separator
or a word of the language is written in quotes, and inside quotes
nothing is read. The readers do not agree on this today (D2); they
should share one tokenizer. A slot in a step that can be cut in more
than one place, with no quotes, is a problem naming the cuts.

**The order of work, if approved.** The system and data readers
first, with the increment in hand (the new parts are built to the
rule from the start); the plan and fact readers in the next P/Ex
iteration, with F23, since most of their cases need a message
reworded and a pinned output changed.

**And as practice:** a tie-break is a decision of notation. None is
added without being put first; each reader's choices are listed in
this file and pinned in a test.

## 6. After the ruling (D49)

Ruled: (a) refuse at the declaration; (b) refuse whenever both
readings are possible, to be compared later with "take the declared
reading and say so"; (c), (d), (e) as recommended. Built for the
system, data and expression readers; pinned in `test/system.t`
("More than one reading", "Nothing is chosen between two readings",
"A line that is said once") and `test/data.t`.

| Case | Now |
|---|---|
| S1 | A problem where the two sentences are declared; the longer-sentence rule is withdrawn |
| S2 | Quotes are respected; a slot that can still be cut in more than one place is a problem listing the readings |
| S3 | A problem when the words are one word from a fact, or part fact and part not. In quotes: only words |
| S4, S7, S10 | As before |
| S5 | A problem |
| S6 | A problem where the sentence is declared. Named record slots would lift it; not built |
| S8 | Stated, on a second look: `concerns: the ROLE` is how the reference says a user is also a thing |
| S9 | Stated: the first written. Not changed; it is a rule of order the reference gives |
| E1 | A problem when the word is both a field and one of the compared field's values. `this.FIELD` or quotes say which |
| E2, E4, E5 | As before |
| E3 | A problem when the word is one of the field's own values. Into an open text field the word keeps its stated meaning, and quotes give the text |
| E6 | A question may not be named as a question is written, so the clash cannot be declared |
| E7 | Cannot arise since S5: a thing cannot fill a plain slot |
| E8, D6 | A problem where the two records are declared |
| D1 | A problem: write `is "not done"` or `is not "done"` |
| D2 | In a question a comma outside quotes is refused. A cell is still cut at commas outside quotes, as the reference says |
| D3, D7 | As before |
| D4, D5 | Problems |
| Said twice | `about:`, `data:`, `domain:`, `started by:`, `record of:`, `does:`, `ends:`, `gives:` twice in one place: a problem. A fact beside its denial under `needs:` or `achieves:`: a problem |
| P1, P7, P8 | A problem where the things are declared, and where a sentence then has two readings; the message shows each reading with its things in brackets |
| P2, P3, P5, P6 | Problems of the domain: a value word that makes two sentences read alike; a value beginning `not ` beside the value; a hand-written sentence that a `called:` value gives |
| P4 | Stated in the reference: names match without regard to capitals or spacing |
| P9 | A number is its value in a fact as in a comparison: `1` and `1.0` are one fact |
| P10 | Text is compared as written, capitals included |
| P11, P12 | Days are figures only: `2.9 days`, `-5 days`, `0x10 days`, `tries: 0b11` are refused |
| P13 | The form blamed is the one with fewest slots that do not fit. Still a guess when no form fits well |
| P14 | A comma inside quotes does not cut. A lone number between commas (`1,000`) is refused |
| P15 | `#` inside quotes is text. `#word` in the middle of a line is refused; `# ` begins a comment |
| P16 | A domain may not have a fact `nothing` |
| P17, P18, P33, P34, P40 | As before |
| P19, P20, P21 | Problems. A name in quotes is only a name |
| P22 to P25 | Problems: said once, and no fact beside its denial |
| P26 to P32 | Problems of the domain |
| P35 | Not changed: the domain beside the plan is used, and the message of a faulty domain says where it was found. A sound plan does not say which was used |
| P36 | The file is found whatever its capitals; the name is compared likewise |
| P37, P38 | Read at the top of the file only; a history is a file whose first line begins `history of` |
| P39 | A problem |
| P41 | Reported in the record: say which, with `for "OUTCOME"` |
| P42 | One person |
| P43 | Refused: an event's date is a day that exists |
| P44 | A way's name may stand in quotes in the plan; a quote mark inside a name is still refused |

Pinned in `test/ambiguity.t`. The audit's own domain
(`ambiguity-inputs/pex/g.domain`) is now refused as a domain, so
the test uses a sound copy of it.

Still to do in these readers: one tokenizer shared by all of them.
What a near fact is, is a measure chosen in building (the words left
when the names of things are set aside differ from a fact's own
words by one word, and there are at least two); it is pinned and can
be moved.

