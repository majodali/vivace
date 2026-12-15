A system is a document: who and what takes part, and what they do
together (docs/domains/system.md). The three examples check clean.

  $ vivace check ../examples/systems/stays.system
  Stays (a system): 2 users, 2 components, 1 external system, 2 activities
  
  Sound, and nothing is open at this level: every participant is described and takes part, and every activity has a starter, a goal and steps. Not checked: whether the steps reach the goal, and anything said only in words.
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
    - "reader" is not a participant of this system (said to start the activity). Name it under `users:`, `components:` or `external systems:`. [line 7]
    - "catalog" is not a participant of this system (the one addressed). Did you mean "catalogue"? Name it under `users:`, `components:` or `external systems:`. [line 8]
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
  The system could not be read (5 errors).
  
    line 3: Participants are listed under `users:`, `components:` or `external systems:`.
    line 4: I can't read "colour: blue" here. The top lines of a system are `system NAME`, `about:`, `users:`, `components:`, `external systems:` and `activity NAME`.
    line 6: A step is written with `asks` or `tells`, not "sends". Here, probably `tells`: `WHO tells WHOM: WHAT`. `asks` expects an answer; `tells` does not.
    line 7: I can't read "member looks at the shelf" as a step. A step is `WHO asks WHOM: WHAT` or `WHO tells WHOM: WHAT`; the other lines of an activity are `started by:`, `goal:` and `about:`.
    line 9: Nothing belongs under a step yet: how it ends and what is inside it come later.
  [2]

The whole system, one participant, one activity.

  $ vivace show ../examples/systems/stays.system
  Stays (a system): 2 users, 2 components, 1 external system, 2 activities
    Travellers find and reserve places to stay; hosts offer them.
  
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
    site asks ledger, card service; tells ledger, host, traveller
    ledger asks and tells nobody
    card service asks and tells nobody
  
  Activities
    Reserve a stay: started by traveller, 7 steps
        goal: the traveller holds a paid reservation for the nights they asked for
    List a place: started by host, 2 steps
        goal: the host's place can be found on the nights it is free
  $ vivace show ../examples/systems/stays.system site
  site (a component of Stays): where travellers search and reserve, and hosts list places
  
  Is asked
    - by traveller: which places are free on my dates  [Reserve a stay, step 1]
  
  Is told
    - by traveller: the place I want  [Reserve a stay, step 3]
    - by host: the place, its price and the nights it is free  [List a place, step 1]
  
  Asks
    - ledger: which places are free on these dates  [Reserve a stay, step 2]
    - card service: take the payment  [Reserve a stay, step 4]
  
  Tells
    - ledger: the place is reserved for these nights  [Reserve a stay, step 5]
    - host: a stay was reserved  [Reserve a stay, step 6]
    - traveller: the reservation is confirmed  [Reserve a stay, step 7]
    - ledger: the place and its free nights  [List a place, step 2]
  $ vivace show ../examples/systems/stays.system "the card service"
  card service (an external system of Stays): takes card payments
  
  Is asked
    - by site: take the payment  [Reserve a stay, step 4]
  
  In this model it is told nothing, asks nobody, tells nobody.
  $ vivace show ../examples/systems/stays.system "Reserve a stay"
  Reserve a stay (an activity of Stays)
    started by: traveller
    goal: the traveller holds a paid reservation for the nights they asked for
  
  Steps, in order
    1. traveller asks site: which places are free on my dates
    2. site asks ledger: which places are free on these dates
    3. traveller tells site: the place I want
    4. site asks card service: take the payment
    5. site tells ledger: the place is reserved for these nights
    6. site tells host: a stay was reserved
    7. site tells traveller: the reservation is confirmed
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
  
  In this model it is told nothing, tells nobody.
  $ vivace show ../examples/systems/clinic.system reminders
  reminders (a component of Clinic appointments): sends a message the day before an appointment
  
  Starts
    - Remind a patient, wanting: every patient with an appointment tomorrow has been told
  
  Asks
    - diary: tomorrow's appointments  [Remind a patient, step 1]
    - message service: send this reminder to this patient  [Remind a patient, step 2]
  
  In this model it is asked nothing, is told nothing, tells nobody.
  $ vivace show ../examples/systems/stays.system ledgr
  Stays has no participant or activity named "ledgr". Did you mean "ledger"? It has: traveller, host, site, ledger, card service, Reserve a stay, List a place.
  [2]

The other commands say what a system can be asked.

  $ vivace status ../examples/systems/stays.system
  This file is a system. `vivace check` checks it, and `vivace show FILE [NAME]` shows it or one of its participants or activities; the other commands are asked of a plan or a history.
  [2]
  $ vivace show ../examples/trip/tokyo.plan
  `show` is asked of a system. Of a plan, ask `status`, `next`, `order`, `waits`, `holds` or `story`.
  [2]
