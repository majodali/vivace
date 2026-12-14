# Task: a domain of your own, and a plan over it

You have a tool, `vivace`, and two reference documents: `domain.md`
(how to write a domain) and `pex.md` (how to write a plan). You have
not seen either notation before. Use only those two documents and the
tool's own output.

A couple, Mira and Tom, are moving from a rented flat to a house they
have bought, on a fixed day. Things that matter to them:

- notice must be given on the old flat, and its deposit returned;
- a removal firm must be booked, or failing that a van hired;
- every room's contents must be boxed before the day (kitchen,
  bedroom, study);
- electricity and broadband must be working at the new house;
- each of them must have told their employer and their bank the new
  address;
- the old flat must be cleaned and its keys handed back.

1. Write a domain for moving house in `work/moving.domain`. It should
   serve other people's moves too, not only this one.
2. Write a plan for Mira and Tom's move in `work/move.plan`, over your
   domain, with at least one outcome that has two ways.
3. Get `vivace check` to pass on both, with no problems. Deal with
   what it reports as you judge right.
4. Use `vivace order work/move.plan` and say whether the order is what
   you would expect.

Then report, plainly:

- how many times you ran the tool, and what each failure was;
- anything in the two references that was missing, wrong or unclear;
- anything you wanted to say in the domain and could not;
- any message from the tool that did not help;
- what you would change.

Do not look for other files on the machine. Work only in `work/`.
