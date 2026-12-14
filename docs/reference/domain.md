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
comment.

| Line | Meaning |
|---|---|
| `domain: NAME` | The domain's name: one word, in lower case. Required |
| `about: ...` | One line on what the domain covers |
| `kinds: bed, crop` | The kinds of thing. A plan lists its things under the plural, `beds: North bed`. The plural is the name with an s unless given in brackets: `person (people)` |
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
| `not so: ...` | The sentence that says the fact is false. Required, with the same slots in the same order. A plan needs it to record that something was found not to hold |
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

## What a domain cannot say yet

A fact is true or false: it carries no date, number or other value.
Nothing says "every bed", that one thing belongs to another, or that
two facts cannot both hold. These are planned.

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

`check` reports: a slot that is not a kind; two sentences that read the
same; a fact with no denial; a denial whose slots differ; a kind given
twice, or whose plural is a word that begins another line of a plan
(`known`, `rules`, `domain`, `kinds`, `facts`, `about`). Words that
begin a line without a colon, such as `plan`, `goal` and `outcome`, are
safe as kinds.
