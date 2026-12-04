# AGENTS.md

litany is an OCaml library of Hypha Stack: Hypha's fork of
[invariant-hq/litany](https://github.com/invariant-hq/litany), a linter
that reads the compiler's typed tree, with rules added and released by
Hypha. It stands on its own: it lints any OCaml project, and
knows nothing of who runs it or what they hold their code to. This file
is for anyone changing it, human or agent. Users start at
[README.md](README.md), then the documentation site, whose pages are in
[docs/](docs/); how a rule is written is
[Writing a rule](https://hyphatech.github.io/litany/guide/writing-a-rule/).

## Commands

```sh
make setup     # once: the switch hypha-litany and litany's test tools
make test      # every test, and litany over itself
make lint      # formatting, the release build, and Hypha's rules by litany
make coverage  # the tests' coverage, held to its floor; CI runs it
make mutate    # the mutants no test kills, to weigh
make bench     # the timing gate, on a quiet machine
make fmt       # format in place
make release VERSION=1.2.3  # once CHANGES.md names it: tag and release with open-opam
make docs      # the documentation site, into _build/docs; make docs-serve
```

A change that makes a sentence of the site false edits that sentence in
the same commit, as it does the README's. The rule catalog on the site is
written by `make docs` from `litany rules` and `litany explain`, never by
hand. A page imports a whole program from `examples/`, built with the
repository, and `test/cli/examples.t` lints `examples/inventory`; short
snippets and console samples are inline, and nothing checks them.

`agents/` is generated, never edited: starlight-hypha-agents writes it
from the site's pages as `make docs` builds them -- llms.txt, the
catalogue, and pages/, each page as Markdown -- and hypha-litany installs
it as its documentation.
A page changed is `make docs` run in the same commit. Why: a user's
agent reads what the release installs, offline. Test: the docs workflow
builds the pages on every pull request and fails if `agents/` then
differs.

## What is Hypha's here

- **It is a library of Hypha Stack like any other.** Its CI, its
  Makefile, its releases and its tests are Hypha's, held to Hypha's
  rules, and changed where they need to be -- on Linux first. Why: Hypha
  builds on it, so it is kept as Hypha keeps its own; upstream's author
  does not answer.
  `upstream` stays a remote, its work taken where it helps.
- **A rule stands on its own.** Its doc says what it refuses and why,
  and its fixture proves it, as upstream's rules are proven. Why: litany
  lints any project, so a rule cannot lean on one project's conventions.
- **What users read names nothing of Hypha's insides.** The site, the
  README, `CHANGES.md`, an `.mli` and a rule's `~doc`, which `litany
  explain` prints, say what litany does in their own words: never a file
  or a system of Hypha's, which their readers never see. Why: they are
  published, and a reader cannot follow them there.
- **What a project refuses is its configuration, not a rule's.** A list
  of names reaches litany through a rule's options, such as
  `restricted-dependency`'s; no project's list is copied into a rule.
  Why: a project changes what it refuses with no release of this
  repository.

## What is litany's own to allow

Hypha's rules, each with its reason here, and nowhere else:

- **Tests are Windtrap, and benchmarks Thumper**, not Alcotest and QCheck.
  They are the fork's choice from upstream, and Windtrap's mutation testing is
  what `make mutate` is.
- **`(lang dune 3.23)`**: `(corrections produce)` in the root `dune`, which is
  the flow litany itself documents, needs it.
- **The driver prints, reads its environment and enters a directory**:
  `lib/driver.ml`, `lib/progress.ml` and `lib/adapter.ml` are the command's own,
  in a library nothing outside this repository can install, so the printing, the
  `Sys.getenv_opt` and `Sys.chdir` are the executable's business in all but name.
- **`Unix.gettimeofday`** in `lib/progress.ml` and for the cache's stamps in
  `lib/driver.ml`, and throughout `bench/`: the stdlib has no monotonic clock,
  and no dependency is worth a meter line, a coarse eviction age or a benchmark.
- **`open Litany`** in `lib/rules/`, **`open Cmdliner`** in `bin/` and
  **`open Windtrap`** in `test/`: the first is the rule author's whole
  vocabulary, the second a library of combinators every line of those files
  reads, and the third the tests' vocabulary, which every test file opens.
  `examples/custom-binary/my_rules/my_rules.ml` opens `Litany` as a rule
  author does, and the site shows the file whole.
- **`test/vendor_ocamlc_loc/` is dune's code, not litany's**: the parser of
  the report page's grammar, vendored as the tests' oracle and kept as dune
  wrote it, so no rule is held over it.
- **The `litany` file holds all of Hypha's, and adds only what is
  litany's**: the fixture trees, and a `per-path` for each place this list
  names -- the three driver files and `bench/` for `restricted-dependency`,
  `lib/rules/`, `bin/`, `test/` and the example for
  `open-of-ordinary-module`, and the vendored parser for every rule. Why: one
  set of rules holds every repository, and an exception is read with its
  reason. Symptom: a rule dropped from `select` or `extend`, or a `per-path`
  or a `[@litany.allow]` with no reason. A `per-path` hides every name its
  rule refuses, so `min`, `max` and `compare` in the driver files and
  `bench/` are held by reading.

## Releases

As Hypha's `LIBRARY.md` says, made with `make release VERSION=…`.
Hypha's first release is 1.1.0, after upstream's 1.0.0.
