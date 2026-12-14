# Vivace prototype: session notes

Read `docs/charter.md` before any work. It holds the goal, the scope,
the principles and the working practice. `docs/decisions.md` is the
decision log; `docs/plan.md` says how work is planned and what is current;
`docs/domains/README.md` lists the domains.

## Commands

```bash
eval $(opam env --switch=5.3.0)   # if dune is not on the PATH
dune build
dune test                         # unit tests and the example corpus
dune fmt                          # format; run before committing
```

## Rules of thumb

- Decisions of goal, scope, semantics or notation are the maintainer's.
  Put the options, their costs and a recommendation; log the outcome in
  `docs/decisions.md`.
- Allegro (`majodali/allegro`) is input, not authority (D3). Do not
  copy its semantics because it has them.
- A specification and its code change together.
- Record what was learned in `docs/findings.md`, and any host code that
  stands in for a model under its "Host-code debts".
- Expected output of an example is pinned in a cram test. When a
  message changes on purpose, promote with `dune promote` and read the
  diff.
