# Report: garden trial (t12)

## 1. Final files

### garden.domain
```
domain: garden
about: opening a community garden: beds, water and an opening day

kinds: bed, person (people)

values:
  size: small, medium, large

facts:
  {bed} is dug over
    about: The soil of the bed is turned and free of weeds.
    not so: {bed} is not dug over

  {bed} is sown
    about: Seed is in the ground in the bed.
    not so: {bed} is not sown

  {bed} is sown on {date}
    about: The day seed went into the bed.
    at most one {date}
    called: the sowing day of {bed}

  {bed} is {size}
    about: How big the bed is.
    at most one {size}
    called: the size of {bed}

  {bed} is {number} metres long
    about: The length of the bed in metres.
    at most one {number}
    called: the length of {bed}

  {bed} is labelled {text}
    about: The words painted on the bed's sign.
    at most one {text}
    called: the label of {bed}

  the water is connected
    about: The garden's tap is plumbed in and runs.
    not so: the water is not connected

  the plumber quotes {number}
    about: The plumber's price for connecting the water.
    at most one {number}
    called: the plumber's quote

  the garden opens on {date}
    about: The day the garden opens to the neighbourhood.
    at most one {date}
    called: the opening day

  the garden is open
    about: Every bed is dug and sown and the water runs.
    not so: the garden is not open
```

### garden.plan
```
plan The community garden opens this spring
domain: garden

beds: North Bed, South Bed, the Herb Spiral
people: Ana, Ben

known:
  South Bed is large
  the Herb Spiral is small
  the Herb Spiral is 2.5 metres long
  the water is not connected

goal The garden is open
  check: "see ticket #12 on the group's board"
  rules: independent
  should be done by: 2027-05-01
  should: the opening day is on or before 2027-05-01

  by Dig, sow and connect the water
    needs: nothing
    also gives: the garden is open

    outcome Beds are ready
      outcome North Bed is dug over
        by Dig by hand
          needs: nothing
        or by Hire a rotavator
          tries: 2
      outcome South Bed is dug over
        by Dig by hand
          needs: nothing
        or by Hire a rotavator
          tries: 2
      outcome the Herb Spiral is dug over
        by Dig by hand
          needs: nothing
        or by Hire a rotavator
          tries: 2

    outcome Beds are sown
      outcome "North Bed is sown"
        done when: North Bed is sown, the sowing day of North Bed is on or before 14 days before the opening day
        by Sow North Bed
          needs: North Bed is dug over
      outcome South Bed is sown
        by Sow South Bed
          needs: South Bed is dug over
      outcome the Herb Spiral is sown
        by Sow the Herb Spiral
          needs: the Herb Spiral is dug over

    outcome "Water is sorted"
      done when: the water is connected
      must: the plumber's quote is at most 1200
      by Have the plumber connect it
        needs: the plumber's quote is known

outcome "The opening day is set"
  done when: the opening day is known
  by Agree a day at the group meeting
    needs: nothing

outcome the plumber's quote is known
  by Ask the plumber for a quote
    needs: nothing
```

### garden.history
```
history of The community garden opens this spring
plan: garden.plan

2027-03-01 Ana: started "Dig by hand" for "North Bed is dug over"
2027-03-02 Ben: started "Hire a rotavator" for "North Bed is dug over"
2027-03-05 Ana: finished "Dig by hand" for "North Bed is dug over"
2027-03-06 Ben: observed: the plumber quotes 1150
2027-03-08 Ana: observed: the garden opens on 2027-04-24
2027-03-10 Ana: started "Dig by hand" for "South Bed is dug over"
2027-03-12 Ana: finished "Dig by hand" for "South Bed is dug over"
2027-03-12 Ben: started "Dig by hand" for "the Herb Spiral is dug over"
2027-03-13 Ben: finished "Dig by hand" for "the Herb Spiral is dug over"
2027-03-20 ana: started "Sow North Bed"
2027-03-20 ana: finished "Sow North Bed"
2027-03-20 ana: observed: North Bed is sown on 2027-03-20, North Bed is labelled "Tomatoes & beans"
2027-03-22 ana: started "Sow South Bed"
2027-03-22 ana: finished "Sow South Bed"
2027-03-24 Ana: started "Sow the Herb Spiral"
2027-03-24 Ana: finished "Sow the Herb Spiral"
2027-03-24 Ana: observed: the Herb Spiral is labelled "Bed #3, herbs"
2027-04-02 Ben: started "Have the plumber connect it"
2027-04-05 Ben: finished "Have the plumber connect it"
2027-04-06 Ana: started "Dig, sow and connect the water"
2027-04-06 Ana: finished "Dig, sow and connect the water"
2027-04-07 Ana: confirmed "The garden is open"
  note: "ticket #12 is closed"
2027-04-08 Ben: confirmed "The garden is open"
  note: "looked at ticket #12 myself"
```

Final state: `check garden.domain` exit 0, no problems, no suggestions.
`check garden.plan` exit 0, "Sound and complete". Remaining: 3 "Alternatives
not detailed" (the three outlined `Hire a rotavator` ways) and 4 suggestions
(nothing needs "The opening day is set"; Ana and Ben are mentioned by no
fact; the `should:` on the opening day is not yet known to hold).
`check garden.history` exit 0, with one "problem in what happened" (Ana
confirming her own work), which is the intended content of the history.

## 2. Runs of `check`, and what was met while writing naturally

13 runs of `check` on the three files: 1 on the domain (sound first time),
7 on the plan, 5 on the history. 64 logged tool runs in all (plus about 20
unnumbered probes), see `log.txt`.

Plan:

1. `line 15: "#12" could begin a comment or belong to the words before it. For a comment, put a space after the `#`. To keep it in the words, put them in double quotes.`
   Enough. Right to refuse, but it hid the three errors below until it was
   fixed: errors come in stages, and nothing in a plan's report says so.
2. `line 52: The name "Water is sorted" has the words of the fact `{bed} is {size}`, with something the plan does not declare where a thing stands. So it could be that fact, or only a name. If it is the fact, declare the thing; if it is a name, put it in quotes.`
   (the same for `The opening day is set`, line 58). Enough to fix, but a
   nuisance and, I think, wrong: "sorted" and "set" are not sizes, so the
   sentence cannot be that fact however "Water" is declared. With a
   `{bed} is {size}` fact in the domain, every outcome named "X is Y" must be
   quoted. "Beds are ready" passed only because it says "are".
3. `line 54: "200" stands alone between commas. A number is written without a comma in it: 1000, not 1,000.`
   Enough, and fair.
4. `"The garden is open" is done when "the garden is open", but the steps of "Dig, sow and connect the water" do not make that true. Add a step that is done when it holds, widen the `done when:` of a step that nearly does, or state it under `also gives:`. [line 13]`
   Enough. Right in the notation's terms, but the brief's "the garden is
   open when every bed is dug over and sown and the water is connected" is a
   definition, and the notation cannot say it: I had to write `also gives:
   the garden is open` on a way, and then record a started/finished of that
   umbrella way in the history, which nobody would naturally do.
5. `"Have the plumber connect it" (the way to "Water is sorted") needs "the plumber's quote is known", and that cannot be told yet: nothing in the plan finds out the value, and `known:` does not give it. Add an outcome that is done when it is known (a fact that gives the value), or give the value under `known:`.`
   Enough. A second message said the way "needs" `the plumber's quote is at
   most 1200`, which is the outcome's `must:`, not a need of the way: a
   small misattribution.
6. Run 5 said `Sound and complete: every goal has a way, and every need is met.`
   for a plan that could never proceed: I had the 14-day limit as a `must:`
   on the goal, and `status` showed every digging way waiting on "the sowing
   day of North Bed is on or before 14 days before the opening day", which
   only sowing can settle. `order` printed stages as if all were well.
   `check` did not notice (copies/deadlock.plan). In `status` the same limit
   was printed two or three times in one "needs" list.
7. `line 41: The name "North Bed is sown" is itself a fact, which says when the outcome is done, and `done when:` says something else. Say it once: drop `done when:`, add the name's fact to it, or put the name in quotes.`
   Not enough and partly wrong: my `done when:` already had the name's fact
   as its first item, so "add the name's fact to it" was done. Only "put the
   name in quotes" works. Nuisance: a fact-named outcome cannot be given one
   more condition.

History:

8. Run 15, with `#12` in an unquoted `note:` on line 26:
   `line 1: The history does not name its plan. Add a line `plan: FILE`.`
   `line 1: The history does not say whose it is. Start with `history of NAME`.`
   `line 26: "#12" could begin a comment or belong to the words before it. ...`
   The two line-1 errors are false: both lines were there. They vanished when
   the `#` errors were fixed. Also only the first `#12` (line 26) was
   reported; line 28 came on the next run. Wrong and misleading. And the
   reference says a note is "checked by nothing", yet it must be quoted to
   hold a `#12`, and `story` then prints it with the quote marks.
9. `line 7: The garden domain has no fact like "150". Run `vivace domain garden` to see every fact it has.`
   for `observed: the plumber quotes 1,150`. Not enough: the plan got a clear
   message for the same mistake ("A number is written without a comma");
   here the number was cut at the comma and "the plumber quotes 1" passed
   without remark.
10. With the limit as `must:` on an outcome whose `done when:` had `the
   sowing day of North Bed is known`, and both dates recorded:
   `The work for "North Bed is sown" is finished, and it must have "the sowing day of North Bed is on or before 14 days before the opening day", which cannot be told. Find the value out and record it. [line 41]`
   Wrong: both values were listed as observed in the same report. The same
   report showed "North Bed is sown" as `done` and the goal as `done` while
   listing the limit as Broken, and exited 1. Reproduced in a six-line plan
   (copies/x2): a `must:` comparing a value on the outcome that is `done
   when:` that value `is known` is never worked out. I had to move the
   comparison into `done when:` (final file). The advice "Find the value out
   and record it" cannot be followed.
11. `"The garden is open" should have "the opening day is on or before 2027-05-01", and that is not known to be so yet.`
   Still printed at the end, with the opening day observed as 2027-04-24.
   Wrong. In probes a comparison that stands only under `should:` is never
   worked out, for numbers as well as dates; the same comparison under
   `must:` or `needs:` is. So "Wanted" never clears.
12. `2027-03-20: ana finished "Sow North Bed", and the sowing day of North Bed is not known yet, so "North Bed is sown" is not done by that alone. Record the value with `observed:`, in the sentence the domain gives for it.`
   Stays for ever as a remark although the value was observed on the next
   line, the same day. "not known yet" reads as the present. Nuisance.

## 3. Task 3

| | What the tool said (exact) | Enough? |
|---|---|---|
| a | `line 4: The bed "North Bed" is declared twice (also as "north bed"). Declare it once.` | Yes |
| b | Nothing. A person `South Bed` beside the bed `South Bed`: exit 0, "Sound and complete", and no suggestion about that person (Ana and Ben get "no fact in the plan mentions it"; the person South Bed does not, presumably because the bed's facts match the name). | No. Silent. It is refused only when the domain has like sentences for both kinds (probe copies/b2): `line 4: "South Bed" is declared as a bed and as a person, and the domain has `{bed} is ready` and `{person} is ready`: a sentence about "South Bed" could mean either. Give the two different names.` plus a second message for the sentence. That message is good |
| c | `line 54: `done when:` stands twice here. It is said once: neither is taken over the other.` | Yes; does not say to join them with a comma |
| d | `line 12: "the water is connected" and "the water is not connected" are both listed here. Both cannot hold: neither is taken over the other.` | Yes; names only the second line (the first was line 8) |
| e | `line 67: The name "East Bed is sown" has the words of the fact `{bed} is sown`, with something the plan does not declare where a thing stands. So it could be that fact, or only a name. If it is the fact, declare the thing; if it is a name, put it in quotes.` | Yes. It does not say which words are the undeclared thing ("East Bed") |
| f | `line 17: I can't read "1.5 days after 2027-05-01" as when this is due. After `due:` comes a date (2027-05-01), a date the domain names (run `vivace domain garden`), or `N days before` or `N days after` either.` | Barely: it never says N must be a whole number, and "1.5 days after" looks like "N days after" |
| g | domain: `With "sown" for {size}, "{bed} is {size}" and "{bed} is sown" (line 14) read the same, so a plan could not say which is meant. Reword one, or give the value another word. [line 23]` (exit 1). Plan over it: `The domain garden (copies/g/garden.domain) has 1 problem, so a plan about it cannot be read. The first: ... Run `vivace check copies/g/garden.domain` for all of them.` (exit 2) | Yes |
| h | `"size" has the words "not large" and "large", so a sentence with "not large" could be the one value or the denial of the other. Give the first another word. [line 7]` | Yes |
| i | `line 14: "#12" could begin a comment or belong to the words before it. For a comment, put a space after the `#`. To keep it in the words, put them in double quotes.` | Yes |
| j | `line 4: An event starts with the date it happened, as YYYY-MM-DD; "2027-02-30" is not one. An event reads `2027-01-04 Ana: started "Ask her manager"`.` | No: the text is in YYYY-MM-DD form; nothing says the day does not exist. In a plan's fact the same date gets the right message (`"2027-02-30" is not a date. A date is a day that exists, written as 2027-04-03.`), and under `due:` a third, vague one (`I can't read "2027-02-30" as when this is due. ...`). Three wordings for one mistake, one of them good |
| k | `line 3: `plan:` stands twice here. A history is of one plan: neither line is taken over the other.` | Yes |
| l | One value. `known: ... 2.5 metres long` and a later `observed: ... 2.50 metres long`: no message; status lists `the Herb Spiral is 2.5 metres long: observed by Ana, 2027-03-24`. Both under `known:`: `line 11: "the Herb Spiral is 2.5 metres long" is listed twice here.` | Treated as one, as the reference says. The message quotes 2.5 for a line that says 2.50, and the observation silently replaced "known from the plan" as the source |
| m | Nothing at check. With `done when: the label of the Herb Spiral is "bed #3, herbs"` and the history's `"Bed #3, herbs"`, the outcome stays `ready`, `"Paint the sign" can start`; `waits` says `"The spiral sign is right" waits on nothing.` With matching capitals it is done. | Behaves as documented, but not enough: nothing says the recorded label differs only in capitals, or shows the recorded value beside the wanted one. Worse, once the goal was confirmed, `status` showed the goal `done`, folded its tree away, and `next` said `Nothing: every goal is done.` with that step never done |

## 4. `status` and `next` on the history

`status` (exit 0): goal `done`, "checked: Ben confirmed "The garden is
open", 2027-04-08"; the two top outcomes done as observed; the facts split
into "given, observed or checked" and "claimed, and checked by nobody" (all
seven digging, sowing and water facts are only claimed); then

- `Wanted - "The garden is open" should have "the opening day is on or before 2027-05-01", and that is not known to be so yet.` (wrong, see 2.11)
- `Problems in what happened (1) - 2027-04-07: Ana confirmed "The garden is open", having finished the work. The plan's rule `independent` asks for someone else, so this does not count as a check.` (right; `ana` and `Ana` are one person for this rule too, tested in copies/x3)
- `Work under way that the standing does not show (1) - "Hire a rotavator" is under way (started 2027-03-02 by Ben) for "North Bed is dug over", which is done. End it with `finished`, `failed` or `cancelled`.`
- the remark of 2.12.

`next` (exit 0): the same rotavator line under "Under way, where the outcome
stands otherwise", then `Nothing: every goal is done.`

Judgment. The standing is right apart from the `should:`. On the rotavator
the group would know something is left hanging and what three words close
it, which is enough to act. It is weaker than it could be: of the three
verbs only `cancelled` is sensible, and `finished` is offered for a bed
already dug by hand; nothing mentions the `tries: 2`. As of 2027-03-03
`next` is better: `"Dig by hand" is under way ... and so is "Hire a
rotavator". One outcome needs one way: end the others with `cancelled`.`
But nothing was said at the moment Ben started a reserve way on an outcome
already under way, and `check` on the history does not mention the dangling
rotavator at all (it appears only in `status` and `next`). When a goal is
done `status` hides the whole tree under it, so the group cannot see from
the final report where each bed stands.

## 5. Criticisms

Wrong or misleading in the tool
- `should:` comparisons never worked out (2.11).
- `must:` on the outcome that finds out the value: "cannot be told" for ever, with `done` and Broken at once (2.10).
- `check` calls a deadlocked plan "Sound and complete" (2.6).
- False "does not name its plan / does not say whose it is" errors in a history when a later line has a `#` problem (2.8).
- "add the name's fact to it" when it is already there (2.7).
- "nothing needs what "The opening day is set" makes true" while a `done when:` and a `should:` read the opening day.
- Errors arrive in stages, one `#` at a time in a history; a plan's report does not say more may follow (the history's does).

Taken without saying how it was read
- `check: see ticket # 12 on the board` (space after `#`) is accepted; the check is now "see ticket" and nothing shows it. No command I found prints a `check:` text back.
- `tries: 2` on an outlined reserve way: accepted, never echoed.
- A person with a bed's name (3b).
- `2.50` shown back as `2.5`; `observed: the plumber quotes 1,150` half-read as 1.
- `{bed} is sown` beside `{bed} is sown on {date}` in one domain: accepted, and nothing links them; the plan has to carry both.

Could not say, or said unnaturally
- "The garden is open when every bed is dug, sown and water is on": no way to define a fact from others; needed `also gives:` on an umbrella way and a fake start/finish of it.
- "Every bed": three copies of each outcome and way; `Hire a rotavator` with `tries: 2` three times.
- "At most 1,200" as money: no unit, no comma.
- "Someone other than whoever did the work": `rules: independent` looks only at who finished the goal's own way. Ana dug and sowed most beds; had Ben recorded the umbrella way, Ana's check would have counted (I believe; not tested).
- The sowing day and the fact of being sown are two facts; finishing "Sow North Bed" does not give the day, so a separate `observed:` is needed, and the order of the two same-day lines leaves a permanent remark.
- Size, length and label of each bed play no part in the plan; the notation gives them nothing to do unless an outcome compares them. A medium size and North Bed's length are simply absent, and nothing notes that.
- Ana and Ben must be declared for the brief but then draw two permanent suggestions, since "who" in a history need not be declared.

On the points asked about
- Quotes for names and free words: the rule is simple to state, but the trigger is surprising. Whether a name needs quotes depends on the domain's facts, not on the name: "Water is sorted" needs them because some fact is `{bed} is {size}`. Adding a fact to a domain can break plans that were fine. Quoted and unquoted names print the same in reports, so one cannot see from a report which form to write. Notes need quotes for `#` though nothing reads them, and the quotes then show in `story`.
- Two readings refused rather than resolved: right for 3a, d, g, h and b2, where the messages name both readings. Over-applied where one reading is impossible ("sorted" as a size) and under-applied in 3b. A refusal costs a run each time because errors are staged.
- Said once, or adding up: clear and well reported (3c, 3d, 3k). The uneven part is that `done when:` is said once while a fact-named outcome already says it, so adding a second condition means quoting the name.
- Comparing numbers, days and text: numbers by value is good (3l). Whole days are stated in the reference but the message for `1.5 days` does not say so. An impossible date gets three different messages. Text by capitals is defensible for a painted label, but sits oddly beside names that ignore capitals and spacing, and a near miss gets no hint (3m).
- `#` and comments: the refusal of `ticket #12` is safe, but `# 12` silently truncates, which is the dangerous case and is the one the message recommends ("For a comment, put a space after the `#`"). A reader fixing `#12` in a check by adding a space loses the ticket number without notice.

References
- pex.md says a `must:` "never blocks the work that settles it"; it does not say that a `must:` on that very outcome cannot then be told (2.10), nor that `should:` comparisons are not worked out.
- pex.md says `note:` is "checked by nothing"; it is still parsed for `#`.
- Nothing says errors are reported in stages, or that a quoted outcome name may still carry `done when:` with the fact of its own words.
- domain.md's example calls a bed `North bed`; the rule that a name with "is" plus any word collides with `{bed} is {size}` is only hinted at ("the words of a fact about something the plan does not declare").
- The CLI needs the outcome in shell quotes for `waits`, `story`, `holds`; fine, but the reference shows `"OUTCOME"` as if the quotes were notation.
