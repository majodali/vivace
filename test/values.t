Facts that carry values (data model iteration 2). The Trip domain has
some; `vivace domain` shows them after the facts.

  $ vivace domain trip | sed -n '/^Kinds of value/,$p'
  Kinds of value
    date (2027-04-03), number (95 or 9.5), text (in quotes)
    class: economy, business
  
  At most one at a time
    the trip leaves on {date}: at most one {date}
    the trip returns on {date}: at most one {date}
    {traveller}'s passport expires on {date}: at most one {date}
    {stay} is reserved from {date}: at most one {date}
    {stay} costs {number} a night: at most one {number}
    {journey} is booked in {class}: at most one {class}
  
  Values with a name (say `NAME is known`, or compare NAME with a value or another name)
    the departure
        a date, from: the trip leaves on {date}
        compare with: is on or before, is on or after, is before, is after, is, is not
    the return
        a date, from: the trip returns on {date}
        compare with: is on or before, is on or after, is before, is after, is, is not
    the expiry of {traveller}'s passport
        a date, from: {traveller}'s passport expires on {date}
        compare with: is on or before, is on or after, is before, is after, is, is not
    the first night of {stay}
        a date, from: {stay} is reserved from {date}
        compare with: is on or before, is on or after, is before, is after, is, is not
    the nightly rate of {stay}
        a number, from: {stay} costs {number} a night
        compare with: is less than, is more than, is at most, is at least, is, is not

A plan needs values it does not yet know. An outcome that finds a
value out settles the comparisons that read it.

  $ cat > kyoto.plan <<END
  > plan Kyoto in spring
  > domain: trip
  > travellers: Ana
  > stays: Ryokan
  > 
  > known:
  >   Ana's passport expires on 2027-03-01
  > 
  > goal Everything is set
  >   outcome Dates fixed
  >     done when: the departure is known, the return is known
  >     by Agree dates
  >       needs: nothing
  >   outcome Ana has a valid passport
  >     by Check the passport
  >       needs: the expiry of Ana's passport is after the return
  >     or by Renew it
  >   outcome Ryokan is reserved
  >     check: the confirmation shows the agreed first night
  >     by Reserve online
  >       needs: the departure is known, the nightly rate of Ryokan is at most 150
  > END
  $ vivace check kyoto.plan
  Kyoto in spring (trip): 1 goal, 4 outcomes, 4 ways
  
  Problems (1)
    - "Reserve online" (the way to "Ryokan is reserved") needs "the nightly rate of Ryokan is at most 150", and that cannot be told yet: nothing in the plan finds out the value, and `known:` does not give it. Add an outcome that is done when it is known (`the nightly rate of Ryokan is known`), or give the value under `known:`.
  
  Alternatives not detailed (1)
    - "Renew it" (another way to "Ana has a valid passport") is only outlined.
  
  Suggestions (1)
    - The goal "Everything is set" does not say how anyone will check that it is reached. Add `check:` with what to look at. [line 9]
  
  Not sound: 1 problem to fix.
  [1]
  $ vivace waits kyoto.plan "Ana has a valid passport"
  "Ana has a valid passport" waits on
    - "Dates fixed": "Check the passport" needs "the expiry of Ana's passport is after the return", which is settled once "Dates fixed" is done

Values are observed like any fact, and what follows from them is
worked out: the rate is within the limit, the passport expires too
soon.

  $ cat > kyoto.history <<END
  > history of Kyoto in spring
  > plan: kyoto.plan
  > 
  > 2027-01-04 Ana: observed: Ryokan costs 120 a night
  > 2027-01-05 Ana: observed: the trip leaves on 2027-04-03, the trip returns on 2027-04-17
  > 2027-01-06 Ana: started "Reserve online"
  > 2027-01-06 Ana: finished "Reserve online"
  > END
  $ vivace status kyoto.history
  Kyoto in spring (trip), as of 2027-01-06, the date of the last event
  
  Goals
    under way   Everything is set
                  1 of 3 parts done
    done          Dates fixed
                    observed by Ana, 2027-01-05
    waiting       Ana has a valid passport
                    "Check the passport" needs "the expiry of Ana's passport is after the return"
    to check      Ryokan is reserved
                    Claimed, and not yet checked. To check: the confirmation shows the agreed first night
  
  Facts given, observed or checked
    Ana's passport expires on 2027-03-01: known from the plan
    Ryokan costs 120 a night: observed by Ana, 2027-01-04
    the nightly rate of Ryokan is at most 150: observed by Ana, 2027-01-04
    the trip leaves on 2027-04-03: observed by Ana, 2027-01-05
    the trip returns on 2027-04-17: observed by Ana, 2027-01-05
    the departure is known: observed by Ana, 2027-01-05
    the return is known: observed by Ana, 2027-01-05
    the expiry of Ana's passport is not after the return: observed by Ana, 2027-01-05
  
  Facts claimed, and checked by nobody
    Ryokan is reserved: claimed: Ana finished "Reserve online", 2027-01-06
  $ vivace check kyoto.history | sed -n '/^Problems/,/^$/p'

A new value takes the place of the old, and what was finished resting
on the old one is in doubt. This is the hotel reserved for the wrong
dates.

  $ cat >> kyoto.history <<END
  > 2027-01-20 Ana: observed: the trip leaves on 2027-04-10
  > END
  $ vivace status kyoto.history | grep -A1 "Ryokan is reserved\|leaves on"
    in doubt      Ryokan is reserved
                    It was done, on ground that has since gone: "Reserve online" rested on "the trip leaves on 2027-04-03", and now "the trip leaves on 2027-04-10" (observed by Ana, 2027-01-20). Look again and record `confirmed` or `rejected`, or redo it. To check: the confirmation shows the agreed first night
                    check: the confirmation shows the agreed first night
  --
    the trip leaves on 2027-04-10: observed by Ana, 2027-01-20
  
  --
    Ryokan is reserved: claimed: Ana finished "Reserve online", 2027-01-06; now in doubt

The passport is renewed; the comparison is worked out again.

  $ cat >> kyoto.history <<END
  > 2027-01-21 Ana: observed: Ana's passport expires on 2037-02-01
  > END
  $ vivace next kyoto.history
  Kyoto in spring (trip), as of 2027-01-21, the date of the last event
  
  Can start now
    - "Check the passport", for "Ana has a valid passport"
  
  In doubt
    - "Ryokan is reserved": It was done, on ground that has since gone: "Reserve online" rested on "the trip leaves on 2027-04-03", and now "the trip leaves on 2027-04-10" (observed by Ana, 2027-01-20). Look again and record `confirmed` or `rejected`, or redo it. To check: the confirmation shows the agreed first night

A value that is not written as its kind asks, and a word that is not
on the list:

  $ sed 's/expires on 2027-03-01/expires on 1 March 2027/; s/at most 150/at most cheap/' kyoto.plan > bad.plan
  $ vivace check bad.plan
  The plan could not be read (2 errors).
  
    line 7: "1 March 2027" is not a date. A date is a day that exists, written as 2027-04-03.
    line 21: "cheap" is not a number. A number is written in figures: 95 or 9.5.
  [2]
  $ printf 'plan X\ndomain: trip\njourneys: Out\nknown: Out is booked in first\ngoal Out is booked\n' > class.plan
  $ vivace check class.plan
  The plan could not be read (1 error).
  
    line 4: "first" is not a class. It is one of: economy, business.
  [2]

In a domain, what is wrong with a value, a limit or a name is said.

  $ cat > shop.domain <<END
  > domain: shop
  > kinds: item
  > values:
  >   size: small, large
  >   item: one, two
  >   date: today
  > facts:
  >   {item} costs {number}
  >     at most one {price}
  >     called: the price of {item}
  >   {item} is {size}
  >     at most one {size}
  >     called: the size
  >   {item} arrived on {date}
  >     called: the arrival of {item}
  >   {item} weighs {number} and {number}
  >     at most one {number}
  > END
  $ vivace check shop.domain
  The domain could not be read (1 error).
  
    line 6: "date" is a kind of value already: date, number and text need no line.
  [2]
  $ sed '/date: today/d; /item: one/d' shop.domain > shop2.domain
  $ sed -i 's/^domain: shop/domain: shop2/' shop2.domain
  $ vivace check shop2.domain
  shop2 (a domain): 1 kind of thing, 4 facts
  
  Problems (8)
    - `at most one {price}` under "{item} costs {number}" must name a slot that the fact has once; it has it not at all. [line 6]
    - "{item} costs {number}" can be stated but not denied. Add under it `not so:` with the sentence that says it is false; a plan needs it to record that the fact was found not to hold. (A fact with `at most one` of a value needs none: another value denies it.) [line 6]
    - "{item} costs {number}" is given a name for its value, and a name needs exactly one value to stand for. Add `at most one {SLOT}` for the value's slot. [line 6]
    - The name "the size" must have the slots of "{item} is {size}" other than {size}, in the same order, so that it names one value. [line 9]
    - "{item} arrived on {date}" can be stated but not denied. Add under it `not so:` with the sentence that says it is false; a plan needs it to record that the fact was found not to hold. (A fact with `at most one` of a value needs none: another value denies it.) [line 12]
    - "{item} arrived on {date}" is given a name for its value, and a name needs exactly one value to stand for. Add `at most one {SLOT}` for the value's slot. [line 12]
    - `at most one {number}` under "{item} weighs {number} and {number}" must name a slot that the fact has once; it has it more than once. [line 14]
    - "{item} weighs {number} and {number}" can be stated but not denied. Add under it `not so:` with the sentence that says it is false; a plan needs it to record that the fact was found not to hold. (A fact with `at most one` of a value needs none: another value denies it.) [line 14]
  
  Suggestions (4)
    - "{item} costs {number}" has no `about:`. A line on what it means helps whoever chooses between facts. [line 6]
    - "{item} is {size}" has no `about:`. A line on what it means helps whoever chooses between facts. [line 9]
    - "{item} arrived on {date}" has no `about:`. A line on what it means helps whoever chooses between facts. [line 12]
    - "{item} weighs {number} and {number}" has no `about:`. A line on what it means helps whoever chooses between facts. [line 14]
  
  Not sound: 8 problems to fix.
  [1]

A plan that says two values are known where one is allowed:

  $ sed 's/^  Ana.s passport expires on 2027-03-01/&\n  Ana'"'"'s passport expires on 2031-03-01/' kyoto.plan > two.plan
  $ vivace check two.plan | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - `known:` says both "Ana's passport expires on 2027-03-01" and "Ana's passport expires on 2031-03-01", and the domain allows at most one of them. Keep the one that is true.
    - "Reserve online" (the way to "Ryokan is reserved") needs "the nightly rate of Ryokan is at most 150", and that cannot be told yet: nothing in the plan finds out the value, and `known:` does not give it. Add an outcome that is done when it is known (`the nightly rate of Ryokan is known`), or give the value under `known:`.
  

From the second trial. Finishing work does not make a value known:
the value is recorded, in the fact's own sentence or by its name.

  $ cat > dates.history <<END
  > history of Kyoto in spring
  > plan: kyoto.plan
  > 
  > 2027-01-03 Ana: started "Agree dates"
  > 2027-01-04 Ana: finished "Agree dates"
  > END
  $ vivace status dates.history | grep -A1 "Dates fixed"
    under way     Dates fixed
                    "Agree dates" was finished on 2027-01-04, and the departure, the return are not recorded. Record the value with `observed:`, in the sentence the domain gives for it.
  --
    - 2027-01-04: Ana finished "Agree dates", and the departure, the return are not known yet, so "Dates fixed" is not done by that alone. Record the value with `observed:`, in the sentence the domain gives for it.
  $ cat >> dates.history <<END
  > 2027-01-05 Ana: observed: the departure is 2027-04-03, the trip returns on 2027-04-17
  > END
  $ vivace status dates.history | grep -A1 "Dates fixed\|leaves on"
    done          Dates fixed
                    observed by Ana, 2027-01-05
  --
    the trip leaves on 2027-04-03: observed by Ana, 2027-01-05
    the trip returns on 2027-04-17: observed by Ana, 2027-01-05
  --
    - 2027-01-04: Ana finished "Agree dates", and the departure, the return are not known yet, so "Dates fixed" is not done by that alone. Record the value with `observed:`, in the sentence the domain gives for it.

What follows from values is worked out again when they change, and is
not put in doubt: the passport check rests on the return, the return
moves, and the comparison still holds.

  $ cat >> dates.history <<END
  > 2027-01-06 Ana: observed: Ana's passport expires on 2030-01-01
  > 2027-01-07 Ana: started "Check the passport"
  > 2027-01-07 Ana: finished "Check the passport"
  > 2027-01-08 Ana: observed: the trip returns on 2027-04-24
  > END
  $ vivace status dates.history | grep -A1 "Ana has a valid passport\|is after the return"
    done          Ana has a valid passport
                    claimed: Ana finished "Check the passport", 2027-01-07
  --
    the expiry of Ana's passport is after the return: observed by Ana, 2027-01-06
    the trip returns on 2027-04-24: observed by Ana, 2027-01-08
  --
    Ana has a valid passport: claimed: Ana finished "Check the passport", 2027-01-07
  

A day that does not exist is not a date.

  $ sed 's/2027-03-01/2027-13-45/' kyoto.plan > nodate.plan
  $ vivace check nodate.plan
  The plan could not be read (1 error).
  
    line 7: "2027-13-45" is not a date. A date is a day that exists, written as 2027-04-03.
  [2]

An outcome that finds a value is needed by what compares that value.

  $ sed 's/^goal Everything is set/outcome the nightly rate of Ryokan is known\n  by Ask the ryokan\n    needs: nothing\n\n&/' kyoto.plan > rate.plan
  $ vivace check rate.plan
  Kyoto in spring (trip): 1 goal, 5 outcomes, 5 ways
  
  Alternatives not detailed (1)
    - "Renew it" (another way to "Ana has a valid passport") is only outlined.
  
  Suggestions (1)
    - The goal "Everything is set" does not say how anyone will check that it is reached. Add `check:` with what to look at. [line 13]
  
  Sound and complete: every goal has a way, and every need is met.

A date can be compared with a day some days before or after another
(D23): the passport must outlast the return by 180 days.

  $ sed 's/is after the return/is on or after 180 days after the return/' kyoto.plan > six.plan
  $ sed 's/kyoto.plan/six.plan/' kyoto.history > six.history
  $ vivace status six.history | grep "180 days\|leaves on\|returns on\|expires on"
                    It was done, on ground that has since gone: "Reserve online" rested on "the trip leaves on 2027-04-03", and now "the trip leaves on 2027-04-10" (observed by Ana, 2027-01-20). Look again and record `confirmed` or `rejected`, or redo it. To check: the confirmation shows the agreed first night
    the trip returns on 2027-04-17: observed by Ana, 2027-01-05
    the trip leaves on 2027-04-10: observed by Ana, 2027-01-20
    Ana's passport expires on 2037-02-01: observed by Ana, 2027-01-21
    the expiry of Ana's passport is on or after 180 days after the return: observed by Ana, 2027-01-21
  $ echo '2027-01-22 Ana: observed: Ana'"'"'s passport expires on 2027-10-01' >> six.history
  $ vivace status six.history | grep "180 days"
                    "Check the passport" needs "the expiry of Ana's passport is on or after 180 days after the return"
    the expiry of Ana's passport is not on or after 180 days after the return: observed by Ana, 2027-01-22
  $ printf 'plan X\ndomain: trip\nstays: Inn\nknown: the first night of Inn is before 3 days after 2027-04-03\ngoal Inn is reserved\n' > off.plan
  $ vivace check off.plan | head -3
  X (trip): 1 goal, 1 outcome, 0 ways
  
  Still open (1)
