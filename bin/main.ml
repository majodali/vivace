open Vivace

let usage =
  "vivace: plans, and what has happened to them, in the Planning/Execution \
   notation\n\n\
  \  vivace check FILE          report what is wrong and what is open\n\
  \  vivace status FILE         where every outcome stands, and what is true\n\
  \  vivace next FILE           what can start now, and what needs a decision\n\
  \  vivace order FILE          the work in stages\n\
  \  vivace waits FILE OUTCOME  what an outcome waits on, and why\n\
  \  vivace holds FILE OUTCOME  what an outcome holds up, and why\n\
  \  vivace story FILE OUTCOME  what has happened for an outcome, in order\n\
  \  vivace propose HISTORY PLAN\n\
  \                             what a new version of the plan would change\n\
  \  vivace domains             list the domains a plan can be about\n\
  \  vivace domain NAME         show a domain's kinds of thing and its facts\n\
  \  vivace version\n\n\
   FILE is a plan, or a history that names its plan. Given a history, every\n\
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
  | [ "domains" ] ->
      List.iter
        (fun (module R : Registry.RUNNER) ->
          Printf.printf "%s: %s\n" R.name R.summary)
        Registry.domains
  | [ "domain"; name ] -> (
      match Registry.find name with
      | Some (module R) -> print_string (R.describe ())
      | None ->
          Printf.printf
            "There is no domain named \"%s\". The domains are: %s.\n" name
            (String.concat ", " (Registry.names ()));
          exit 2)
  | [ "version" ] -> Printf.printf "vivace %s\n" version
  | [] | [ "help" ] | [ "--help" ] -> print_string usage
  | _ ->
      print_string usage;
      exit 2
