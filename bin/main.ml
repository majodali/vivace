open Vivace

let usage =
  "vivace: check plans written in the Planning/Execution notation\n\n\
  \  vivace check FILE     read a plan and report what is wrong and what is open\n\
  \  vivace domains        list the domains a plan can be about\n\
  \  vivace domain NAME    show a domain's kinds of thing and its facts\n\
  \  vivace version\n\n\
   check exits with 0 when the plan is sound (it may still have open parts),\n\
   1 when it has problems, 2 when it could not be read.\n"

let read_file path =
  let ic = open_in_bin path in
  let s = really_input_string ic (in_channel_length ic) in
  close_in ic;
  s

let () =
  match List.tl (Array.to_list Sys.argv) with
  | [ "check"; file ] -> (
      match read_file file with
      | exception Sys_error m ->
          prerr_endline m;
          exit 2
      | text ->
          let code, out = Registry.check_text text in
          print_string out;
          exit code)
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
