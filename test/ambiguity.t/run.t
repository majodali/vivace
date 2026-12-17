The plan and fact readers under D49: a text with more than one reading is
refused, and nothing is chosen between them. The cases are those of
docs/ambiguity.md, section 4.

One name in two kinds, where the domain has a sentence for each (P1).

  $ vivace check p1.plan
  The plan could not be read (2 errors).
  
    line 4: "X" is declared as a bed and as a crop, and the domain has `{bed} is dug over` and `{crop} is dug over`: a sentence about "X" could mean either. Give the two different names.
    line 6: "X is dug over" can be read as two facts: as `{bed} is dug over` and as `{crop} is dug over`. Nothing is chosen between them. Rename a thing, or have the domain reword one of the sentences.
  [2]

A slot that could end in two places (P7).

  $ vivace check p3.plan
  The plan could not be read (1 error).
  
    line 5: "A is next to B is next to C" can be read two ways, with the things in brackets: [A] is next to [B is next to C], or [A is next to B] is next to [C]. Two declared names fit the same words. Rename one.
  [2]

A thing declared twice, in any capitals (P4, P8).

  $ vivace check p4.plan
  The plan could not be read (2 errors).
  
    line 3: The bed "North" is declared twice. Declare it once.
    line 3: The bed "north" is declared twice (also as "North"). Declare it once.
  [2]

A comparison of a named value, and `known` (P5, P6).

  $ vivace check p5.plan
  P (g): 1 goal, 1 outcome, 1 way
  
  Suggestions (1)
    - "Y" is declared as a bed, and no fact in the plan mentions it.
  
  Sound and complete: every goal has a way, and every need is met.

  $ vivace check p5b.plan
  P (g): 1 goal, 1 outcome, 1 way
  
  Problems (1)
    - "W" (the way to "G") needs "the status of X is not known", and that cannot be told yet: nothing in the plan finds out the value, and `known:` does not give it. Add an outcome that is done when it is known (a fact that gives the value), or give the value under `known:`.
  
  Not sound: 1 problem to fix.
  [1]

A number is its value: 1, 1.0 and 3.0 (P9).

  $ vivace check p6.plan
  P (g): 1 goal, 1 outcome, 1 way
  
  Sound and complete: every goal has a way, and every need is met.

  $ vivace check p6b.plan
  The plan could not be read (3 errors).
  
    line 6: "X is 3 metres long" is listed twice here.
    line 7: "X is 3 metres long" is listed twice here.
    line 9: "X costs 1" and "X does not cost 1" are both listed here. Both cannot hold: neither is taken over the other.
  [2]

Text in quotes is compared as written (P10).

  $ vivace check p6c.plan
  P (g): 1 goal, 1 outcome, 2 ways
  
  Problems (1)
    - "W" (the way to "G") needs "X has motto "menu"", but that is known to be false and nothing in the plan changes it. Add an outcome, with a way, that is done when it holds.
  
  Suggestions (1)
    - The plan asks for the text "menu", and what is recorded is "Menu": they differ only in capitals. Text in quotes is compared as written.
  
  Not sound: 1 problem to fix.
  [1]

Whole days only, counted forward (P11, P12).

  $ vivace check p6d.plan
  The plan could not be read (2 errors).
  
    line 10: "2.9 days before 2027-03-13" is not a date. A date is a day that exists, written as 2027-04-03.
    line 12: "-5 days before 2027-03-01" is not a date. A date is a day that exists, written as 2027-04-03.
  [2]

  $ vivace check q3.plan
  The plan could not be read (2 errors).
  
    line 7: I can't read "0x10 days after 2027-01-01" as when this is due. After `due:` comes a date (2027-05-01), a date the domain names (run `vivace domain g`), or `N days before` or `N days after` either, with N a whole number of days written in figures.
    line 10: `tries:` takes a whole number, 1 or more, as in `tries: 2`: how many times the way may fail before it is ruled out.
  [2]

A name that is a fact, nearly a fact, or a fact with another `done when:` (P18 to P21).

  $ vivace check p7.plan
  The plan could not be read (3 errors).
  
    line 6: The name "Z is dug over" has the words of the fact `{bed} is dug over`, with something the plan does not declare where a thing stands. So it could be that fact, or only a name. If it is the fact, declare the thing; if it is a name, put it in quotes.
    line 12: The name "X is sown, Y is sown" has a comma, and part of it reads as a fact: it could be a list of facts, or only a name. For an outcome that is done when several facts hold, give it a name and list them under `done when:`; if it is a name, put it in quotes.
    line 15: The name "Y is not sown" is itself a fact, which says when the outcome is done, and `done when:` says something else. Say it once: drop `done when:`, add the name's fact to it, or put the name in quotes.
  [2]

  $ vivace check q4.plan
  The plan could not be read (1 error).
  
    line 8: Two outcomes are named "dig it" (lines 7 and 8). Give each its own name.
  [2]

A line given twice (P22, P23, P25).

  $ vivace check p8.plan
  The plan could not be read (10 errors).
  
    line 1: `known:` says both "X is sown" and "X is not sown". Both cannot hold: neither is taken over the other.
    line 5: A plan has one name: `plan NAME` stands twice. Neither is taken over the other.
    line 6: `domain:` stands twice here. It is said once: neither is taken over the other.
    line 15: `done when:` stands twice here. It is said once: neither is taken over the other.
    line 17: `check:` stands twice here. It is said once: neither is taken over the other.
    line 19: `note:` stands twice here. It is said once: neither is taken over the other.
    line 21: `due:` stands twice here. It is said once: neither is taken over the other.
    line 24: `needs:` stands twice here. It is said once: neither is taken over the other.
    line 26: `also gives:` stands twice here. It is said once: neither is taken over the other.
    line 28: `tries:` stands twice here. It is said once: neither is taken over the other.
  [2]

  $ vivace check p11.plan
  The plan could not be read (3 errors).
  
    line 6: "X is sown" and "X is not sown" are both listed here. Both cannot hold: neither is taken over the other.
    line 9: `done when:` stands twice here. It is said once: neither is taken over the other.
    line 11: `check:` stands twice here. It is said once: neither is taken over the other.
  [2]

  $ vivace check p11b.plan
  The plan could not be read (1 error).
  
    line 6: "X is not sown" and "X is sown" are both listed here. Both cannot hold: neither is taken over the other.
  [2]

  $ vivace check p12.plan
  The plan could not be read (3 errors).
  
    line 7: `done when:` stands twice here. It is said once: neither is taken over the other.
    line 9: `check:` stands twice here. It is said once: neither is taken over the other.
    line 13: `also gives:` stands twice here. It is said once: neither is taken over the other.
  [2]

A rule beside its opposite (P24).

  $ vivace check q5.plan
  The plan could not be read (1 error).
  
    line 4: `strict` and `not strict` are both said here, or one is said twice. The rule is said once.
  [2]

A sentence that is no fact (P13).

  $ vivace check p10.plan
  The plan could not be read (3 errors).
  
    line 8: "Q" is not one of this plan's beds (X, Y). Correct the name, or add it to the `beds:` line near the top of the plan.
    line 8: "huge" is not a size. It is one of: small, large, tiny.
    line 8: "nxt to Y" is not a size. It is one of: small, large, tiny.
  [2]

A comma inside a number (P14).

  $ vivace check p13.plan
  The plan could not be read (1 error).
  
    line 5: "000" stands alone between commas. A number is written without a comma in it: 1000, not 1,000.
  [2]

A `#` with a word straight after it (P15).

  $ vivace check p9.plan
  The plan could not be read (2 errors).
  
    line 9: "#12" could begin a comment or belong to the words before it. For a comment, put a space after the `#`. To keep it in the words, put them in double quotes.
    line 10: "#7" could begin a comment or belong to the words before it. For a comment, put a space after the `#`. To keep it in the words, put them in double quotes.
  [2]

  $ vivace check p9b.plan
  The plan could not be read (3 errors).
  
    line 6: "#12" could begin a comment or belong to the words before it. For a comment, put a space after the `#`. To keep it in the words, put them in double quotes.
    line 7: "#3" could begin a comment or belong to the words before it. For a comment, put a space after the `#`. To keep it in the words, put them in double quotes.
    line 8: "#2" could begin a comment or belong to the words before it. For a comment, put a space after the `#`. To keep it in the words, put them in double quotes.
  [2]

Words in quotes are kept whole: a check, a note, a way's name.

  $ vivace check n.plan
  P (g): 1 goal, 1 outcome, 1 way
  
  Suggestions (1)
    - "Y" is declared as a bed, and no fact in the plan mentions it.
  
  Sound and complete: every goal has a way, and every need is met.

`history of` and `domain:` are read only at the top (P37, P38).

  $ vivace check q1.plan
  P (g): 1 goal, 1 outcome, 0 ways
  
  Still open (1)
    - "G" has no way to achieve it yet. Add `by NAME` under it. [line 6]
  
  Suggestions (1)
    - "History of Rome" is declared as a bed, and no fact in the plan mentions it.
  
  Sound so far: 1 thing is still open.

  $ vivace check q2.plan
  P (g): 1 goal, 1 outcome, 0 ways
  
  Still open (1)
    - "G" has no way to achieve it yet. Add `by NAME` under it. [line 6]
  
  Suggestions (1)
    - "domain: website" is declared as a bed, and no fact in the plan mentions it.
  
  Sound so far: 1 thing is still open.

One person in two spellings cannot check their own work (P42).

  $ vivace check n.history
  P (g), as of 2027-01-03, the date of the last event: 1 goal, 1 outcome, 1 way
  
  Problems in what happened, kept as the record (nothing here can be fixed) (1)
    - 2027-01-03: ana confirmed "G", having finished the work. The plan's rule `independent` asks for someone else, so this does not count as a check.
  
  Suggestions (1)
    - "Y" is declared as a bed, and no fact in the plan mentions it.
  
  Sound and complete: every goal has a way, and every need is met.

Two `plan:` lines, and a date that does not exist (P39, P43).

  $ vivace check n2.history
  The history could not be read (2 errors).
  
    line 3: `plan:` stands twice here. A history is of one plan: neither line is taken over the other.
    line 4: An event starts with the date it happened, as YYYY-MM-DD, a day that exists; "2027-02-31" is not one. An event reads `2027-01-04 Ana: started "Ask her manager"`.
  
  The names of ways and the order of events are checked once every line can be read, so more may follow.
  [2]

Two ways of one name the plan no longer has (P41).

  $ vivace check s.history
  P (g), as of 2027-01-03, the date of the last event: 1 goal, 3 outcomes, 2 ways
  
  Problems (2)
    - "Sow" is under way (started 2027-01-01 by Ana) for "Y is sown", and the plan no longer has that way. Record it as `cancelled`, or restore the way.
    - "Sow" is under way (started 2027-01-01 by Ana) for "X is sown", and the plan no longer has that way. Record it as `cancelled`, or restore the way.
  
  Problems in what happened, kept as the record (nothing here can be fixed) (1)
    - 2027-01-03: more than one way named "Sow" is under way that the plan no longer has. Say which: `"Sow" for "Y is sown"` or `"Sow" for "X is sown"`.
  
  Not sound: 2 problems to fix.
  [1]

A domain file is found whatever its capitals (P36).

  $ vivace check caps/p.plan
  P (Garden): 1 goal, 1 outcome, 1 way
  
  Sound and complete: every goal has a way, and every need is met.

Domains: a value beginning `not`, a hand-written comparison (P3, P5).

  $ vivace check d2.domain
  h (a domain): 1 kind of thing, 4 facts
  
  Problems (3)
    - "size" has the words "not small" and "small", so a sentence with "not small" could be the one value or the denial of the other. Give the first another word. [line 4]
    - With "small" for {size}, "{bed} is not {size}" and "{bed} is {size}" (line 6) read the same, so a plan could not say which is meant. Reword one, or give the value another word. [line 6]
    - "the length of {bed} is at least {number}" reads the same as the sentence on line 12, so a plan could not say which is meant. Reword one of them. [line 16]
  
  Not sound: 3 problems to fix.
  [1]

Domains: kinds named as values, things said twice (P29 to P31).

  $ vivace check d3.domain
  h (a domain): 2 kinds of thing, 2 facts
  
  Problems (6)
    - "date" is a kind of value already (date, number and text), so a kind of thing cannot have the name. Rename the kind. [line 2]
    - "number" is a kind of value already (date, number and text), so a kind of thing cannot have the name. Rename the kind. [line 2]
    - "size" has the word "big" twice. [line 4]
    - The kind of value "size" is given twice. Its words are listed once. [line 5]
    - `not so:` is said twice under "{date} is free". It is said once: neither is taken over the other. [line 10]
    - `about:` is said twice under "{date} is free". It is said once: neither is taken over the other. [line 11]
  
  Suggestions (1)
    - "{number} is {size}" has no `about:`. A line on what it means helps whoever chooses between facts. [line 12]
  
  Not sound: 6 problems to fix.
  [1]

Domains: plurals that begin a plan's line (P26 to P28).

  $ vivace check d4.domain
  h (a domain): 5 kinds of thing, 4 facts
  
  Problems (7)
    - The kind "cot", or its plural "beds", is given twice. Each kind needs its own two words. [line 2]
    - A plan lists its things under the plural of their kind, and a line of a plan that begins "goal" is read as something else. Give the kind "goal area" another plural. [line 2]
    - A plan lists its things under the plural of their kind, and a line of a plan that begins "plan" is read as something else. Give the kind "plan item" another plural. [line 2]
    - A plan lists its things under the plural of their kind, and a line of a plan that begins "outcome" is read as something else. Give the kind "outcome type" another plural. [line 2]
    - A plan lists its things under the plural of their kind, and a line of a plan that begins "must" is read as something else. Give the kind "need" another plural. [line 2]
    - "{cot} is dug" has a slot for "cot", which is not a kind of this domain (bed, goal area, plan item, outcome type, need) nor a kind of value (date, number, text). Correct it, or add the kind to `kinds:`. [line 7]
    - "{cot} is not dug" has a slot for "cot", which is not a kind of this domain (bed, goal area, plan item, outcome type, need) nor a kind of value (date, number, text). Correct it, or add the kind to `kinds:`. [line 7]
  
  Not sound: 7 problems to fix.
  [1]

Domains: a value that is another sentence's word, `nothing` (P2, P16).

  $ vivace check d7.domain
  h (a domain): 1 kind of thing, 5 facts
  
  Problems (3)
    - With "sown" for {size}, "{bed} is {size}" and "{bed} is sown" (line 6) read the same, so a plan could not say which is meant. Reword one, or give the value another word. [line 9]
    - "the opening of {bed} is {date}" reads the same as the sentence on line 16, so a plan could not say which is meant. Reword one of them. [line 16]
    - "nothing" cannot be a fact: under `needs:` it says that a way needs nothing. Give the fact other words. [line 20]
  
  Not sound: 3 problems to fix.
  [1]

Domains: brackets in a kind (P32).

  $ vivace check d8.domain
  The domain could not be read (2 errors).
  
    line 5: I can't read "a(b)(c)" as a kind. Write its name, and its plural in brackets if it is not the name with an s: `person (people)`.
    line 5: I can't read "person (people) of note" as a kind. Write its name, and its plural in brackets if it is not the name with an s: `person (people)`.
  [2]

Work under way is reported apart from where its outcome stands (F23, D23):
a second way started on an outcome that is done, or that a broken limit has
stopped, is shown.

  $ vivace status w.history
  P (g), as of 2027-01-06, the date of the last event
  
  Goals
    done        G
                  claimed: Ana finished "Sow by hand", 2027-01-02
    stopped     H
                  It was done, and a limit on it is now broken: it must have "Y is small", and now "it is not so that Y is small" (observed by Ana, 2027-01-06). Change what broke it, or change the plan.
  
  Facts given, observed or checked
    Y is large: observed by Ana, 2027-01-06
  
  Facts claimed, and checked by nobody
    X is sown: claimed: Ana finished "Sow by hand", 2027-01-02
    Y is sown: claimed: Ana finished "Scatter", 2027-01-05; now in doubt
  
  Limits and due dates
    Broken
      - "H" must have "Y is small", and now "it is not so that Y is small" (observed by Ana, 2027-01-06). Change what broke it, or change the plan. [line 10]
  
  Work under way that the standing does not show (2)
    - "Sow by drill" is under way (started 2027-01-03 by Ben) for "G", which is done. End it with `cancelled`, or with `finished` or `failed` if the work went on to its end.
    - "Plant out" is under way (started 2027-01-04 by Ben) for "H", which is stopped. End it with `cancelled`, or with `finished` or `failed` if the work went on to its end.
  
  Remarks (1)
    - 2027-01-04: Ben started "Plant out" for "H" while another way to it is under way: "Scatter" (started 2027-01-03 by Ana). One outcome needs one way; the other is ended with `cancelled`.
  [1]

  $ vivace next w.history
  P (g), as of 2027-01-06, the date of the last event
  
  Can start now
    nothing
  
  Under way, where the outcome stands otherwise
    - "Sow by drill" is under way (started 2027-01-03 by Ben) for "G", which is done. End it with `cancelled`, or with `finished` or `failed` if the work went on to its end.
    - "Plant out" is under way (started 2027-01-04 by Ben) for "H", which is stopped. End it with `cancelled`, or with `finished` or `failed` if the work went on to its end.
  
  Needs a decision
    - "H": It was done, and a limit on it is now broken: it must have "Y is small", and now "it is not so that Y is small" (observed by Ana, 2027-01-06). Change what broke it, or change the plan.
  
  Limits broken
    - "H" must have "Y is small", and now "it is not so that Y is small" (observed by Ana, 2027-01-06). Change what broke it, or change the plan. [line 10]

The ninth trial's garden (`usability/pex-5`): what stands under `should:` or
`must:` is worked out from the values recorded, and a name whose second word
is no value of the domain is a name.

  $ vivace check garden/garden.plan | tail -1
  Sound and complete: every goal has a way, and every need is met.

  $ vivace status garden/garden.history | grep -A3 "^Limits\|^Work under way\|opening day is on"
    the opening day is on or before 2027-05-01: observed by Ana, 2027-03-08
    North Bed is sown on 2027-03-20: observed by ana, 2027-03-20
    North Bed is labelled "Tomatoes & beans": observed by ana, 2027-03-20
    the sowing day of North Bed is on or before 14 days before the opening day: observed by ana, 2027-03-20
  --
  Work under way that the standing does not show (1)
    - "Hire a rotavator" is under way (started 2027-03-02 by Ben) for "North Bed is dug over", which is done. End it with `cancelled`, or with `finished` or `failed` if the work went on to its end.
  
  Remarks (2)

After the ninth trial (D54). One name in two kinds is refused whatever the
domain's sentences.

  $ vivace check k.plan
  The plan could not be read (1 error).
  
    line 4: "X" is declared as a bed and as a person. One name stands for one thing: give the two different names.
  [2]

A limit that would keep its own outcome from starting is a problem of the
plan.

  $ vivace check garden/deadlock.plan | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - Nothing under "The garden is open" can start until it has "the sowing day of North Bed is on or before 14 days before the opening day", as its `must:` says, and nothing in the plan finds out whether "the sowing day of North Bed is known". Add an outcome, not under this one, that is done when it is known; or put the limit in the `done when:` of the outcome it is about. [line 13]
  
