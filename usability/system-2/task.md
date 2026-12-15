# Task: a system with failures, choices and a domain

You have a tool, `./vivace`, two reference documents, `system.md` (how
to write a system) and `domain.md` (how to write a domain), and one
worked example, `stays.system` with its domain `lodging.domain`. Use
only these and the tool's own output. Work only in `work/`. Do not
look for other files on the machine.

Below is how a colleague described a service. Write it as
`work/library.domain` and `work/library.system`, as fully as the
notation lets you, until `./vivace check` on each reports no problems,
nothing still open that you could settle from the description, and no
goal flagged that the description says is met. Where the description
does not decide something, mark it as not decided; do not decide it
yourself.

> Our library lends books to members. A member looks a title up in
> the catalogue as often as they like. If a copy is on the shelf they
> can borrow it at the desk or at a self-service kiosk; either way the
> loans register records the loan and the catalogue shows the copy as
> out. The kiosk checks the member's card with the membership service
> the council runs; if the card has expired the kiosk says so and
> nothing is lent, and if the membership service does not answer the
> member is sent to the desk. If no copy is on the shelf the member
> can place a hold; when a copy comes back, something tells the member
> it is waiting - we have not settled whether that is the catalogue or
> the desk staff. Every morning overdue loans are found and each
> member is sent a reminder by the council's email service. Returning
> a book is the reverse of borrowing: the loan is closed and the copy
> shows as in.

Then answer, from the tool's output only:

1. What must the loans register be able to do, and what does it keep?
2. In how many places can "borrow a book" finish, and where?
3. Does your model guarantee that after borrowing, the loan is
   recorded, whichever way the member borrowed? How do you know?

Then report, plainly:

- how many times you ran the tool, and what each failure was (quote
  the message, and say whether it was enough to fix the fault);
- anything in the references that was missing, wrong or unclear;
- anything in the description you wanted to say and could not, and
  how you would have liked to write it;
- any choice you were unsure of (which verb; `ends:` or only `when`;
  `stops`, `continues` or `goes to:`; what to put in `carries:`,
  `holds:`, `achieves:`);
- anything the tool reported that you think is wrong, including any
  flag you believe is false and any guarantee you believe it should
  not have given;
- what you would change.
