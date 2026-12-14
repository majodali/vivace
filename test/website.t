P/Ex iteration 1, over the Website domain: the same model, another subject.

  $ P=../examples/website/bakery.plan
  $ vivace check $P
  A website for the bakery (website): 3 goals, 13 outcomes, 13 ways
  
  Still open (2)
    - "Add a privacy-friendly counter" (the way to "We can see who visits") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 76]
    - "Customers can order online" has no way to achieve it yet. Add `by NAME` under it. [line 68]
  
  Alternatives not detailed (1)
    - "Rent a small server" (another way to "Somewhere to run") is only outlined.
  
  Suggestions (1)
    - "the editor" is declared as a person, and no fact in the plan mentions it.
  
  Sound so far: 2 things are still open.

A need nothing meets.

  $ sed 's/needs: the domain name is registered/needs: Order online is in the navigation/' $P > v.plan
  $ vivace check v.plan
  A website for the bakery (website): 3 goals, 13 outcomes, 13 ways
  
  Problems (1)
    - "Use a static host" (the way to "Somewhere to run") needs "Order online is in the navigation", but nothing in the plan makes that true and it is not listed under `known:`. Add an outcome, with a way, that is done when it holds; or, if it is already true, list it under `known:`.
  
  Still open (2)
    - "Add a privacy-friendly counter" (the way to "We can see who visits") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 76]
    - "Customers can order online" has no way to achieve it yet. Add `by NAME` under it. [line 68]
  
  Alternatives not detailed (1)
    - "Rent a small server" (another way to "Somewhere to run") is only outlined.
  
  Suggestions (1)
    - "the editor" is declared as a person, and no fact in the plan mentions it.
  
  Not sound: 1 problem to fix.
  [1]

A need that is known to be false.

  $ sed 's/^  the domain name is registered/  the domain name is not registered/' $P > v.plan
  $ vivace check v.plan
  A website for the bakery (website): 3 goals, 13 outcomes, 13 ways
  
  Problems (1)
    - "Use a static host" (the way to "Somewhere to run") needs "the domain name is registered", but that is known to be false and nothing in the plan changes it. Add an outcome, with a way, that is done when it holds.
  
  Still open (2)
    - "Add a privacy-friendly counter" (the way to "We can see who visits") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 76]
    - "Customers can order online" has no way to achieve it yet. Add `by NAME` under it. [line 68]
  
  Alternatives not detailed (1)
    - "Rent a small server" (another way to "Somewhere to run") is only outlined.
  
  Suggestions (1)
    - "the editor" is declared as a person, and no fact in the plan mentions it.
  
  Not sound: 1 problem to fix.
  [1]

Steps that do not add up: nothing publishes the fourth page.

  $ sed 's/done when: the site is live, Home is published/&, Order online is published/' $P > v.plan
  $ vivace check v.plan
  A website for the bakery (website): 3 goals, 13 outcomes, 13 ways
  
  Problems (1)
    - "The site is launched" is done when "Order online is published", but the steps of "Build, fill and switch on" do not make that true. Add a step that is done when it holds, widen the `done when:` of a step that nearly does, or state it under `also gives:`. [line 10]
  
  Still open (2)
    - "Add a privacy-friendly counter" (the way to "We can see who visits") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 76]
    - "Customers can order online" has no way to achieve it yet. Add `by NAME` under it. [line 68]
  
  Alternatives not detailed (1)
    - "Rent a small server" (another way to "Somewhere to run") is only outlined.
  
  Suggestions (1)
    - "the editor" is declared as a person, and no fact in the plan mentions it.
  
  Not sound: 1 problem to fix.
  [1]

Outcomes that wait on each other: review needs the build, the build needs the review.

  $ sed 's/needs: the page template is built, /needs: Rosa has reviewed Home, the page template is built, /' $P > v.plan
  $ vivace check v.plan
  A website for the bakery (website): 3 goals, 13 outcomes, 13 ways
  
  Problems (1)
    - These outcomes wait on each other, so none of them can start: "Pages checked" waits on "Pages built" waits on "Pages checked". The reasons: "Review on a preview link" needs "Home is built", which "Pages built" makes true; "Fill the template" needs "Rosa has reviewed Home", which "Pages checked" makes true. One of these needs has to go, or be met some other way.
  
  Still open (2)
    - "Add a privacy-friendly counter" (the way to "We can see who visits") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 76]
    - "Customers can order online" has no way to achieve it yet. Add `by NAME` under it. [line 68]
  
  Alternatives not detailed (1)
    - "Rent a small server" (another way to "Somewhere to run") is only outlined.
  
  Suggestions (1)
    - "the editor" is declared as a person, and no fact in the plan mentions it.
  
  Not sound: 1 problem to fix.
  [1]

A way that needs what only its own step makes true.

  $ sed '/by Build, fill and switch on/,/needs/s/needs: the brief is agreed/needs: the design is approved/' $P > v.plan
  $ vivace check v.plan
  A website for the bakery (website): 3 goals, 13 outcomes, 13 ways
  
  Problems (1)
    - "Build, fill and switch on" (the way to "The site is launched") needs "the design is approved" before it starts, but that is only made true by "Design signed off", which is part of it. Move the need to the step that has it, or make it true elsewhere. [line 14]
  
  Still open (2)
    - "Add a privacy-friendly counter" (the way to "We can see who visits") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 76]
    - "Customers can order online" has no way to achieve it yet. Add `by NAME` under it. [line 68]
  
  Alternatives not detailed (1)
    - "Rent a small server" (another way to "Somewhere to run") is only outlined.
  
  Suggestions (1)
    - "the editor" is declared as a person, and no fact in the plan mentions it.
  
  Not sound: 1 problem to fix.
  [1]

A need that waits on a goal nobody has planned.

  $ sed 's/needs: Home is published, the site passes the accessibility check/&, Order online is published/' $P > v.plan
  $ vivace check v.plan
  A website for the bakery (website): 3 goals, 13 outcomes, 13 ways
  
  Still open (2)
    - "Add a privacy-friendly counter" (the way to "We can see who visits") is only outlined. Say what it needs (`needs: nothing` if nothing). [line 76]
    - "Customers can order online" has no way to achieve it yet. Add `by NAME` under it. Waiting on it: "Point the domain at the host" (the way to "Switched on"), which needs "Order online is published". [line 68]
  
  Alternatives not detailed (1)
    - "Rent a small server" (another way to "Somewhere to run") is only outlined.
  
  Suggestions (1)
    - "the editor" is declared as a person, and no fact in the plan mentions it.
  
  Sound so far: 2 things are still open.

A page that was never declared, and a fact from another domain.

  $ sed 's/done when: analytics is installed/done when: analytics is installed, About us is published, Rosa has packed/' $P > v.plan
  $ vivace check v.plan
  The plan could not be read (2 errors).
  
    line 74: "About us" is not one of this plan's pages (Home, Menu, Find us, Order online). Correct the name, or add it to the `pages:` line near the top of the plan.
    line 74: The website domain has no fact like "Rosa has packed". Run `vivace domain website` to see every fact it has.
  [2]
