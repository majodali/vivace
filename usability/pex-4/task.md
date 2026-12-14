# Task: limits and deadlines on a plan

You have a tool, `vivace`, and two reference documents: `pex.md` (how
to write a plan and a history) and `domain.md` (how to write a
domain). Use only those two documents and the tool's own output.

In `work/` are a domain for moving house, `moving.domain`, and a plan
over it, `move.plan`, written by someone else. Both pass
`vivace check`. The people who use them now want the plan to say:

- the removal firm's quote must be at most 900, however transport is
  arranged in the end;
- notice on the flat has to be given at least 28 days before the
  moving day;
- transport should be arranged by 2027-05-15;
- they would like the flat's deposit back within 14 days after the
  moving day, but nothing depends on it;
- they would like the removal firm to be booked, if possible, and it
  is no disaster if a van is hired.

1. Change `work/move.plan` (and `work/moving.domain` only if you must)
   to say these things. Keep `vivace check` passing with no problems.
2. Write `work/move.history` recording, in order and with dates of
   your choosing: the moving day is set to 2027-06-12; the firm quotes
   850; the removal firm is booked; notice is given on 2027-05-20;
   then the firm revises its quote to 980.
3. Run `vivace status`, `vivace next` and `vivace check` on the
   history, as of the last event and as of 2027-05-16
   (`--as-of 2027-05-16`). Say what the tool tells you at each date,
   whether it is right, and whether it is what the couple would need
   to be told.

Then report, plainly:

- how many times you ran the tool, and what each failure was (quote
  the message, and say whether it was enough to fix the fault);
- anything in the references that was missing, wrong or unclear;
- anything you wanted to say and could not;
- anything the tool reported that you think is wrong, with the exact
  output;
- what you would change.

Do not look for other files on the machine. Work only in `work/`.
