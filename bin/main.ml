open Vivace

let usage =
  "vivace: plans and what has happened to them, the domains they are about, \
   systems and data models, each written as a document\n\n\
  \  vivace check FILE          report what is wrong and what is open\n\
  \  vivace status FILE         where every outcome stands, and what is true\n\
  \  vivace next FILE           what can start now, and what needs a decision\n\
  \  vivace order FILE          the work in stages\n\
  \  vivace waits FILE OUTCOME  what an outcome waits on, and why\n\
  \  vivace holds FILE OUTCOME  what an outcome holds up, and why\n\
  \  vivace story FILE OUTCOME  what has happened for an outcome, in order\n\
  \  vivace propose HISTORY PLAN\n\
  \                             what a new version of the plan would change\n\
  \  vivace show FILE [NAME]    a system or a data model, or one element of it\n\
  \  vivace ask FILE SET QUESTION\n\
  \                             a question put to an example set of a data model\n\
  \  vivace domains             list the domains shipped with the tool\n\
  \  vivace domain NAME|FILE    show a domain's kinds of thing and its facts\n\
  \  vivace version\n\n\
   FILE is a plan, a history that names its plan, or (for `check` and `show`) \
   a domain, a system or a data model.\n\
   A plan's domain NAME is the file NAME.domain beside it, or a shipped one. \
   Given a history, every\n\
   command answers for the plan as it stands after the events; add\n\
   `--as-of YYYY-MM-DD` to answer as things stood on that date.\n\n\
   Exit codes: 0 when all is well (a plan may still have open parts), 1 when\n\
   there are problems, 2 when something could not be read.\n"

let read_file path =
  match open_in_bin path with
  | exception Sys_error m -> Error m
  | ic ->
      let s = really_input_string ic (in_channel_length ic) in
      close_in ic;
      Ok s

let as_of = ref None

let ask question file =
  let code, out = Registry.run ~read_file ?as_of:!as_of question file in
  print_string out;
  exit code

(** Take `--as-of DATE` out of the arguments, wherever it stands. *)
let rec without_as_of = function
  | "--as-of" :: date :: rest ->
      as_of := Some date;
      without_as_of rest
  | x :: rest -> x :: without_as_of rest
  | [] -> []

let () =
  match without_as_of (List.tl (Array.to_list Sys.argv)) with
  | [ "check"; file ] -> ask Registry.Check file
  | [ "status"; file ] -> ask Registry.Status file
  | [ "next"; file ] -> ask Registry.Next file
  | [ "order"; file ] -> ask Registry.Order file
  | [ "waits"; file; name ] -> ask (Registry.Waits name) file
  | [ "holds"; file; name ] -> ask (Registry.Holds name) file
  | [ "story"; file; name ] -> ask (Registry.Story name) file
  | [ "propose"; file; plan ] -> ask (Registry.Propose plan) file
  | [ "show"; file ] -> ask (Registry.Show None) file
  | [ "ask"; file; set; text ] -> ask (Registry.Ask (set, text)) file
  | [ "show"; file; name ] -> ask (Registry.Show (Some name)) file
  | [ "domains" ] ->
      List.iter
        (fun name ->
          match Registry.find ~read:read_file ~dir:"." name with
          | Ok (module R) -> Printf.printf "%s: %s\n" R.name R.summary
          | Error _ -> ())
        (Registry.names ())
  | [ "domain"; name ] -> (
      (* A name, or the path of a domain's file. *)
      let dir, name =
        if Filename.check_suffix name ".domain" then
          ( Filename.dirname name,
            Filename.remove_extension (Filename.basename name) )
        else (".", name)
      in
      match Registry.find ~read:read_file ~dir name with
      | Ok (module R) -> print_string (R.describe ())
      | Error m ->
          print_string m;
          exit 2)
  | [ "version" ] -> Printf.printf "vivace %s\n" version
  | [] | [ "help" ] | [ "--help" ] -> print_string usage
  | _ ->
      print_string usage;
      exit 2
