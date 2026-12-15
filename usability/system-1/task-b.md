# Task B: answer questions about a system someone else wrote

You have a tool, `./vivace`, and one reference document, `system.md`.
In `work/` is `clinic.system`, written by someone else.

Answer the questions below using only the output of `./vivace check`
and `./vivace show` (with or without a name). Do not open
`clinic.system` itself, and do not look for other files on the
machine.

1. Which participants would have to change if the clinic replaced its
   diary with a different product? For each, say what it relies on the
   diary for.
2. A patient says they were never reminded of their appointment.
   Which participants could be at fault, in order along the way a
   reminder travels?
3. The clinic wants patients to be able to cancel an appointment.
   Without writing it, say which existing participants would take
   part, and what each would need to be able to do that it does not
   do today.
4. Is there anything a receptionist does that the system does not
   support them in? Say what you can and cannot tell from the model.

Then report, plainly:

- which commands you ran, and for each question which output answered
  it;
- anything you needed to know that no output gave you, and what you
  would have wanted to ask the tool;
- anything in the output that was unclear or that you think is wrong;
- what you would change.
