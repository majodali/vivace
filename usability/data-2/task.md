# Task: dates and amounts in a plan

You have a tool, `vivace`, and two reference documents: `domain.md`
(how to write a domain) and `pex.md` (how to write a plan and a
history). Use only those two documents and the tool's own output.

In `work/` are a domain for moving house, `moving.domain`, and a plan
over it, `move.plan`, written by someone else. Both pass
`vivace check`. They cannot say anything about dates or amounts. The
people who use them now need to:

- record the moving day as a date, and be told what is affected if it
  changes;
- require that notice on the flat is given at least by a certain date
  (they know the date: 2027-05-01), and that it is given before the
  moving day;
- require that the removal firm's quote is at most 900 before it is
  booked;
- say who each contact belongs to (Mira's bank is Mira's).

1. Change `work/moving.domain` and `work/move.plan` to say these
   things, as far as the notation lets you. Keep `vivace check`
   passing on both with no problems.
2. Write `work/move.history` recording, in order: the moving day is
   set to 2027-06-12; the firm quotes 850; notice is given on
   2027-04-20; the removal firm is booked; then the moving day changes
   to 2027-06-19. Use `vivace status` and `vivace next` after it and
   say what the tool tells you about the change of day, and whether
   that is what you would want to be told.

Then report, plainly:

- how many times you ran the tool, and what each failure was (quote
  the message, and say whether it was enough to fix the fault);
- anything in the two references that was missing, wrong or unclear;
- anything you wanted to say and could not;
- anything the tool reported that you think is wrong;
- what you would change.

Do not look for other files on the machine. Work only in `work/`.
