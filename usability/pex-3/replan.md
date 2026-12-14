# Task: repair a plan after a surprise

`tokyo.plan` and `tokyo.history` are a plan and what has happened to
it; you wrote neither. `reference.md` describes the notation, and
`./vivace` is the tool (`./vivace help`).

Two things have just happened, on 2027-02-01:

- The airline cancelled the route. Ana and Ben will fly to Osaka
  instead and take a train to Tokyo; there is no direct booking with
  the airline any more, so they will use a travel agent, who needs
  both passports and the agreed dates and takes payment at once.
- Ben's manager withdrew his leave. He will ask again.

Bring the plan and the history up to date, so that
`./vivace check tokyo.history` reports no problems and
`./vivace next tokyo.history` shows what the two should do next. Do
not edit `tokyo.plan`.

Then write `notes.md`:

1. What you changed, and how you decided what to change.
2. What the tool told you that you would not have seen yourself.
3. What you had to work out by hand, or got wrong first.
4. Anything in the status after your changes that you do not believe.
