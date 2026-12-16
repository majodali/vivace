# Texts with more than one reading

An audit of every place where a reader of the prototype takes one of
several readings of a text, made on 2026-12-16 at the maintainer's
request after the rule "of two sentences a step's words fit, the one
with more words of its own is taken" was added without being put
first. Each case below was reproduced by running the tool, except
those marked *(from the code)*, which were read and not run; what
the tool said is quoted or summarised. The ruling asked for is in §5 and in
[decisions.md](decisions.md), D48.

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

## 4. Plans and facts (`lib/pex.ml`, `lib/model.ml`)

Not yet in this file: the audit of the plan and fact readers was
still running when this was written, and is added as §6 when it is
done. The ruling asked for in §5 does not wait on it; the three
groups are the same.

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
slot may be left unfilled (data.md §16.3, approved), which removes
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

**And as practice:** a tie-break is a decision of notation. None is
added without being put first; each reader's choices are listed in
this file and pinned in a test.
