A history names its plan, and every command answers for the plan as it
stands after the events.

  $ cp ../examples/trip/tokyo.plan ../examples/trip/tokyo.history .
  $ vivace status tokyo.history
  Two weeks in Tokyo (trip), as of 2027-01-21, the date of the last event
  
  Goals
    waiting     Both arrive in Tokyo
                  "Fly and take the train" needs "Flight out is paid for", "Ana has packed", "Ben has packed", "Ben has a valid passport", "Hotel in Shinjuku is reserved"
                  check: both have sent a photo from the hotel lobby
  
  Outcomes
    under way   Everything is ready to leave
                  2 of 8 parts done
    under way     The plan is settled
                    1 of 2 parts done
    done            Dates fixed
                      claimed: Ana finished "Agree dates around work", 2027-01-10
    ready           Itinerary fixed
                      "Draft and review together" can start
    done          Ana has leave from work
                    claimed: Ana finished "Ask her manager", 2027-01-06
    done          Ben has leave from work
                    claimed: Ben finished "Ask his manager", 2027-01-08
    ready         Ben has a valid passport
                    "Renew in person" can start (it is only outlined, so what it needs is not known)
    waiting       Travel is booked
                    "Book direct with the airline" needs "Ben has a valid passport"
    waiting         Seats held
                      "Reserve on the airline site" needs "Ben has a valid passport"
    waiting         Flights paid
                      "Pay by card" needs "Ben has a valid passport", "Flight out is booked", "Flight home is booked"
    under way     Somewhere to stay
                    "Reserve with free cancellation", started 2027-01-11 by Ana
                    check: the confirmation names both travellers and the agreed dates
    waiting       Both are insured
                    "Buy a joint policy" needs "Flight out is booked", "Flight home is booked"
    waiting       Bags are packed
                    "Pack the night before" needs "the itinerary is agreed"
  
  Facts given, observed or checked
    Ana has a valid passport: known from the plan
    Ben has no valid passport: known from the plan
  
  Facts claimed, and checked by nobody
    Ana has leave from work: claimed: Ana finished "Ask her manager", 2027-01-06
    Ben has leave from work: claimed: Ben finished "Ask his manager", 2027-01-08
    the dates are agreed: claimed: Ana finished "Agree dates around work", 2027-01-10
  $ vivace next tokyo.history
  Two weeks in Tokyo (trip), as of 2027-01-21, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
    - "Renew in person", for "Ben has a valid passport"
  
  Under way
    - "Reserve with free cancellation", started 2027-01-11 by Ana, for "Somewhere to stay"
  $ vivace order tokyo.history
  Two weeks in Tokyo: the order the plan allows. Work in one stage can go on at the same time.
  
  Already done: "Dates fixed", "Ana has leave from work", "Ben has leave from work"
  
  Stage 1
    - "Draft and review together", for "Itinerary fixed"
    - "Renew in person", for "Ben has a valid passport"
    - "Reserve with free cancellation", for "Somewhere to stay"
    which completes: "The plan is settled"
  
  Stage 2
    - "Reserve on the airline site", for "Seats held"
    - "Pack the night before", for "Bags are packed"
  
  Stage 3
    - "Pay by card", for "Flights paid"
    - "Buy a joint policy", for "Both are insured"
    which completes: "Travel is booked", "Everything is ready to leave"
  
  Stage 4
    - "Fly and take the train", for "Both arrive in Tokyo"
  $ vivace check tokyo.history
  Two weeks in Tokyo (trip), as of 2027-01-21, the date of the last event: 1 goal, 14 outcomes, 14 ways
  
  Still open (1)
    - "Renew in person" (the way to "Ben has a valid passport") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 49]
  
  Alternatives not detailed (2)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Sound so far: 1 thing is still open.

A way that failed can be started again, or another chosen. Before Ben
chooses, his passport needs a decision.

  $ sed '$d' tokyo.history > failed.history
  $ vivace next failed.history
  Two weeks in Tokyo (trip), as of 2027-01-20, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
  
  Under way
    - "Reserve with free cancellation", started 2027-01-11 by Ana, for "Somewhere to stay"
  
  Needs a decision
    - "Ben has a valid passport": "Renew by post" failed on 2027-01-20: the form came back, photo rejected. It can be started again (the plan allows it to fail twice), or another way chosen: "Renew in person" (one day, costs more); the plan says other ways exist.
  $ vivace status failed.history | grep -A1 stopped
    stopped       Ben has a valid passport
                    "Renew by post" failed on 2027-01-20: the form came back, photo rejected. It can be started again (the plan allows it to fail twice), or another way chosen: "Renew in person" (one day, costs more); the plan says other ways exist.

He tries again, and fails again.

  $ cat >> failed.history <<END
  > 2027-01-22 Ben: started "Renew by post"
  > 2027-01-30 Ben: failed "Renew by post"
  > END
  $ vivace status failed.history | grep -A1 stopped
    stopped       Ben has a valid passport
                    "Renew by post" has failed twice, which is all the plan allows. Choose another way: "Renew in person" (one day, costs more); the plan says other ways exist.

The plan allows "Renew by post" to fail twice, so it is now ruled out,
and `check` says a decision is needed.

  $ vivace next failed.history
  Two weeks in Tokyo (trip), as of 2027-01-30, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
  
  Under way
    - "Reserve with free cancellation", started 2027-01-11 by Ana, for "Somewhere to stay"
  
  Needs a decision
    - "Ben has a valid passport": "Renew by post" has failed twice, which is all the plan allows. Choose another way: "Renew in person" (one day, costs more); the plan says other ways exist.
  $ vivace check failed.history
  Two weeks in Tokyo (trip), as of 2027-01-30, the date of the last event: 1 goal, 14 outcomes, 12 ways
  
  Still open (1)
    - "Ben has a valid passport" needs a decision. "Renew by post" has failed twice, which is all the plan allows. Choose another way: "Renew in person" (one day, costs more); the plan says other ways exist. Waiting on it: "Fly and take the train" (the way to "Both arrive in Tokyo"), which needs "Ben has a valid passport"; "Book direct with the airline" (the way to "Travel is booked"), which needs "Ben has a valid passport". [line 44]
  
  Alternatives not detailed (1)
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Sound so far: 1 thing is still open.

A third try can still happen. It is kept, and reported.

  $ cat >> failed.history <<END
  > 2027-02-01 Ben: started "Renew by post"
  > END
  $ vivace status failed.history | sed -n '/^Problems/,$p'
  Problems in what happened (1)
    - 2027-02-01: Ben started "Renew by post", though "Renew by post" has failed twice, which is all the plan allows.

A way can be ruled out by saying so, with or without an attempt. With
no way left, the outcome needs one.

  $ sed '$d' tokyo.history > ruled.history
  $ cat >> ruled.history <<END
  > 2027-01-21 Ben: ruled out "Renew by post"
  >   note: the postal service has stopped taking applications
  > END
  $ vivace next ruled.history
  Two weeks in Tokyo (trip), as of 2027-01-21, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
  
  Under way
    - "Reserve with free cancellation", started 2027-01-11 by Ana, for "Somewhere to stay"
  
  Needs a decision
    - "Ben has a valid passport": "Renew by post" was ruled out on 2027-01-21 by Ben: the postal service has stopped taking applications. Choose another way: "Renew in person" (one day, costs more); the plan says other ways exist.
  $ cat >> ruled.history <<END
  > 2027-01-22 Ben: ruled out "Renew in person"
  >   note: no appointments before March
  > END
  $ vivace next ruled.history
  Two weeks in Tokyo (trip), as of 2027-01-22, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
  
  Under way
    - "Reserve with free cancellation", started 2027-01-11 by Ana, for "Somewhere to stay"
  
  Needs a way
    - "Ben has a valid passport": "Renew by post" was ruled out on 2027-01-21 by Ben: the postal service has stopped taking applications. The plan says other ways exist and describes none. Add a way to the plan.
  $ vivace check ruled.history
  Two weeks in Tokyo (trip), as of 2027-01-22, the date of the last event: 1 goal, 14 outcomes, 12 ways
  
  Still open (1)
    - "Ben has a valid passport" has no way to achieve it yet. Add `by NAME` under it. Waiting on it: "Fly and take the train" (the way to "Both arrive in Tokyo"), which needs "Ben has a valid passport"; "Book direct with the airline" (the way to "Travel is booked"), which needs "Ben has a valid passport". [line 44]
  
  Alternatives not detailed (1)
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Sound so far: 1 thing is still open.
  $ cat >> ruled.history <<END
  > 2027-01-23 Ben: chose "Renew in person" for "Ben has a valid passport"
  > END
  $ vivace status ruled.history | sed -n '/^Problems/,$p'
  Problems in what happened (1)
    - 2027-01-23: Ben chose "Renew in person", though "Renew in person" was ruled out on 2027-01-22 by Ben: no appointments before March.
  $ cat >> ruled.history <<END
  > 2027-01-24 Ben: ruled out "Renew in person"
  > END
  $ vivace status ruled.history
  The history could not be read (1 error).
  
    line 19: "Renew in person" was already ruled out on 2027-01-22.
  [2]

A cancelled attempt does not count against the tries the plan allows.

  $ cat > cancelled.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-06 Ben: started "Renew by post"
  > 2027-01-07 Ben: cancelled "Renew by post"
  > 2027-01-08 Ben: started "Renew by post"
  > 2027-01-09 Ben: cancelled "Renew by post"
  > END
  $ vivace status cancelled.history | grep -A1 stopped
    stopped       Ben has a valid passport
                    "Renew by post" was cancelled on 2027-01-09 (the second time). It can be started again (the plan allows it to fail twice), or another way chosen: "Renew in person" (one day, costs more); the plan says other ways exist.

The state as it stood on an earlier date. No command reads the clock:
without a date, it is the date of the last event.

  $ vivace next tokyo.history --as-of 2027-01-07
  Two weeks in Tokyo (trip), as of 2027-01-07, the date asked for (6 later events are left out)
  
  Can start now
    nothing
  
  Under way
    - "Ask his manager", started 2027-01-04 by Ben, for "Ben has leave from work"
    - "Renew by post", started 2027-01-06 by Ben, for "Ben has a valid passport"
  $ vivace status --as-of 2027-01-07 tokyo.history | sed -n '/^Facts/,$p'
  Facts given, observed or checked
    Ana has a valid passport: known from the plan
    Ben has no valid passport: known from the plan
  
  Facts claimed, and checked by nobody
    Ana has leave from work: claimed: Ana finished "Ask her manager", 2027-01-06
  $ vivace next tokyo.history --as-of 2027-03-01 | head -1
  Two weeks in Tokyo (trip), as of 2027-03-01, the date asked for
  $ vivace next tokyo.history --as-of yesterday
  `--as-of` takes a date as YYYY-MM-DD; "yesterday" is not one.
  [2]
  $ vivace next tokyo.plan --as-of 2027-01-07
  `--as-of` needs a history: a plan alone has no dates. Give the history file.
  [2]

What is observed is true from then on, whoever finished what.

  $ cat > seen.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-05 Ben: observed: Ben has a valid passport, the dates are agreed
  >   note: the old passport runs to 2029 after all
  > END
  $ vivace next seen.history
  Two weeks in Tokyo (trip), as of 2027-01-05, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
    - "Ask her manager", for "Ana has leave from work"
    - "Ask his manager", for "Ben has leave from work"
    - "Reserve on the airline site", for "Seats held"
    - "Reserve with free cancellation", for "Somewhere to stay"

An event that breaks the plan's rules, and can have happened, is recorded
and reported.

  $ cat > early.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-05 Ana: started "Reserve with free cancellation"
  > 2027-01-06 Ana: finished "Reserve with free cancellation"
  > END
  $ vivace status early.history | sed -n '/^Facts/,$p'
  Facts given, observed or checked
    Ana has a valid passport: known from the plan
    Ben has no valid passport: known from the plan
  
  Facts claimed, and checked by nobody
    Hotel in Shinjuku is reserved: claimed: Ana finished "Reserve with free cancellation", 2027-01-06
  
  Problems in what happened (1)
    - 2027-01-05: Ana started "Reserve with free cancellation" before what it needs held: "the dates are agreed".
  $ vivace check early.history | head -4
  Two weeks in Tokyo (trip), as of 2027-01-06, the date of the last event: 1 goal, 14 outcomes, 14 ways
  
  Problems in what happened, kept as the record (nothing here can be fixed) (1)
    - 2027-01-05: Ana started "Reserve with free cancellation" before what it needs held: "the dates are agreed".

An event that cannot have happened is refused.

  $ cat > impossible.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-05 Ana: started "Ask her manager"
  > 2027-01-06 Ana: started "Ask her manager"
  > 2027-01-06 Ben: finished "Ask his manager"
  > 2027-01-04 Ben: started "Ask his manager"
  > 2027-01-07 Ben: started "Ask the manager"
  > 2027-01-07 Ben: started "Ben has leave from work"
  > 2027-01-07 Ben: chose "Renew in person" for "Bags are packed"
  > END
  $ vivace status impossible.history
  The history could not be read (6 errors).
  
    line 5: "Ask her manager" is already under way (started 2027-01-05). It ends with `finished`, `failed` or `cancelled` before it can start again.
    line 6: "Ask his manager" is not under way, so it cannot be finished. A `started` event comes first.
    line 7: This event is dated 2027-01-04, before the event above it (2027-01-06). Events are written in the order they happened.
    line 8: The plan has no way named "Ask the manager". An event names a way (what follows `by`), not an outcome.
    line 9: The plan has no way named "Ben has leave from work". An event names a way (what follows `by`), not an outcome.
    line 10: "Renew in person" is not a way to "Bags are packed" in the plan.
  [2]

A history that cannot be read says where.

  $ cat > unread.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-05 Ana: begun "Ask her manager"
  > 2027-01-05 Ana: observed: Ben has a passport
  > 2027-01-05 Ana: chose "Renew in person"
  > Ana started something
  > 2027-01-05 Ana: started Ask her manager
  >   because: she was in
  > END
  $ vivace status unread.history
  The history could not be read (6 errors).
  
    line 4: I don't understand "begun "Ask her manager"" as an event. An event is one of: `started "WAY"`, `finished "WAY"`, `failed "WAY"`, `cancelled "WAY"`, `ruled out "WAY"`, `observed: FACT, FACT`, `chose "WAY" for "OUTCOME"`, `confirmed "OUTCOME"`, `rejected "OUTCOME"`, `changed the plan to FILE`.
    line 5: The trip domain has no fact like "Ben has a passport". Closest: {traveller} has a valid passport; {traveller} has no valid passport; {traveller}'s passport expires on {date}. Run `vivace domain trip` to see every fact it has.
    line 6: Say which outcome the way is chosen for: `chose "WAY" for "OUTCOME"`.
    line 7: An event starts with the date it happened, as YYYY-MM-DD, a day that exists; "Ana" is not one. An event reads `2027-01-04 Ana: started "Ask her manager"`.
    line 8: Name the way in double quotes, as it is named in the plan: `started "Pay by card"`.
    line 9: Only `note: ...` can be indented under an event.
  
  The names of ways and the order of events are checked once every line can be read, so more may follow.
  [2]
  $ cat > lost.history <<END
  > history of Two weeks in Tokyo
  > plan: kyoto.plan
  > END
  $ vivace status lost.history
  The history names the plan ./kyoto.plan, which could not be opened: ./kyoto.plan: No such file or directory
  [2]

Questions of a plan: what an outcome waits on, what it holds up, the
order, and what can start. They take a plan or a history.

  $ vivace order tokyo.plan
  Two weeks in Tokyo: the order the plan allows. Work in one stage can go on at the same time.
  
  Stage 1
    - "Ask her manager", for "Ana has leave from work"
    - "Ask his manager", for "Ben has leave from work"
    - "Renew by post", for "Ben has a valid passport"
  
  Stage 2
    - "Agree dates around work", for "Dates fixed"
  
  Stage 3
    - "Draft and review together", for "Itinerary fixed"
    - "Reserve on the airline site", for "Seats held"
    - "Reserve with free cancellation", for "Somewhere to stay"
    which completes: "The plan is settled"
  
  Stage 4
    - "Pay by card", for "Flights paid"
    - "Buy a joint policy", for "Both are insured"
    - "Pack the night before", for "Bags are packed"
    which completes: "Travel is booked", "Everything is ready to leave"
  
  Stage 5
    - "Fly and take the train", for "Both arrive in Tokyo"
  $ vivace next tokyo.plan
  Two weeks in Tokyo (trip), before anything has happened
  
  Can start now
    - "Ask her manager", for "Ana has leave from work"
    - "Ask his manager", for "Ben has leave from work"
    - "Renew by post", for "Ben has a valid passport"
  $ vivace waits tokyo.plan "Travel is booked"
  "Travel is booked" waits on
    - "Seats held": "Travel is booked" includes "Seats held"
    - "Flights paid": "Travel is booked" includes "Flights paid"
    - "Dates fixed": "Book direct with the airline" needs "the dates are agreed", which "Dates fixed" makes true
    - "Ben has a valid passport": "Book direct with the airline" needs "Ben has a valid passport", which is an outcome of the plan
  
  And, through those, on
    "Ana has leave from work", "Ben has leave from work"
  $ vivace holds tokyo.plan "Dates fixed"
  "Dates fixed" holds up
    - "The plan is settled": "The plan is settled" includes "Dates fixed"
    - "Itinerary fixed": "Draft and review together" needs "the dates are agreed", which "Dates fixed" makes true
    - "Travel is booked": "Book direct with the airline" needs "the dates are agreed", which "Dates fixed" makes true
    - "Seats held": "Seats held" is a step of a way that needs "the dates are agreed", which "Dates fixed" makes true
    - "Flights paid": "Flights paid" is a step of a way that needs "the dates are agreed", which "Dates fixed" makes true
    - "Somewhere to stay": "Reserve with free cancellation" needs "the dates are agreed", which "Dates fixed" makes true
  
  And, through those
    "Everything is ready to leave", "Bags are packed", "Both are insured", "Both arrive in Tokyo"
  $ vivace waits tokyo.plan "Ana has leave from work"
  "Ana has leave from work" waits on nothing.
  $ vivace holds tokyo.history "Ben has a valid passport"
  "Ben has a valid passport" holds up
    - "Both arrive in Tokyo": "Fly and take the train" needs "Ben has a valid passport", which is an outcome of the plan
    - "Everything is ready to leave": "Everything is ready to leave" includes "Ben has a valid passport"
    - "Travel is booked": "Book direct with the airline" needs "Ben has a valid passport", which is an outcome of the plan
    - "Seats held": "Seats held" is a step of a way that needs "Ben has a valid passport", which is an outcome of the plan
    - "Flights paid": "Flights paid" is a step of a way that needs "Ben has a valid passport", which is an outcome of the plan
  
  And, through those
    "Both are insured"
  $ vivace waits tokyo.plan "Travel booked"
  The plan has no outcome named "Travel booked". Its outcomes are: "Both arrive in Tokyo", "Everything is ready to leave", "The plan is settled", "Dates fixed", "Itinerary fixed", "Ana has leave from work", "Ben has leave from work", "Ben has a valid passport", "Travel is booked", "Seats held", "Flights paid", "Somewhere to stay", "Both are insured", "Bags are packed".
  [2]
  $ vivace next ../examples/website/bakery.plan
  A website for the bakery (website), before anything has happened
  
  Can start now
    - "Add a privacy-friendly counter", for "We can see who visits"
    - "Workshop with Rosa", for "the brief is agreed"
  
  Needs a way
    - "Customers can order online"
  $ vivace order ../examples/website/bakery.plan
  A website for the bakery: the order the plan allows. Work in one stage can go on at the same time.
  
  Stage 1
    - "Customers can order online" (no way yet)
    - "Add a privacy-friendly counter", for "We can see who visits"
    - "Workshop with Rosa", for "the brief is agreed"
  
  Stage 2
    - "Two rounds of mock-ups with Rosa", for "Design signed off"
    - "Use a static host", for "Somewhere to run"
    - "Rosa writes, the editor tidies", for "Pages written"
  
  Stage 3
    - "Code the approved design", for "Template ready"
  
  Stage 4
    - "Fill the template", for "Pages built"
  
  Stage 5
    - "Review on a preview link", for "Pages checked"
  
  Stage 6
    - "Publish to the host", for "Pages published"
  
  Stage 7
    - "Run the checker and fix what it finds", for "Accessible"
  
  Stage 8
    - "Point the domain at the host", for "Switched on"
    which completes: "The site is launched"

The questions of the first read trial that a command now answers: what
must be true before the pages are published (1), what can start today
(2, above), whether the site can be switched on before the
accessibility check (5), what is held up if nobody reviews (6), and an
order (7, above).

  $ vivace waits ../examples/website/bakery.plan "Pages published"
  "Pages published" waits on
    - "the brief is agreed": "Pages published" is a step of a way that needs "the brief is agreed", which is an outcome of the plan
    - "Somewhere to run": "Publish to the host" needs "hosting is set up", which "Somewhere to run" makes true
    - "Pages checked": "Publish to the host" needs "Rosa has reviewed Home", which "Pages checked" makes true
  
  And, through those, on
    "Pages built", "Template ready", "Pages written", "Design signed off"
  $ vivace waits ../examples/website/bakery.plan "Switched on"
  "Switched on" waits on
    - "the brief is agreed": "Switched on" is a step of a way that needs "the brief is agreed", which is an outcome of the plan
    - "Pages published": "Point the domain at the host" needs "Home is published", which "Pages published" makes true
    - "Accessible": "Point the domain at the host" needs "the site passes the accessibility check", which "Accessible" makes true
  
  And, through those, on
    "Somewhere to run", "Pages checked", "Pages built", "Template ready", "Pages written", "Design signed off"
  $ vivace holds ../examples/website/bakery.plan "Pages checked"
  "Pages checked" holds up
    - "The site is launched": "The site is launched" includes "Pages checked"
    - "Pages published": "Publish to the host" needs "Rosa has reviewed Home", which "Pages checked" makes true
  
  And, through those
    "Switched on", "Accessible"

The story of one outcome: what was tried for it, in order.

  $ vivace story failed.history "Ben has a valid passport"
  "Ben has a valid passport": what has happened
    2027-01-06 Ben started "Renew by post"
    2027-01-20 Ben failed "Renew by post"
        the form came back, photo rejected
    2027-01-22 Ben started "Renew by post"
    2027-01-30 Ben failed "Renew by post"
    2027-02-01 Ben started "Renew by post"
  
  Now: under way. "Renew by post", started 2027-02-01 by Ben
  $ vivace story tokyo.history "Everything is ready to leave"
  "Everything is ready to leave": what has happened
    2027-01-04 Ana started "Ask her manager"
    2027-01-04 Ben started "Ask his manager"
    2027-01-06 Ana finished "Ask her manager"
    2027-01-06 Ben started "Renew by post"
    2027-01-08 Ben finished "Ask his manager"
    2027-01-09 Ana started "Agree dates around work"
    2027-01-10 Ana finished "Agree dates around work"
    2027-01-11 Ana started "Reserve with free cancellation"
    2027-01-20 Ben failed "Renew by post"
        the form came back, photo rejected
    2027-01-21 Ben chose "Renew in person"
  
  Now: under way. 2 of 8 parts done
  $ vivace story tokyo.plan "Dates fixed"
  Nothing has happened yet for "Dates fixed".
  
  Now: waiting. "Agree dates around work" needs "Ana has leave from work", "Ben has leave from work"
  $ vivace story tokyo.history "Passport"
  The plan has no outcome named "Passport". Its outcomes are: "Both arrive in Tokyo", "Everything is ready to leave", "The plan is settled", "Dates fixed", "Itinerary fixed", "Ana has leave from work", "Ben has leave from work", "Ben has a valid passport", "Travel is booked", "Seats held", "Flights paid", "Somewhere to stay", "Both are insured", "Bags are packed".
  [2]

With the tries used up and no way chosen, every command reads the same
state: no way is in force for the passport until one is chosen.

  $ sed '$d' failed.history > undecided.history
  $ vivace next undecided.history | sed -n '/^Needs/,$p'
  Needs a decision
    - "Ben has a valid passport": "Renew by post" has failed twice, which is all the plan allows. Choose another way: "Renew in person" (one day, costs more); the plan says other ways exist.
  $ vivace order undecided.history | sed -n '/^Stage 1/,/^$/p'
  Stage 1
    - "Draft and review together", for "Itinerary fixed"
    - "Ben has a valid passport" (needs a decision)
    - "Reserve with free cancellation", for "Somewhere to stay"
    which completes: "The plan is settled"
  
  $ vivace waits undecided.history "Ben has a valid passport"
  "Ben has a valid passport" needs a decision. "Renew by post" has failed twice, which is all the plan allows. Choose another way: "Renew in person" (one day, costs more); the plan says other ways exist.
  
  "Ben has a valid passport" waits on nothing.
  $ vivace check undecided.history | sed -n '/^Still open/,/^$/p'
  Still open (1)
    - "Ben has a valid passport" needs a decision. "Renew by post" has failed twice, which is all the plan allows. Choose another way: "Renew in person" (one day, costs more); the plan says other ways exist. Waiting on it: "Fly and take the train" (the way to "Both arrive in Tokyo"), which needs "Ben has a valid passport"; "Book direct with the airline" (the way to "Travel is booked"), which needs "Ben has a valid passport". [line 44]
  

An outcome that says how it is checked is not done on a claim alone.
The hotel is reserved on Ana's word, and waits to be checked.

  $ cat > hotel.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-08 Ana: observed: the dates are agreed
  > 2027-01-11 Ana: started "Reserve with free cancellation"
  > 2027-01-12 Ana: finished "Reserve with free cancellation"
  > END
  $ vivace status hotel.history | grep -A1 "Somewhere to stay"
    to check      Somewhere to stay
                    Claimed, and not yet checked. To check: the confirmation names both travellers and the agreed dates
  $ vivace status hotel.history | sed -n '/^Facts/,$p'
  Facts given, observed or checked
    Ana has a valid passport: known from the plan
    Ben has no valid passport: known from the plan
    the dates are agreed: observed by Ana, 2027-01-08
  
  Facts claimed, and checked by nobody
    Hotel in Shinjuku is reserved: claimed: Ana finished "Reserve with free cancellation", 2027-01-12
  $ vivace next hotel.history | sed -n '/^To check/,/^$/p'
  To check
    - "Somewhere to stay": the confirmation names both travellers and the agreed dates

Ben checks it and confirms. The check is recorded with its author.

  $ cp hotel.history confirmed.history
  $ cat >> confirmed.history <<END
  > 2027-01-13 Ben: confirmed "Somewhere to stay"
  >   note: both names, 3 to 17 April
  > END
  $ vivace status confirmed.history | grep -A1 "Somewhere to stay"
    done          Somewhere to stay
                    checked: Ben confirmed "Somewhere to stay", 2027-01-13
    waiting       Both are insured
  --
    Hotel in Shinjuku is reserved: checked: Ben confirmed "Somewhere to stay", 2027-01-13
  $ vivace status confirmed.history | sed -n '/^Facts/,$p'
  Facts given, observed or checked
    Ana has a valid passport: known from the plan
    Ben has no valid passport: known from the plan
    the dates are agreed: observed by Ana, 2027-01-08
    Hotel in Shinjuku is reserved: checked: Ben confirmed "Somewhere to stay", 2027-01-13

Or he rejects it: the claim fails its check, and the outcome is not done.

  $ cat >> hotel.history <<END
  > 2027-01-13 Ben: rejected "Somewhere to stay"
  >   note: booked for March, not April
  > END
  $ vivace status hotel.history | grep -A1 "Somewhere to stay"
    stopped       Somewhere to stay
                    "Reserve with free cancellation" was finished on 2027-01-12, but since then: "Hotel in Shinjuku is not reserved" (checked: Ben rejected "Somewhere to stay", 2027-01-13). It can be started again.
                    check: the confirmation names both travellers and the agreed dates
  --
    Hotel in Shinjuku is not reserved: checked: Ben rejected "Somewhere to stay", 2027-01-13
  $ vivace story hotel.history "Somewhere to stay"
  "Somewhere to stay": what has happened
    2027-01-11 Ana started "Reserve with free cancellation"
    2027-01-12 Ana finished "Reserve with free cancellation"
    2027-01-13 Ben rejected "Somewhere to stay"
        booked for March, not April
  
  Now: stopped. "Reserve with free cancellation" was finished on 2027-01-12, but since then: "Hotel in Shinjuku is not reserved" (checked: Ben rejected "Somewhere to stay", 2027-01-13). It can be started again.
  $ vivace next hotel.history | sed -n '/^Needs a decision/,$p'
  Needs a decision
    - "Somewhere to stay": "Reserve with free cancellation" was finished on 2027-01-12, but since then: "Hotel in Shinjuku is not reserved" (checked: Ben rejected "Somewhere to stay", 2027-01-13). It can be started again.

A fact observed to hold needs no further check, and one that stops
holding stops the outcome that had it (finding F11, in part).

  $ cat > leave.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-04 Ben: started "Ask his manager"
  > 2027-01-08 Ben: finished "Ask his manager"
  > 2027-01-25 Ben: observed: Ben has no leave from work
  >   note: his manager withdrew it
  > END
  $ vivace status leave.history | grep -A1 "Ben has leave"
                      "Agree dates around work" needs "Ana has leave from work", "Ben has leave from work"
    waiting         Itinerary fixed
  --
    stopped       Ben has leave from work
                    "Ask his manager" was finished on 2027-01-08, but since then: "Ben has no leave from work" (observed by Ben, 2027-01-25). It can be started again.

Verdicts name an outcome that has facts of its own.

  $ cat > verdicts.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-13 Ben: confirmed "Reserve with free cancellation"
  > 2027-01-13 Ben: rejected "Everything is ready to leave"
  > 2027-01-13 Ben: confirmed Somewhere to stay
  > END
  $ vivace status verdicts.history
  The history could not be read (1 error).
  
    line 6: Name the outcome in double quotes and nothing more: `confirmed "OUTCOME"`. A reason goes in a `note:` beneath.
  
  The names of ways and the order of events are checked once every line can be read, so more may follow.
  [2]
  $ sed -i '$d' verdicts.history
  $ vivace status verdicts.history
  The history could not be read (2 errors).
  
    line 4: The plan has no outcome named "Reserve with free cancellation". `confirmed` and `rejected` name an outcome, not a way.
    line 5: "Everything is ready to leave" has no facts of its own (no `done when:`), so there is nothing to confirm or reject. Name one of its parts.
  [2]

A goal that does not say how it is checked draws advice, no more.

  $ sed '/check: both have sent/d' tokyo.plan > unchecked.plan
  $ vivace check unchecked.plan | sed -n '/^Suggestions/,$p'
  Suggestions (1)
    - The goal "Both arrive in Tokyo" does not say how anyone will check that it is reached. Add `check:` with what to look at. [line 13]
  
  Sound and complete: every goal has a way, and every need is met.

Rules. Under `strict`, what needs a checked outcome waits for the
verdict; a claim is not enough. The rule can stand on the plan or on
one outcome, and holds for everything inside.

  $ cat > claim.history <<END
  > history of Two weeks in Tokyo
  > plan: strict.plan
  > 
  > 2027-01-08 Ana: observed: the dates are agreed, Flight out is paid for, Ana has packed, Ben has packed, Ben has a valid passport
  > 2027-01-11 Ana: started "Reserve with free cancellation"
  > 2027-01-12 Ana: finished "Reserve with free cancellation"
  > END
  $ sed 's/^domain: trip/&\nrules: strict/' tokyo.plan > strict.plan
  $ vivace status claim.history | grep -A1 "Both arrive"
    waiting     Both arrive in Tokyo
                  "Fly and take the train" needs "Hotel in Shinjuku is reserved" (claimed, and strict: it waits for its check)
  $ sed 's/^    check: the confirmation.*/&\n    rules: strict/' tokyo.plan > strict.plan
  $ vivace status claim.history | grep -A1 "Both arrive"
    waiting     Both arrive in Tokyo
                  "Fly and take the train" needs "Hotel in Shinjuku is reserved" (claimed, and strict: it waits for its check)
  $ cp tokyo.plan strict.plan
  $ vivace status claim.history | grep -A1 "Both arrive"
    ready       Both arrive in Tokyo
                  "Fly and take the train" can start

Starting on the claim all the same is kept, and reported.

  $ sed 's/^domain: trip/&\nrules: strict/' tokyo.plan > strict.plan
  $ cp claim.history early-strict.history
  $ cat >> early-strict.history <<END
  > 2027-04-03 Ana: started "Fly and take the train"
  > END
  $ vivace status early-strict.history | sed -n '/^Problems/,$p'
  Problems in what happened (1)
    - 2027-04-03: Ana started "Fly and take the train" before what it needs held: "Hotel in Shinjuku is reserved" (claimed, and strict: it waits for its check).

Whoever finished the work may confirm it, and it is remarked on.

  $ cp claim.history own.history
  $ cat >> own.history <<END
  > 2027-01-13 Ana: confirmed "Somewhere to stay"
  > END
  $ vivace status own.history | grep -A1 "Somewhere to stay" | head -2
    done          Somewhere to stay
                    checked: Ana confirmed "Somewhere to stay", 2027-01-13
  $ vivace status own.history | sed -n '/^Remarks/,$p'
  Remarks (1)
    - 2027-01-13: Ana confirmed "Somewhere to stay", having finished the work. Nothing forbids it; a check by someone else is worth more.
  $ vivace check own.history | sed -n '/^Suggestions/,/^$/p'
  Suggestions (1)
    - 2027-01-13: Ana confirmed "Somewhere to stay", having finished the work. Nothing forbids it; a check by someone else is worth more.
  

Under `independent` they may not: it is reported, and the outcome is
still to be checked, by a verdict or by an observation of their own.

  $ sed 's/^domain: trip/&\nrules: strict, independent/' tokyo.plan > strict.plan
  $ cat >> own.history <<END
  > 2027-01-14 Ana: observed: Hotel in Shinjuku is reserved
  > END
  $ vivace status own.history | grep -A1 "Somewhere to stay" | head -2
    to check      Somewhere to stay
                    Claimed, and not yet checked. To check: the confirmation names both travellers and the agreed dates
  $ vivace status own.history | sed -n '/^Problems/,$p'
  Problems in what happened (2)
    - 2027-01-13: Ana confirmed "Somewhere to stay", having finished the work. The plan's rule `independent` asks for someone else, so this does not count as a check.
    - 2027-01-14: Ana observed "Hotel in Shinjuku is reserved", having finished the work that claims it. The plan's rule `independent` asks for someone else, so it is still only claimed.
  $ cat >> own.history <<END
  > 2027-01-15 Ben: confirmed "Somewhere to stay"
  > END
  $ vivace status own.history | grep -A1 "Somewhere to stay" | head -2
    done          Somewhere to stay
                    checked: Ben confirmed "Somewhere to stay", 2027-01-15

A rule can be lifted for one outcome.

  $ sed 's/^    check: the confirmation.*/&\n    rules: not independent, not strict/' strict.plan > lifted.plan
  $ sed 's/strict.plan/lifted.plan/; $d' own.history > lifted.history
  $ vivace status lifted.history | grep -A1 "Somewhere to stay" | head -2
    done          Somewhere to stay
                    observed by Ana, 2027-01-14

Rules that cannot be read, and a strict outcome with nothing to check.

  $ sed 's/^domain: trip/&\nrules: strict, careful/' tokyo.plan > bad-rules.plan
  $ vivace check bad-rules.plan
  The plan could not be read (1 error).
  
    line 3: "careful" is not a rule. The rules are: `strict` (what needs a checked outcome waits for its check), `independent` (whoever finished the work may not check it), and `not strict`, `not independent` to lift one.
  [2]
  $ sed 's/^      done when: the dates are agreed$/&\n      rules: strict/' tokyo.plan > nocheck.plan
  $ vivace check nocheck.plan | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - "Dates fixed" is `strict`, so what needs it waits for its check, but it does not say how it is checked. Add `check:`. [line 26]
  

When a fact stops holding, what was finished on it is in doubt, and so
is what was finished on that. Ben's leave is withdrawn after the dates
were agreed around it and the hotel reserved for them.

  $ cat > doubt.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-04 Ana: started "Ask her manager"
  > 2027-01-04 Ben: started "Ask his manager"
  > 2027-01-06 Ana: finished "Ask her manager"
  > 2027-01-08 Ben: finished "Ask his manager"
  > 2027-01-09 Ana: started "Agree dates around work"
  > 2027-01-10 Ana: finished "Agree dates around work"
  > 2027-01-11 Ana: started "Reserve with free cancellation"
  > 2027-01-12 Ana: finished "Reserve with free cancellation"
  > 2027-01-13 Ben: confirmed "Somewhere to stay"
  > 2027-01-25 Ben: observed: Ben has no leave from work
  >   note: his manager withdrew it
  > END
  $ vivace status doubt.history | sed -n '/^Outcomes/,/^$/p'
  Outcomes
    under way   Everything is ready to leave
                  1 of 8 parts done
    under way     The plan is settled
                    0 of 2 parts done
    in doubt        Dates fixed
                      It was done, on ground that has since gone: "Agree dates around work" rested on "Ben has leave from work", and now "Ben has no leave from work" (observed by Ben, 2027-01-25). Look again and record `confirmed` or `rejected`, or redo it.
    ready           Itinerary fixed
                      "Draft and review together" can start
    done          Ana has leave from work
                    claimed: Ana finished "Ask her manager", 2027-01-06
    stopped       Ben has leave from work
                    "Ask his manager" was finished on 2027-01-08, but since then: "Ben has no leave from work" (observed by Ben, 2027-01-25). It can be started again.
    ready         Ben has a valid passport
                    "Renew by post" can start
    waiting       Travel is booked
                    "Book direct with the airline" needs "Ben has a valid passport"
    waiting         Seats held
                      "Reserve on the airline site" needs "Ben has a valid passport"
    waiting         Flights paid
                      "Pay by card" needs "Ben has a valid passport", "Flight out is booked", "Flight home is booked"
    in doubt      Somewhere to stay
                    It was done, on ground that has since gone: "Reserve with free cancellation" rested on "the dates are agreed", which "Agree dates around work" rested on "Ben has leave from work", and now "Ben has no leave from work" (observed by Ben, 2027-01-25). Look again and record `confirmed` or `rejected`, or redo it. To check: the confirmation names both travellers and the agreed dates
                    check: the confirmation names both travellers and the agreed dates
    waiting       Both are insured
                    "Buy a joint policy" needs "Flight out is booked", "Flight home is booked"
    waiting       Bags are packed
                    "Pack the night before" needs "the itinerary is agreed"
  
  $ vivace next doubt.history
  Two weeks in Tokyo (trip), as of 2027-01-25, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
    - "Renew by post", for "Ben has a valid passport"
  
  In doubt
    - "Dates fixed": It was done, on ground that has since gone: "Agree dates around work" rested on "Ben has leave from work", and now "Ben has no leave from work" (observed by Ben, 2027-01-25). Look again and record `confirmed` or `rejected`, or redo it.
    - "Somewhere to stay": It was done, on ground that has since gone: "Reserve with free cancellation" rested on "the dates are agreed", which "Agree dates around work" rested on "Ben has leave from work", and now "Ben has no leave from work" (observed by Ben, 2027-01-25). Look again and record `confirmed` or `rejected`, or redo it. To check: the confirmation names both travellers and the agreed dates
  
  Needs a decision
    - "Ben has leave from work": "Ask his manager" was finished on 2027-01-08, but since then: "Ben has no leave from work" (observed by Ben, 2027-01-25). It can be started again.

Looking again settles it. The dates still stand; the hotel is then no
longer in doubt either.

  $ cat >> doubt.history <<END
  > 2027-01-26 Ana: confirmed "Dates fixed"
  >   note: Ben will take unpaid leave for the same dates
  > END
  $ vivace status doubt.history | grep -B1 -A1 "in doubt"
  [1]
  $ vivace status doubt.history | grep -A1 "Dates fixed\|Somewhere to stay"
    done            Dates fixed
                      checked: Ana confirmed "Dates fixed", 2027-01-26
    ready           Itinerary fixed
  --
    done          Somewhere to stay
                    checked: Ben confirmed "Somewhere to stay", 2027-01-13
    waiting       Both are insured
  --
    Hotel in Shinjuku is reserved: checked: Ben confirmed "Somewhere to stay", 2027-01-13
    Ben has no leave from work: observed by Ben, 2027-01-25
    the dates are agreed: checked: Ana confirmed "Dates fixed", 2027-01-26
  
  --
    - 2027-01-26: Ana confirmed "Dates fixed", having finished the work. Nothing forbids it; a check by someone else is worth more.

Under `strict`, what needs a fact in doubt waits until it is looked at.

  $ sed 's/^domain: trip/&\nrules: strict/' tokyo.plan > strict.plan
  $ sed 's/tokyo.plan/strict.plan/; $d' doubt.history | sed '$d' > strict-doubt.history
  $ vivace status strict-doubt.history | grep -A1 "Itinerary fixed"
    waiting         Itinerary fixed
                      "Draft and review together" needs "the dates are agreed" (in doubt, and strict: it waits to be looked at again)

Every view reads the same state (finding F18). Under `strict` the
itinerary waits on the dates in `waits` and `order` as it does in
`status`; without it, it waits on nothing in all three.

  $ vivace waits strict-doubt.history "Itinerary fixed"
  "Itinerary fixed" waits on
    - "Dates fixed": "Draft and review together" needs "the dates are agreed", which "Dates fixed" makes true
  
  And, through those, on
    "Ben has leave from work"
  $ vivace order strict-doubt.history | sed -n '/^Stage 1/,/^Stage 3/p'
  Stage 1
    - "Ask his manager", for "Ben has leave from work"
    - "Renew by post", for "Ben has a valid passport"
  
  Stage 2
    - "Agree dates around work", for "Dates fixed"
  
  Stage 3
  $ sed '$d' doubt.history | sed '$d' > open-doubt.history
  $ vivace status open-doubt.history | grep -A1 "Itinerary fixed"
    ready           Itinerary fixed
                      "Draft and review together" can start
  $ vivace waits open-doubt.history "Itinerary fixed"
  "Itinerary fixed" waits on nothing.

A change to the plan. The author edits a copy of the document; the
history names the new version; the tool works out what differs. Before
recording it, `propose` tries it against what has happened.

  $ sed '/by Renew by post/,/tries: 2/d; s/^    or by Renew in person/    by Renew in person\n      needs: nothing/' tokyo.plan > tokyo-2.plan
  $ vivace propose tokyo.history tokyo-2.plan
  If the plan became tokyo-2.plan, as of 2027-01-21, the date of the last event
  
  What differs
    - "Renew in person" is no longer only outlined
    - removed the way "Renew by post" from "Ben has a valid passport"
  
  What it does to the work so far
    nothing
  
  The plan as it would then stand
  
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 13 ways
  
  Alternatives not detailed (2)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Sound and complete: every goal has a way, and every need is met.

Recorded, it is an event like any other, with its date, author and
reason.

  $ cp tokyo.history changed.history
  $ cat >> changed.history <<END
  > 2027-01-22 Ben: changed the plan to tokyo-2.plan
  >   note: the post is no use; an appointment is booked
  > END
  $ vivace status changed.history | sed -n '/^Changes/,$p'
  Changes to the plan (1)
    2027-01-22 Ben: to tokyo-2.plan (the post is no use; an appointment is booked)
      - "Renew in person" is no longer only outlined
      - removed the way "Renew by post" from "Ben has a valid passport"
  $ vivace story changed.history "Ben has a valid passport"
  "Ben has a valid passport": what has happened
    2027-01-21 Ben chose "Renew in person"
    2027-01-22 Ben changed the plan to tokyo-2.plan: removed the way "Renew by post" from "Ben has a valid passport"
        the post is no use; an appointment is booked
  
  Now: ready. "Renew in person" can start
  $ vivace next changed.history --as-of 2027-01-20 | sed -n '/^Needs/,$p'
  Needs a decision
    - "Ben has a valid passport": "Renew by post" failed on 2027-01-20: the form came back, photo rejected. It can be started again (the plan allows it to fail twice), or another way chosen: "Renew in person" (one day, costs more); the plan says other ways exist.

A change that removes a way with work under way on it is reported, and
the work can still be ended.

  $ sed 's/Reserve with free cancellation/Book through an agent/' tokyo-2.plan > tokyo-3.plan
  $ vivace propose changed.history tokyo-3.plan | sed -n '/^What differs/,/^The plan/p'
  What differs
    - added the way "Book through an agent" to "Somewhere to stay"
    - removed the way "Reserve with free cancellation" from "Somewhere to stay"
  
  What it does to the work so far
    - "Somewhere to stay": ready, was under way. "Book through an agent" can start
    - "Reserve with free cancellation" is under way (started 2027-01-11 by Ana) for "Somewhere to stay", and the plan no longer has that way. Record it as `cancelled`, or restore the way.
  
  The plan as it would then stand
  $ cat >> changed.history <<END
  > 2027-01-23 Ana: changed the plan to tokyo-3.plan
  > END
  $ vivace status changed.history | sed -n '/^Problems/,/^$/p'
  Problems in what happened (1)
    - "Reserve with free cancellation" is under way (started 2027-01-11 by Ana) for "Somewhere to stay", and the plan no longer has that way. Record it as `cancelled`, or restore the way.
  
  $ cat >> changed.history <<END
  > 2027-01-24 Ana: cancelled "Reserve with free cancellation"
  > END
  $ vivace status changed.history | grep -A1 "Somewhere to stay"
    ready         Somewhere to stay
                    "Book through an agent" can start
  --
      - added the way "Book through an agent" to "Somewhere to stay"
      - removed the way "Reserve with free cancellation" from "Somewhere to stay"
  $ vivace status changed.history | grep -c "^Problems"
  0
  [1]

A change to when an outcome is done can undo it.

  $ sed 's/^    done when: Hotel in Shinjuku is reserved/&, Hotel in Shinjuku is paid for/' tokyo.plan > tokyo-4.plan
  $ vivace propose confirmed.history tokyo-4.plan | sed -n '/^What differs/,/^The plan/p'
  What differs
    - "Somewhere to stay" is now done when "Hotel in Shinjuku is reserved", "Hotel in Shinjuku is paid for" (was: "Hotel in Shinjuku is reserved")
  
  What it does to the work so far
    - "Somewhere to stay": stopped, was done. "Reserve with free cancellation" was finished on 2027-01-12, but since then: "Hotel in Shinjuku is paid for" is not known to hold. It can be started again.
  
  The plan as it would then stand

A proposal that is not sound says so, and a version that cannot be read
stops the history.

  $ sed 's/^      needs: nothing$/      needs: Ben has a visa for Tokyo/' tokyo-2.plan > tokyo-5.plan
  $ vivace propose tokyo.history tokyo-5.plan | sed -n '/^The plan as/,$p'
  The plan as it would then stand
  
  Two weeks in Tokyo (trip): 1 goal, 14 outcomes, 13 ways
  
  Problems (1)
    - "Ask her manager" (the way to "Ana has leave from work") and "Ask his manager" (the way to "Ben has leave from work") and "Renew in person" (the way to "Ben has a valid passport") each need "Ben has a visa for Tokyo", but nothing in the plan makes that true and it is not listed under `known:`. Add an outcome, with a way, that is done when it holds; or, if it is already true, list it under `known:`.
  
  Alternatives not detailed (2)
    - "Ben has a valid passport": other ways are said to exist and are not described.
    - "Use a travel agent" (another way to "Travel is booked") is only outlined.
  
  Not sound: 1 problem to fix.
  $ vivace propose tokyo.plan tokyo-2.plan
  `propose` tries a new version of the plan against what has happened: give the history first, then the new plan.
  [2]
  $ cat > lost-version.history <<END
  > history of Two weeks in Tokyo
  > plan: tokyo.plan
  > 
  > 2027-01-22 Ben: changed the plan to tokyo-9.plan
  > 2027-01-23 Ben: changed the plan to bad-rules.plan
  > 2027-01-23 Ben: changed the plan
  > END
  $ vivace status lost-version.history
  The history could not be read (1 error).
  
    line 6: A change to the plan names its new version: `changed the plan to FILE`.
  
  The names of ways and the order of events are checked once every line can be read, so more may follow.
  [2]
  $ sed -i '$d' lost-version.history
  $ vivace status lost-version.history
  The history could not be read (2 errors).
  
    line 4: The plan ./tokyo-9.plan could not be opened: ./tokyo-9.plan: No such file or directory
    line 5: The plan ./bad-rules.plan could not be read. Line 3: "careful" is not a rule. The rules are: `strict` (what needs a checked outcome waits for its check), `independent` (whoever finished the work may not check it), and `not strict`, `not independent` to lift one.
  [2]

A choice holds across a change of plan (D17). Ben chose "Renew in
person" on 2027-01-21. A later version still writes "Renew by post"
first; the chosen way stays the expected one, and the change does not
list a new expected way.

  $ sed 's/tries: 2/tries: 3/' tokyo.plan > tokyo-4.plan
  $ cp tokyo.history kept.history
  $ cat >> kept.history <<END
  > 2027-01-22 Ana: changed the plan to tokyo-4.plan
  > END
  $ vivace story kept.history "Ben has a valid passport"
  "Ben has a valid passport": what has happened
    2027-01-06 Ben started "Renew by post"
    2027-01-20 Ben failed "Renew by post"
        the form came back, photo rejected
    2027-01-21 Ben chose "Renew in person"
  
  Now: ready. "Renew in person" can start (it is only outlined, so what it needs is not known)
  $ vivace next kept.history
  Two weeks in Tokyo (trip), as of 2027-01-22, the date of the last event
  
  Can start now
    - "Draft and review together", for "Itinerary fixed"
    - "Renew in person", for "Ben has a valid passport"
  
  Under way
    - "Reserve with free cancellation", started 2027-01-11 by Ana, for "Somewhere to stay"
