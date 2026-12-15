# Vivace prototype

A prototype of Vivace, the model-driven tier of the
[Allegro](https://github.com/majodali/allegro) project: meta-modelling,
domain languages, declared mappings and transformations between models,
and solution finding and optimization over them.

Allegro builds a language platform on which Vivace will eventually be
implemented. This project does not wait for that. It builds Vivace's
features in OCaml with third-party libraries, models a few concrete
domains, and tests the result, so that the design and ergonomics of
Vivace are validated early and Allegro learns what Vivace needs of it.

## Where things are

| | |
|---|---|
| [docs/charter.md](docs/charter.md) | Goals, scope, principles, approach. Read first |
| [docs/plan.md](docs/plan.md) | How work is planned, what is in progress and what is done |
| [docs/domains/](docs/domains/README.md) | The domains to model, their order, and one specification per domain |
| [docs/decisions.md](docs/decisions.md) | The decision log |
| [docs/findings.md](docs/findings.md) | What the prototype has learned, for Vivace and for Allegro |

## Build

Requires OCaml 5.3 and opam.

```bash
opam install . --deps-only --with-test
```

```bash
dune build
```

```bash
dune test
```

## Try it

```bash
dune exec vivace -- check examples/trip/tokyo.plan
```

```bash
dune exec vivace -- status examples/trip/tokyo.history
```

```bash
dune exec vivace -- next examples/trip/tokyo.history
```

```bash
dune exec vivace -- domain trip
```

The notations are described in [docs/reference/](docs/reference/): `pex.md` for plans and histories, `domain.md` for domains, `system.md` for systems, `data.md` for data models.

## Status

Of the Planning/Execution model, built so far: two subject domains;
plans over them that can be read and checked; and a history of what
happened, from which where everything stands is worked out. Retries
and dates are waiting on rulings.
[docs/plan.md](docs/plan.md) says what is next.

## License

[CC0 1.0 Universal](LICENSE), as Allegro.
