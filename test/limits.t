Limits and due dates (P/Ex iteration 5). A `must:` holds whichever way
is taken; a `should:` is wanted and blocks nothing; `due:` takes a
date, a date the domain names, or days before or after either.

  $ cat > kyoto.plan <<END
  > plan Kyoto in spring
  > domain: trip
  > travellers: Ana
  > stays: Ryokan
  > 
  > must: the return is after the departure
  > 
  > goal Everything is set
  >   outcome Dates fixed
  >     done when: the departure is known, the return is known
  >     by Agree dates
  >       needs: nothing
  >   outcome Ryokan is reserved
  >     must: the nightly rate of Ryokan is at most 150
  >     should: Ryokan is paid for
  >     due: 60 days before the departure
  >     by Reserve online
  >       needs: the departure is known
  >     or by Ask an agent
  >   outcome Ana has a valid passport
  >     due: 2027-02-01
  >     by Renew it
  >       needs: nothing
  > 
  > outcome the nightly rate of Ryokan is known
  >   by Ask the ryokan
  >     needs: nothing
  > END
  $ vivace check kyoto.plan
  Kyoto in spring (trip): 1 goal, 5 outcomes, 5 ways
  
  Problems (1)
    - Nothing under "Everything is set" can start until it has "the return is after the departure", as its `must:` says, and "the return is known" is found out only by work under it ("Dates fixed"): it would wait on itself. Put the limit in the `done when:` of the outcome it is about, or have the value found out by an outcome that is not under this one. [line 8]
  
  Alternatives not detailed (1)
    - "Ask an agent" (another way to "Ryokan is reserved") is only outlined.
  
  Suggestions (2)
    - The goal "Everything is set" does not say how anyone will check that it is reached. Add `check:` with what to look at. [line 8]
    - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
  
  Not sound: 1 problem to fix.
  [1]

A limit gates every way: the reservation waits for the rate to be
found, though no way says it needs it.

  $ vivace waits kyoto.plan "Ryokan is reserved"
  "Ryokan is reserved" waits on
    - "Dates fixed": "Reserve online" needs "the departure is known", which "Dates fixed" makes true
    - "the nightly rate of Ryokan is known": "Reserve online" needs "the nightly rate of Ryokan is at most 150", which is settled once "the nightly rate of Ryokan is known" is done

With a history, reports say what is due, soonest first.

  $ cat > kyoto.history <<END
  > history of Kyoto in spring
  > plan: kyoto.plan
  > 
  > 2027-01-04 Ana: observed: Ryokan costs 120 a night
  > 2027-01-05 Ana: observed: the trip leaves on 2027-04-03, the trip returns on 2027-04-17
  > 2027-01-06 Ana: started "Reserve online"
  > 2027-01-06 Ana: finished "Reserve online"
  > END
  $ vivace next kyoto.history
  Kyoto in spring (trip), as of 2027-01-06, the date of the last event
  
  Can start now
    - "Renew it", for "Ana has a valid passport"
  
  Due
    - 2027-02-01: "Ana has a valid passport", in 26 days
  $ vivace status kyoto.history | sed -n '/^Limits/,$p'
  Limits and due dates
    Wanted
      - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
    Due
      - 2027-02-01: "Ana has a valid passport", in 26 days
  $ vivace status kyoto.history > /dev/null; echo $?
  0

Before the dates are known, a due date that reads them cannot be told.

  $ vivace --as-of 2027-01-04 next kyoto.history | sed -n '/^Due/,$p'
  Due
    - "Ryokan is reserved" is due 60 days before the departure, which cannot be told until the departure is known.
    - 2027-02-01: "Ana has a valid passport", in 28 days

A limit that breaks after the work is done: the outcome is no longer
done, what needs it waits, and the report says what broke it.

  $ cat >> kyoto.history <<END
  > 2027-02-10 Ana: observed: Ryokan costs 180 a night
  > END
  $ vivace status kyoto.history | sed -n '/^Goals/,/^$/p;/^Limits/,$p'
  Goals
    under way   Everything is set
                  1 of 3 parts done
    done          Dates fixed
                    observed by Ana, 2027-01-05
    stopped       Ryokan is reserved
                    It was done, and a limit on it is now broken: it must have "the nightly rate of Ryokan is at most 150", and now "the nightly rate of Ryokan is not at most 150" (observed by Ana, 2027-02-10). Change what broke it, or change the plan.
    ready         Ana has a valid passport
                    "Renew it" can start
  
  Limits and due dates
    Broken
      - "Ryokan is reserved" must have "the nightly rate of Ryokan is at most 150", and now "the nightly rate of Ryokan is not at most 150" (observed by Ana, 2027-02-10). Change what broke it, or change the plan. [line 13]
    Late
      - "Ana has a valid passport" was due on 2027-02-01 and is not done: 9 days late.
      - Held up by "Ana has a valid passport" being late: "Everything is set".
    Wanted
      - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
  $ vivace check kyoto.history | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - "Ryokan is reserved" must have "the nightly rate of Ryokan is at most 150", and now "the nightly rate of Ryokan is not at most 150" (observed by Ana, 2027-02-10). Change what broke it, or change the plan. [line 13]
    - "Ana has a valid passport" was due on 2027-02-01 and is not done: 9 days late.
  
  $ vivace status kyoto.history > /dev/null; echo $?
  1

The date asked for decides what is late.

  $ vivace --as-of 2027-01-31 status kyoto.history | sed -n '/^Limits/,$p'
  Limits and due dates
    Wanted
      - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
    Due
      - 2027-02-01: "Ana has a valid passport", in 1 day

Done after the due date is kept as part of the record.

  $ cat >> kyoto.history <<END
  > 2027-02-11 Ana: observed: Ryokan costs 140 a night
  > 2027-02-12 Ana: started "Renew it"
  > 2027-02-14 Ana: finished "Renew it"
  > END
  $ vivace status kyoto.history | sed -n '/^Limits/,$p'
  Limits and due dates
    Done late
      - "Ana has a valid passport" was due on 2027-02-01 and was done on 2027-02-14: 13 days late.
    Wanted
      - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
  $ vivace check kyoto.history | sed -n '/kept as the record/,/^$/p'
  Problems in what happened, kept as the record (nothing here can be fixed) (1)
    - "Ana has a valid passport" was due on 2027-02-01 and was done on 2027-02-14: 13 days late.
  
  $ vivace status kyoto.history > /dev/null; echo $?
  0

A limit at the top of the plan holds for every goal.

  $ cat >> kyoto.history <<END
  > 2027-02-20 Ana: observed: the trip returns on 2027-04-01
  > END
  $ vivace next kyoto.history | sed -n '/^Limits broken/,/^$/p'
  Limits broken
    - "Everything is set" must have "the return is after the departure", and now "the return is not after the departure" (observed by Ana, 2027-02-20). Change what broke it, or change the plan. [line 8]
  

What cannot be read after `due:`.

  $ sed 's/due: 2027-02-01/due: next Tuesday/; s/due: 60 days before the departure/due: the nightly rate of Ryokan/' kyoto.plan > bad.plan
  $ vivace check bad.plan
  The plan could not be read (2 errors).
  
    line 16: "the nightly rate of Ryokan" is a number, and `due:` takes a date.
    line 21: I can't read "next Tuesday" as when this is due. After `due:` comes a date (2027-05-01), a date the domain names (run `vivace domain trip`), or `N days before` or `N days after` either, with N a whole number of days written in figures.
  [2]

From the fourth trial. Work finished while a limit could not be told
is not done: not knowing is treated no better than knowing it fails.

  $ cat > untold.history <<END
  > history of Kyoto in spring
  > plan: kyoto.plan
  > 
  > 2027-01-05 Ana: observed: the trip leaves on 2027-04-03, the trip returns on 2027-04-17
  > 2027-01-06 Ana: started "Ask an agent"
  > 2027-01-07 Ana: finished "Ask an agent"
  > END
  $ vivace status untold.history | grep -A1 "Ryokan is reserved"
    stopped       Ryokan is reserved
                    The work is finished, and a limit on it cannot be told: it must have "the nightly rate of Ryokan is at most 150" (not known: the nightly rate of Ryokan). Find the value out and record it.
  --
    Ryokan is reserved: claimed: Ana finished "Ask an agent", 2027-01-07
  
  --
      - The work for "Ryokan is reserved" is finished, and it must have "the nightly rate of Ryokan is at most 150" (not known: the nightly rate of Ryokan), which cannot be told. Find the value out and record it. [line 13]
    Wanted
      - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
    Due
  --
      - 2027-02-02 (60 days before the departure): "Ryokan is reserved", in 26 days
  $ vivace status untold.history > /dev/null; echo $?
  1

A deadline that is wanted is never a problem (D23).

  $ sed 's/    due: 2027-02-01/    should be done by: 2027-02-01/' kyoto.plan > soft.plan
  $ sed 's/kyoto.plan/soft.plan/' untold.history | sed '$d' | sed '$d' > soft.history
  $ vivace status soft.history | sed -n '/^Limits/,$p'
  Limits and due dates
    Wanted
      - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
    Due
      - 2027-02-01: "Ana has a valid passport", wanted by then
      - 2027-02-02 (60 days before the departure): "Ryokan is reserved", in 28 days
  $ echo '2027-02-10 Ana: observed: Ryokan costs 120 a night' >> soft.history
  $ vivace status soft.history | sed -n '/^Limits/,$p'
  Limits and due dates
    Late
      - "Ryokan is reserved" was due on 2027-02-02 (60 days before the departure) and is not done: 8 days late.
      - Held up by "Ryokan is reserved" being late: "Everything is set".
    Wanted
      - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
      - "Ana has a valid passport" should be done by 2027-02-01 and is not: 9 days past.
  $ vivace check soft.history | sed -n '/^Problems/,/^$/p;/^Suggestions/,/^$/p'
  Problems (1)
    - "Ryokan is reserved" was due on 2027-02-02 (60 days before the departure) and is not done: 8 days late.
  
  Suggestions (3)
    - The goal "Everything is set" does not say how anyone will check that it is reached. Add `check:` with what to look at. [line 8]
    - "Ryokan is reserved" should have "Ryokan is paid for", and that is not known to be so yet.
    - "Ana has a valid passport" should be done by 2027-02-01 and is not: 9 days past.
  
