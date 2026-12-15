# Task A: write a system from a description

You have a tool, `./vivace`, and one reference document, `system.md`
(how to write a system). Use only that document and the tool's own
output. Work only in `work/`. Do not look for other files on the
machine.

Below is how a colleague described a service. Write it as
`work/lockers.system`, as fully as the notation lets you, until
`./vivace check work/lockers.system` reports no problems and nothing
still open. Then use `./vivace show` to answer: what does the locker
bank have to be able to do?

> We run parcel lockers. A courier brings a parcel to a bank of
> lockers, scans it, and the bank opens a free compartment of the
> right size; if none is free the courier takes the parcel back to the
> depot. Once the door is shut the bank lets our back office know,
> and the back office texts the recipient a pickup code through an SMS
> gateway we rent. The recipient comes, types the code, the bank
> checks it with the back office, and the door opens. Every night the
> back office works out which parcels have sat for more than three
> days, texts those recipients a reminder, and after seven days tells
> the courier firm's dispatch system to collect them. Support staff
> can look up any parcel in the back office and reissue a code. The
> depot's own tracking system wants to hear about every delivery and
> every pickup as they happen.

Then report, plainly:

- how many times you ran the tool, and what each failure was (quote
  the message, and say whether it was enough to fix the fault);
- anything in the reference that was missing, wrong or unclear;
- anything in the description you wanted to say and could not, and
  how you would have liked to write it;
- any choice you were unsure of (what is a user, a component, an
  external system; what is one activity or two; `asks` or `tells`);
- anything the tool reported that you think is wrong;
- what you would change.
