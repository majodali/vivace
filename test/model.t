A domain is a document. The two shipped with the tool are checked like
any other.

  $ vivace check ../domains/trip.domain
  trip (a domain): 4 kinds of thing, 18 facts
  
  Sound: every fact can be stated and denied, and no two read alike.
  $ vivace check ../domains/website.domain
  website (a domain): 2 kinds of thing, 13 facts
  
  Sound: every fact can be stated and denied, and no two read alike.

A domain of one's own sits beside the plan that uses it.

  $ cat > garden.domain <<END
  > domain: garden
  > about: growing things in beds, through a season
  > 
  > kinds: bed, crop, person (people)
  > 
  > facts:
  >   {bed} is dug over
  >     about: The soil of the bed is turned and free of weeds.
  >     not so: {bed} is not dug over
  > 
  >   {crop} is sown in {bed}
  >     not so: {crop} is not sown in {bed}
  > 
  >   {person} has watered {bed}
  >     about: The person watered the bed today.
  >     not so: {person} has not watered {bed}
  > END
  $ vivace check garden.domain
  garden (a domain): 3 kinds of thing, 3 facts
  
  Suggestions (1)
    - "{crop} is sown in {bed}" has no `about:`. A line on what it means helps whoever chooses between facts. [line 11]
  
  Sound: every fact can be stated and denied, and no two read alike.
  $ vivace domain garden
  garden: growing things in beds, through a season
  
  Kinds of thing (declare them as `beds: Name, Name`)
    bed (plural: beds)
    crop (plural: crops)
    person (plural: people)
  
  Facts, and how each is denied
    {bed} is dug over
        The soil of the bed is turned and free of weeds.
        not so: {bed} is not dug over
    {crop} is sown in {bed}
        not so: {crop} is not sown in {bed}
    {person} has watered {bed}
        The person watered the bed today.
        not so: {person} has not watered {bed}
  $ cat > spring.plan <<END
  > plan Spring sowing
  > domain: garden
  > beds: North bed
  > crops: Garlic
  > people: Ida
  > 
  > goal Garlic is sown in North bed
  >   by Sow in rows
  >     needs: North bed is dug over
  > 
  > outcome North bed is dug over
  >   by Dig on Saturday
  >     needs: nothing
  > END
  $ vivace check spring.plan
  Spring sowing (garden): 1 goal, 2 outcomes, 2 ways
  
  Suggestions (2)
    - The goal "Garlic is sown in North bed" does not say how anyone will check that it is reached. Add `check:` with what to look at. [line 7]
    - "Ida" is declared as a person, and no fact in the plan mentions it.
  
  Sound and complete: every goal has a way, and every need is met.
  $ vivace order spring.plan
  Spring sowing: the order the plan allows. Work in one stage can go on at the same time.
  
  Stage 1
    - "Dig on Saturday", for "North bed is dug over"
  
  Stage 2
    - "Sow in rows", for "Garlic is sown in North bed"
  $ cat > spring.history <<END
  > history of Spring sowing
  > plan: spring.plan
  > 
  > 2027-03-06 Ida: started "Dig on Saturday"
  > 2027-03-06 Ida: finished "Dig on Saturday"
  > 2027-03-07 Ida: observed: Ida has watered North bed
  > END
  $ vivace next spring.history
  Spring sowing (garden), as of 2027-03-07, the date of the last event
  
  Can start now
    - "Sow in rows", for "Garlic is sown in North bed"

A domain beside the plan is used before a shipped one of the same name.

  $ sed 's/^domain: garden/domain: trip/' garden.domain > trip.domain
  $ sed 's/^domain: garden/domain: trip/' spring.plan > shadow.plan
  $ vivace check shadow.plan | head -1
  Spring sowing (trip): 1 goal, 2 outcomes, 2 ways

What is wrong with a domain is said in its own words. A domain that
cannot be read:

  $ cat > unread.domain <<END
  > domain: unread
  > kinds: bed, (beds)
  > colour: green
  > facts:
  >   {bed is dug over
  >     not so: {bed} is not dug over
  >   {bed} is sown
  >     denied: {bed} is not sown
  > END
  $ vivace check unread.domain
  The domain could not be read (4 errors).
  
    line 2: I can't read "(beds)" as a kind. Write its name, and its plural in brackets if it is not the name with an s: `person (people)`.
    line 3: I don't understand "colour: green" at the top of a domain. The top can hold: `domain: NAME`, `about:`, `kinds:`, `values:`, `facts:`.
    line 5: The braces in "{bed is dug over" do not pair up. A slot is a kind in braces: `{traveller} has a valid passport`.
    line 8: I don't understand "denied: {bed} is not sown" under a fact. A fact can have `about: what it means`, `not so: the sentence that denies it`, `at most one {SLOT}` and `called: a name for its value`. A new fact starts at the same indent as the fact above.
  [2]

A domain that can be read and is not sound:

  $ cat > unsound.domain <<END
  > domain: unsound
  > kinds: bed, crop, rule, bed
  > facts:
  >   {bed} is dug over
  >     not so: {bed} is not dug over
  >   {plot} is dug over
  >     not so: {plot} is not dug over
  >   {Bed} is  dug over
  >     not so: {bed} is fallow
  >   {crop} is sown in {bed}
  >     not so: {bed} has no {crop}
  >   {crop} {bed} are paired
  >     not so: {crop} {bed} are not paired
  >   {bed} is mulched
  > END
  $ vivace check unsound.domain
  unsound (a domain): 3 kinds of thing, 6 facts
  
  Problems (9)
    - A plan lists its things under the plural of their kind, and "rules:" already begins another line of a plan. Give the kind "rule" another plural. [line 2]
    - The kind "bed", or its plural "beds", is given twice. Each kind needs its own two words. [line 2]
    - "{plot} is dug over" has a slot for "plot", which is not a kind of this domain (bed, crop, rule) nor a kind of value (date, number, text). Correct it, or add the kind to `kinds:`. [line 6]
    - "{plot} is not dug over" has a slot for "plot", which is not a kind of this domain (bed, crop, rule) nor a kind of value (date, number, text). Correct it, or add the kind to `kinds:`. [line 6]
    - "{Bed} is  dug over" has a slot for "Bed", which is not a kind of this domain (bed, crop, rule) nor a kind of value (date, number, text). Correct it, or add the kind to `kinds:`. [line 8]
    - "{Bed} is  dug over" reads the same as the sentence on line 4, so a plan could not say which is meant. Reword one of them. [line 8]
    - "{Bed} is  dug over" and its denial "{bed} is fallow" do not have the same slots in the same order, so the denial would not be about the same things. [line 8]
    - "{crop} is sown in {bed}" and its denial "{bed} has no {crop}" do not have the same slots in the same order, so the denial would not be about the same things. [line 10]
    - "{bed} is mulched" can be stated but not denied. Add under it `not so:` with the sentence that says it is false; a plan needs it to record that the fact was found not to hold. (A fact with `at most one` of a value needs none: another value denies it.) [line 14]
  
  Suggestions (6)
    - "{bed} is dug over" has no `about:`. A line on what it means helps whoever chooses between facts. [line 4]
    - "{plot} is dug over" has no `about:`. A line on what it means helps whoever chooses between facts. [line 6]
    - "{Bed} is  dug over" has no `about:`. A line on what it means helps whoever chooses between facts. [line 8]
    - "{crop} is sown in {bed}" has no `about:`. A line on what it means helps whoever chooses between facts. [line 10]
    - "{crop} {bed} are paired" has no `about:`. A line on what it means helps whoever chooses between facts. [line 12]
    - "{bed} is mulched" has no `about:`. A line on what it means helps whoever chooses between facts. [line 14]
  
  Not sound: 9 problems to fix.
  [1]

A plan about a domain that is not sound, or not there, is not read.

  $ printf 'plan X\ndomain: unsound\ngoal Y\n' > x.plan
  $ vivace check x.plan
  The domain unsound (./unsound.domain) has 9 problems, so a plan about it cannot be read. The first: A plan lists its things under the plural of their kind, and "rules:" already begins another line of a plan. Give the kind "rule" another plural. [line 2] Run `vivace check ./unsound.domain` for all of them.
  [2]
  $ printf 'plan X\ndomain: unread\ngoal Y\n' > y.plan
  $ vivace check y.plan
  The domain unread (./unread.domain) could not be read (4 errors).
  
    line 2: I can't read "(beds)" as a kind. Write its name, and its plural in brackets if it is not the name with an s: `person (people)`.
    line 3: I don't understand "colour: green" at the top of a domain. The top can hold: `domain: NAME`, `about:`, `kinds:`, `values:`, `facts:`.
    line 5: The braces in "{bed is dug over" do not pair up. A slot is a kind in braces: `{traveller} has a valid passport`.
    line 8: I don't understand "denied: {bed} is not sown" under a fact. A fact can have `about: what it means`, `not so: the sentence that denies it`, `at most one {SLOT}` and `called: a name for its value`. A new fact starts at the same indent as the fact above.
  [2]
  $ printf 'plan X\ndomain: orchard\ngoal Y\n' > z.plan
  $ vivace check z.plan
  There is no domain named "orchard". The domains shipped with the tool are: trip, website. A domain of your own is a file orchard.domain beside the file that names it.
  [2]
  $ sed 's/^domain: garden/domain: allotment/' garden.domain > plot.domain
  $ printf 'plan X\ndomain: plot\ngoal Y\n' > w.plan
  $ vivace check w.plan
  The domain found for "plot" (./plot.domain) calls itself "allotment". The name in its `domain:` line and the name a plan uses must be the same.
  [2]

The other commands are asked of a plan or a history.

  $ vivace status garden.domain
  This file is a domain. `vivace check` checks it, and `vivace domain NAME` shows it; the other commands are asked of a plan or a history.
  [2]

A domain can be shown by the path of its file.

  $ mkdir sub && cp garden.domain sub/
  $ vivace domain sub/garden.domain | head -1
  garden: growing things in beds, through a season
