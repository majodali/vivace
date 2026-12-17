# Writing a domain

A domain says what a plan can be about: the kinds of thing there are,
and the facts that can be stated about them. A plan names its domain,
declares its things, and writes its needs and outcomes in the domain's
facts. See [the plan reference](pex.md) for plans.

## The shape of a domain

```
domain: garden
about: growing things in beds, through a season

kinds: bed, crop, person (people)

facts:
  {bed} is dug over
    about: The soil of the bed is turned and free of weeds.
    not so: {bed} is not dug over

  {crop} is sown in {bed}
    about: Seed of the crop is in the ground in that bed.
    not so: {crop} is not sown in {bed}

  the tools are sharpened
    about: Every cutting tool has been sharpened this season.
    not so: the tools are not sharpened
```

Indentation shows what belongs to what. Use spaces. `#` starts a
comment, as in a plan.

A domain is refused where a plan over it could be read two ways:
two sentences that read alike, also once a value word is put in a
slot (`{bed} is {size}` beside `{bed} is sown`, with `sown` a
size); a value beginning `not ` beside the value it would deny; a
sentence written by hand that a `called:` value already gives
(`the length of {bed} is at least {number}`); a kind named `date`,
`number` or `text`; a plural that begins a line of a plan (`goal`,
`plan`, `outcome`, `must`, `should`, `by`, `history`); a fact that
reads `nothing`. `domain:`, and under a fact `about:`, `not so:`
and `called:`, are said once. The file of a domain is found
whatever the capitals of its name.

| Line | Meaning |
|---|---|
| `domain: NAME` | The domain's name: one word, in lower case. Required |
| `about: ...` | One line on what the domain covers |
| `kinds: bed, crop` | The kinds of thing. A plan lists its things under the plural, `beds: North bed`. The plural is the name with an s unless given in brackets: `person (people)` |
| `values:` | Kinds of value that are one of a list of words, each on its own line beneath: `size: small, large`. See "Values" |
| `facts:` | The facts, each on its own line beneath |

## Facts

A fact is a sentence. Where it is about a thing, the sentence has a
slot: a kind in braces. `{crop} is sown in {bed}` becomes, in a plan
with the crop Garlic and the bed North bed, `Garlic is sown in North
bed`. A fact with no slot, such as `the tools are sharpened`, is one
fact for the whole plan. A fact may have several slots, and the same
kind twice: `{bed} is next to {bed}`; the slots are told apart by
their place in the sentence.

A thing's name, in a plan, is any text without a comma: `North bed`,
`Ida's shed`, `the flat`.

Under each fact:

| Line | Meaning |
|---|---|
| `not so: ...` | The sentence that says the fact is false, with the same slots in the same order. A plan needs it to record that something was found not to hold. Required, except for a fact with `at most one` of a value |
| `at most one {SLOT}` | See "Values" and "One at a time" |
| `called: ...` | A name for the fact's one value. See "Values" |
| `about: ...` | What the fact means, for someone choosing between facts. Asked for, not required |

Write each fact so that it reads as a state, something that is true or
false at a moment: "is sown", "has watered", "is agreed". What someone
does to make it true belongs in the plan, as a way.

A sentence is matched as written. A name fills a slot whole, so choose
wording that reads well with the names a plan will use: `{crop} is
sown` reads badly for a crop named "Peas".

## A plan over it

```
plan Spring sowing
domain: garden
beds: North bed
crops: Garlic
people: Ida

goal Garlic is sown in North bed
  by Sow in rows
    needs: North bed is dug over

outcome North bed is dug over
  by Dig on Saturday
    needs: nothing
```

## Values

A slot can hold a value in place of a thing. Three kinds of value are
built in, and a domain can add kinds that are one of a list of words:

| Slot | Written in a plan as |
|---|---|
| `{date}` | `2027-04-03` |
| `{number}` | `95` or `9.5` |
| `{text}` | `"anything in quotes"` |
| `{size}`, after `values:` has `size: small, large` | `small` |

```
values:
  size: small, large

facts:
  {bed} is sown on {date}
    about: The day seed went into the bed.
    at most one {date}
    called: the sowing day of {bed}

  {bed} is {number} metres long
    at most one {number}
    called: the length of {bed}

  {bed} is {size}
    at most one {size}
```

`at most one {date}` says the fact has one date at a time for each
bed: when a new date is stated, the old one stops holding. Without the
line, a bed could be sown on many dates at once. Such a fact needs no
`not so:`.

`called:` gives that one value a name. The name has the fact's other
slots, in the same order. A plan can then say three things about the
value without knowing it in advance:

| In a plan | Meaning |
|---|---|
| `the sowing day of North bed is known` | Some date has been stated for it |
| `the length of North bed is at least 3` | Compared with a value written out |
| `the sowing day of North bed is after the sowing day of South bed` | Compared with another named value of the same kind |

To state the value itself, in a plan's `known:` or a history's
`observed:`, write the fact's own sentence, `North bed is sown on
2027-03-14`, or the name with `is`: `the sowing day of North bed is
2027-03-14`. Both say the same.

For a fact with `at most one` of a value, the tool makes the denial
`it is not so that ...`; a plan seldom needs it, since stating another
value denies the first.

The comparisons are, for dates: `is`, `is not`, `is before`, `is
after`, `is on or before`, `is on or after`. For numbers: `is`, `is
not`, `is less than`, `is more than`, `is at most`, `is at least`. For
words and texts: `is`, `is not`.

A date can be compared with a day some days away from another:
`the expiry of Ana's passport is on or after 180 days after the
return`, `the notice day of the flat is before 28 days before
2027-06-01`. The words are `N days before` and `N days after`, and
stand between the comparison and the date or name.

A comparison is true or false once the values it reads are known, and
not known until then. `vivace domain NAME` lists the named values and
the comparisons each takes.

## One at a time

`at most one` works on a thing's slot too. This says each bed has one
keeper, and that a new keeper replaces the old:

```
  {bed} is kept by {person}
    not so: {bed} is not kept by {person}
    at most one {person}
```

## What a domain cannot say yet

Nothing says "every bed", that a fact about a bed's keeper should
follow who keeps it, or that two different facts cannot both hold.
Amounts have no units: money and lengths are plain numbers. These are
planned.

## Where a domain lives

A plan's `domain: NAME` means the file `NAME.domain` in the same folder
as the plan. If there is none, a domain shipped with the tool is used;
`vivace domains` lists those. The name in the file's `domain:` line and
the file's name must be the same.

## Commands

| Command | Answers |
|---|---|
| `vivace check NAME.domain` | Whether the domain can be read, what is wrong with it, and suggestions. Exit code 0 when sound, 1 with problems, 2 when it cannot be read |
| `vivace domain NAME` | The domain as a plan's author needs it: kinds, facts and how each is denied. NAME is a shipped domain, a domain in the current folder, or the path of a file: `vivace domain work/garden.domain` |
| `vivace domains` | The domains shipped with the tool |

`check` reports: a slot that is neither a kind nor a kind of value; an
`at most one` that names no slot of the fact; a name without exactly
one value to stand for; two sentences that read the
same; a fact with no denial; a denial whose slots differ; a kind given
twice, or whose plural is a word that begins another line of a plan
(`known`, `rules`, `domain`, `kinds`, `facts`, `about`). Words that
begin a line without a colon, such as `plan`, `goal` and `outcome`, are
safe as kinds.
