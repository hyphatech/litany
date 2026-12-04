(*---------------------------------------------------------------------------
   Copyright (c) 2026 Invariant Systems. All rights reserved.
   SPDX-License-Identifier: ISC
  ---------------------------------------------------------------------------*)

open Cmdliner

(* Everything derives from [Rule.meta] — the one-declaration law: this
   table cannot drift from what the engine runs because there is nothing
   else to read. The default-state column is [Litany.Rule.on_by_default],
   the very predicate selection's [default] token resolves through —
   never re-spelled here. *)

let rules () =
  let catalog = Cli_common.catalog in
  let name_w =
    List.fold_left
      (fun w r -> Int.max w (String.length (Litany.Rule.name r)))
      0 catalog
  in
  List.iter
    (fun r ->
      Printf.printf "%-*s  %-11s  %-7s  %-9s  %-3s  %s\n" name_w
        (Litany.Rule.name r)
        (Litany.Rule.Group.to_string (Litany.Rule.group r))
        (Litany.Rule.Stability.to_string (Litany.Rule.stability r))
        (Cli_common.fix_word r)
        (if Litany.Rule.on_by_default r then "on" else "off")
        (Litany.Rule.summary r))
    catalog;
  let n = List.length catalog in
  let on = List.length (List.filter Litany.Rule.on_by_default catalog) in
  let restriction =
    List.length
      (List.filter
         (fun r -> Litany.Rule.group r = Litany.Rule.Restriction)
         catalog)
  in
  let nursery =
    List.length
      (List.filter
         (fun r -> Litany.Rule.stability r = Litany.Rule.Stability.Nursery)
         catalog)
  in
  (* Restriction rules are the one group [all] leaves out, so the line says
     how they are turned on, for a reader without the manual. *)
  Printf.printf
    "%d rules, %d on by default. %d are experimental. %d are restrictions, \
     each turned on by name.\n"
    n on nursery restriction;
  Cli_common.exit_ok

let man =
  [
    `S Manpage.s_description;
    `P
      "$(iname) lists every rule, one per line: its name, its group \
       (correctness, suspicious, perf, style, pedantic, restriction), whether \
       it is stable or experimental (nursery), whether its findings have an \
       automatic fix (never, sometimes, always), whether it is on by default, \
       and what it finds.";
    `P
      "Correctness findings are errors and the rest are warnings. The stable \
       correctness, suspicious and perf rules run by default. An experimental \
       rule runs only under $(b,--select nursery) or its own name. Restriction \
       rules forbid code that is valid in general, so $(b,all) leaves them out \
       and each is turned on by name. $(b,litany explain) $(i,RULE) prints one \
       rule's documentation.";
  ]

let cmd =
  let info =
    Cmd.info "rules" ~doc:"List the rule catalog." ~man ~exits:Cli_common.exits
  in
  Cmd.v info Term.(const rules $ const ())
