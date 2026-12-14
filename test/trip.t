P/Ex iteration 1, over the Trip domain. The plan is examples/trip/tokyo.plan;
each broken variant is that plan with one change.

  $ P=../examples/trip/tokyo.plan
  $ vivace check $P
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 14 ways
  
  Alternatives not detailed (3)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has a valid passport") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Sound and complete: every goal has a way, and every need is met.

A need nothing meets.

  $ sed 's/needs: the itinerary is agreed/needs: Ana has a visa for Tokyo/' $P > v.plan
  $ vivace check v.plan
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 14 ways
  
  Problems (1)
    - "Pack the night before" (the way to "Bags are packed") needs "Ana has a visa for Tokyo", but nothing in the plan makes that true and it is not listed under `known:`. Add an outcome, with a way, that is done when it holds; or, if it is already true, list it under `known:`.
  
  Alternatives not detailed (3)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has a valid passport") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Not sound: 1 problem to fix.
  [1]

A need that is known to be false, once nothing renews the passport.

  $ sed 's/outcome Ben has a valid passport/outcome Ben has travel insurance/' $P > v.plan
  $ vivace check v.plan
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 14 ways
  
  Problems (1)
    - "Fly and take the train" (the way to "Both arrive in Tokyo") and "Book direct with the airline" (the way to "Travel is booked") each need "Ben has a valid passport", but that is known to be false and nothing in the plan changes it. Add an outcome, with a way, that is done when it holds.
  
  Alternatives not detailed (3)
    - "Ben has travel insurance": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has travel insurance") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Not sound: 1 problem to fix.
  [1]

Parts that do not add up to the whole.

  $ sed 's/done when: the dates are agreed, the itinerary is agreed/&, Hotel in Shinjuku is paid for/' $P > v.plan
  $ vivace check v.plan
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 14 ways
  
  Problems (1)
    - "The plan is settled" is done when "Hotel in Shinjuku is paid for", but none of its parts makes that true. Add a part that does, or drop it from `done when:`. [line 23]
  
  Alternatives not detailed (3)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has a valid passport") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Not sound: 1 problem to fix.
  [1]

Steps that do not add up to the outcome of their way.

  $ sed 's/done when: Flight out is paid for, Flight home is paid for$/done when: Flight out is paid for/' $P > v.plan
  $ vivace check v.plan
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 14 ways
  
  Problems (1)
    - "Travel is booked" is done when "Flight home is paid for", but the steps of "Book direct with the airline" do not make that true. Add a step that is done when it holds, widen the `done when:` of a step that nearly does, or state it under `also gives:`. [line 53]
  
  Alternatives not detailed (3)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has a valid passport") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Not sound: 1 problem to fix.
  [1]

Outcomes that wait on each other.

  $ sed '/by Ask her manager/,/needs/s/needs: nothing/needs: the itinerary is agreed/' $P > v.plan
  $ vivace check v.plan
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 14 ways
  
  Problems (1)
    - These outcomes wait on each other, so none of them can start: "Dates fixed" waits on "Ana has leave from work" waits on "Itinerary fixed" waits on "Dates fixed". The reasons: "Agree dates around work" needs "Ana has leave from work", which is an outcome of the plan; "Ask her manager" needs "the itinerary is agreed", which "Itinerary fixed" makes true; "Draft and review together" needs "the dates are agreed", which "Dates fixed" makes true. One of these needs has to go, or be met some other way.
  
  Alternatives not detailed (3)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has a valid passport") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Not sound: 1 problem to fix.
  [1]

A way that needs what only its own step makes true.

  $ sed 's/needs: the dates are agreed, Ana has a valid passport, Ben has a valid passport/&, Flight out is booked/' $P > v.plan
  $ vivace check v.plan
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 14 ways
  
  Problems (1)
    - "Book direct with the airline" (the way to "Travel is booked") needs "Flight out is booked" before it starts, but that is only made true by "Seats held", which is part of it. Move the need to the step that has it, or make it true elsewhere. [line 56]
  
  Alternatives not detailed (3)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has a valid passport") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Not sound: 1 problem to fix.
  [1]

An outcome left with no way: the plan is still sound, and says what waits.

  $ sed '/by Ask his manager/,/needs: nothing/d' $P > v.plan
  $ vivace check v.plan
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 13 ways
  
  Still open (1)
    - "Ben has leave from work" has no way to achieve it yet. Add `by NAME` under it. Waiting on it: "Agree dates around work" (the way to "Dates fixed"), which needs "Ben has leave from work". [line 40]
  
  Alternatives not detailed (3)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Renew in person" (another way to "Ben has a valid passport") is only outlined.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Sound so far: 1 thing is still open.

A plan that cannot be read reports every fault it finds, by line.

  $ cat > bad.plan <<END
  > plan Weekend away
  > domain: trip
  > travellers: Ana
  > stays: Cabin
  > task Book the cabin
  > goal Ready
  >   done when: Cabin is reserved, Carl has packed
  >   by Sort it out
  >     need: Ana has a passport
  >   by Wing it
  >   outcome Ready
  >     done when: Ana is happy
  > END
  $ vivace check bad.plan
  The plan could not be read (6 errors).
  
    line 5: I don't understand "task Book the cabin" at the top of a plan. The top can hold: `plan NAME`, `domain: trip`, `travellers:`, `places:`, `journeys:`, `stays:`, `known:`, `rules:`, `must:`, `should:`, `goal NAME`, `outcome NAME`.
    line 6: "Ready" has both parts and ways. Put the outcomes that belong to one way under that way, or remove the ways.
    line 7: "Carl" is not one of this plan's travellers (Ana). Correct the name, or add it to the `travellers:` line near the top of the plan.
    line 9: I don't understand "need: Ana has a passport" inside a way. A way can hold: `needs:`, `also gives:`, `tries:`, `note:`, `outcome NAME`.
    line 10: An outcome has one expected way, written `by`. Write further ways as `or by`.
    line 12: The trip domain has no fact like "Ana is happy". Run `vivace domain trip` to see every fact it has.
  [2]

  $ printf 'plan X\ngoal Y\n' > nodomain.plan
  $ vivace check nodomain.plan
  The plan does not say what it is about. Add a line `domain: NAME`; the domains shipped with the tool are: trip, website.
  [2]

Advice is given apart from problems, and does not make a plan unsound.

  $ cat > advice.plan <<END
  > plan Weekend away
  > domain: trip
  > travellers: Ana, Ben
  > stays: Cabin
  > goal Cabin is reserved
  >   done when: Cabin is reserved
  >   by Phone the owner
  >     needs: nothing
  > outcome Ana has packed
  >   by Pack on Friday
  >     needs: nothing
  > END
  $ vivace check advice.plan
  Weekend away (trip): 1 goal, 2 outcomes, 2 ways
  
  Suggestions (4)
    - The goal "Cabin is reserved" does not say how anyone will check that it is reached. Add `check:` with what to look at. [line 5]
    - "Cabin is reserved" is named after the fact that makes it done, so its `done when:` line says nothing more and can go. [line 5]
    - Nothing in the plan needs what "Ana has packed" makes true. If the plan exists for it, write it as a `goal`; if not, it may not belong here. [line 9]
    - "Ben" is declared as a traveller, and no fact in the plan mentions it.
  
  Sound and complete: every goal has a way, and every need is met.
