---
title: Selecting rules
description: "Choose which rules run."
---

By default litany runs the rules that find bugs. You turn on everything else.
[The rules](/litany/reference/rules/) lists them all.

## Turn rules on and off

In [the `litany` file](/litany/guide/configuration/):

```lisp
(lint
 (select default)
 (extend trailing-whitespace)
 (ignore needless-list-length))
```

- `select` sets the starting set.
- `extend` adds to it.
- `ignore` removes from it.

For one run, `--select` and `--ignore` replace the file's lists:

```console
$ litany check --select all --ignore style
```

Each takes rule names, group names, or one of these sets:

| Set | Runs |
| --- | --- |
| `default` | the stable `correctness`, `suspicious` and `perf` rules |
| `all` | every stable rule except `restriction` rules |
| `nursery` | the experimental rules |

A group name means its stable rules. A rule named exactly wins over its group,
and a group wins over `default` or `all`. When two entries tie, `ignore` wins.
So `(select perf) (ignore needless-list-length)` runs every other `perf` rule.

## Groups

| Group | Finds | Reported as | On by default |
| --- | --- | --- | --- |
| `correctness` | code that is wrong | error | yes |
| `suspicious` | code that probably doesn't do what you meant | warning | yes |
| `perf` | needless work | warning | yes |
| `style` | code with a clearer way to write it | warning | no |
| `pedantic` | stricter checks some projects want | warning | no |
| `restriction` | valid code your project chooses to forbid | warning | no |

`restriction` rules forbid things that are fine in general, such as printing or
`Obj.magic`. Some contradict each other, so `all` leaves them out. Turn each one
on by name.

## Experimental rules

A new rule starts experimental, in the `nursery`. Only `nursery` or its own name
turns it on. Once reviewed it becomes stable and keeps its name and group.

## Fixes

Each rule says whether `--fix` can repair what it finds: always, sometimes or
never. Its tests hold it to that. [Fixing](/litany/guide/fixing/) explains which
fixes are applied.

## Project rules

Two rules read the whole project rather than one module. `unused-export` reports
an exported value no other module uses. `dead-code` reports an exported value
nothing reaches from a root. Both are experimental:

```console
$ litany check --select unused-export,dead-code
```

The roots are:

- the exports of public libraries, unless
  [`closed-world`](/litany/guide/configuration/#closed-world) is set
- the top level of executables and tests
- any value you mark with a reason:

```ocaml
val migrate : (string * int) list -> (string * int) list
[@@litany.root "run by the ops console"]
```

Both need every module checked. If litany skips one, for example because its
build is out of date, they report nothing for that run. `--explain-withheld`
says which module stopped which rule.

## Renamed rules

A renamed rule still answers to its old name in selections, the `litany` file
and attributes, with a warning naming the new one.
