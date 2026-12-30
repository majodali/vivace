A system is a document: who and what takes part, and what they do
together (docs/domains/system.md). The three examples check clean.

  $ vivace check ../examples/systems/stays.system
  Stays (a system): 2 users, 2 components, 1 external system, 2 activities
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Checked of each goal: that what it achieves is carried to where it is held. Not checked: anything said only in words.
  $ vivace check ../examples/systems/vivace.system
  Vivace (a system): 3 users, 6 components, 2 external systems, 4 activities
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Not checked: whether the steps reach the goal, and anything said only in words.
  $ vivace check ../examples/systems/clinic.system
  Clinic appointments (a system): 3 users, 3 components, 2 external systems, 3 activities
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Not checked: whether the steps reach the goal, and anything said only in words.

A model is valid from its first lines, and says what is still open.

  $ printf 'system Lending\n' > lending.system
  $ vivace check lending.system
  Lending (a system): 0 users, 0 components, 0 external systems, 0 activities
  
  Still open (4)
    - The system has no `about:`: a line on what it is for. [line 1]
    - No user is named yet (`users:`). [line 1]
    - No component is named yet (`components:`). [line 1]
    - No activity is described yet (`activity NAME`). [line 1]
  
  Sound so far: 4 things are still open.
  $ printf 'users: member, librarian\ncomponents:\n  catalogue: what the library holds\n' >> lending.system
  $ vivace check lending.system
  Lending (a system): 2 users, 1 component, 0 external systems, 0 activities
  
  Still open (4)
    - The system has no `about:`: a line on what it is for. [line 1]
    - No activity is described yet (`activity NAME`). [line 1]
    - The user "member" has no description. Write it after the name: `member: ...`. [line 2]
    - The user "librarian" has no description. Write it after the name: `librarian: ...`. [line 2]
  
  Sound so far: 4 things are still open.
  $ printf 'activity Borrow a book\n  member asks catalogue\n' >> lending.system
  $ vivace check lending.system
  Lending (a system): 2 users, 1 component, 0 external systems, 1 activity
  
  Still open (7)
    - The system has no `about:`: a line on what it is for. [line 1]
    - The user "member" has no description. Write it after the name: `member: ...`. [line 2]
    - The user "librarian" has no description. Write it after the name: `librarian: ...`. [line 2]
    - The user "librarian" takes part in no activity. [line 2]
    - The activity "Borrow a book" does not say who starts it (`started by: WHO`). [line 5]
    - The activity "Borrow a book" has no goal: what its starter wants to be true at the end (`goal: ...`). [line 5]
    - In "Borrow a book", "member" asks "catalogue", and the step does not say what. Write it after a colon. [line 6]
  
  Suggestions (1)
    - "Borrow a book" is a single step. An activity usually delivers something of value to whoever starts it, from the first request to the last result; one exchange is more often a step of a larger activity. [line 6]
  
  Sound so far: 7 things are still open.
  $ cat > lending.system <<END
  > system Lending
  > about: Members borrow and return books.
  > users:
  >   member: someone with a card
  >   librarian: staffs the desk
  > components:
  >   catalogue: what the library holds
  > activity Borrow a book
  >   started by: member
  >   goal: the member has the book and the catalogue shows it out
  >   member asks catalogue: is this book in
  >   member asks the librarian: lend me this book
  >   librarian tells catalogue: the book is out to this member
  > END
  $ vivace check lending.system
  Lending (a system): 2 users, 1 component, 0 external systems, 1 activity
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Not checked: whether the steps reach the goal, and anything said only in words.

What is wrong is named with its line.

  $ cat > wrong.system <<END
  > system Lending
  > users: member, librarian
  > components:
  >   catalogue: what the library holds
  >   member: a duplicate
  > activity Borrow a book
  >   started by: reader
  >   member asks catalog: is this book in
  >   librarian tells librarian: nothing
  > activity Borrow a book
  >   started by: member
  > END
  $ vivace check wrong.system
  Lending (a system): 2 users, 1 component, 0 external systems, 2 activities
  
  Problems (5)
    - "member" is named twice: it is already a user (line 2). Each participant needs its own name. [line 5]
    - "reader" is not a participant of this system (it is given as who starts "Borrow a book"). Name it under `users:`, `components:` or `external systems:`, or write `unknown` if it is not decided. [line 7]
    - "catalog" is not a participant of this system (it is given as whom the step addresses). Did you mean "catalogue"? Name it under `users:`, `components:` or `external systems:`, or write `unknown` if it is not decided. [line 8]
    - "librarian" tells itself. A step is between two participants; what one does alone is not a step. [line 9]
    - There are two activities named "Borrow a book". [line 10]
  
  Still open (8)
    - The system has no `about:`: a line on what it is for. [line 1]
    - The user "member" has no description. Write it after the name: `member: ...`. [line 2]
    - The user "librarian" has no description. Write it after the name: `librarian: ...`. [line 2]
    - The component "catalogue" takes part in no activity. [line 4]
    - The activity "Borrow a book" does not say who starts it (`started by: WHO`). [line 6]
    - The activity "Borrow a book" has no goal: what its starter wants to be true at the end (`goal: ...`). [line 6]
    - The activity "Borrow a book" has no goal: what its starter wants to be true at the end (`goal: ...`). [line 10]
    - The activity "Borrow a book" has no steps yet. [line 10]
  
  Not sound: 5 problems to fix.
  [1]

What cannot be read is said, with what was expected.

  $ cat > unread.system <<END
  > system Lending
  > users: member
  > parts: catalogue
  > colour: blue
  > activity Borrow a book
  >   member sends catalogue: a request
  >   member looks at the shelf
  >   member asks catalogue: is this book in
  >     ends: yes, no
  > END
  $ vivace check unread.system
  The system could not be read (4 errors).
  
    line 3: Participants are listed under `users:`, `components:` or `external systems:`.
    line 4: I can't read "colour: blue" here. The top lines of a system are `system NAME`, `about:`, `domain:`, `data:`, `users:`, `components:`, `external systems:` and `activity NAME`.
    line 6: A step is not written with "sends". Here, probably `tells`: `WHO tells WHOM: WHAT`. A step is `WHO asks WHOM: WHAT`, `WHO tells WHOM: WHAT`, `WHO calls WHOM: WHAT`, `WHO gets from WHOM: WHAT`, `WHO sets in WHOM: WHAT` or `WHO updates WHOM: WHAT`.
    line 7: I can't read "member looks at the shelf" as a step. A step is `WHO asks WHOM: WHAT`, `WHO tells WHOM: WHAT`, `WHO calls WHOM: WHAT`, `WHO gets from WHOM: WHAT`, `WHO sets in WHOM: WHAT` or `WHO updates WHOM: WHAT`. Steps may sit under `WHO chooses:` (in named branches), `WHO repeats until WORDS:` or `in any order:`; the other lines of an activity are `started by:`, `goal:` and `about:`.
  [2]

The whole system, one participant, one activity.

  $ vivace show ../examples/systems/stays.system
  Stays (a system): 2 users, 2 components, 1 external system, 2 activities
    Travellers find and reserve places to stay; hosts offer them.
    domain: lodging
  
  Users
    traveller: someone planning a trip who needs a place to stay
    host: someone who offers a place and wants it filled
  
  Components
    site: where travellers search and reserve, and hosts list places
    ledger: keeps which place is reserved for which nights
  
  External systems
    card service: takes card payments
  
  Who exchanges with whom
    traveller asks site; tells site
    host tells site
    site tells traveller, host, ledger; calls card service; gets from ledger; sets in ledger
    ledger begins no step
    card service begins no step
  
  Activities
    Reserve a stay: started by traveller, 12 steps
        goal: the traveller holds a reservation for the nights they asked for
    List a place: started by host, 2 steps
        goal: the host's place can be found on the nights it is free
  $ vivace show ../examples/systems/stays.system site
  site (a component of Stays): where travellers search and reserve, and hosts list places
  
  Is asked
    - by traveller: can I have the place for the stay  [Reserve a stay, step 1]
  
  Is told
    - by traveller: the place I want  [Reserve a stay, step 3]
    - by traveller: I will pay now, with this card  [Reserve a stay, step 4]
    - by traveller: I will pay when I arrive  [Reserve a stay, step 8]
    - by host: the place, its price and the nights it is free  [List a place, step 1]
  
  Tells
    - traveller: the payment failed  [Reserve a stay, step 6]
    - traveller: the card service did not answer; nothing was charged  [Reserve a stay, step 7]
    - host: the traveller will pay on arrival  [Reserve a stay, step 9]
    - host: a stay was reserved  [Reserve a stay, step 11]
    - traveller: the reservation is confirmed  [Reserve a stay, step 12]
    - ledger: the place is listed  [List a place, step 2]
  
  Calls
    - card service: take the payment  [Reserve a stay, step 5]
  
  Gets
    - ledger: the place is free for the stay  [Reserve a stay, step 2]
  
  Sets
    - ledger: the stay is reserved  [Reserve a stay, step 10]
  $ vivace show ../examples/systems/stays.system "the card service"
  card service (an external system of Stays): takes card payments
  
  Is called
    - by site: take the payment  [Reserve a stay, step 5]
  
  In this model it begins no step.
  $ vivace show ../examples/systems/stays.system "Reserve a stay"
  Reserve a stay (an activity of Stays)
    started by: traveller
    goal: the traveller holds a reservation for the nights they asked for
    concerns: the traveller, the place, the stay
    needs: the place is listed
    achieves: the stay is reserved
  
  Steps, in order
    repeated until a place suits, as traveller decides:
      1. traveller asks site: can I have the place for the stay
      2. site gets from ledger: the place is free for the stay  [fact]
    3. traveller tells site: the place I want
    traveller chooses one of:
      pay now:
        4. traveller tells site: I will pay now, with this card
        5. site calls card service: take the payment
           carries: the price of the stay
           ends: paid, declined, no answer
           when declined:
             6. site tells traveller: the payment failed
             stops
           when no answer:
             7. site tells traveller: the card service did not answer; nothing was charged
             stops
      pay on arrival:
        8. traveller tells site: I will pay when I arrive
        9. site tells host: the traveller will pay on arrival
    in any order, or together:
      10. site sets in ledger: the stay is reserved  [fact]
      11. site tells host: a stay was reserved
    12. site tells traveller: the reservation is confirmed
  
  Where it can finish
    - at its last step
    - stopped when step 5 ends "declined"
    - stopped when step 5 ends "no answer"
  $ vivace show ../examples/systems/vivace.system registry
  registry (a component of Vivace): tells what kind of document a file holds and finds the domain a plan names
  
  Is asked
    - by command line: answer `check` for this file  [Check a plan, step 2]
    - by command line: answer `next` for this history  [Record what happened, step 3]
    - by command line: answer `show` for this file  [Describe a system, step 2]
  
  Asks
    - file system: the text of the plan  [Check a plan, step 3]
    - file system: the domain document the plan names  [Check a plan, step 4]
    - data model: read this domain  [Check a plan, step 5]
    - planning model: check this plan over this domain  [Check a plan, step 7]
    - file system: the history and the plan it names  [Record what happened, step 4]
    - planning model: replay the history and say what is next  [Record what happened, step 5]
    - system model: read this system  [Describe a system, step 3]
  $ vivace show ../examples/systems/clinic.system reminders
  reminders (a component of Clinic appointments): sends a message the day before an appointment
  
  Starts
    - Remind a patient, wanting: every patient with an appointment tomorrow has been told
  
  Asks
    - diary: tomorrow's appointments  [Remind a patient, step 1]
    - message service: send this reminder to this patient  [Remind a patient, step 2]
  
  In this model no step is addressed to it.
  $ vivace show ../examples/systems/stays.system ledgr
  Stays has no participant or activity named "ledgr". Did you mean "ledger"? It has: traveller, host, site, ledger, card service, Reserve a stay, List a place.
  [2]

Low-level exchanges have verbs of their own, and any place may be
left `unknown` or `to be decided`, with a note (D25).

  $ vivace check ../examples/systems/lockers.system
  Lockers (a system): 4 users, 4 components, 3 external systems, 3 activities
  
  Still open (2)
    - To be decided: who begins the step: the locker bank or the back office. [line 40]
    - To be decided: the goal of "Chase uncollected parcels": reminded after three days; collected after seven, by whom? [line 51]
  
  Sound so far: 2 things are still open.
  $ vivace show ../examples/systems/lockers.system
  Lockers (a system): 4 users, 4 components, 3 external systems, 3 activities
    Parcels are left in banks of lockers and collected with a code sent by text.
  
  Users
    sender: someone who hands a parcel to the courier firm
    courier: brings parcels to a locker bank
    recipient: someone a parcel is addressed to
    support staff: answer questions about parcels and reissue codes
  
  Components
    locker bank: compartments with a scanner and a keypad
    back office: decides who is told what about each parcel
    parcel records: holds every parcel, its compartment and its pickup code
    nightly timer: fires once a night; it must be set up wherever the back office runs
  
  External systems
    sms gateway: sends text messages; rented
    dispatch system: the courier firm's system that sends couriers out
    depot tracking: the depot's own record of where each parcel is
  
  Who exchanges with whom
    sender tells dispatch system
    courier asks locker bank; tells dispatch system
    recipient asks locker bank
    support staff asks back office
    locker bank asks back office; tells back office, recipient
    back office tells depot tracking, dispatch system; calls sms gateway; gets from parcel records; sets in parcel records; updates parcel records
    parcel records begins no step
    nightly timer tells back office
    sms gateway tells recipient
    dispatch system tells courier
    depot tracking begins no step
    someone not yet decided begins 1 step
  
  Activities
    Send a parcel to its recipient: started by sender, 16 steps
        goal: the recipient has the parcel
    Chase uncollected parcels: started by nightly timer, 4 steps
        goal: to be decided (reminded after three days; collected after seven, by whom?)
    Reissue a code: started by support staff, 4 steps
        goal: the recipient has a new pickup code that works, and the old one does not
  $ vivace show ../examples/systems/lockers.system "parcel records"
  parcel records (a component of Lockers): holds every parcel, its compartment and its pickup code
  
  Is read
    - by back office: the recipient's number  [Send a parcel to its recipient, step 7]
    - by back office: the parcels left more than three days  [Chase uncollected parcels, step 2]
  
  Is set
    - by back office: the compartment and a new pickup code  [Send a parcel to its recipient, step 6]
  
  Is updated
    - by back office: the parcel is collected  [Send a parcel to its recipient, step 15]
    - by back office: a new code for this parcel  [Reissue a code, step 2]
  
  In this model it begins no step.
  $ vivace show ../examples/systems/lockers.system "back office"
  back office (a component of Lockers): decides who is told what about each parcel
  
  Is asked
    - by locker bank: is this code good, and for which compartment  [Send a parcel to its recipient, step 12]
    - by support staff: reissue the code for this parcel  [Reissue a code, step 1]
  
  Is told
    - by locker bank: this parcel is in this compartment  [Send a parcel to its recipient, step 4]
    - by locker bank: the parcel was collected  [Send a parcel to its recipient, step 14]
    - by nightly timer: it is night  [Chase uncollected parcels, step 1]
  
  Tells
    - depot tracking: the parcel was picked up  [Send a parcel to its recipient, step 16]
    - dispatch system: collect the parcels left more than seven days  [Chase uncollected parcels, step 4]
  
  Calls
    - sms gateway: text the recipient the pickup code  [Send a parcel to its recipient, step 8]
    - sms gateway: text each of those recipients a reminder  [Chase uncollected parcels, step 3]
    - sms gateway: text the recipient the new code  [Reissue a code, step 3]
  
  Gets
    - parcel records: the recipient's number  [Send a parcel to its recipient, step 7]
    - parcel records: the parcels left more than three days  [Chase uncollected parcels, step 2]
  
  Sets
    - parcel records: the compartment and a new pickup code  [Send a parcel to its recipient, step 6]
  
  Updates
    - parcel records: the parcel is collected  [Send a parcel to its recipient, step 15]
    - parcel records: a new code for this parcel  [Reissue a code, step 2]
  $ vivace show ../examples/systems/lockers.system "Chase uncollected parcels"
  Chase uncollected parcels (an activity of Lockers)
    started by: nightly timer
    goal: to be decided (reminded after three days; collected after seven, by whom?)
  
  Steps, in order
    1. nightly timer tells back office: it is night
    2. back office gets from parcel records: the parcels left more than three days
    3. back office calls sms gateway: text each of those recipients a reminder
    4. back office tells dispatch system: collect the parcels left more than seven days
  $ cat > open.system <<END
  > system Lending
  > about: to be decided
  > users: member
  > components:
  >   catalogue: unknown (a product, or a spreadsheet?)
  >   unknown: what is this
  > activity Borrow a book
  >   started by: tbd
  >   goal: unknown
  >   member asks catalogue: to be decided (by title, or by shelf mark)
  >   member reads catalogue: the entry
  > END
  $ vivace check open.system
  The system could not be read (2 errors).
  
    line 6: "unknown" says that something is not decided, so it cannot be a participant's name.
    line 11: A step is not written with "reads". Here, probably `gets from`: `WHO gets from WHOM: WHAT`. A step is `WHO asks WHOM: WHAT`, `WHO tells WHOM: WHAT`, `WHO calls WHOM: WHAT`, `WHO gets from WHOM: WHAT`, `WHO sets in WHOM: WHAT` or `WHO updates WHOM: WHAT`.
  [2]
  $ grep -v "what is this\|member reads" open.system > open2.system
  $ vivace check open2.system
  Lending (a system): 1 user, 1 component, 0 external systems, 1 activity
  
  Still open (6)
    - To be decided: what the system is for. [line 1]
    - The user "member" has no description. Write it after the name: `member: ...`. [line 3]
    - To be decided: what the component "catalogue" is: a product, or a spreadsheet? [line 5]
    - To be decided: the goal of "Borrow a book". [line 6]
    - To be decided: who starts "Borrow a book". [line 7]
    - To be decided: what "member" asks "catalogue" in "Borrow a book": by title, or by shelf mark. [line 9]
  
  Suggestions (1)
    - "Borrow a book" is a single step. An activity usually delivers something of value to whoever starts it, from the first request to the last result; one exchange is more often a step of a larger activity. [line 9]
  
  Sound so far: 6 things are still open.
  $ vivace show open2.system "Borrow a book"
  Borrow a book (an activity of Lending)
    started by: (to be decided)
    goal: unknown
  
  Steps, in order
    1. member asks catalogue: to be decided (by title, or by shelf mark)

A choice is made by someone, a repeat is ended by someone, and steps
may need no order (D26). Someone who acts in one way of a choice
without being told of it is pointed out.

  $ cat > blocks.system <<END
  > system Lending
  > about: Members borrow and return books.
  > users:
  >   member: someone with a card
  >   librarian: staffs the desk
  > components:
  >   catalogue: what the library holds
  >   shelf robot: fetches books from the stack
  > activity Borrow a book
  >   started by: member
  >   goal: the member has the book
  >   member repeats until a book is found:
  >     member asks catalogue: is this book in
  >   member chooses:
  >     at the desk:
  >       member asks librarian: lend me this book
  >       librarian updates catalogue: the book is out
  >     from the stack:
  >       shelf robot tells member: your book is at hatch 3
  >     by post:
  >   in any order:
  >     catalogue tells member: a receipt
  >     catalogue tells librarian: the day's count
  >   librarian chooses:
  >     only way:
  >       librarian tells member: goodbye
  >   member chooses:
  >     nothing here
  > END
  $ vivace check blocks.system
  The system could not be read (1 error).
  
    line 28: Under `member chooses:` each way is a name ending in a colon, with its steps beneath: `pay now:`.
  [2]
  $ grep -v "nothing here" blocks.system | sed '$d' > blocks2.system
  $ vivace check blocks2.system
  Lending (a system): 2 users, 2 components, 0 external systems, 1 activity
  
  Still open (2)
    - The way "by post" of the choice by "member" has no steps yet. [line 20]
    - The choice by "librarian" has 1 way. A choice is between at least two ways. [line 24]
  
  Suggestions (1)
    - In "Borrow a book", "shelf robot" begins a step in the way "from the stack" of a choice made by "member", and nothing before it there reaches "shelf robot" to say so. [line 19]
  
  Sound so far: 2 things are still open.
  $ vivace show blocks2.system "Borrow a book"
  Borrow a book (an activity of Lending)
    started by: member
    goal: the member has the book
  
  Steps, in order
    repeated until a book is found, as member decides:
      1. member asks catalogue: is this book in
    member chooses one of:
      at the desk:
        2. member asks librarian: lend me this book
        3. librarian updates catalogue: the book is out
      from the stack:
        4. shelf robot tells member: your book is at hatch 3
      by post:
    in any order, or together:
      5. catalogue tells member: a receipt
      6. catalogue tells librarian: the day's count
    librarian chooses one of:
      only way:
        7. librarian tells member: goodbye

A step may end in more than one way (D27). For a failure, the block
says whether the activity stops or continues. Where every ending has
its own block, going on is the plain reading. A block may hand over to
another activity.

  $ vivace show ../examples/systems/stays.system "Reserve a stay"
  Reserve a stay (an activity of Stays)
    started by: traveller
    goal: the traveller holds a reservation for the nights they asked for
    concerns: the traveller, the place, the stay
    needs: the place is listed
    achieves: the stay is reserved
  
  Steps, in order
    repeated until a place suits, as traveller decides:
      1. traveller asks site: can I have the place for the stay
      2. site gets from ledger: the place is free for the stay  [fact]
    3. traveller tells site: the place I want
    traveller chooses one of:
      pay now:
        4. traveller tells site: I will pay now, with this card
        5. site calls card service: take the payment
           carries: the price of the stay
           ends: paid, declined, no answer
           when declined:
             6. site tells traveller: the payment failed
             stops
           when no answer:
             7. site tells traveller: the card service did not answer; nothing was charged
             stops
      pay on arrival:
        8. traveller tells site: I will pay when I arrive
        9. site tells host: the traveller will pay on arrival
    in any order, or together:
      10. site sets in ledger: the stay is reserved  [fact]
      11. site tells host: a stay was reserved
    12. site tells traveller: the reservation is confirmed
  
  Where it can finish
    - at its last step
    - stopped when step 5 ends "declined"
    - stopped when step 5 ends "no answer"
  $ vivace show ../examples/systems/lockers.system "Send a parcel to its recipient"
  Send a parcel to its recipient (an activity of Lockers)
    started by: sender
    goal: the recipient has the parcel
  
  Steps, in order
    1. sender tells dispatch system: a parcel and who it is for
    2. dispatch system tells courier: take this parcel to this locker bank
    3. courier asks locker bank: a compartment for this scanned parcel
       when one opens:
         4. locker bank tells back office: this parcel is in this compartment
         continues
       when none is free:
         5. courier tells dispatch system: the parcel goes back to the depot
         stops
    6. back office sets in parcel records: the compartment and a new pickup code
    7. back office gets from parcel records: the recipient's number
    8. back office calls sms gateway: text the recipient the pickup code
    9. sms gateway tells recipient: your parcel is waiting, and the code
    10. (to be decided: the locker bank or the back office) tells depot tracking: the parcel was delivered
    11. recipient asks locker bank: open my compartment, here is my code
    12. locker bank asks back office: is this code good, and for which compartment
       ends: good, wrong
       when wrong:
         13. locker bank tells recipient: that code is not right
         stops
    14. locker bank tells back office: the parcel was collected
    15. back office updates parcel records: the parcel is collected
    16. back office tells depot tracking: the parcel was picked up
  
  Where it can finish
    - at its last step
    - stopped when step 3 ends "none is free"
    - stopped when step 12 ends "wrong"
  $ cat > ends.system <<END
  > system Lending
  > about: Members borrow and return books.
  > users:
  >   member: someone with a card
  >   librarian: staffs the desk
  > components:
  >   catalogue: what the library holds
  > activity Borrow a book
  >   started by: member
  >   goal: the member has the book
  >   member asks catalogue: is this book in
  >     ends: in, out, not held
  >     when out:
  >       catalogue tells member: it is due back on Friday
  >     when lost:
  >       stops
  >   member asks librarian: lend me this book
  >     when the card has expired:
  >       librarian tells member: renew your card first
  >   librarian updates catalogue: the book is out
  >     when it works:
  >       catalogue tells member: a receipt
  >     when the catalogue is down:
  >       goes to: Write it in the day book
  >     when it is slow:
  >       goes to: unknown (wait, or use the day book?)
  > END
  $ vivace check ends.system
  Lending (a system): 2 users, 1 component, 0 external systems, 1 activity
  
  Problems (2)
    - `when lost:` names an ending that `ends:` does not list (in, out, not held). Did you mean "out"? [line 15]
    - `goes to: Write it in the day book` names no activity of this system. [line 24]
  
  Still open (4)
    - "member" asks "catalogue" can end "not held", and nothing says what happens then (`when not held:`). [line 11]
    - When "member" asks "catalogue" ends "out", nothing says whether the activity goes on. End the block with `stops`, `continues` or `goes to: ACTIVITY`. [line 13]
    - When "member" asks "librarian" ends "the card has expired", nothing says whether the activity goes on. End the block with `stops`, `continues` or `goes to: ACTIVITY`. [line 18]
    - To be decided: which activity this goes to: wait, or use the day book? [line 26]
  
  Not sound: 2 problems to fix.
  [1]
  $ cat > misplaced.system <<END
  > system Lending
  > users: member
  > components: catalogue
  > activity Borrow a book
  >   member asks catalogue: is this book in
  >     when out:
  >       stops
  >       catalogue tells member: sorry
  >     because: it is
  >   in any order:
  >     member tells catalogue: thanks
  >     continues
  > END
  $ vivace check misplaced.system
  The system could not be read (3 errors).
  
    line 7: "stops" says how a block finishes, so it is the block's last line.
    line 9: Under a step belong `gives: the NAME` naming what an operation answers with, `carries:` with what it carries as facts, `ends: WAY, WAY` naming the ways it can end, and `when WAY:` with what happens then.
    line 10: `stops`, `continues` and `goes to:` end a `when` block or a way of a choice, not this kind of block.
  [2]

A system names the metamodel of its domain, and says in its terms what
an activity concerns, needs and achieves, what a step carries and what
a component holds (D28). A fact achieved that is not carried to where
it is held, on every way through, is flagged; the model stays valid.

  $ vivace check ../examples/systems/stays.system
  Stays (a system): 2 users, 2 components, 1 external system, 2 activities
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Checked of each goal: that what it achieves is carried to where it is held. Not checked: anything said only in words.
  $ vivace show ../examples/systems/stays.system ledger
  ledger (a component of Stays): keeps which place is reserved for which nights
  
  Holds
    - every fact about places
    - every fact about stays
  
  Is told
    - by site: the place is listed  [List a place, step 2]
  
  Is read
    - by site: the place is free for the stay  [Reserve a stay, step 2]
  
  Is set
    - by site: the stay is reserved  [Reserve a stay, step 10]
  
  In this model it begins no step.
  $ cp ../examples/systems/lodging.domain .
  $ cat > flagged.system <<END
  > system Stays
  > domain: lodging
  > about: Travellers reserve places to stay.
  > users:
  >   traveller: someone planning a trip
  > components:
  >   site: where travellers reserve
  >   ledger: keeps what is reserved
  >     holds: a stay is reserved
  > activity Reserve a stay
  >   started by: traveller
  >   goal: the traveller holds a paid reservation
  >   concerns: a traveller, a stay, a place
  >   achieves: the stay is reserved, the stay is paid for, the place is listed
  >   traveller chooses:
  >     pay now:
  >       traveller tells site: I will pay now
  >         carries: the stay is paid for
  >       site sets in ledger: reserved
  >         carries: the stay is reserved
  >     pay on arrival:
  >       traveller tells site: I will pay at the door
  > END
  $ vivace check flagged.system
  Stays (a system): 1 user, 2 components, 0 external systems, 1 activity
  
  Goals not guaranteed (3)
    - "Reserve a stay" achieves "the place is listed", and nothing guarantees it: no step carries it (`carries:` beneath a step). [line 10]
    - "Reserve a stay" achieves "the stay is paid for", and nothing guarantees it: it is carried to "site", and nothing says that such a fact is held there (`holds:` beneath the participant). [line 17]
    - "Reserve a stay" achieves "the stay is reserved", and nothing guarantees it: it is not carried to where it is held when "traveller" chooses "pay on arrival". [line 19]
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Checked of each goal: that what it achieves is carried to where it is held. Not checked: anything said only in words.
  Flagged: 3 things said to be achieved do not follow from the model. It is valid all the same.
  $ cat > terms.system <<END
  > system Stays
  > domain: lodging
  > users: traveller
  > components:
  >   ledger: keeps what is reserved
  >     holds: the stay is reserved, a stay is booked
  > activity Reserve a stay
  >   concerns: a traveller, an old stay, a new stay, a stay, a room, old stay
  >   achieves: the new stay is reserved, the stay is reserved, the place is listed
  >   traveller tells ledger: reserve
  >     carries: the old stay is not reserved, the price of the new stay, the new stay costs lots
  > END
  $ vivace check terms.system
  Stays (a system): 1 user, 1 component, 0 external systems, 1 activity
  
  Problems (6)
    - Under `holds:` write a kind (`stays`) for every fact about it, or one fact of any thing of its kind (`a stay ...`), not "the stay". [line 6]
    - The lodging domain has no fact like "a stay is booked". Run `vivace domain lodging` to see every fact it has. [line 6]
    - "a room" is not `a` or `an` and then a kind of the domain (place, stay, traveller), with a word before the kind if two are meant: `an old stay`. [line 8]
    - "old stay" is not `a` or `an` and then a kind of the domain (place, stay, traveller), with a word before the kind if two are meant: `an old stay`. [line 8]
    - "the place" is not something this activity concerns. Name each thing in `concerns:`, as `a place`, and then write `the place`. [line 9]
    - "lots" is not a number. A number is written in figures: 95 or 9.5. [line 11]
  
  Still open (4)
    - The system has no `about:`: a line on what it is for. [line 1]
    - The user "traveller" has no description. Write it after the name: `traveller: ...`. [line 3]
    - The activity "Reserve a stay" does not say who starts it (`started by: WHO`). [line 7]
    - The activity "Reserve a stay" has no goal: what its starter wants to be true at the end (`goal: ...`). [line 7]
  
  Goals not guaranteed (2)
    - "Reserve a stay" achieves "the new stay is reserved", and nothing guarantees it: no step carries it (`carries:` beneath a step). [line 7]
    - "Reserve a stay" achieves "the stay is reserved", and nothing guarantees it: no step carries it (`carries:` beneath a step). [line 7]
  
  Suggestions (1)
    - "Reserve a stay" is a single step. An activity usually delivers something of value to whoever starts it, from the first request to the last result; one exchange is more often a step of a larger activity. [line 10]
  
  Not sound: 6 problems to fix.
  Flagged: 2 things said to be achieved do not follow from the model. It is valid all the same.
  [1]
  $ sed 's/domain: lodging/domain: hotels/' terms.system > nodomain.system
  $ vivace check nodomain.system
  The system could not be read (1 error).
  
    line 2: There is no domain named "hotels". The domains shipped with the tool are: trip, website. A domain of your own is a file hotels.domain beside the file that names it.
  [2]
  $ grep -v "domain:" terms.system > without.system
  $ vivace check without.system
  The system could not be read (4 errors).
  
    line 5: This line speaks in the terms of a domain, and the system names none. Add `domain: NAME` near the top.
    line 7: `concerns:` names things of the domain's kinds, and the system names no domain. Add `domain: NAME` near the top.
    line 8: This line speaks in the terms of a domain, and the system names none. Add `domain: NAME` near the top.
    line 10: This line speaks in the terms of a domain, and the system names none. Add `domain: NAME` near the top.
  [2]

An activity is built around something of value, not one exchange; a
user is told things and holds nothing (D29).

  $ vivace check ../examples/systems/library.system
  Library (a system): 4 users, 4 components, 1 external system, 3 activities
  
  Still open (2)
    - No component stores the notices of Library records yet (`keeps: notices` beneath a component).
    - To be decided: the renewal rule: can a held title be renewed at all? the rule belongs to the domain. One place waits on it: line 60. [line 13]
  
  Suggestions (1)
    - In "Get a title that is out", "desk staff" begins a step in the way "to let it lapse" of a choice made by "member", and nothing before it there reaches "desk staff" to say so. [line 87]
  
  Sound so far: 2 things are still open.
  Scenarios: 8 run, 8 as expected.
  `when` blocks no scenario went into: `when renewed:` of "Get a title that is out" (line 59); `when it is not:` of "Get a title that is out" (line 67); `when already out:` of "Get a title that is out" (line 83); `when card in use:` of "Join the library" (line 125).
  Endings no scenario reached: "card in use" of `enrol {name: text} of {street: text} in {town: text} with card {card number: text}`.
  Made true with no meaning in the data model, so not checked: `{copy} is on the shelf` of `put {copy} back on the shelf`; `{member} has been reminded that {copy} is waiting` of `note that {member} has been reminded that {copy} is waiting`.
  $ vivace show ../examples/systems/library.system "Get a title that is out"
  Get a title that is out (an activity of Library)
    started by: member
    goal: a member who wants a title whose copies are all out gets the next copy that comes back
    concerns: the title, the copy (with borrower), the member, the borrower (a member)
    needs: the copy is a copy of the title, the copy is lent to the borrower
    achieves: the copy is lent to the member
  
  Steps, in order
    repeated until the title is found, as member decides:
      1. member asks catalogue: is a copy of the title in  [operation]
    2. member tells catalogue: place a hold for the member on the title  [operation]
       carries: the member has a hold on the title
       ends: placed, already held
       when already held:
         stops
    3. borrower asks loans register: renew the loan of the copy  [operation]
       ends: refused, renewed
       when renewed:
         goes to: the renewal rule
    4. borrower tells desk staff: I am returning the copy
    5. desk staff updates loans register: take the copy back from the borrower  [operation]
       carries: the copy is not lent to the borrower
    6. desk staff asks catalogue: is the copy's title held  [operation]
       gives: the hold
       when it is held:
         7. desk staff updates catalogue: set the copy aside for the hold's member  [operation]
            carries: the copy is set aside for the hold's member
         continues
       when it is not:
         8. desk staff updates catalogue: put the copy back on the shelf  [operation]
            carries: the copy is on the shelf
         stops
    9. catalogue calls email service: tell the member a copy is waiting
    10. email service tells member: a copy of your title is waiting at the desk
    repeated until the copy is collected or seven days have passed, as hold clock decides:
      11. hold clock tells catalogue: another morning has come  [operation]
      12. catalogue calls email service: remind the member that the copy is waiting
      13. email service tells member: your copy is still waiting
      14. email service tells catalogue: note that the member has been reminded that the copy is waiting  [operation]
         carries: the member has been reminded that the copy is waiting
    member chooses one of:
      to collect it:
        15. member tells desk staff: I have come for my copy of the title
        in any order, or together:
          16. desk staff sets in loans register: lend the copy to the member at the street in the town  [operation]
             carries: the copy is lent to the member
             ends: lent, already out
             when already out:
               stops
          17. desk staff updates catalogue: close the hold of the member on the title  [operation]
             carries: the member has no hold on the title
      to let it lapse:
        18. desk staff asks catalogue: which held copies have waited seven days  [operation]
        19. catalogue tells desk staff: the hold of the member on the title has lapsed
        20. desk staff updates catalogue: put the copy back on the shelf  [operation]
           carries: the copy is on the shelf
        21. desk staff updates catalogue: close the hold of the member on the title  [operation]
           carries: the member has no hold on the title
        stops
  
  Where it can finish
    - at its last step
    - stopped when step 2 ends "already held"
    - in "the renewal rule", when step 3 ends "renewed"
    - stopped when step 6 ends "it is not"
    - stopped when step 16 ends "already out"
    - stopped when member chooses "to let it lapse"
  $ cat > told.system <<END
  > system Stays
  > domain: lodging
  > about: Travellers reserve places to stay.
  > users:
  >   traveller: someone planning a trip
  >     holds: a stay is reserved
  >   host: offers a place
  > components:
  >   site: where travellers reserve
  > activity Confirm a stay
  >   started by: site
  >   goal: the host knows
  >   concerns: a stay
  >   achieves: the stay is reserved
  >   site tells host: a stay was reserved
  >     carries: the stay is reserved
  > END
  $ vivace check told.system
  Stays (a system): 2 users, 1 component, 0 external systems, 1 activity
  
  Problems (1)
    - A user is told things and does not keep them for the system: `holds:` belongs beneath a component or an external system. A fact that a step carries to a user has reached them, with nothing more to say. [line 6]
  
  Still open (1)
    - The user "traveller" takes part in no activity. [line 5]
  
  Suggestions (1)
    - "Confirm a stay" is a single step. An activity usually delivers something of value to whoever starts it, from the first request to the last result; one exchange is more often a step of a larger activity. [line 15]
  
  Not sound: 1 problem to fix.
  [1]

A step's words are read as a fact when they are one (D30), so the fact
is not written twice; `show` marks such a step. A participant may hold
every fact about a kind. A system may add facts of its own to its
domain's, and a participant named under `concerns:` is also a thing.

  $ cat > short.system <<END
  > system Desk
  > domain: lodging
  > about: A desk that takes reservations.
  > 
  > facts:
  >   {traveller} has been sent a receipt for {stay}
  >     about: The desk's own record.
  >     not so: {traveller} has not been sent a receipt for {stay}
  > 
  > users:
  >   guest: wants a stay
  > 
  > components:
  >   desk: takes reservations
  >   book: keeps them
  >     holds: stays
  > 
  > activity Reserve
  >   started by: guest
  >   goal: the guest has a stay and a receipt for it
  >   concerns: the guest (a traveller), a stay
  >   achieves: the stay is reserved, the guest has been sent a receipt for the stay
  >   guest asks desk: a room for the stay please
  >   desk sets in book: the stay is reserved
  >   desk tells book: the guest has been sent a receipt for the stay
  >   desk tells guest: here is your receipt
  >     carries: the stay is paid for
  > END
  $ vivace check short.system
  Desk (a system): 1 user, 2 components, 0 external systems, 1 activity
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Checked of each goal: that what it achieves is carried to where it is held. Not checked: anything said only in words.
  $ vivace show short.system | sed -n 1,3p
  Desk (a system): 1 user, 2 components, 0 external systems, 1 activity
    A desk that takes reservations.
    domain: lodging, and 1 fact of its own: {traveller} has been sent a receipt for {stay}
  $ vivace show short.system Reserve
  Reserve (an activity of Desk)
    started by: guest
    goal: the guest has a stay and a receipt for it
    concerns: the guest (a traveller), the stay
    achieves: the stay is reserved, the guest has been sent a receipt for the stay
  
  Steps, in order
    1. guest asks desk: a room for the stay please
    2. desk sets in book: the stay is reserved  [fact]
    3. desk tells book: the guest has been sent a receipt for the stay  [fact]
    4. desk tells guest: here is your receipt
       carries: the stay is paid for
  $ vivace show short.system book
  book (a component of Desk): keeps them
  
  Holds
    - every fact about stays
  
  Is told
    - by desk: the guest has been sent a receipt for the stay  [Reserve, step 3]
  
  Is set
    - by desk: the stay is reserved  [Reserve, step 2]
  
  In this model it begins no step.

A kind that the domain lacks, a user role that is no kind, facts of its
own that do not read, and facts with no domain are each said.

  $ sed 's/holds: stays/holds: rooms/' short.system > short1.system
  $ vivace check short1.system
  The system could not be read (1 error).
  
    line 16: Under `holds:`, "rooms" is no kind of the domain. Its kinds: places, stays, travellers. Write one for every fact about it, or write one fact (`a KIND ...`).
  [2]
  $ sed 's/the guest (a traveller), a stay/the guest, a stay/' short.system > short2.system
  $ vivace check short2.system
  Desk (a system): 1 user, 2 components, 0 external systems, 1 activity
  
  Problems (2)
    - "guest" is a user of the system, and `concerns:` needs to know what kind of thing of the domain it is (place, stay, traveller). Say it in brackets: `the guest (a KIND)`. [line 21]
    - "the guest" is not something this activity concerns. Name each thing in `concerns:`, as `a traveller`, and then write `the traveller`. [line 22]
  
  Not sound: 2 problems to fix.
  [1]
  $ sed 's/    not so: {traveller} has not been sent.*/    not so: never/' short.system > short3.system
  $ vivace check short3.system
  The system could not be read (1 error).
  
    line 2: The system's own `facts:` do not fit its domain lodging: "{traveller} has been sent a receipt for {stay}" and its denial "never" do not have the same slots in the same order, so the denial would not be about the same things.
  [2]
  $ grep -v "^domain:" short.system > short4.system
  $ vivace check short4.system
  The system could not be read (5 errors).
  
    line 1: A system's own `facts:` are added to the facts of its domain, and this system names none. Add `domain: NAME` near the top.
    line 15: This line speaks in the terms of a domain, and the system names none. Add `domain: NAME` near the top.
    line 20: `concerns:` names things of the domain's kinds, and the system names no domain. Add `domain: NAME` near the top.
    line 21: This line speaks in the terms of a domain, and the system names none. Add `domain: NAME` near the top.
    line 26: This line speaks in the terms of a domain, and the system names none. Add `domain: NAME` near the top.
  [2]

One thing not decided is written once, under `to be decided:`, and
named wherever something waits on it. An activity may use another with
`does:` and go on from there (D31).

  $ cat > q.system <<END
  > system Desk
  > about: A desk that lends books.
  > 
  > to be decided:
  >   the keeper: the catalogue or the desk staff; whoever sets a copy aside
  >   the fines rule: are fines charged at all?
  > 
  > users:
  >   member: borrows books
  >   desk staff: lend books
  > 
  > components:
  >   catalogue: knows every copy
  > 
  > activity Check a member
  >   started by: desk staff
  >   goal: the desk knows the member may borrow
  >   desk staff asks catalogue: is this member's card good
  > 
  > activity Borrow a book
  >   started by: member
  >   goal: the member leaves with the book
  >   member tells desk staff: I would like this book
  >   does: Check a member
  >   desk staff tells the keeper: set this copy aside
  >   the keeper tells member: your copy is ready
  >   does: Check a membr
  > END
  $ vivace check q.system
  Desk (a system): 2 users, 1 component, 0 external systems, 2 activities
  
  Problems (1)
    - `does: Check a membr` names no activity of this system. Did you mean "Check a member"? [line 27]
  
  Still open (2)
    - To be decided: the keeper: the catalogue or the desk staff; whoever sets a copy aside. 2 places wait on it: lines 25, 26. [line 5]
    - To be decided: the fines rule: are fines charged at all? Nothing waits on it yet. [line 6]
  
  Suggestions (1)
    - The goal of "Check a member" speaks of "member", who takes no part in its steps. If something reaches them, a step should say so. [line 15]
  
  Not sound: 1 problem to fix.
  [1]
  $ vivace show q.system "Borrow a book"
  Borrow a book (an activity of Desk)
    started by: member
    goal: the member leaves with the book
  
  Steps, in order
    1. member tells desk staff: I would like this book
    does: Check a member (the whole of that activity, then on from here)
    2. desk staff tells (to be decided: the keeper): set this copy aside
    3. (to be decided: the keeper) tells member: your copy is ready
    does: Check a membr (the whole of that activity, then on from here)

The other commands say what a system can be asked.

  $ vivace status ../examples/systems/stays.system
  This file is a system. `vivace check` checks it, and `vivace show FILE [NAME]` shows it or one of its participants or activities; the other commands are asked of a plan or a history.
  [2]
  $ vivace show ../examples/trip/tokyo.plan
  `show` is asked of a system. Of a plan, ask `status`, `next`, `order`, `waits`, `holds` or `story`.
  [2]

A system may name a data model. A component then keeps its
repositories and says what it can be asked to do, each a sentence
whose slots are records; a step addressed to it is one of those
sentences (data model increment 3).

  $ vivace check ../examples/systems/library.system
  Library (a system): 4 users, 4 components, 1 external system, 3 activities
  
  Still open (2)
    - No component stores the notices of Library records yet (`keeps: notices` beneath a component).
    - To be decided: the renewal rule: can a held title be renewed at all? the rule belongs to the domain. One place waits on it: line 60. [line 13]
  
  Suggestions (1)
    - In "Get a title that is out", "desk staff" begins a step in the way "to let it lapse" of a choice made by "member", and nothing before it there reaches "desk staff" to say so. [line 87]
  
  Sound so far: 2 things are still open.
  Scenarios: 8 run, 8 as expected.
  `when` blocks no scenario went into: `when renewed:` of "Get a title that is out" (line 59); `when it is not:` of "Get a title that is out" (line 67); `when already out:` of "Get a title that is out" (line 83); `when card in use:` of "Join the library" (line 125).
  Endings no scenario reached: "card in use" of `enrol {name: text} of {street: text} in {town: text} with card {card number: text}`.
  Made true with no meaning in the data model, so not checked: `{copy} is on the shelf` of `put {copy} back on the shelf`; `{member} has been reminded that {copy} is waiting` of `note that {member} has been reminded that {copy} is waiting`.
  $ vivace show ../examples/systems/library.system | sed -n '/^Components/,/^External/p'
  Components
    catalogue: shows which copies are in, and keeps the holds
        keeps: titles, copies, holds
        can: is a copy of {title} in; place a hold for {member} on {title}; is {title} held; set {copy} aside for {member}; put {copy} back on the shelf; close the hold of {member} on {title}; which held copies have waited seven days; another morning has come; note that {member} has been reminded that {copy} is waiting
    loans register: records which copy is lent to which member
        implements: loans register
        keeps: loans
        can: lend {copy} to {member} at {street: text} in {town: text}; take {copy} back from {member}; renew the loan of {copy}
    membership: keeps who the members are
        keeps: members
        can: enrol {name: text} of {street: text} in {town: text} with card {card number: text}
    hold clock: fires each morning for every copy set aside; set up where the catalogue runs
  
  External systems
  $ vivace show ../examples/systems/library.system "loans register" | sed -n '/^Keeps/,/^Holds/p'
  Keeps
    - loans
  
  Points to records it does not store (known here by what identifies them; nothing guarantees there is one)
    - copy of a loan: a copy, stored by "catalogue"
    - member of a loan: a member, stored by "membership"
  
  Can
    - lend {copy} to {member} at {street: text} in {town: text}
        gives: a loan
        ends: lent, already out
        makes true: {copy} is lent to {member}
        adds: a loan
        used: by desk staff in Get a title that is out, step 16
    - take {copy} back from {member}
        makes true: {copy} is not lent to {member}
        changes: a loan
        used: by desk staff in Get a title that is out, step 5; by desk staff in Bring a copy back, step 2
    - renew the loan of {copy}
        ends: refused, renewed
        changes: a loan
        used: by borrower in Get a title that is out, step 3
  
  Holds
  $ vivace show ../examples/systems/library.system "Get a title that is out" | sed -n '/^Steps/,/5\./p'
  Steps, in order
    repeated until the title is found, as member decides:
      1. member asks catalogue: is a copy of the title in  [operation]
    2. member tells catalogue: place a hold for the member on the title  [operation]
       carries: the member has a hold on the title
       ends: placed, already held
       when already held:
         stops
    3. borrower asks loans register: renew the loan of the copy  [operation]
       ends: refused, renewed
       when renewed:
         goes to: the renewal rule
    4. borrower tells desk staff: I am returning the copy
    5. desk staff updates loans register: take the copy back from the borrower  [operation]

What cannot be so is a problem.

  $ cp ../examples/systems/library.domain ../examples/systems/library.data .
  $ awk '/^operations:/{s=1;next} /^[^ #]/{s=0} !s' ../examples/systems/library.data > library.data
  $ cat >> library.data <<END
  > operations:
  >   is {title} in
  >     gives: a list of tittles
  >     reads: copies
  >   find {book}
  >   lend {copy} to {member}
  >     ends: lent, already out
  >     adds: a loan
  >   note the address of {member}
  >     changes: an address
  >   forget {copy}
  >     removes: a copy, a volume
  >   who has {copy}
  >     gives: a member, if any
  >     ends: someone, no one
  >     reads: loans
  >   never asked
  > END
  $ cat > faults.system <<END
  > system Desk
  > domain: library
  > data: Library records
  > 
  > users:
  >   member: borrows
  >     keeps: members
  > 
  > components:
  >   catalogue: knows the copies
  >     keeps: titles, copies, holds, shelf lists
  >     can:
  >       is {title} in
  >       find {book}
  >       lend {copy} to {member}
  >       note the address of {member}
  >       forget {copy}
  >       is {title} in
  >   register: knows the loans
  >     keeps: loans, titles
  >     can:
  >       who has {copy}
  >       never asked
  > 
  > activity Borrow
  >   started by: member
  >   goal: the member has the copy
  >   concerns: a title, a copy, the member
  >   member asks catalogue: is the title in
  >   member asks catalogue: have you this one
  >   member asks catalogue: is the copy in
  >   member asks catalogue: is this book in
  >   member tells catalogue: lend the copy to the member
  >     ends: lent, lost
  >   member tells catalogue: lend the copy to the member
  >   member gets from catalogue: forget the copy
  >   member updates register: who has the copy
  >     when someone:
  >       continues
  >     when no one:
  >       stops
  > END
  $ vivace check faults.system
  Desk (a system): 1 user, 2 components, 0 external systems, 1 activity
  
  Problems (14)
    - Only a component stores the system's records: "member" is a user. What a user knows or an external system stores is not in the system's data model. [line 7]
    - "shelf lists" is not a record of Library records. Beneath `keeps:` stand the records a component stores, as `keeps: titles, copies`. [line 11]
    - "is {title} in" is said twice of "catalogue". [line 18]
    - "have you this one" is not something "catalogue" can do. It can: `is {title} in`; `find {book}`; `lend {copy} to {member}`; `note the address of {member}`; `forget {copy}`. Write the step in one of those sentences, or add this one under its `can:`. [line 30]
    - `is {title} in` takes a title where this step gives it "the copy", which is a copy. [line 31]
    - "this book" is not something this activity concerns (it concerns the title, the copy, the member). Name each thing in `concerns:`, as `a title`, and then write `the title`. [line 32]
    - `lend {copy} to {member}` does not end "lost". It ends: lent, already out. Did you mean "lent"? [line 33]
    - `gets from` only reads, and `forget {copy}` removes a copy. Write `asks` or `tells`, or `updates`. [line 36]
    - `updates` changes what is kept, and `who has {copy}` only reads. Write `asks` or `gets from`. [line 37]
    - "tittles" is not a type. What an operation gives is text, number, date, yes or no, a record of Library records (title, copy, member, address, loan, notice, notice line, hold), or a list or a set of one of these; `, if any` may follow. Did you mean "title"? [line 198 of the data model]
    - A slot names a record of the data model, and "book" is not one. Its records: title, copy, member, address, loan, notice, notice line, hold. For a plain value write `{NAME: TYPE}`, as `{fault: text}`. [line 200 of the data model]
    - `lend {copy} to {member}` adds a loan, and "catalogue" does not store loans. Leave them to whoever does and ask it, or have "catalogue" store them (`keeps: loans`). [line 203 of the data model]
    - Nothing identifies an address, so nothing can change one on its own. It is kept inside the record that holds it: name that record. [line 205 of the data model]
    - "a volume" is not a record of Library records. Its records: title, copy, member, address, loan, notice, notice line, hold. [line 207 of the data model]
  
  Still open (3)
    - No component stores the members, notices of Library records yet (`keeps: members, notices` beneath a component).
    - The system has no `about:`: a line on what it is for. [line 1]
    - "member" tells "catalogue" can end "lost", and nothing says what happens then (`when lost:`). [line 33]
  
  Suggestions (1)
    - `lend {copy} to {member}` can also end "already out", and this step does not say what happens then. Add `ends:` and a `when` block for each. [line 35]
  
  Not sound: 14 problems to fix.
  [1]
  $ sed 's/^data: Library records/data: Shop records/' faults.system > nodata.system
  $ vivace check nodata.system
  The system could not be read (1 error).
  
    line 3: There is no data model named "Shop records" beside this system. A data model is a file ending in .data that begins `data Shop records`. Found here: Library records.
  [2]
  $ grep -v "^data:" faults.system > none.system
  $ vivace check none.system 2>&1 | head -6
  The system could not be read (3 errors).
  
    line 6: `keeps:` speaks of the records of a data model, and the system names none. Add `data: NAME` near the top.
    line 10: `keeps:` speaks of the records of a data model, and the system names none. Add `data: NAME` near the top.
    line 19: `keeps:` speaks of the records of a data model, and the system names none. Add `data: NAME` near the top.

Words that fit two sentences are read as the one whose slots hold
things the activity concerns. What the third system trial wrote is
kept.

  $ vivace check ../usability/system-3/written/shop.system
  Repair shop (a system): 3 users, 3 components, 1 external system, 1 activity
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Checked of each goal: that what it achieves is carried to where it is held. Not checked: anything said only in words.
  $ vivace show ../usability/system-3/written/shop.system stockroom | sed -n '/^Can/,/^Holds/p'
  Can
    - take {part}: One of the part leaves the shelf.
        gives: a part
        ends: taken, out of stock
        changes: a part
        used: by mechanic in Get a bicycle repaired, step 9
    - what does {part} cost
        gives: a number
        reads: parts
        used: by counter staff in Get a bicycle repaired, step 18
  
  Holds
  $ cp ../usability/system-3/given/* .
  $ sed 's/enter {bicycle} as belonging to {customer}/register {bicycle} of {customer}/' ../usability/system-3/written/shop.data > shop.data
  $ sed 's/enter {bicycle} as belonging to {customer}/register {bicycle} of {customer}/; s/enter the bicycle as belonging to the customer/register the bicycle of the part/' ../usability/system-3/written/shop.system > overlap.system
  $ vivace check overlap.system | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - `register {customer}` and `register {bicycle} of {customer}` are two things "customer book" can do, and a step that is one can be read as the other: a slot of the shorter takes the rest of the longer. Reword one so that its own words differ; or make them one sentence, with the words only one has in square brackets. [line 18]
    - `register {bicycle} of {customer}` takes a customer where this step gives it "the part", which is a part. The step was read as `register {bicycle} of {customer}`; its words also fit `register {customer}`. [line 55]
  

An operation says what it makes true, in its own slots. A step that
names the operation carries those facts of the things it names, and
the component holds them; to keep a repository is to hold every fact
about the kinds its records are of (D44).

  $ grep -c "carries:\|holds:" ../examples/systems/library.system
  0
  [1]
  $ vivace show ../examples/systems/library.system "loans register" | sed -n '/^Holds/,/^$/p'
  Holds
    - a copy is lent to a member
    - a copy is not lent to a member
  
  $ vivace show ../examples/systems/library.system "Get a title that is out" | sed -n '/16\./,/17\./p'
          16. desk staff sets in loans register: lend the copy to the member at the street in the town  [operation]
             carries: the copy is lent to the member
             ends: lent, already out
             when already out:
               stops
          17. desk staff updates catalogue: close the hold of the member on the title  [operation]
  $ awk '/^operations:/{s=1;next} /^[^ #]/{s=0} !s' ../examples/systems/library.data > library.data
  $ cat >> library.data <<END
  > operations:
  >   lend {copy} to {member}
  >     makes true: {copy} is lent to {member}, {title} is popular, {copy} is very nice
  > END
  $ cat > makes.system <<END
  > system Desk
  > domain: library
  > data: Library records
  > about: A desk.
  > users: member
  > components:
  >   register: knows the loans
  >     keeps: loans
  >     can:
  >       lend {copy} to {member}
  > activity Borrow
  >   started by: member
  >   goal: the member has the copy
  >   concerns: a copy, the member
  >   achieves: the copy is lent to the member
  >   member asks register: lend the copy to the member
  > END
  $ vivace check makes.system
  Desk (a system): 1 user, 1 component, 0 external systems, 1 activity
  
  Problems (2)
    - `makes true:` speaks of {title}, which is neither a slot of `lend {copy} to {member}` nor the record it gives. A fact here is written with the operation's slots, and `{RECORD}` for what it `gives:`. [line 198 of the data model]
    - The library domain has no fact like "a copy is very nice". Closest: {copy} is a copy of {title}; {copy} is not a copy of {title}. Run `vivace domain library` to see every fact it has. [line 198 of the data model]
  
  Still open (2)
    - No component stores the titles, copies, members, notices, holds of Library records yet (`keeps: titles, copies, members, notices, holds` beneath a component).
    - The user "member" has no description. Write it after the name: `member: ...`. [line 5]
  
  Suggestions (1)
    - "Borrow" is a single step. An activity usually delivers something of value to whoever starts it, from the first request to the last result; one exchange is more often a step of a larger activity. [line 16]
  
  Not sound: 2 problems to fix.
  [1]

A scenario runs an activity against an example set of the data model
(data model increment 4). An operation says on what condition it ends
in each way and what it does to the records, in a plain form; a step
may name what it is given.

  $ vivace check ../examples/systems/library.system | tail -1
  Made true with no meaning in the data model, so not checked: `{copy} is on the shelf` of `put {copy} back on the shelf`; `{member} has been reminded that {copy} is waiting` of `note that {member} has been reminded that {copy} is waiting`.
  $ vivace show ../examples/systems/library.system | sed -n '/^Scenarios/,$p'
  Scenarios
    Tom gets the copy Ana brings back: of Get a title that is out, from before Tom asks; ended done
    Tom lets it lapse: of Get a title that is out, from before Tom asks; ended stopped, to let it lapse
    Tom asks twice: of Get a title that is out, from a quiet week; ended stopped, already held
    A copy that is out cannot be lent: of lend {copy} to {member} at {street: text} in {town: text}, from before Tom asks; ended already out
    A copy on the shelf is lent: of lend {copy} to {member} at {street: text} in {town: text}, from before Tom asks; ended lent
    Ana brings back the copy Tom waits for: of Bring a copy back, from a quiet week; ended done
    Ana brings back a copy nobody waits for: of Bring a copy back, from before Tom asks; ended done
    Kit joins: of Join the library, from before Tom asks; ended done
  $ vivace show ../examples/systems/library.system "Tom gets the copy Ana brings back"
  Tom gets the copy Ana brings back (a scenario of "Get a title that is out", from "before Tom asks")
  
  What happened
      needed, and so: the copy is lent to the borrower
    member repeats until the title is found (run once)
    1. member asks catalogue: is a copy of the title in  (no body: nothing is run)
    2. member tells catalogue: place a hold for the member on the title  -> placed
         added the hold Middlemarch / M-9: title = Middlemarch, member = M-9, placed on = 2026-12-10; so: the member has a hold on the title
    3. borrower asks loans register: renew the loan of the copy  -> refused  (no body: nothing is run)
    4. borrower tells desk staff: I am returning the copy  (words: nothing is run)
    5. desk staff updates loans register: take the copy back from the borrower
         changed the loan B-104 / 2026-12-01: returned on = 2026-12-10; so: the copy is not lent to the borrower
    6. desk staff asks catalogue: is the copy's title held  -> it is held
         the hold: Middlemarch / M-9
    7. desk staff updates catalogue: set the copy aside for the hold's member
         changed the hold Middlemarch / M-9: set aside = B-104; so: the copy is set aside for the hold's member
    9. catalogue calls email service: tell the member a copy is waiting  (words: nothing is run)
    10. email service tells member: a copy of your title is waiting at the desk  (words: nothing is run)
    hold clock repeats until the copy is collected or seven days have passed (run once)
    11. hold clock tells catalogue: another morning has come  (no body: nothing is run)
    12. catalogue calls email service: remind the member that the copy is waiting  (words: nothing is run)
    13. email service tells member: your copy is still waiting  (words: nothing is run)
    14. email service tells catalogue: note that the member has been reminded that the copy is waiting  (no body: nothing is run)
    member chooses: to collect it
    15. member tells desk staff: I have come for my copy of the title  (words: nothing is run)
    16. desk staff sets in loans register: lend the copy to the member at the street in the town  -> lent
         added the loan B-104 / 2026-12-10: copy = B-104, member = M-9, lent on = 2026-12-10, due = 2026-12-31, sent to = (street = 4 Mill Lane, town = Ely); so: the copy is lent to the member
    17. desk staff updates catalogue: close the hold of the member on the title
         removed the hold Middlemarch / M-9; so: the member has no hold on the title
      achieved, and so: the copy is lent to the member
  
  Ended: done
  
  Afterwards
    ends: done
    still out: B-104 / 2026-12-10
    loans where member = {member}: B-104 / 2026-12-10
    count(holds): 0
    the copy is lent to the member: yes
    the copy is lent to the borrower or the member has a hold on the title: no
  $ vivace show ../examples/systems/library.system "Tom asks twice"
  Tom asks twice (a scenario of "Get a title that is out", from "a quiet week")
  
  What happened
      needed, and so: the copy is lent to the borrower
    member repeats until the title is found (run once)
    1. member asks catalogue: is a copy of the title in  (no body: nothing is run)
    2. member tells catalogue: place a hold for the member on the title  -> already held
  
  Ended: stopped, already held
  
  Afterwards
    ends: stopped, already held
    count(holds where member = {member}): 1
  $ awk '/^operations:/{s=1;next} /^[^ #]/{s=0} !s' ../examples/systems/library.data > library.data
  $ cat >> library.data <<END
  > operations:
  >   lend {copy} to {member}
  >     gives: a loan
  >     ends: lent, already out
  >     already out when: exists(loans where copy = {copy} and returned on is missing)
  >     does:
  >       add loan: copy = {copy}, member = {member}, lent on = today, due = today + 21 days, sent to = {member}.address
  >     makes true: {copy} is lent to {member}
  >   extend {loan} by a week
  >     does:
  >       change {loan}: due = {loan}.due + 7 days
  >   who has {copy}
  >     gives: a member, if any
  > END
  $ cat > lend.system <<END
  > system Desk
  > domain: library
  > data: Library records
  > about: A desk that lends.
  > 
  > users:
  >   member: borrows
  > 
  > components:
  >   register: knows the loans
  >     keeps: loans, members
  >     can:
  >       lend {copy} to {member}
  >       extend {loan} by a week
  >       who has {copy}
  > 
  > activity Borrow
  >   started by: member
  >   goal: the member has the copy for four weeks
  >   concerns: a copy, the member
  >   achieves: the copy is lent to the member
  >   member asks register: lend the copy to the member
  >     gives: the loan
  >     ends: lent, already out
  >     when already out:
  >       stops
  >   member asks register: extend the loan by a week
  > 
  > scenario Tom borrows Walden
  >   of: Borrow
  >   from: a quiet week
  >   today: 2026-12-10
  >   the copy: B-220
  >   the member: M-9
  >   expect:
  >     ends: done
  >     loans where member = {member}: B-220 / 2026-12-10
  >     loans where due = 2027-01-07 and member.address.town = Ely: B-220 / 2026-12-10
  >     {loan}.sent to.street: 4 Mill Lane
  > 
  > scenario Tom wants what Ana has
  >   of: Borrow
  >   from: a quiet week
  >   today: 2026-12-10
  >   the copy: B-104
  >   the member: M-9
  >   expect:
  >     ends: stopped, already out
  >     count(loans): 1
  > END
  $ vivace check lend.system
  Desk (a system): 1 user, 1 component, 0 external systems, 1 activity
  
  Still open (1)
    - No component stores the titles, copies, notices, holds of Library records yet (`keeps: titles, copies, notices, holds` beneath a component).
  
  Sound so far: 1 thing is still open.
  Scenarios: 2 run, 2 as expected.
  $ vivace show lend.system "Tom borrows Walden"
  Tom borrows Walden (a scenario of "Borrow", from "a quiet week")
  
  What happened
    1. member asks register: lend the copy to the member  -> lent
         added the loan B-220 / 2026-12-10: copy = B-220, member = M-9, lent on = 2026-12-10, due = 2026-12-31, sent to = (street = 4 Mill Lane, town = Ely); so: the copy is lent to the member; the loan: B-220 / 2026-12-10
    2. member asks register: extend the loan by a week
         changed the loan B-220 / 2026-12-10: due = 2027-01-07
      achieved, and so: the copy is lent to the member
  
  Ended: done
  
  Afterwards
    ends: done
    loans where member = {member}: B-220 / 2026-12-10
    loans where due = 2027-01-07 and member.address.town = Ely: B-220 / 2026-12-10
    {loan}.sent to.street: 4 Mill Lane
  $ vivace show lend.system Borrow | sed -n '/^Steps/,$p'
  Steps, in order
    1. member asks register: lend the copy to the member  [operation]
       carries: the copy is lent to the member
       gives: the loan
       ends: lent, already out
       when already out:
         stops
    2. member asks register: extend the loan by a week  [operation]
  
  Where it can finish
    - at its last step
    - stopped when step 1 ends "already out"

What cannot be so, in a body, a step's answer or a scenario.

  $ awk '/^operations:/{s=1;next} /^[^ #]/{s=0} !s' ../examples/systems/library.data > library.data
  $ cat >> library.data <<END
  > operations:
  >   lend {copy} to {member}
  >     gives: a loan
  >     ends: lent, already out
  >     lost when: count(loans where copy = {copy}) > 0
  >     already out when: {copy} is out
  >     does:
  >       add loan: copy = {copy}, member = {member}, lent on = today, colour = blue
  >       add hold: title = {copy}.title, member = {member}, placed on = today
  >       tidy up
  >   scrap {copy}
  >     does:
  >       add loan: copy = {copy}, member = M-9, lent on = today, due = yesterday
  >   who has {copy}
  >     gives: a member, if any
  > END
  $ cat > bad.system <<END
  > system Desk
  > domain: library
  > data: Library records
  > about: A desk that lends.
  > 
  > users:
  >   member: borrows
  > 
  > components:
  >   register: knows the loans
  >     keeps: loans
  >     can:
  >       lend {copy} to {member}
  >       scrap {copy}
  >       who has {copy}
  > 
  > activity Borrow
  >   started by: member
  >   goal: the member has the copy
  >   concerns: a copy, the member, a loan
  >   member asks register: lend the copy to the member
  >     gives: the loan
  >   member asks register: who has the copy
  >     gives: the holders
  >   member tells register: scrap the copy
  >     gives: the scrap
  > 
  > activity Scrap
  >   started by: member
  >   goal: the copy is gone
  >   concerns: a copy
  >   member chooses:
  >     now:
  >       member tells register: scrap the copy
  >     later:
  >       stops
  > 
  > scenario No such copy
  >   of: Borrow
  >   from: a quiet week
  >   the copy: B-999
  >   the member: M-9
  >   the shelf: 3
  >   colour: blue
  > 
  > scenario Nothing chosen
  >   of: Scrap
  >   from: a quiet week
  >   the copy: B-220
  > 
  > scenario Refused
  >   of: Scrap
  >   from: a quiet week
  >   today: 2026-12-10
  >   the copy: B-220
  >   member chooses: now
  >   expect:
  >     ends: done
  > 
  > scenario Nowhere
  >   of: Borow
  >   from: a quiet weak
  > END
  $ vivace check bad.system
  Desk (a system): 1 user, 1 component, 0 external systems, 2 activities
  
  Problems (19)
    - "a loan" is not `a` or `an` and then a kind of the domain (member, title, copy), with a word before the kind if two are meant: `an old stay`. [line 20]
    - `who has {copy}` gives a member, if any: there may be none, so a step cannot rely on one. Say under the operation with which ending it gives one (`gives: a member when WAY`); the step may then name it, and use it inside its `when WAY:` block. [line 24]
    - `scrap {copy}` gives nothing back. Say what under the operation: `gives: TYPE`. [line 26]
    - There is no copy "B-999" in "a quiet week". There are: B-104, B-105, B-220. [line 41]
    - "the shelf" is not something "Borrow" concerns at its start (it concerns the copy, the member), nor a plain value one of its steps gives an operation. [line 43]
    - I can't read "colour: blue" in a scenario. Its lines are `of: ACTIVITY` or `of operation: SENTENCE`, `from: EXAMPLE SET`, `today: DATE`, `the THING: KEY` for each thing the activity concerns, `the NAME: VALUE` for a plain value a step gives, `WHO chooses: WAY`, `STEP'S WORDS ends: WAY` for a step with nothing to run, and `expect:`. [line 44]
    - member chooses at line 32, and the scenario does not say which way: add `member chooses: WAY` (now, later). [line 46]
    - `from: a quiet weak` names no example set of Library records. Did you mean "a quiet week"? [line 60]
    - `of: Borow` names no activity of this system. Did you mean "Borrow"? [line 60]
    - `lost when:` names an ending that `lend {copy} to {member}` does not have (lent, already out). [line 200 of the data model]
    - "{copy} is out" is not a condition of the plain form, and the data model gives no fact written so a meaning. If it is a fact of the domain, say what it means under `facts:` in the data model; then it can stand here by its words. [line 201 of the data model]
    - A loan has no field "colour". Its fields: copy, member, lent on, due, returned on, sent to. [line 203 of the data model]
    - `add loan` does not set "due", which is never missing. [line 203 of the data model]
    - `add loan` does not set "sent to", which is never missing. [line 203 of the data model]
    - `lend {copy} to {member}` adds holds, and "register" does not store them (`keeps: holds` beneath it). [line 204 of the data model]
    - `lend {copy} to {member}` reads copies, and "register" does not store them. A component works on what it stores: have it store them (`keeps: copies`), or have the activity ask whoever does and pass on what is needed. [line 204 of the data model]
    - "tidy up" is not a line of a body. A body has `add RECORD: FIELD = VALUE, ...`, `add RECORD to {RECORD}.FIELD: ...`, `change {RECORD}: FIELD = VALUE`, `change RECORD KEY: ...`, `change every RECORDS where CONDITION: ...`, `remove {RECORD}`, `remove RECORD KEY`, `remove every RECORDS where CONDITION` and `give VALUE`. [line 205 of the data model]
    - "due" is a date, written YYYY-MM-DD, and "yesterday" is not one. [line 208 of the data model]
    - `add loan` does not set "sent to", which is never missing. [line 208 of the data model]
  
  Still open (1)
    - No component stores the titles, copies, members, notices, holds of Library records yet (`keeps: titles, copies, members, notices, holds` beneath a component).
  
  Suggestions (2)
    - `lend {copy} to {member}` can also end "already out", and this step does not say what happens then. Add `ends:` and a `when` block for each. [line 21]
    - "Scrap" is a single step. An activity usually delivers something of value to whoever starts it, from the first request to the last result; one exchange is more often a step of a larger activity. [line 34]
  
  Not sound: 19 problems to fix.
  Scenarios: 4, not run while a condition or a body has a problem.
  [1]

One language for conditions and values (D47). What is wrong in a body
is found with nothing run: a field that is not there, a value of the
wrong type for its field, `empty` said of one value and `missing` of a
list, a record of the wrong type, a field never set.

  $ mkdir shop && cp "../examples/systems/bicycle repair.domain" ../examples/systems/repairs.data shop/
  $ awk '/^operations:/{s=1;next} /^[^ #]/{s=0} !s' ../examples/systems/repairs.data > shop/repairs.data
  $ cat >> shop/repairs.data <<END
  > operations:
  >   book {bicycle} in
  >     gives: a repair job
  >     ends: booked, here already, odd
  >     here already when: exists(repair jobs where bike = {bicycle})
  >     odd when: {bicycle}.owner.phones is empty
  >     does:
  >       add repair job: job number = count(repair jobs) + 1, bicycle = {bicycle}, booked in = tomorrow, status = new
  >   start {repair job}
  >     ends: started, not waiting, bare, late
  >     not waiting when: {repair job}.status is empty
  >     bare when: {repair job}.work done is missing
  >     late when: {repair job}.booked in > 7
  >     does:
  >       change {repair job}: status = in progress, booked in = today, bicycle = {repair job}
  >       change {part}: price = 3
  >       add part to {repair job}.work done: name = Chain
  >       add piece of work to {repair job}.work done: description = Oiled
  >       give {repair job}.bicycle.owner.name + 1
  >   count the jobs of {bicycle}
  >     ends: some, none
  >     none when: count(repair jobs where bicycle = {bicycle})
  >     does:
  >       remove every repair jobs where status = done and finished < today - 30 days
  > END
  $ cat > shop/faults.system <<END
  > system Shop
  > domain: bicycle repair
  > data: Shop records
  > about: A shop with faults in its bodies.
  > 
  > users:
  >   mechanic: works
  > 
  > components:
  >   job sheet: keeps the repair jobs
  >     keeps: repair jobs
  >     can:
  >       book {bicycle} in
  >       start {repair job}
  >       count the jobs of {bicycle}
  > END
  $ vivace check shop/faults.system | sed -n '/^Problems/,/^$/p'
  Problems (21)
    - A repair job has no field "bike". Its fields: job number, bicycle, booked in, finished, status, work done. [line 206 of the data model]
    - A customer has no field "phones". Did you mean "phone"? Its fields: name, phone, email. [line 207 of the data model]
    - `book {bicycle} in` reads bicycles, and "job sheet" does not store them. A component works on what it stores: have it store them (`keeps: bicycles`), or have the activity ask whoever does and pass on what is needed. [line 207 of the data model]
    - `book {bicycle} in` reads customers, and "job sheet" does not store them. A component works on what it stores: have it store them (`keeps: customers`), or have the activity ask whoever does and pass on what is needed. [line 207 of the data model]
    - "booked in" is a date, written YYYY-MM-DD, and "tomorrow" is not one. [line 209 of the data model]
    - "job number" of a repair job is text, and "count(repair jobs) + 1" is a number. [line 209 of the data model]
    - "status" is one of waiting, in progress, done, collected, not "new". [line 209 of the data model]
    - "{repair job}.status" is one of waiting, in progress, done, collected: one value, which is missing or not, never empty. Write `{repair job}.status is missing`. [line 212 of the data model]
    - "{repair job}.work done" is a list; each a piece of work, held inside, which is never missing: with nothing in it, it is empty. Write `{repair job}.work done is empty`. [line 213 of the data model]
    - "{repair job}.booked in" is a date, written YYYY-MM-DD, and "7" is not one. [line 214 of the data model]
    - "bicycle" of a repair job is a bicycle, and "{repair job}" is a repair job. [line 216 of the data model]
    - "booked in" of a repair job is immutable: it is never changed once written. [line 216 of the data model]
    - {part} is not a slot here. The slots: {repair job}. [line 217 of the data model]
    - "{repair job}.work done" is a list; each a piece of work, held inside, not a list of parts, so a part cannot be added to it. [line 218 of the data model]
    - `add part` does not set "part number", which is never missing. [line 218 of the data model]
    - `add part` does not set "price", which is never missing. [line 218 of the data model]
    - `add piece of work` does not set "minutes", which is never missing. [line 219 of the data model]
    - "{repair job}.bicycle.owner.name" is not a number. `+` and `-` join two numbers, or move a date by days (`today + 21 days`). [line 220 of the data model]
    - `start {repair job}` reads bicycles, and "job sheet" does not store them. A component works on what it stores: have it store them (`keeps: bicycles`), or have the activity ask whoever does and pass on what is needed. [line 220 of the data model]
    - `start {repair job}` reads customers, and "job sheet" does not store them. A component works on what it stores: have it store them (`keeps: customers`), or have the activity ask whoever does and pass on what is needed. [line 220 of the data model]
    - "count(repair jobs where bicycle = {bicycle})" is not a condition. A condition compares two values (`=`, `!=`, `<`, `<=`, `>`, `>=`), or is `... is empty`, `... is missing`, `... includes ...` or `exists(...)`, as `exists(loans where copy = {copy})`. [line 223 of the data model]
  

The same language in a scenario, with plain values in slots, a record
numbered by the model, and a list held inside a record added to.

  $ vivace check ../examples/systems/repairs.system | tail -2
  Endings no scenario reached: "already in the workshop" of `book a job for {bicycle}`; "already started" of `start {repair job}`; "nothing done" of `finish {repair job}`.
  Made true with no meaning in the data model, so not checked: `{repair job} is for {bicycle}` of `book a job for {bicycle}`; `{repair job} is finished` of `finish {repair job}`.
  $ vivace show ../examples/systems/repairs.system "Kit brings a first bicycle in"
  Kit brings a first bicycle in (a scenario of "Bring a first bicycle in", from "a week in March")
  
  What happened
    1. customer tells counter staff: my bicycle needs repairing  (words: nothing is run)
    2. counter staff asks customer book: is the phone known  -> not known
    4. counter staff sets in customer book: register the name with the phone
         added the customer 555 0199: name = Kit Wu, phone = 555 0199, email = missing; the customer: 555 0199
    5. counter staff sets in customer book: enter the customer's bicycle the frame number, make the make, kind the kind
         added the bicycle KW70001: frame number = KW70001, owner = 555 0199, make = Brompton, kind = city; so: the bicycle belongs to the customer; the bicycle: KW70001
    6. counter staff sets in job sheet: book a job for the bicycle  -> booked
         added the repair job J-6: bicycle = KW70001, booked in = 2026-03-09, status = waiting; the repair job: J-6
    7. counter staff tells mechanic: the repair job is ready to start  (words: nothing is run)
    8. mechanic updates job sheet: start the repair job  -> started
         changed the repair job J-6: status = in progress
    9. mechanic updates job sheet: log 30 minutes of the work on the repair job
         added a piece of work to "work done" of the repair job J-6: description = Fit a new chain, minutes = 30
    10. mechanic updates job sheet: finish the repair job  -> finished
         changed the repair job J-6: status = done, finished = 2026-03-09
    11. mechanic tells counter staff: the job is finished  (words: nothing is run)
  
  Ended: done
  
  Afterwards
    ends: done
    customers where name = "Kit Wu": 555 0199
    {repair job}.job number: J-6
    {repair job}.status: done
    {repair job}.bicycle: KW70001
    {bicycle}.owner.name: Kit Wu
    count(repair jobs where finished = today): 1
    not yet finished: J-2, J-4
    {repair job}.work done.description: Fit a new chain
    sum({repair job}.work done.minutes): 30
    count({repair job}.work done where minutes >= 30): 1
  $ vivace show ../examples/systems/repairs.system "customer book" | sed -n '/^Can/,/^$/p'
  Can
    - is {phone: text} known
        ends: not known, known
        reads: customers
        used: by counter staff in Bring a first bicycle in, step 2
    - register {name: text} with {phone: text} [and email {email: text}]
        gives: a customer
        adds: a customer
        used: by counter staff in Bring a first bicycle in, step 4
    - enter {customer}'s bicycle {frame number: text}, make {make: text}, kind {kind: text}
        gives: a bicycle
        makes true: {bicycle} belongs to {customer}
        adds: a bicycle
        used: by counter staff in Bring a first bicycle in, step 5
  
  $ sed 's/^  the work: .*$//; s/log 30 minutes/log some minutes/' ../examples/systems/repairs.system > ../examples/systems/unsaid.system
  $ vivace check ../examples/systems/unsaid.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - In the scenario "Kit brings a first bicycle in", step 9: {minutes} of `log {minutes: number} minutes of {work: text} on {repair job}` takes a number, and "some" is not one. Write the value in the step, or name it (`the minutes`) and give it in the scenario (`the minutes: VALUE`). [line 54]
  
  $ sed 's/^  the phone: 555 0199$/  the phone: 555 0199\n  the minutes: many/; s/log 30 minutes/log the minutes minutes/' ../examples/systems/repairs.system > ../examples/systems/unsaid.system
  $ vivace check ../examples/systems/unsaid.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - "the minutes" is a number, and "many" is not one. [line 70]
  
  $ rm ../examples/systems/unsaid.system
  $ vivace show ../examples/systems/repairs.data "repair job" | grep "numbered"
    job number: text; numbered from J-1: given when a record is added without it

What the fifth system trial wrote is kept, and passes. After it: of
two sentences a step's words fit, the one with more words of its own
is taken, whatever order they were written in; a plain value may be
`missing`; a list held inside can be counted and is shown; nothing is
run while a condition or a body has a problem.

  $ mkdir five && cp ../usability/system-5/written/* five/
  $ vivace check five/clinic.system | tail -2
  Scenarios: 2 run, 2 as expected.
  What the scenarios leave untested is said once nothing is a problem and each is as expected.
  $ (sed -n '1,14p' five/clinic.system; sed -n '16p' five/clinic.system; sed -n '15p' five/clinic.system; sed -n '17,$p' five/clinic.system) > five/swapped.system
  $ grep -n "^      register" five/swapped.system
  15:      register {name: text} born {born: date}
  16:      register {name: text} born {born: date} with phone {phone: text}
  $ vivace check five/swapped.system | tail -1
  What the scenarios leave untested is said once nothing is a problem and each is as expected.
  $ sed 's/^  the phone: 555 0177$/  the phone: missing/; s/^    {patient}.phone: 555 0177$/    {patient}.phone is missing: yes\n    count({appointment}.notes): 1\n    {appointment}.notes: none/' five/clinic.system > five/nophone.system
  $ vivace check five/nophone.system | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - `register {name: text} born {born: date} with phone {phone: text}` and `register {name: text} born {born: date}` are two things "patient list" can do, and a step that is one can be read as the other: a slot of the shorter takes the rest of the longer. Reword one so that its own words differ; or make them one sentence, with the words only one has in square brackets. [line 16]
    - In the scenario "Sam Reyes becomes a patient and is seen", "{appointment}.notes" was expected to be none, and it is: "(written on = 2026-05-12; words = Sore throat, rest and fluids)". [line 70]
  
  $ sed -i 's/{appointment}.notes is empty/{appointment}.notes includes "a cough" or {appointment}.day = soon/' five/clinic.data
  $ vivace check five/clinic.system | sed -n '/^Problems/,$p'
  Problems (3)
    - `register {name: text} born {born: date} with phone {phone: text}` and `register {name: text} born {born: date}` are two things "patient list" can do, and a step that is one can be read as the other: a slot of the shorter takes the rest of the longer. Reword one so that its own words differ; or make them one sentence, with the words only one has in square brackets. [line 16]
    - "{appointment}.day" is a date, written YYYY-MM-DD, and "soon" is not one. [line 62 of the data model]
    - "{appointment}.notes" holds notes inside, with nothing to identify them, so `includes` can find none. What can be asked of it: `is empty`, `count(...)`. [line 62 of the data model]
  
  Still open (1)
    - The component "staff list" takes part in no activity. [line 17]
  
  Not sound: 3 problems to fix.
  Scenarios: 2, not run while a condition or a body has a problem.
  $ vivace show five/clinic.system "Sam Reyes becomes a patient and is seen"
  Sam Reyes becomes a patient and is seen (a scenario of "See a clinician", from "an ordinary Monday")
  
  Ended: not run: a condition or a body has a problem

More than one reading (D48). A value in quotes is never taken for the
sentence's own words; a record cannot stand where a plain value is
taken; two records, or two files, cannot share a name.

  $ awk '/^operations:/{s=1;next} /^[^ #]/{s=0} !s' ../examples/systems/library.data > library.data
  $ cat >> library.data <<END
  > operations:
  >   note {words: text} for {reason: text}
  >   tag {copy} as {member: text}
  >   lend {copy} to {member}
  >   lend {copy} to {member} to read
  > END
  $ cat > two.system <<END
  > system Desk
  > domain: library
  > data: Library records
  > about: A desk.
  > 
  > users:
  >   member: borrows
  > 
  > components:
  >   register: knows the loans
  >     keeps: loans
  >     can:
  >       note {words: text} for {reason: text}
  >       tag {copy} as {member: text}
  >       lend {copy} to {member}
  >       lend {copy} to {member} to read
  > 
  > activity Borrow
  >   started by: member
  >   goal: the member has the copy
  >   concerns: a copy, the member
  >   member asks register: note "one for all" for "all for one"
  >   member asks register: tag the copy as the member
  >   member asks register: lend the copy to the member to read
  > END
  $ vivace check two.system | sed -n '/^Problems/,/^$/p;/^Suggestions/,/^$/p'
  Problems (2)
    - `lend {copy} to {member}` and `lend {copy} to {member} to read` are two things "register" can do, and a step that is one can be read as the other: a slot of the shorter takes the rest of the longer. Reword one so that its own words differ; or make them one sentence, with the words only one has in square brackets. [line 16]
    - `tag {copy} as {member: text}` takes text for {member}, a plain value, where this step gives it "the member", which is a member. Name the value otherwise, or write it in the step. [line 23]
  
  $ mkdir twice && cp ../examples/systems/library.domain twice/ && cp ../examples/systems/library.data twice/a.data && cp ../examples/systems/library.data twice/b.data && cp two.system twice/
  $ vivace check twice/two.system
  The system could not be read (1 error).
  
    line 3: 2 files beside this system call themselves the data model "Library records": a.data, b.data. A name is one model's; rename one.
  [2]

Nothing is chosen between two readings (D49). A sentence with two slots
of one name; words one word away from a fact; a value that is also a
word of the language. Words in quotes are only words, and `this.FIELD`
is the field of the record at hand.

  $ mkdir desk && cd desk
  $ cat > workshop.domain <<END
  > domain: workshop
  > about: jobs done in a workshop
  > 
  > kinds: job
  > 
  > facts:
  >   {job} is closed
  >     about: The work is done.
  >     not so: {job} is not closed
  > END
  $ cat > jobs.data <<END
  > data Jobs
  > domain: workshop
  > about: Jobs in a workshop.
  > 
  > a job has:
  >   record of: job
  >   number: text
  >   state: one of open, done, not done, today
  >   note: text
  >   raised: date
  >   identified by: number
  > 
  > END
  $ cat >> jobs.data <<END
  > operations:
  >   close {job}
  >     does:
  >       change {job}: state = done
  >   park {job}
  >     does:
  >       change {job}: state = not done
  >   mark {job} with {note: text}
  >     does:
  >       change {job}: note = note
  >   move {job} past {job}
  >     does:
  >       change every jobs where this.state = open: state = today
  > END
  $ cat > desk.system <<END
  > system Desk
  > domain: workshop
  > data: Jobs
  > about: A desk.
  > 
  > users:
  >   clerk: keeps the book
  > 
  > components:
  >   board: shows the jobs
  >   ledger: holds the jobs
  >     keeps: jobs
  >     can:
  >       close {job}
  >       park {job}
  >       mark {job} with {note: text}
  >       move {job} past {job}
  > 
  > activity Close a job
  >   started by: clerk
  >   goal: the job is closed
  >   concerns: a job
  >   clerk asks ledger: close the job
  >   clerk asks ledger: park the job
  >   clerk asks ledger: mark the job with late
  >   clerk tells board: the job are closed
  >   clerk tells board: "the job are closed"
  > END
  $ vivace check desk.system | sed -n '/^Problems/,/^$/p'
  Problems (4)
    - `the job are closed` can be read two ways: as free words, or as the fact `{job} is closed` with a word wrong or words added. Neither is chosen. Write the fact as it is declared; or put the words in quotes to say they are only words. [line 26]
    - `move {job} past {job}` has two slots {job}: what it does could not say which it means. Two records of one type in one sentence are not in the notation yet. [line 23 of the data model]
    - "not done" can be read two ways here: it has a word of the language in it, and it is one of the values of "state". Nothing is chosen between them. For the value write "not done". [line 19 of the data model]
    - "today" can be read two ways here: it has a word of the language in it, and it is one of the values of "state". Nothing is chosen between them. For the value write "today". [line 25 of the data model]
  
  $ cd ..

A line that is said once is a problem when it stands twice, and so is
a fact beside its denial (D49). Neither is taken over the other.

  $ mkdir once && cd once && cp ../../examples/systems/lodging.domain ../../examples/systems/stays.data .
  $ S=../../examples/systems/stays.system
  $ sed 's/^about: /about: Something else.\nabout: /' $S > about.system
  $ vivace check about.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - `about:` is written twice here (also on line 3). It is said once: neither line is taken over the other. [line 4]
  
  $ sed 's/^  started by: traveller/  started by: traveller\n  started by: host/' $S > started.system
  $ vivace check started.system | grep "written twice"
    - `started by:` is written twice here (also on line 18). It is said once: neither line is taken over the other. [line 19]
  $ sed 's/^        ends: paid, declined, no answer/&\n        ends: paid, declined, no answer, late/' $S > ends.system
  $ vivace check ends.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - `ends:` is written twice here (also on line 32). It is said once: neither line is taken over the other. [line 33]
  
  $ sed 's/^  needs: the place is listed/&\n  needs: the place is not listed/' $S > needs.system
  $ vivace check needs.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - "Reserve a stay" has both `the place is listed` and `the place is not listed` under `needs:`. Both cannot hold: neither is taken over the other. Remove one. [line 17]
  
  $ sed 's/^  traveller tells site: the place I want/  traveller tells site: the place is listed, and its price/' $S > mixed.system
  $ vivace check mixed.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - `the place is listed` is a fact and `and its price` is not, on one line: the line can be read as facts with one wrong, or as free words. Neither is chosen. Give them a line each; or put the whole in quotes to say it is only words. [line 26]
  
  $ cd ..

What a fact means in the records (D48, 5). The data model says it
under `facts:`; where an operation says `makes true:` that fact, or
its denial, a scenario checks it after the body has run.

  $ vivace show ../examples/systems/library.system "Tom gets the copy Ana brings back" | grep "so:"
      needed, and so: the copy is lent to the borrower
         added the hold Middlemarch / M-9: title = Middlemarch, member = M-9, placed on = 2026-12-10; so: the member has a hold on the title
         changed the loan B-104 / 2026-12-01: returned on = 2026-12-10; so: the copy is not lent to the borrower
         changed the hold Middlemarch / M-9: set aside = B-104; so: the copy is set aside for the hold's member
         added the loan B-104 / 2026-12-10: copy = B-104, member = M-9, lent on = 2026-12-10, due = 2026-12-31, sent to = (street = 4 Mill Lane, town = Ely); so: the copy is lent to the member
         removed the hold Middlemarch / M-9; so: the member has no hold on the title
      achieved, and so: the copy is lent to the member
  $ vivace show ../examples/systems/repairs.system "Kit brings a first bicycle in" | grep "so:"
         added the bicycle KW70001: frame number = KW70001, owner = 555 0199, make = Brompton, kind = city; so: the bicycle belongs to the customer; the bicycle: KW70001

A body that does not make its fact true is a problem of the scenario,
and the run goes on.

  $ mkdir means && cd means && cp ../../examples/systems/library.* .
  $ sed -i 's/missing: returned on = today/missing: due = today/' library.data
  $ vivace check library.system | sed -n '/^Problems/,/^$/p' | grep "makes true"
    - In the scenario "Tom gets the copy Ana brings back", step 5: `take {copy} back from {member}` says it makes true `the copy is not lent to the borrower`, and after what it does that is not so in the records: `exists(loans where copy = {copy} and member = {member} and returned on is missing)` is so. [line 62]
    - In the scenario "Tom lets it lapse", step 5: `take {copy} back from {member}` says it makes true `the copy is not lent to the borrower`, and after what it does that is not so in the records: `exists(loans where copy = {copy} and member = {member} and returned on is missing)` is so. [line 62]
    - In the scenario "Ana brings back a copy nobody waits for", step 2: `take {copy} back from {member}` says it makes true `the copy is not lent to the borrower`, and after what it does that is not so in the records: `exists(loans where copy = {copy} and member = {member} and returned on is missing)` is so. [line 104]
    - In the scenario "Ana brings back the copy Tom waits for", step 2: `take {copy} back from {member}` says it makes true `the copy is not lent to the borrower`, and after what it does that is not so in the records: `exists(loans where copy = {copy} and member = {member} and returned on is missing)` is so. [line 104]

A meaning is a condition, of a fact the domain has, said once.

  $ cat >> library.data <<END
  > 
  > facts:
  >   {copy} is lent to {member}
  >     means: count(loans where copy = {copy})
  >   {copy} is on fire
  >     means: exists(loans where copy = {copy})
  >   {copy} is on the shelf
  >     means: exists(loans where copy = {shelf})
  >   {copy} is a copy of {title}
  > END
  $ vivace check library.data | sed -n '/^Problems/,/^$/p'
  Problems (7)
    - "{copy} is lent to {member}" is given a meaning twice (also on line 74). It is said once: neither is taken over the other. [line 247]
    - "count(loans where copy = {copy})" is not a condition, and a fact is so or not so. [line 248]
    - The meaning of "{copy} is lent to {member}" does not speak of {member}: it would be so, or not so, of every member alike. Say it with {member} in it. [line 248]
    - The library domain has no fact like "the copy is on fire". Closest: {copy} is a copy of {title}; {copy} is not a copy of {title}; {copy} is on the shelf. Run `vivace domain library` to see every fact it has. [line 249]
    - The meaning of "{copy} is on the shelf" does not speak of {copy}: it would be so, or not so, of every copy alike. Say it with {copy} in it. [line 252]
    - {shelf} is not a slot here. The slots: {copy}. [line 252]
    - "{copy} is a copy of {title}" is not said to mean anything. Beneath it write `means: CONDITION`. [line 253]
  
  $ cd ..

A scenario of one operation (D48, 4): the sentence as it stands under
`can:`, a record or a value for each slot, and the operation's own
ending.

  $ vivace show ../examples/systems/library.system "A copy that is out cannot be lent"
  A copy that is out cannot be lent (a scenario of "lend {copy} to {member} at {street: text} in {town: text}", from "before Tom asks")
  
  What happened
    1. the scenario asks loans register: lend the copy to the member at the street in the town  -> already out
  
  Ended: already out
  
  Afterwards
    ends: already out
    count(loans where copy = {copy}): 1
  $ vivace show ../examples/systems/library.system "A copy on the shelf is lent" | sed -n '/^What happened/,/^Ended/p'
  What happened
    1. the scenario asks loans register: lend the copy to the member at the street in the town  -> lent
         added the loan B-220 / 2026-12-10: copy = B-220, member = M-9, lent on = 2026-12-10, due = 2026-12-31, sent to = (street = 4 Mill Lane, town = Ely); so: the copy is lent to the member
  
  Ended: lent
  $ mkdir one && cd one && cp ../../examples/systems/library.* .
  $ cat >> library.system <<END
  > 
  > scenario Nobody can do this
  >   of operation: lend {copy}
  >   from: before Tom asks
  > 
  > scenario Both at once
  >   of: Borrow a copy
  >   of operation: lend {copy} to {member} at {street: text} in {town: text}
  >   from: before Tom asks
  > 
  > scenario The copy is not said
  >   of operation: lend {copy} to {member} at {street: text} in {town: text}
  >   from: before Tom asks
  >   today: 2026-12-10
  >   the member: M-9
  > END
  $ vivace check library.system | sed -n '/^Problems/,/^$/p;/^Scenarios/p'
  Problems (3)
    - `of operation: lend {copy}` names nothing a participant of this system can do. Write the sentence as it stands under `can:`, slots and all. [line 243]
    - A scenario runs an activity (`of:`) or one operation (`of operation:`), not both. [line 248]
    - In the scenario "The copy is not said", step 1: the scenario does not say which record "the copy" is. Add `the copy: KEY`. [line 252]
  
  Scenarios: 11 run, 8 as expected.
  $ cd ..

A field of each of a list, `where` over a list held inside, and a sum
(D48, 2).

  $ vivace show ../examples/systems/repairs.system "Kit brings a first bicycle in" | grep "work done"
         added a piece of work to "work done" of the repair job J-6: description = Fit a new chain, minutes = 30
    {repair job}.work done.description: Fit a new chain
    sum({repair job}.work done.minutes): 30
    count({repair job}.work done where minutes >= 30): 1
  $ mkdir lists && cd lists && cp ../../examples/systems/repairs.* "../../examples/systems/bicycle repair.domain" .
  $ sed -i 's/^    not yet finished: J-2, J-4/&\n    sum({repair job}.work done.description): 0\n    count({repair job}.status where minutes > 1): 0\n    count({repair job}.work done where hours > 1): 0/' repairs.system
  $ vivace check repairs.system | sed -n '/^Problems/,/^$/p'
  Problems (3)
    - `sum(...)` takes a list of numbers (`sum({job}.work done.minutes)`), and "{repair job}.work done.description" is not one. [line 83]
    - "{repair job}.status" is not a list of records, so `where` cannot choose among them. [line 84]
    - A piece of work has no field "hours". Its fields: description, minutes, parts used. [line 85]
  
  $ cd ..

An optional part of a sentence (D50): `[and email {email: text}]`. A
step is written with it or without; left out, its slot has no value.
A scenario of the operation leaves the slot's line out.

  $ grep -n "and email" ../examples/systems/repairs.system | sed -n 1p
  20:      register {name: text} with {phone: text} [and email {email: text}]
  $ vivace show ../examples/systems/repairs.system "Kit brings a first bicycle in" | grep "register"
    4. counter staff sets in customer book: register the name with the phone
  $ vivace show ../examples/systems/repairs.system "A customer with an email" | sed -n '/^What happened/,$p'
  What happened
    1. the scenario asks customer book: register the name with the phone and email the email
         added the customer 555 0142: name = Bo Li, phone = 555 0142, email = bo@example.org
  
  Ended: done
  
  Afterwards
    customers where name = "Bo Li": 555 0142
    count(customers where email = "bo@example.org"): 1
  $ vivace show ../examples/systems/repairs.system "A customer without one" | sed -n '/^Afterwards/,$p'
  Afterwards
    count(customers where email is missing and name = "Bo Li"): 1

A slot that may be left out cannot be written to a field that is never
missing; the part's words belong to it, so another sentence that is
this one with the part is refused; brackets are closed, and one part
to a sentence.

  $ mkdir part && cd part && cp ../../examples/systems/repairs.* "../../examples/systems/bicycle repair.domain" .
  $ sed -i 's/email = {email}/email = {email}, name = {email}/' repairs.data
  $ vivace check repairs.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - {email} may be left out of a step, and "name" of a customer is never missing: its type does not say `if any`. [line 70 of the data model]
  
  $ cp ../../examples/systems/repairs.* . && sed -i 's/^ *is {phone: text} known/      register {name: text} with {phone: text} and email {email: text}\n&/' repairs.system && sed -i 's/^  is {phone: text} known/  register {name: text} with {phone: text} and email {email: text}\n&/' repairs.data
  $ vivace check repairs.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - `register {name: text} with {phone: text} and email {email: text}` and `register {name: text} with {phone: text} [and email {email: text}]` are two things "customer book" can do, and a step that is one can be read as the other: a slot of the shorter takes the rest of the longer. Reword one so that its own words differ; or make them one sentence, with the words only one has in square brackets. [line 21]
  
  $ cp ../../examples/systems/repairs.* . && sed -i 's/ \[and email {email: text}\]$/ [and email {email: text}/' repairs.system repairs.data
  $ vivace check repairs.system 2>&1 | sed -n 1,4p
  The system could not be read (1 error).
  
    line 67 of the data model: An optional part of a sentence is written in square brackets, opened and closed: `[with phone {phone: text}]`.
  $ cp ../../examples/systems/repairs.* . && sed -i 's/ \[and email {email: text}\]$/ [and email {email: text}] [twice]/' repairs.system repairs.data
  $ vivace check repairs.system 2>&1 | sed -n '/^Problems/,/^$/p' | cut -c1-120
  Problems (7)
    - "register the name with the phone" is not something "customer book" can do. It can: `is {phone: text} known`; `regis
    - `gives:` beneath a step names the answer of an operation, and this step names none: its receiver says nothing under 
    - "the customer" is not something this activity concerns. Name each thing in `concerns:`, as `a customer`, and then wr
    - A sentence has one optional part in square brackets for now. [line 67 of the data model]
    - "the name" is not something "Bring a first bicycle in" concerns at its start, nor a plain value one of its steps giv
    - "the name" is not something "Bring a first bicycle in" concerns at its start, nor a plain value one of its steps giv
    - In the scenario "A customer without one", step 1: the scenario does not say what "the email" is. Add `the email: VAL
  
  $ cd ..

The sixth trial's files, as the subject left them but for quotes
around a list's one value that has a comma in it (D51, 2): sound, every
scenario as expected, and every body run by some scenario.

  $ mkdir six && cd six && cp ../../usability/system-6/given/clinic.domain ../../usability/system-6/written/* .
  $ sed -i 's/notes.words: \(.*\)$/notes.words: "\1"/' clinic.system
  $ vivace check clinic.data | tail -1
  Sound: every type can be read, and every example fits its type. 5 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace check clinic.system | tail -2
  Scenarios: 7 run, 7 as expected.
  `when` blocks no scenario went into: `when clinician full:` of "See a clinician" (line 38); `when already has one:` of "See a clinician" (line 41); `when no note:` of "See a clinician" (line 50).
  $ cd ..

The seventh trial's files, as the subject left them: every scenario
as expected. The scenario the subject could not write then, where
what an activity needs is not so at the start (F58): the activity is
refused, nothing changes, and the scenario can expect that (D52, 1).

  $ mkdir seven && cd seven && cp "../../usability/system-7/given/bicycle repair.domain" ../../usability/system-7/written/* .
  $ vivace check repairs.data | tail -1
  Sound: every type can be read, and every example fits its type. 13 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace check repairs.system | tail -1
  `when` blocks no scenario went into: `when already in the workshop:` of "Bring a first bicycle in" (line 48); `when already started:` of "Bring a first bicycle in" (line 53); `when nothing done:` of "Bring a first bicycle in" (line 59); `when already finished:` of "Bring a first bicycle in" (line 61); `when not finished:` of "Collect a bicycle" (line 74); `when already collected:` of "Collect a bicycle" (line 77).
  $ vivace check collect-unfinished.system | grep "refused\|Scenarios"
    - In the scenario "Ana comes too early for her Gazelle", the activity was expected to end "stopped, not finished", and it ended: refused, since `the repair job is finished` is not so. [line 164]
  Scenarios: 12 run, 11 as expected.
  $ sed -i 's/    ends: stopped, not finished/    ends: refused/' collect-unfinished.system
  $ vivace check collect-unfinished.system | grep "refused\|Scenarios"
  Scenarios: 12 run, 12 as expected.
  $ vivace show collect-unfinished.system "Ana comes too early for her Gazelle"
  Ana comes too early for her Gazelle (a scenario of "Collect a bicycle", from "a week in March")
  
  What happened
      needed, and so: the bicycle belongs to the customer
      needed, and so: the repair job is for the bicycle
      needed, and NOT so: the repair job is finished  (so not started)
  
  Ended: refused, since `the repair job is finished` is not so
  
  Afterwards
    ends: refused, since `the repair job is finished` is not so
    {repair job}.status: waiting
  $ sed -i '/    ends: refused/d' collect-unfinished.system
  $ vivace check collect-unfinished.system | grep "refused\|Scenarios"
    - In the scenario "Ana comes too early for her Gazelle", "Collect a bicycle" was refused, since `the repair job is finished` is not so, so it did not start and nothing changed. If that is what the scenario is for, expect it: `ends: refused` beneath `expect:`, or `ends: refused, since FACT` to say which need. [line 156]
  Scenarios: 12 run, 11 as expected.
  $ vivace ask repairs.data "a week in March" "how many repair jobs where estimate > 10"
  "how many repair jobs where estimate > 10" is partly in words (as `is before`, `is more than`, `how many`) and partly in the plain form (as `=`, `<`, `.`, `count(...)`). A question is in one or the other. Read as the plain form: "how many repair jobs" names no records. Its records: customers, bicycles, parts, pieces of work, repair jobs.
  [2]
What an activity needs, said in the plain form of what it starts with
(D52, 2): here, that the phone is not yet known.

  $ sed -i 's/^  achieves: the bicycle belongs to the customer, the repair job is for the bicycle, the repair job is finished$/  needs: count(customers where phone = {phone}) = 0\n&/' repairs.system
  $ vivace show repairs.system "Kit brings a first bicycle in" | sed -n 3,5p
  What happened
      needed, and so: count(customers where phone = {phone}) = 0
    1. customer tells counter staff: my bicycle needs repairing  (words: nothing is run)
  $ vivace show repairs.system "Ana is known already" | sed -n 3,7p
  What happened
      needed, and NOT so: count(customers where phone = {phone}) = 0  (so not started)
  
  Ended: refused, since `count(customers where phone = {phone}) = 0` is not so
  
  $ vivace check repairs.system | grep "Ana is known\|Scenarios\|untested"
    - In the scenario "Ana is known already", the activity was expected to end "stopped, known", and it ended: refused, since `count(customers where phone = {phone}) = 0` is not so. [line 122]
  Scenarios: 11 run, 10 as expected.
  What the scenarios leave untested is said once nothing is a problem and each is as expected.

A fact about the record at hand, after `where` (D52, 3); a question
by its name inside another (D52, 4); and a condition written back
with its brackets (F59).

  $ vivace ask repairs.data "a week in March" "repair jobs where this is finished and status = done" | tail -1
  2 of 5 repair jobs
  $ vivace ask repairs.data "a week in March" "count(repair jobs where not this is finished)" | tail -1
  2, of 5 repair jobs
  $ vivace ask repairs.data "a week in March" "customers where exists(bicycles where this belongs to {this customer})" | tail -1
  3 of 4 customers
  $ vivace ask repairs.data "a week in March" "bicycles where this is finished"
  In "this is finished", `this` is a bicycle, the record at hand, and the fact `{repair job} is finished` does not speak of one there.
  [2]
  $ vivace ask repairs.data "a week in March" "how many repair jobs where this is finished"
  A repair job has no field "this". Its fields: job number, bicycle, booked in, finished, status, work done. A fact about the record at hand (`this is ...`) stands in the plain form: `RECORDS where this ...`, `count(RECORDS where this ...)`.
  [2]
  $ vivace ask repairs.data "a week in March" "count(not yet finished)" | tail -1
  2, of 5 repair jobs
  $ vivace ask repairs.data "a week in March" "not yet finished where bicycle.kind = cargo" | tail -1
  1 of 5 repair jobs
  $ vivace ask repairs.data "a week in March" "count(dear parts)"
  The question "dear parts" is a number (`how many`), not records, so nothing can be asked of it.
  [2]
  $ vivace ask repairs.data "a week in March" "count(repair jobs where (status = done or status = collected) and status = waiting)" | tail -1
  0, of 5 repair jobs
  $ sed -i 's/^questions:$/&\n  finished jobs: repair jobs where this is finished\n  finished and dear: count(finished jobs where bicycle.kind = cargo)/' repairs.data
  $ vivace check repairs.data | tail -1
  Sound: every type can be read, and every example fits its type. 13 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace show repairs.data | grep "finished jobs\|finished and dear\|no meaning\|in stock"
    finished jobs: repair jobs where this is finished  (read in the plain form)
    finished and dear: count(finished jobs where bicycle.kind = cargo)  (read in the plain form)
  Facts of the domain with no meaning here, so never checked on the records
    {part} is in stock
  $ vivace ask repairs.data "a week in March" "finished and dear" | tail -1
  0, of 5 repair jobs

A meaning that does not speak of what the fact speaks of (D52, 7).

  $ sed -i 's/^    means: {repair job}.status = collected$/    means: count(repair jobs where status = collected) > 0/' repairs.data
  $ vivace check repairs.data | grep "does not speak"
    - The meaning of "{repair job} is collected" does not speak of {repair job}: it would be so, or not so, of every repair job alike. Say it with {repair job} in it. [line 59]
  $ cd ..

The eighth trial's files, as the subject left them (F60), and three
of what did not work then: `or` under `achieves:` (read since D53),
a question used above where it is written, and a fact about the
record at hand said in words.

  $ mkdir eight && cd eight && cp ../../usability/system-8/given/library.domain ../../usability/system-8/written/* .
  $ vivace check library.data | tail -1
  Sound: every type can be read, and every example fits its type. 17 things expected of the examples hold. Not checked: whether the examples are true to the world.
  $ vivace check library.system | tail -3
  Scenarios: 12 run, 12 as expected.
  `when` blocks no scenario went into: `when renewed:` of "Get a title that is out" (line 63); `when it is not:` of "Get a title that is out" (line 70); `when already out:` of "Get a title that is out" (line 86).
  Made true with no meaning in the data model, so not checked: `{member} has been reminded that {copy} is waiting` of `note that {member} has been reminded that {copy} is waiting`.
  $ sed -i 's/^  achieves: the copy is not lent to the borrower$/  achieves: the copy is not lent to the borrower, the copy is set aside for the member or the copy is on the shelf/' library.system
  $ vivace check library.system | grep "achieves\|Scenarios\|untested"
  Scenarios: 12 run, 12 as expected.
  $ sed -i 's/^questions:$/&\n  worn early: copies on the shelf where condition = worn/' library.data
  $ vivace check library.data | grep "worn early"
    - In the question "worn early": "copies on the shelf" names no records. Its records: titles, copies, members, addresses, loans, notices, notice lines, holds. If "copies on the shelf" is meant as the question of that name, that question is written below this one: a question is used by name only beneath where it is written. [line 86]
  $ vivace ask library.data "a quiet week" "how many copies that are on the shelf"
  A question asks for records of one type: `titles`, `titles where CONDITION`, `how many titles`. "copies that are on the shelf" is not a record of this model. Its records: titles, copies, members, addresses, loans, notices, notice lines, holds. A fact about the record at hand (`this is ...`) stands in the plain form: `RECORDS where this ...`, `count(RECORDS where this ...)`.
  [2]
The proposals after the eighth trial (D53), on the same files. A part
of `needs:` or `achieves:` is a condition in which facts stand, so
`or` and `not` are read there (4); a scenario can say which need
refused it (5); a name in such a condition is checked with nothing
run (6).

  $ cp ../../usability/system-8/written/* .
  $ sed -i 's/^  achieves: the copy is not lent to the borrower$/  achieves: not the copy is lent to the borrower, the copy is set aside for the member or the copy is on the shelf/' library.system
  $ vivace show library.system "Ana brings back the copy Tom waits for" | grep "achieved"
      achieved, and so: not the copy is lent to the borrower
      achieved, and so: the copy is set aside for the member or the copy is on the shelf
  $ sed -i '212s/.*/    ends: refused, since the copy is lent to the borrower/' library.system
  $ vivace check library.system | grep "Scenarios"
  Scenarios: 12 run, 12 as expected.
  $ sed -i '212s/.*/    ends: refused, since the copy is a copy of the title/' library.system
  $ vivace check library.system | grep "refused, since\|Scenarios"
    - In the scenario "Tom waits for a copy nobody has out", the activity was expected to end "refused, since the copy is a copy of the title", and it ended: refused, since `the copy is lent to the borrower` is not so. [line 212]
  Scenarios: 12 run, 11 as expected.
  $ sed -i '212s/.*/    ends: refused/' library.system
  $ sed -i 's/^  needs: count(members where name = {name}) = 0/&, count(members where email = {email}) = 0/' library.system
  $ vivace check library.system | grep "Under\|Scenarios"
    - Under `needs:` of "Join the library", {email} is neither a thing the activity concerns nor a value one of its steps names (`the email`). [line 99]
  Scenarios: 12, not run while a condition or a body has a problem.
  $ sed -i 's/, count(members where email = {email}) = 0//' library.system

A record held inside, made in a body from the values given (1): the
address the subject could not write.

  $ sed -i 's/^  address: an address, if any/  address: an address/' library.data
  $ sed -i 's/enrol {name: text} with card {card number: text}/enrol {name: text} of {street: text} in {town: text} with card {card number: text}/; s/add member: card number = {card number}, name = {name}$/add member: card number = {card number}, name = {name}, address = (street = {street}, town = {town})/; s/enrol the name with card the card number/enrol the name of the street in the town with card the card number/; s/^    members where address is missing: M-12/    members where address.street = "3 High St": M-12/' library.system library.data
  $ sed -i 's/^  the card number: \(.*\)$/&\n  the street: 3 High St\n  the town: March/' library.system
  $ vivace check library.system | grep "Problems\|Scenarios"
  Scenarios: 12 run, 12 as expected.
  $ vivace show library.system "Kit joins" | grep "added"
         added the member M-12: card number = M-12, name = Kit Wu, address = (street = 3 High St, town = March)
  $ sed -i 's/address = (street = {street}, town = {town})/address = (street = {street}, twn = {town})/' library.data
  $ vivace check library.system | grep "twn\|never missing"
    - An address has no field "twn". Did you mean "town"? Its fields: street, town. [line 154 of the data model]
    - `address = (...)` does not set "town", which is never missing. [line 154 of the data model]
  $ sed -i 's/address = (street = {street}, twn = {town})/address = {street}/' library.data
  $ vivace check library.system | grep "holds an address"
    - "address" of a member holds an address inside, and "{street}" is a single value. In a body, write its fields in brackets, as `address = (street = {street}, town = {town})`, or copy one whole from another record. [line 154 of the data model]
  $ sed -i 's/address = {street}/address = (street = {street}, town = {town})/' library.data

How a step with nothing to run ends, said by the scenario (2): the
`when renewed:` block the subject could not reach.

  $ cat >> library.system <<'EOF'
  > 
  > scenario Ana renews instead
  >   of: Get a title that is out
  >   from: before Tom asks
  >   today: 2026-12-10
  >   the title: Middlemarch
  >   the copy: B-104
  >   the member: M-9
  >   the borrower: M-7
  >   renew the loan of the copy ends: renewed
  >   expect:
  >     ends: goes to the renewal rule
  > EOF
  $ vivace check library.system | tail -3
  Scenarios: 13 run, 13 as expected.
  `when` blocks no scenario went into: `when it is not:` of "Get a title that is out" (line 70); `when already out:` of "Get a title that is out" (line 86).
  Made true with no meaning in the data model, so not checked: `{member} has been reminded that {copy} is waiting` of `note that {member} has been reminded that {copy} is waiting`.
  $ vivace show library.system "Ana renews instead" | grep "renew the loan"
    3. borrower asks loans register: renew the loan of the copy  -> renewed  (no body: nothing is run; the scenario says how it ends)
  $ sed -i 's/  renew the loan of the copy ends: renewed/  renew the loan of the copy ends: granted/' library.system
  $ vivace check library.system | grep "granted"
    - In the scenario "Ana renews instead", step 3 is said to end "granted", and its endings are: refused, renewed. [line 308]
  $ sed -i 's/  renew the loan of the copy ends: granted/  take the copy back from the borrower ends: taken back/' library.system
  $ vivace check library.system | grep "taken back"
    - In the scenario "Ana renews instead", step 5 is said to end "taken back", and its endings are: none said (`ends:` beneath it). [line 308]
  $ cd ..

A fact wherever a condition stands (D51, 1): by its words in
`expect:` and `WAY when:`, once the data model says what it means;
and what an activity needs and achieves is worked out on the records.

  $ vivace show ../examples/systems/library.system "Tom gets the copy Ana brings back" | grep "needed\|achieved\|is lent to the"
      needed, and so: the copy is lent to the borrower
         added the loan B-104 / 2026-12-10: copy = B-104, member = M-9, lent on = 2026-12-10, due = 2026-12-31, sent to = (street = 4 Mill Lane, town = Ely); so: the copy is lent to the member
      achieved, and so: the copy is lent to the member
    the copy is lent to the member: yes
    the copy is lent to the borrower or the member has a hold on the title: no
  $ mkdir facts && cd facts && cp ../../examples/systems/library.* .
  $ sed -i 's/^    count(holds): 0/&\n    the copy is on the shelf: no/' library.system
  $ sed -i '0,/^  needs: the copy is a copy of the title, the copy is lent to the borrower/s//  needs: the copy is a copy of the title, the copy is lent to the member/' library.system
  $ sed -i 's/already out when: exists(loans where copy = {copy} and returned on is missing)/already out when: {copy} is lent to {member} or exists(loans where copy = {copy} and returned on is missing)/' library.data
  $ vivace check library.system | sed -n '/^Problems/,/^$/p;/^Scenarios/p'
  Problems (3)
    - In the scenario "Tom gets the copy Ana brings back", the activity was expected to end "done", and it ended: refused, since `the copy is lent to the member` is not so. [line 145]
    - In the scenario "Tom lets it lapse", the activity was expected to end "stopped", and it ended: refused, since `the copy is lent to the member` is not so. [line 163]
    - In the scenario "Tom asks twice", the activity was expected to end "stopped, already held", and it ended: refused, since `the copy is lent to the member` is not so. [line 177]
  
  Scenarios: 8 run, 5 as expected.
  $ cd ..

A list answer is compared in order, and a value with a comma in it is
in quotes (D51, 2); records found and sets are compared without order.

  $ mkdir order && cd order && cp ../../examples/systems/repairs.* "../../examples/systems/bicycle repair.domain" .
  $ sed -i 's/^  mechanic updates job sheet: log 30 minutes of the work on the repair job/&\n  mechanic updates job sheet: log 5 minutes of "Oil, then test" on the repair job/' repairs.system
  $ sed -i 's/^    {repair job}.work done.description: Fit a new chain/    {repair job}.work done.description: Fit a new chain, "Oil, then test"\n    {repair job}.work done.minutes: 5, 30\n    not yet finished: J-4, J-2/' repairs.system
  $ vivace check repairs.system | sed -n '/^Problems/,/^$/p' | grep -v "sum("
  Problems (2)
    - In the scenario "Kit brings a first bicycle in", "{repair job}.work done.minutes" was expected to be 5, 30, and it is: 30, 5. [line 85]
  
  $ vivace show repairs.system "Kit brings a first bicycle in" | grep "work done"
         added a piece of work to "work done" of the repair job J-6: description = Fit a new chain, minutes = 30
         added a piece of work to "work done" of the repair job J-6: description = "Oil, then test", minutes = 5
    {repair job}.work done.description: Fit a new chain, "Oil, then test"
    {repair job}.work done.minutes: 30, 5  (expected: 5, 30)
    sum({repair job}.work done.minutes): 35  (expected: 30)
    count({repair job}.work done where minutes >= 30): 1
    - In the scenario "Kit brings a first bicycle in", "{repair job}.work done.minutes" was expected to be 5, 30, and it is: 30, 5. [line 85]
    - In the scenario "Kit brings a first bicycle in", "sum({repair job}.work done.minutes)" was expected to be 30, and it is: 35. [line 87]
  $ cd ..

An operation is defined in the data model, under `operations:`; a
component says which it offers by their sentences alone (D56). A
definition beneath `can:`, a sentence the data model does not define,
and one listed twice are problems. The data model's own check reads
each of its operations.

  $ mkdir where && cd where && cp ../../examples/systems/repairs.* "../../examples/systems/bicycle repair.domain" .
  $ sed -i 's/^      is {phone: text} known$/&\n        reads: customers\n      forget {customer}\n      is {phone: text} known/' repairs.system
  $ vivace check repairs.system | sed -n '/^Problems/,/^$/p'
  Problems (5)
    - An operation is defined in the data model, under `operations:`. Beneath `can:` only its sentence is written: move the lines under `is {phone: text} known` to the data model Shop records. [line 19]
    - `forget {customer}` is not an operation of the data model Shop records. It defines: `is {phone: text} known`; `register {name: text} with {phone: text} [and email {email: text}]`; `enter {customer}'s bicycle {frame number: text}, make {make: text}, kind {kind: text}`; `book a job for {bicycle}`; `start {repair job}`; `log {minutes: number} minutes of {work: text} on {repair job}`; `finish {repair job}`. [line 21]
    - "is {phone: text} known" is said twice of "customer book". [line 22]
    - "is the phone known" is not something "customer book" can do. It can: `register {name: text} with {phone: text} [and email {email: text}]`; `enter {customer}'s bicycle {frame number: text}, make {make: text}, kind {kind: text}`. Write the step in one of those sentences, or add this one under its `can:`. [line 38]
    - In the scenario "Ana is known already", step 4: `register {name: text} with {phone: text} [and email {email: text}]` was refused. There is already a customer whose phone is "555 0101". What a record is identified by must differ. [line 43]
  
  $ cp ../../examples/systems/repairs.system .
  $ sed -i 's/add customer: name = {name}/add customer: nme = {name}/' repairs.data
  $ vivace check repairs.data | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - A customer has no field "nme". Did you mean "name"? Its fields: name, phone, email. [line 70]
    - `add customer` does not set "name", which is never missing. [line 70]
  
  $ vivace check repairs.system 2>&1 | head -3
  Repair shop (a system): 3 users, 2 components, 0 external systems, 1 activity
  
  Problems (2)
  $ cd ..

What an external system can be asked is written beneath it: it is not
an operation of the system's data model.

  $ mkdir outside && cd outside && cp ../../usability/system-3/written/* .
  $ sed -n '/^external systems:/,/^$/p' shop.system
  external systems:
    text service: sends text messages to phones
      can:
        text {customer} that {repair job} is finished
          ends: sent, not delivered
  
  $ vivace check shop.system | sed -n 3p | cut -c1-40
  Sound, and nothing is open at this level
  $ cd ..

An activity uses what its operations give back (D57). An answer given
with one ending is named by the step and is a thing inside that
`when` block only; what it points to is reached with `'s`; a plain
value is used where a value stands.

  $ mkdir gives && cd gives && cp ../../examples/systems/library.* .
  $ vivace show library.system "Ana brings back the copy Tom waits for" | sed -n '/^  3\./,/^  5\./p'
    3. desk staff asks catalogue: is the copy's title held  -> it is held
         the hold: Middlemarch / M-9
    4. desk staff updates catalogue: set the copy aside for the hold's member
         changed the hold Middlemarch / M-9: set aside = B-104; so: the copy is set aside for the hold's member
    5. catalogue calls email service: tell the hold's member a copy is waiting  (words: nothing is run)
  $ sed -i '/^activity Bring a copy back/,/^activity Join/s/set the copy aside for the hold.s member/set the copy aside for the hold'"'"'s title/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (3)
    - `set {copy} aside for {member}` takes a member where this step gives it "the hold's title", which is a title. [line 108]
    - In the scenario "Ana brings back the copy Tom waits for", step 4: `set {copy} aside for {member}` says it makes true `the copy is set aside for the hold's title`, and after what it does that is not so in the records: `exists(holds where member = {member} and set aside = {copy})` is not so. [line 108]
    - In the scenario "Ana brings back the copy Tom waits for", "exists(holds where member = M-9 and set aside = {copy})" was expected to be yes, and it is: no. [line 213]
  
  $ sed -i 's/set the copy aside for the hold.s title/set the copy aside for the hold'"'"'s set aside/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - "set aside" of a hold may be missing, so "the hold's set aside" cannot be relied on to be there. [line 108]
    - In the scenario "Ana brings back the copy Tom waits for", step 4: "the hold's set aside" is missing. [line 108]
  
  $ sed -i 's/set the copy aside for the hold.s set aside/set the copy aside for the hold'"'"'s owner/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - A hold has no field "owner" that is another record. Its fields that are: title, member, set aside. [line 108]
    - In the scenario "Ana brings back the copy Tom waits for", step 4: A hold has no field "owner". Its fields: title, member, placed on, set aside. [line 108]
  
  $ cp ../../examples/systems/library.system .
  $ sed -i '/^activity Bring a copy back/,/^# A scenario/s/^      desk staff updates catalogue: put the copy back on the shelf$/&\n  desk staff updates catalogue: set the copy aside for the hold'"'"'s member/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - "the hold" is not a thing of this activity here, so "the hold's member" cannot be reached from it. [line 113]
    - In the scenario "Ana brings back a copy nobody waits for", step 8: the scenario does not say which record "the hold's member" is. Add `the hold's member: KEY`. [line 113]
  
  $ cp ../../examples/systems/library.system .
  $ sed -i 's/^    it is not when: not exists(holds where title = {title})$/    it is held when: exists(holds where title = {title})/; s/^    ends: it is held, it is not$/    ends: it is not, it is held/' library.data
  $ vivace check library.data | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - `is {title} held` gives its answer when it ends "it is held", and what an operation does is done only when it ends in the ordinary way, the first of `ends:` ("it is not"). Put "it is held" first, or give the answer with that ending. [line 101]
  
  $ cp ../../examples/systems/library.data .
  $ sed -i 's/^      give first(holds where title.*$/      change every holds where title = {title}: placed on = today/' library.data
  $ vivace check library.data | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - `is {title} held` gives a hold when it ends "it is held", and what it does gives none: under `does:` there is no `give` and no `add hold`. [line 101]
  
  $ cp ../../examples/systems/library.data .
  $ sed -i 's/, by placed on)/)/' library.data
  $ vivace check library.data | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - I can't read "first(holds where title = {title})". `first(...)` says by which field: `first(holds where title = {title}, by placed on)`. [line 105]
  
  $ cd ..

A plain value an operation gives is named and used where a value
stands.

  $ mkdir plain && cd plain && cp ../../examples/systems/repairs.* "../../examples/systems/bicycle repair.domain" .
  $ sed -i 's/^  log {minutes: number} minutes of {work: text} on {repair job}$/  how long does {work: text} take\n    gives: a number\n    does:\n      give 30\n&/' repairs.data
  $ sed -i 's/^      log {minutes: number} minutes of {work: text} on {repair job}$/      how long does {work: text} take\n&/; s/^  mechanic updates job sheet: log 30 minutes of the work on the repair job$/  mechanic asks job sheet: how long does the work take\n    gives: the time\n  mechanic updates job sheet: log the time minutes of the work on the repair job/' repairs.system
  $ vivace check repairs.system | grep "Problems\|Scenarios"
  Scenarios: 4 run, 4 as expected.
  $ vivace show repairs.system "Kit brings a first bicycle in" | grep -A1 "how long"
    9. mechanic asks job sheet: how long does the work take
         the time: 30
  $ sed -i 's/log the time minutes of the work on the repair job/log 5 minutes of the work on the time/' repairs.system
  $ vivace check repairs.system | sed -n '/^Problems/,/^$/p' | sed -n 2p
    - `log {minutes: number} minutes of {work: text} on {repair job}` takes a repair job where this step gives it "the time", which is a number: a plain value an earlier step was given. [line 57]
  $ cd ..

A record that takes part (D59). A participant may be said to be each
a record of one type; a thing of that type then stands in a step as
itself. A component that is each a record keeps where those records
are, and what is asked of one is asked about that one.

  $ mkdir each && cd each && cp ../../examples/systems/library.* .
  $ vivace check library.system | grep "Problems\|Scenarios"
  Scenarios: 8 run, 8 as expected.
  $ vivace show library.system "Ana brings back the copy Tom waits for" | grep "tells the hold"
    6. email service tells the hold's member: a copy of your title is waiting at the desk  (words: nothing is run)
  $ vivace show library.system "Kit joins" | sed -n '/^  2\./,/^  4\./p'
    2. desk staff sets in membership: enrol the name of the street in the town with card the card number  -> enrolled
         added the member M-12: card number = M-12, name = Kit Wu, address = (street = 3 High St, town = March); the newcomer: M-12
    4. desk staff tells newcomer: here is your card  (words: nothing is run)
  $ sed -i 's/^  member (each a member): /  member: /' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - "the hold's member" is a member, and no participant of this system is each a member. Say so on a participant's line, as `NAME (each a member): ...`; or, where it is none of the users, components or external systems, name the record under `entities:`. [line 110]
  
  $ cp ../../examples/systems/library.system .
  $ sed -i 's/gives: the newcomer (a member)/gives: the stranger (a member)/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p' | sed -n 2p
    - `the stranger (a member)` says that a participant is the record given, and "the stranger" is not a participant of this system. For a new thing, write only its name: `gives: the stranger`. [line 123]
  $ sed -i 's/gives: the stranger (a member)/gives: the newcomer (a copy)/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p' | sed -n 2p
    - The operation gives a member, and the step says "the newcomer" is a copy. [line 123]
  $ cd ..
  $ mkdir jobs && cd jobs && cp ../desk/workshop.domain .
  $ cat > jobs.data <<END
  > data Jobs
  > domain: workshop
  > about: Jobs in a workshop.
  > 
  > a job has:
  >   record of: job
  >   number: text
  >   state: one of open, done
  >   after: a job, if any
  >   identified by: number
  > 
  > operations:
  >   close {job}
  >     does:
  >       change {job}: state = done
  >   how many are open
  >     gives: a number
  >     does:
  >       give count(jobs where state = open)
  > 
  > examples: a Monday
  >   jobs:
  >     | number | state |
  >     | J-1    | open  |
  >     | J-2    | open  |
  > END
  $ cat > desk.system <<END
  > system Desk
  > domain: workshop
  > data: Jobs
  > about: A clerk closes jobs.
  > 
  > users:
  >   clerk: closes jobs
  > 
  > components:
  >   job (each a job): one piece of work
  >     can:
  >       close {job}
  >       how many are open
  > 
  > activity Close a job
  >   started by: clerk
  >   goal: the job is done
  >   concerns: a job, an old job (a job)
  >   clerk asks the job: close the job
  >   clerk asks the job: close the old job
  >   clerk asks the old job: how many are open
  > 
  > scenario One is closed
  >   of: Close a job
  >   from: a Monday
  >   the job: J-1
  >   the old job: J-2
  >   expect:
  >     {job}.state: done
  > END
  $ vivace check desk.system 2>&1 | sed -n '/could not/,/^$/p;/^Problems/,/^$/p;/^Still open/,/^$/p'
  Problems (2)
    - This step is to "the job", and asks about "the old job": what is asked of one job is asked about that one. Write "the job" in {job}, or address the step to the other. [line 20]
    - `how many are open` has no slot {job}, so it is not asked of one job. Address the step to a component that offers it, or ask "the old job" something with {job} in it. [line 21]
  
  $ vivace show desk.system "One is closed" | sed -n '/^What happened/,/^Ended/p'
  What happened
    1. clerk asks the job: close the job
         changed the job J-1: state = done
    2. clerk asks the job: close the old job
         changed the job J-2: state = done
    3. clerk asks the old job: how many are open
  
  Ended: done
  $ cd ..

Several of one type are told apart by the names the activity gives
them: in `concerns:` with a word before the kind, or by a step's
`gives:`.

  $ mkdir two && cd two && cp ../../examples/systems/library.* .
  $ cat >> library.system <<END
  > 
  > activity Pass a copy on
  >   started by: member
  >   goal: one member hands a copy to another
  >   concerns: a copy, a first member, a second member
  >   the first member tells the second member: this one is worth reading
  >   the second member tells the first member: thank you
  >   the second member tells the second member: thank you
  > END
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - "the second member" tells itself. A step is between two participants; what one does alone is not a step. [line 248]
  
  $ vivace show library.system "Pass a copy on" | sed -n '/^Steps/,/^$/p'
  Steps, in order
    1. the first member tells the second member: this one is worth reading
    2. the second member tells the first member: thank you
    3. the second member tells the second member: thank you
  $ cd ..

An abstract type of participant (D60): a role is declared, a user, a
component or an external system says it belongs, and a step is
written with the role. One may belong to several; those of different
sorts may belong to one.

  $ mkdir roles && cd roles && cp ../../examples/systems/library.* .
  $ sed -i 's/^users:$/roles:\n  checker: decides whether a member may borrow\n  notifier: tells a member something\n\n&/; s/^  desk staff: lend books and take them back at the desk$/&\n    is: checker/' library.system
  $ sed -i 's/^external systems:$/&/; /^  email service:/a\    is: notifier, checker, courier' library.system
  $ cat >> library.system <<END
  > 
  > activity Ask to borrow
  >   started by: member
  >   goal: the member knows whether they may borrow
  >   member asks checker: may I borrow
  >   checker tells member: you may
  > END
  $ vivace check library.system | sed -n '1p;/^Problems/,/^$/p;/^Still open/,/^$/p'
  Library (a system): 4 users, 4 components, 1 external system, 2 roles, 4 activities
  Problems (1)
    - "email service" is said to be a courier, and no role has that name. Declare it under `roles:`, as `courier: ...`. [line 49]
  
  Still open (3)
    - No component stores the notices of Library records yet (`keeps: notices` beneath a component).
    - To be decided: the renewal rule: can a held title be renewed at all? the rule belongs to the domain. One place waits on it: line 66. [line 13]
    - The role "notifier" takes part in no activity. [line 17]
  
  $ vivace show library.system | sed -n '/^Roles/,/^$/p'
  Roles
    checker: decides whether a member may borrow
        those that are: desk staff, email service
    notifier: tells a member something
        those that are: email service
  
  $ vivace show library.system | grep -A3 "^  desk staff"
    desk staff: lend books and take them back at the desk
        is: checker
  
  Components
  --
    desk staff asks catalogue; tells newcomer; sets in loans register, membership; updates loans register, catalogue
    catalogue tells desk staff; calls email service
    loans register begins no step
    membership begins no step
  $ cd ..

A record type that takes part and is none of the users, components or
external systems is named under `entities:` (D61). The name is the
record's; it keeps the repository its records are in, and beneath
`can:` stand sentences of the data model's operations.

  $ mkdir entities && cd entities
  $ cat > workshop.domain <<END
  > domain: workshop
  > about: jobs done in a workshop
  > 
  > kinds: job
  > 
  > facts:
  >   {job} is closed
  >     about: The work is done.
  >     not so: {job} is not closed
  > END
  $ cat > jobs.data <<END
  > data Jobs
  > domain: workshop
  > about: Jobs in a workshop.
  > 
  > a job has:
  >   record of: job
  >   number: text
  >   state: one of open, done
  >   identified by: number
  > 
  > operations:
  >   close {job}
  >     ends: closed, closed already
  >     closed already when: {job}.state = done
  >     makes true: {job} is closed
  >     does:
  >       change {job}: state = done
  > 
  > facts:
  >   {job} is closed
  >     means: {job}.state = done
  > 
  > examples: one open
  >   jobs:
  >     | number | state |
  >     | J-1    | open  |
  >     | J-2    | done  |
  > END
  $ cat > desk.system <<END
  > system Desk
  > domain: workshop
  > data: Jobs
  > about: A desk.
  > 
  > users:
  >   clerk: keeps the book
  > 
  > entities:
  >   job: one piece of work
  >     can:
  >       close {job}
  > 
  > activity Close a job
  >   started by: clerk
  >   goal: the job is closed
  >   concerns: a job
  >   clerk asks the job: close the job
  >     when closed:
  >       the job tells clerk: the job is closed
  >     when closed already:
  >       the job tells clerk: "nothing to do"
  > 
  > scenario Clerk closes J-1
  >   of: Close a job
  >   from: one open
  >   the job: J-1
  >   expect:
  >     ends: done
  >     {job}.state: done
  > 
  > scenario Clerk closes J-2 again
  >   of: Close a job
  >   from: one open
  >   the job: J-2
  >   expect:
  >     {job}.state: done
  > END
  $ vivace check desk.system
  Desk (a system): 1 user, 0 components, 0 external systems, 1 entity, 1 activity
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Checked of each goal: that what it achieves is carried to where it is held. Not checked: anything said only in words.
  Scenarios: 2 run, 2 as expected.
  $ vivace show desk.system | sed -n '/^Entities/,/^Activities/p'
  Entities
    job: one piece of work
        keeps: jobs
        can: close {job}
  
  Who exchanges with whom
    clerk asks job
    job tells clerk
  
  Activities
  $ vivace show desk.system job
  job (an entity of Desk): one piece of work
  
  Keeps
    - jobs
  
  Can
    - close {job}
        ends: closed, closed already
        makes true: {job} is closed
        used: by clerk in Close a job, step 1
  
  Holds
    - a job is closed
  
  Is asked
    - by clerk: close the job  [Close a job, step 1]
  
  Tells
    - clerk: the job is closed  [Close a job, step 2]
    - clerk: "nothing to do"  [Close a job, step 3]
  $ vivace show desk.system "Clerk closes J-1" | sed -n '/^What happened/,/^$/p'
  What happened
    1. clerk asks the job: close the job  -> closed
         changed the job J-1: state = done; so: the job is closed
    2. the job tells clerk: the job is closed  (words: nothing is run)
  

What is refused: `(each ...)` there, a name that is no record, a
`keeps:` beneath, an operation defined in place, and a system that
names no data model.

  $ t () { sed "$1" desk.system > t.system; vivace check t.system | sed -n '/could not/,$p;/^Problems/,/^$/p'; }
  $ t 's/^  job: one piece of work/  job (each a job): one piece of work/'
  Problems (1)
    - Under `entities:` the name is the record's own, so `(each ...)` is not written: `job: ...`. [line 10]
  
  $ t 's/^  job: one piece of work/  task: one piece of work/'
  Problems (5)
    - "task" is not a record of Jobs. Its records: job. [line 10]
    - "the job" is a job, and no participant of this system is each a job. Say so on a participant's line, as `NAME (each a job): ...`; or, where it is none of the users, components or external systems, name the record under `entities:`. [line 18]
    - "the job" is a job, and no participant of this system is each a job. Say so on a participant's line, as `NAME (each a job): ...`; or, where it is none of the users, components or external systems, name the record under `entities:`. [line 20]
    - "the job" is a job, and no participant of this system is each a job. Say so on a participant's line, as `NAME (each a job): ...`; or, where it is none of the users, components or external systems, name the record under `entities:`. [line 22]
    - `close {job}` changes jobs, and "task" does not store them (`keeps: jobs` beneath it). [line 17 of the data model]
  
  $ t 's/^    can:$/    keeps: jobs\n    can:/'
  Problems (1)
    - An entity is its own record and stores no other: nothing is written under `keeps:` for "job". Where a component also stores it, a step of the activity tells that component. [line 11]
  
  $ t 's/^      close {job}$/&\n        does:\n          change {job}: state = open/'
  Problems (2)
    - An operation is defined in the data model, under `operations:`. Beneath `can:` only its sentence is written: move the lines under `close {job}` to the data model Jobs. [line 12]
    - In the scenario "Clerk closes J-1", "{job}.state" was expected to be done, and it is: open. [line 32]
  
  $ t '/^data: Jobs/d'
  The system could not be read (1 error).
  
    line 9: An entity is a record of a data model, and the system names none. Add `data: NAME` near the top.

Two participants that are each one record make two readings of `the
job`, and neither is taken (D49).

  $ t 's/^entities:/components:\n  card (each a job): a card\n\nentities:/' | grep -c "two participants are each a job"
  3
  $ cd ..

A repository is a component that stores records (D62): beneath
`keeps:` stand the records it stores, and each component's are its
own. Two may store one type. An operation works on what the
component asked stores; a scenario says what each begins with, and
asks `in COMPONENT:` where a type is stored by more than one.

  $ mkdir stores && cd stores
  $ cat > workshop.domain <<END
  > domain: workshop
  > about: jobs done in a workshop
  > 
  > kinds: job, mechanic
  > 
  > facts:
  >   {job} is closed
  >     about: The work is done.
  >     not so: {job} is not closed
  > END
  $ cat > jobs.data <<END
  > data Jobs
  > domain: workshop
  > about: Jobs in a workshop.
  > 
  > a mechanic has:
  >   record of: mechanic
  >   name: text
  >   bench: text
  >   identified by: name
  > 
  > a job has:
  >   record of: job
  >   number: text
  >   state: one of open, done
  >   given to: a mechanic
  >   identified by: number
  > 
  > operations:
  >   close {job}
  >     makes true: {job} is closed
  >     does:
  >       change {job}: state = done
  >   show {job} as done
  >     does:
  >       change {job}: state = done
  >   which is the oldest open job
  >     gives: a job when there is one
  >     ends: there is one, there is none
  >     there is none when: not exists(jobs where state = open)
  >     does:
  >       give first(jobs where state = open, by number)
  >   where does the mechanic of {job} work
  >     gives: text
  >     does:
  >       give {job}.given to.bench
  > 
  > facts:
  >   {job} is closed
  >     means: {job}.state = done
  > 
  > examples: one open
  >   mechanics:
  >     | name | bench |
  >     | Ada  | north |
  >   jobs:
  >     | number | state | given to |
  >     | J-1    | open  | Ada      |
  >     | J-2    | done  | Ada      |
  > END
  $ cat > desk.system <<END
  > system Desk
  > domain: workshop
  > data: Jobs
  > about: A desk with a book of jobs and a board that shows them.
  > 
  > users:
  >   clerk: keeps the book
  >   mechanic (each a mechanic): does the work
  > 
  > components:
  >   book: the record of every job
  >     keeps: jobs
  >     can:
  >       close {job}
  >       which is the oldest open job
  >   board: what the workshop sees; a second store of the jobs
  >     keeps: jobs
  >     can:
  >       show {job} as done
  >   staff list: who works here
  >     keeps: mechanics
  > 
  > activity Close a job
  >   started by: clerk
  >   goal: the job is closed in the book and shown so on the board
  >   concerns: a job
  >   clerk asks book: close the job
  >   clerk asks board: show the job as done
  > 
  > activity Tell whoever has the oldest job
  >   started by: clerk
  >   goal: the mechanic knows
  >   clerk asks book: which is the oldest open job
  >     gives: the job
  >     when there is one:
  >       clerk tells the job's given to: yours is the oldest
  >     when there is none:
  >       stops
  > 
  > scenario Clerk closes J-1
  >   of: Close a job
  >   from: one open
  >   the job: J-1
  >   expect:
  >     ends: done
  >     in book:
  >       {job}.state: done
  >     in board:
  >       count(jobs where state = done): 2
  > 
  > scenario The board is behind
  >   of: Close a job
  >   from:
  >     book: one open
  >     staff list: one open
  >   the job: J-1
  >   expect:
  >     in book:
  >       count(jobs where state = done): 2
  > END
  $ vivace check desk.system | sed -n '/^Problems/,/^$/p;/^Scenarios/p'
  Problems (1)
    - In the scenario "The board is behind", step 2: `show {job} as done` was refused. There is no job "J-1". [line 28]
  
  Scenarios: 2 run, 1 as expected.
  $ vivace show desk.system | sed -n '/^Components/,/^$/p'
  Components
    book: the record of every job
        keeps: jobs
        can: close {job}; which is the oldest open job
    board: what the workshop sees; a second store of the jobs
        keeps: jobs
        can: show {job} as done
    staff list: who works here
        keeps: mechanics
  
  $ vivace show desk.system "Clerk closes J-1" | sed -n '/^Afterwards/,$p'
  Afterwards
    ends: done
    in book: {job}.state: done
    in board: count(jobs where state = done): 2
  $ vivace show desk.system "The board is behind" | sed -n '1p;/^What happened/,/^Ended/p'
  The board is behind (a scenario of "Close a job", from "book: one open; staff list: one open")
  What happened
    1. clerk asks book: close the job
         changed the job J-1: state = done; so: the job is closed
    2. clerk asks board: show the job as done  !! `show {job} as done` was refused. There is no job "J-1".
  
  Ended: not run to its end

What is refused. A line that does not say whose records are meant; a
name under `from:` or after `in` that stores nothing; an operation
that reads what its component does not store; what is not a record
beneath `keeps:`.

  $ t () { sed "$1" desk.system > t.system; vivace check t.system | sed -n '/^Problems/,/^$/p' | grep -v "The board is behind\|given by\|^Problems\|^$"; }
  $ t 's/^    in board:$/    count(jobs): 2/'
    - Jobs are stored by "book" and "board", each its own: this does not say whose are meant. Put the line beneath `in COMPONENT:`. [line 48]
  $ t 's/^    book: one open$/    book: one opn\n    clerk: one open/'
    - `one opn` names no example set of Jobs. Did you mean "one open"? [line 54]
    - Beneath `from:` each line is `COMPONENT: EXAMPLE SET`, and "clerk" is not a participant that stores records. Those that do: book, board, staff list. [line 55]
    - There is no job "J-1" in what the scenario begins with. [line 57]
  $ t 's/^    in board:$/    in clerk:/'
    - `in clerk:` names no participant that stores records. [line 48]
  $ t 's/^      which is the oldest open job$/&\n      where does the mechanic of {job} work/'
    - `where does the mechanic of {job} work` reads mechanics, and "book" does not store them. A component works on what it stores: have it store them (`keeps: mechanics`), or have the activity ask whoever does and pass on what is needed. [line 35 of the data model]
  $ t 's/^    keeps: mechanics$/    keeps: mechanics, benches/'
    - "benches" is not a record of Jobs. Beneath `keeps:` stand the records a component stores, as `keeps: mechanics, jobs`. [line 21]

The record a field points to may be named wherever the thing is known,
though it is stored elsewhere: it is then known by what identifies it
(D67). The book gave the job and stores no mechanics, and the clerk
may still tell the job's mechanic.

  $ vivace check desk.system | grep -c "given to"
  0
  [1]
  $ cd ..

Who knows what (D67, D68). A participant knows what it stores and what
a step has passed to it. At the start, whoever starts the activity
knows which things it concerns; another has one only where `concerns:`
says so, as `a copy (with the borrower)`. A step whose words name what
the one who begins it was never given is a problem: a component that
was not told, a user who was not told, or one who names an answer
given to someone else. A record stored elsewhere is known by what
identifies it, and its own fields cannot be read.

  $ mkdir knows && cd knows && cp ../../examples/systems/library.* ../../examples/systems/repairs.* "../../examples/systems/bicycle repair.domain" .
  $ sed -i 's/remind the member that the copy is waiting/remind the member/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - "email service" names "the copy" here and was never given it. A participant knows only what it stores and what a step has passed to it: name the copy in an earlier step to "email service", or have "email service" ask for it. Or, where "email service" has it when the activity starts, say so in `concerns:`: `a copy (with email service)`. [line 76]
  
  $ grep -v "counter staff tells mechanic" ../../examples/systems/repairs.system > repairs.system
  $ vivace check repairs.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - "mechanic" names "the repair job" here and was never given it. A participant knows only what it stores and what a step has passed to it: name the repair job in an earlier step to "mechanic", or have "mechanic" ask for it. [line 49]
  
  $ cp ../../examples/systems/library.system .
  $ sed -i 's/a copy (with the borrower)/a copy/; s/I have come for my copy of the title/I have come for my held copy/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - "borrower" names "the copy" here and was never given it. A participant knows only what it stores and what a step has passed to it: name the copy in an earlier step to "borrower", or have "borrower" ask for it. Or, where "borrower" has it when the activity starts, say so in `concerns:`: `a copy (with borrower)`. [line 57]
    - "desk staff" names "the title" here and was never given it. A participant knows only what it stores and what a step has passed to it: name the title in an earlier step to "desk staff", or have "desk staff" ask for it. Or, where "desk staff" has it when the activity starts, say so in `concerns:`: `a title (with desk staff)`. [line 85]
  
  $ sed -i 's/: a title, a copy,/: a title, a copy (with the lender and desk staff),/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (3)
    - "the lender" is not a participant of this system. In `concerns:`, `(with WHO)` says who has the thing when the activity starts. [line 48]
    - "borrower" names "the copy" here and was never given it. A participant knows only what it stores and what a step has passed to it: name the copy in an earlier step to "borrower", or have "borrower" ask for it. Or, where "borrower" has it when the activity starts, say so in `concerns:`: `a copy (with borrower)`. [line 57]
    - "desk staff" names "the title" here and was never given it. A participant knows only what it stores and what a step has passed to it: name the title in an earlier step to "desk staff", or have "desk staff" ask for it. Or, where "desk staff" has it when the activity starts, say so in `concerns:`: `a title (with desk staff)`. [line 85]
  
  $ cp ../../examples/systems/library.system .
  $ sed -i "s/tell the hold.s member a copy is waiting/write to the hold's member's address/" library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - "catalogue" has "the hold's member" only by what identifies it, so "the hold's member's address" cannot be read here: neither "catalogue" nor "email service" stores members. Have "catalogue" ask whoever stores them for it in an earlier step. [line 109]
    - "email service" names "the hold's member" here and was never given it. A participant knows only what it stores and what a step has passed to it: name the hold's member in an earlier step to "email service", or have "email service" ask for it. [line 110]
  
An answer is a copy taken when it is given: what is read of it later
is read as it was then. The hold is removed in step 5, and the member
it pointed to is still named in step 6.

  $ cp ../../examples/systems/library.system .
  $ sed -i "s/^      desk staff updates catalogue: set the copy aside for the hold's member$/&\n      desk staff updates catalogue: close the hold of the hold's member on the title\n      desk staff tells catalogue: place a hold for the hold's member on the title/" library.system
  $ vivace show library.system "Ana brings back the copy Tom waits for" | sed -n '/^  5\./,/^  7\./p'
    5. desk staff updates catalogue: close the hold of the hold's member on the title
         removed the hold Middlemarch / M-9; so: the hold's member has no hold on the title
    6. desk staff tells catalogue: place a hold for the hold's member on the title  -> placed
         added the hold Middlemarch / M-9: title = Middlemarch, member = M-9, placed on = 2026-12-18; so: the hold's member has a hold on the title
    7. catalogue calls email service: tell the hold's member a copy is waiting  (words: nothing is run)

What a scenario expects is asked from outside, of one component's
records at a time; parts joined with `and`, `or` and `not` are each
asked of the component that stores what that part reads. A line that
follows a field from one component's records into another's is
refused. `show` lists, for a component, the fields that point to what
it does not store.

  $ cp ../../examples/systems/library.system .
  $ grep -c "the copy is lent to the borrower or the member has a hold on the title: no" library.system
  1
  $ sed -i 's/holds where member = M-9 and/holds where member.name = "Tom Reed" and/' library.system
  $ vivace check library.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - This reads holds and members, and no one component stores them all: "catalogue" stores holds; "membership" stores members. What is asked from outside is asked of one component's records, and a record stored elsewhere is known there only by what identifies it. Ask each component of its own, in a line for each. [line 213]
  
  $ vivace show library.system "loans register" | sed -n '/^Points/,/^$/p'
  Points to records it does not store (known here by what identifies them; nothing guarantees there is one)
    - copy of a loan: a copy, stored by "catalogue"
    - member of a loan: a member, stored by "membership"
  
  $ cd ..

A data model may define a repository (D65): the records it stores and
the operations that belong to it. It holds no records. A component
implements it, and then stores and offers what it says.

  $ mkdir implements && cd implements
  $ vivace show ../../examples/systems/library.data | sed -n '/^Repositories/,/^$/p'
  Repositories
    loans register: stores loans
        lend {copy} to {member} at {street: text} in {town: text}
        take {copy} back from {member}
        renew the loan of {copy}
    A repository holds no records: a component of a system implements it, with its own.
  
  $ vivace show ../../examples/systems/library.system | sed -n '/^  loans register:/,/^  hold clock/p'
    loans register: records which copy is lent to which member
        implements: loans register
        keeps: loans
        can: lend {copy} to {member} at {street: text} in {town: text}; take {copy} back from {member}; renew the loan of {copy}
    membership: keeps who the members are
        keeps: members
        can: enrol {name: text} of {street: text} in {town: text} with card {card number: text}
    hold clock: fires each morning for every copy set aside; set up where the catalogue runs
  $ t () { cp ../../examples/systems/library.* .; sed -i "$1" $2; vivace check $2 | sed -n '/^Problems/,/^$/p' | sed -n '2,3p'; }

An operation of a repository is held to what the repository stores,
with no system read.

  $ t 's/sent to = (street = {street}, town = {town})/sent to = {member}.address/' library.data
    - `lend {copy} to {member} at {street: text} in {town: text}` reads members, and "loans register" does not store them. A component works on what it stores: have it store them (`keeps: members`), or have the activity ask whoever does and pass on what is needed. [line 146]
  

What is refused in the data model: the older form, what is not a
record, a record nothing identifies, a repository that stores nothing.

  $ t 's/^  loans register:$/  loans register: keeps loans/' library.data
    - A repository is written with what it stores and its operations beneath its name:
        loans register:
  $ t 's/^    stores: loans$/    stores: loans, shelves, addresses/' library.data
    - The repository "loans register" cannot store addresses on their own: an address is not identified by anything, so it lives inside the record that holds it and is stored with that. [line 139]
    - The repository "loans register" stores "shelves", which is not a record of this model. [line 139]
  $ t '/^    stores: loans$/d' library.data
    - The repository "loans register" does not say what it stores (`stores: RECORDS` beneath it). [line 138]
  

What is refused in the system: a name that is no repository, a user
that implements one, a sentence listed again.

  $ t 's/implements: loans register/implements: loan book/' library.system | head -1
    - "loan book" is not a repository of Library records. Its repositories: loans register. [line 35]
  $ t 's/^  desk staff: lend books.*/&\n    implements: loans register/' library.system
    - Only a component implements a repository of the data model. [line 20]
  
  $ t 's/^    implements: loans register/&\n    can:\n      renew the loan of {copy}/' library.system
    - "renew the loan of {copy}" is said twice of "loans register". [line 37]
  
  $ cd ..

A component may name a data model of its own (D62): `data: NAME`
beneath it. What it stores, implements and can do is read in that
model, and its records are apart. A thing of the activity is known
to it by what identifies it, as its own record of that kind; plain
values pass as they are.

  $ mkdir models && cd models
  $ cat > workshop.domain <<END
  > domain: workshop
  > about: jobs done in a workshop
  > 
  > kinds: job, part
  > 
  > facts:
  >   {job} is closed
  >     about: The work is done.
  >     not so: {job} is not closed
  > END
  $ cat > jobs.data <<END
  > data Jobs
  > domain: workshop
  > about: Jobs in a workshop.
  > 
  > a job has:
  >   record of: job
  >   number: text
  >   state: one of open, done
  >   identified by: number
  > 
  > repositories:
  >   job book:
  >     stores: jobs
  >     operations:
  >       close {job}
  >         makes true: {job} is closed
  >         does:
  >           change {job}: state = done
  > 
  > facts:
  >   {job} is closed
  >     means: {job}.state = done
  > 
  > examples: one open
  >   jobs:
  >     | number | state |
  >     | J-1    | open  |
  > END
  $ cat > parts.data <<END
  > data Parts
  > domain: workshop
  > about: What the stockroom has, and which job each part went to.
  > 
  > a part has:
  >   record of: part
  >   part number: text
  >   in stock: number
  >   identified by: part number
  > 
  > a fitting has:
  >   part: a part
  >   for job: text
  >   identified by: part, for job
  > 
  > a job slip has:
  >   record of: job
  >   number: text
  >   identified by: number
  > 
  > repositories:
  >   stock book:
  >     stores: parts, fittings, job slips
  >     operations:
  >       take a {part} for job {job number: text}
  >         ends: taken, none left
  >         none left when: {part}.in stock = 0
  >         does:
  >           change {part}: in stock = {part}.in stock - 1
  >           add fitting: part = {part}, for job = {job number}
  >       open a slip for {job slip}
  >         does:
  >           add job slip: number = {job slip}
  > 
  > examples: a full shelf
  >   parts:
  >     | part number | in stock |
  >     | P-7         | 2        |
  > END
  $ cat > desk.system <<END
  > system Desk
  > domain: workshop
  > data: Jobs
  > about: A desk with a book of jobs, and a stockroom with records of its own.
  > 
  > users:
  >   clerk: keeps the book
  > 
  > components:
  >   book: the record of every job
  >     implements: job book
  >   stockroom: the parts, kept apart from the jobs
  >     data: Parts
  >     implements: stock book
  > 
  > activity Fit a part and close
  >   started by: clerk
  >   goal: the job has its part and is closed
  >   concerns: a job, a part
  >   clerk asks stockroom: take a the part for job the job number
  >     ends: taken, none left
  >     when none left:
  >       stops
  >   clerk asks stockroom: open a slip for the job
  >   clerk asks book: close the job
  > 
  > scenario A part for J-1
  >   of: Fit a part and close
  >   from:
  >     book: one open
  >     stockroom: a full shelf
  >   the job: J-1
  >   the part: P-7
  >   the job number: J-1
  >   expect:
  >     ends: done
  >     {job}.state: done
  >     in stockroom:
  >       count(fittings where for job = "J-1"): 1
  >       parts where in stock = 1: P-7
  > END
  $ vivace check desk.system | sed -n '1p;/^Problems/,/^$/p;/^Scenarios/p'
  Desk (a system): 1 user, 2 components, 0 external systems, 1 activity
  Scenarios: 1 run, 1 as expected.
  $ vivace show desk.system | sed -n '/^Components/,/^$/p'
  Components
    book: the record of every job
        implements: job book
        keeps: jobs
        can: close {job}
    stockroom: the parts, kept apart from the jobs
        data: Parts
        implements: stock book
        keeps: parts, fittings, job slips
        can: take a {part} for job {job number: text}; open a slip for {job slip}
  
  $ vivace show desk.system "A part for J-1" | sed -n '/^What happened/,$p'
  What happened
    1. clerk asks stockroom: take a the part for job the job number  -> taken
         changed the part P-7: in stock = 1; added the fitting P-7 / J-1: part = P-7, for job = J-1
    2. clerk asks stockroom: open a slip for the job
         added the job slip J-1: number = J-1
    3. clerk asks book: close the job
         changed the job J-1: state = done; so: the job is closed
  
  Ended: done
  
  Afterwards
    ends: done
    {job}.state: done
    in stockroom: count(fittings where for job = "J-1"): 1
    in stockroom: parts where in stock = 1: P-7

A problem in a component's own model says which model. Only a
component names one, and one only; a line that does not say whose
records it asks is not asked of a model apart.

  $ sed -i 's/in stock = {part}.in stock - 1/in stok = {part}.in stock - 1/' parts.data
  $ vivace check desk.system | sed -n '/^Problems/,/^$/p'
  Problems (1)
    - A part has no field "in stok". Did you mean "in stock"? Its fields: part number, in stock. [line 29 of the data model Parts]
  
  $ sed -i 's/in stok = /in stock = /' parts.data
  $ t () { sed "$1" desk.system > t.system; vivace check t.system | sed -n '/could not/,$p;/^Problems/,/^$/p'; }
  $ t 's/^  clerk: keeps the book$/&\n    data: Parts/'
  Problems (1)
    - Only a component names a data model of its own. [line 8]
  
  $ t 's/^    data: Parts$/&\n    data: Jobs/'
  Problems (1)
    - A component names one data model. [line 14]
  
  $ t 's/^    data: Parts$/    data: Pats/'
  The system could not be read (1 error).
  
    line 13: There is no data model named "Pats" beside this system. A data model is a file ending in .data that begins `data Pats`. Found here: Jobs, Parts.
  $ t 's/^    {job}.state: done$/    count(parts): 1/'
  Problems (1)
    - "parts" names no records of Jobs. Its records: jobs. [line 37]
  
  $ cd ..
