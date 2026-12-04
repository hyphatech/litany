(*---------------------------------------------------------------------------
   Copyright (c) 2026 Invariant Systems. All rights reserved.
   SPDX-License-Identifier: ISC
  ---------------------------------------------------------------------------*)

open Cmdliner

(* Resolution mirrors selection ([Cli_common.find_rule] is the lookup):
   exact name, then tombstone alias with the same rename warning wording
   [Litany.Rule.select] prints; unknown is a refusal with a did-you-mean
   over names and aliases — never a silent nothing. *)
let resolve name =
  match Cli_common.find_rule name with
  | Some (`Exact r) -> Ok r
  | Some (`Renamed r) ->
      Format.eprintf "litany: rule %S was renamed to %S@." name
        (Litany.Rule.name r);
      Ok r
  | None ->
      let candidates =
        List.concat_map
          (fun r -> Litany.Rule.name r :: Litany.Rule.renamed_from r)
          Cli_common.catalog
      in
      Error
        (match Litany.Rule.suggest ~candidates name with
        | Some near ->
            Cli_common.refuse "unknown rule %S (did you mean %S?)" name near
        | None -> Cli_common.refuse "unknown rule %S" name)

(* The doc is markdown and is printed as markdown — the maintainer decision:
   rule docs are one markdown source, rendered by odoc on the docs site and
   emitted verbatim here, where markdown is its own terminal rendering. *)
let explain name =
  match resolve name with
  | Error code -> code
  | Ok r ->
      Printf.printf "%s — %s\n" (Litany.Rule.name r) (Litany.Rule.summary r);
      (* One line of sentences, the default first: what a reader with a
         finding, or deciding to adopt the rule, needs before the doc. *)
      let name = Litany.Rule.name r in
      let sentences =
        [
          (if Litany.Rule.on_by_default r then "On by default."
           else
             Printf.sprintf "Off by default: turn it on with `(extend %s)`."
               name);
        ]
        @ (match Litany.Rule.Severity.of_group (Litany.Rule.group r) with
          | Litany.Rule.Severity.Error -> [ "Reported as an error." ]
          | Litany.Rule.Severity.Warning -> [])
        @ (match Litany.Rule.stability r with
          | Litany.Rule.Stability.Nursery -> [ "Experimental." ]
          | Litany.Rule.Stability.Stable -> [])
        @ [
            (match Litany.Rule.fix r with
            | Litany.Fix.Always -> "Every finding has an automatic fix."
            | Litany.Fix.Sometimes -> "Some findings have an automatic fix."
            | Litany.Fix.Never -> "No automatic fix.");
            Printf.sprintf "Added in %s." (Litany.Rule.since r);
          ]
      in
      print_endline (String.concat " " sentences);
      print_newline ();
      let doc = Litany.Rule.doc r in
      print_string doc;
      (* The doc contract does not require a trailing newline; the page
         always ends with one. *)
      if String.equal doc "" || doc.[String.length doc - 1] <> '\n' then
        print_newline ();
      Cli_common.exit_ok

let name_arg =
  let doc = "The rule to explain — a rule name or a former (renamed) name." in
  Arg.(required & pos 0 (some string) None & info [] ~docv:"RULE" ~doc)

let man =
  [
    `S Manpage.s_description;
    `P
      "$(iname) prints one rule's full story: a header line (name and \
       summary), its policy line (group, derived severity, stability, \
       introducing release, fix promise, default state), then the rule's \
       complete Markdown documentation — what fires, why it matters, a \
       bad/good pair, and what deliberately does not fire. The text is the \
       same declaration the engine runs and the docs site renders; it cannot \
       drift.";
    `P
      "A former name resolves to the renamed rule with a note on standard \
       error; an unknown name is a refusal with a suggestion, never a silent \
       nothing.";
  ]

let cmd =
  let info =
    Cmd.info "explain" ~doc:"Print one rule's full documentation." ~man
      ~exits:Cli_common.exits
  in
  Cmd.v info Term.(const explain $ name_arg)
