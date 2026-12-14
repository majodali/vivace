# Writing a plan: reference

A plan says what must become true and how. `vivace check FILE` reads a
plan and reports what is wrong with it and what is still open.

## The shape of a plan

```
plan A website for the bakery
domain: website

pages: Home

known:
  the domain name is registered

goal The site is launched
  done when: the site is live, Home is published

  by Build it and switch it on
    needs: the brief is agreed

    outcome Home is published
      by Write and publish it
        needs: hosting is set up

    outcome the site is live
      by Point the domain at the host
        needs: Home is published, the domain name is registered

outcome hosting is set up
  by Use a static host
    needs: nothing
  or by Rent a server
    note: only if we outgrow the static host
  or others

outcome the brief is agreed
```

Indentation shows what belongs to what. Use spaces. `#` starts a
comment. A trailing colon after a name is allowed.

## The top of a plan

| Line | Meaning |
|---|---|
| `plan NAME` | The plan's name. Required |
| `domain: NAME` | The domain the plan is about. Required. `vivace domains` lists them |
| `pages: Home, Menu` | The things of one kind that this plan is about. The kinds come from the domain |
| `known:` | Facts that are already true, or already false, before anything is done |
| `goal NAME` | What the plan exists for. At least one, and usually only one |
| `outcome NAME` | An outcome that serves the goals without being part of one of them |

## Facts

A fact is a sentence the domain defines, with the plan's things in it:
`Home is published`, `Rosa has reviewed Menu`. Each fact has a denying
form: `Home is not published`. `vivace domain NAME` lists every fact of
a domain and the kinds of thing it has.

A thing must be declared at the top before a fact can name it. A name
may be several words (`journeys: the flight out, the flight home`) and
is written in facts exactly as declared.

Under `known:`, the denying form records something known to be false:
`Tom has no valid passport`. A plan can then include an outcome that
makes it true.

Several facts are written on one line with commas between them, or one
to a line, indented under the key:

```
done when: the site is live, Home is published
done when:
  the site is live
  Home is published
```

All of them must hold. There is no "or" between facts yet.

## Outcomes

An outcome is something that must become true. A `goal` is an outcome
the plan exists for; keep goals few. Every other outcome is written
`outcome NAME`, at the top of the plan or inside another outcome. Every
outcome's name is unique in the plan.

**An outcome can be named after its fact.** When the name is itself a
fact of the domain, that fact is when the outcome is done, and no
`done when:` line is needed:

```
outcome hosting is set up
  by Use a static host
    needs: nothing
```

Give an outcome a name of its own, and a `done when:` line, when it
stands for several facts or when a name reads better.

| Inside an outcome | Meaning |
|---|---|
| `done when: FACTS` | The facts that hold when the outcome is achieved. Left out when the name is the fact |
| `note: TEXT` | A remark for readers. Checked by nothing |
| `outcome NAME` | A part. The outcome is achieved when its parts are |
| `by NAME` | The expected way to achieve it |
| `or by NAME` | Another way, kept in reserve |
| `or others` | Says more ways exist that nobody has written down |

An outcome has either parts or ways, not both. It may have neither yet:
that is reported as open, and is not an error.

An outcome with parts may leave out `done when:`; it is then done when
its parts are. If it states `done when:`, its parts must make every
one of those facts true.

## Ways

A way is how an outcome gets achieved. Carrying out the way makes the
outcome's `done when:` facts true.

| Inside a way | Meaning |
|---|---|
| `needs: FACTS` | What must be true before the way can start. `needs: nothing` when nothing |
| `also gives: FACTS` | Facts the way makes true beyond its outcome's `done when:` |
| `note: TEXT` | A remark |
| `outcome NAME` | A step: an outcome achieved as part of this way |

A way's needs hold for the whole way: none of its steps starts before
they are met, so a step does not repeat them.

A way with none of `needs:`, `also gives:` or steps is an *outline*: a
name and perhaps a note. An outlined reserve way is normal. An outlined
expected way is reported as open: nobody has yet said what it takes.

Leaving out `or others` claims nothing. It does not say the ways
written are the only ones.

When a way has steps and its outcome states `done when:`, the steps
(with `also gives:`) must make every one of those facts true.

## What makes a need true

A fact that a way needs must come from somewhere:

- it is listed as true under `known:`, or
- some outcome elsewhere in the plan is `done when:` it holds, or some
  expected way states it under `also gives:`.

The order of work is never written. It follows from this: a way that
needs a fact waits for the outcome that makes it true.

## What `vivace check` reports

| Section | Meaning | Exit code |
|---|---|---|
| The plan could not be read | Mistakes in the notation, each with its line | 2 |
| Problems | The plan cannot work as written: a need nothing meets, parts or steps that do not add up, outcomes that wait on each other | 1 |
| Still open | Not wrong, not finished: an outcome with no way, an expected way only outlined. A plan with open parts is sound | 0 |
| Alternatives not detailed | Reserve ways left as outlines, by design | 0 |
| Suggestions | Advice. Nothing here makes the plan wrong, and you may leave it: a line that says nothing new, an outcome nothing needs, a thing no fact mentions | 0 |

A message ends with the line it is about, as `[line 12]`, where it is
about one place.
