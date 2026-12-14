(** The domains this build knows, and the commands that work on any of them. *)

module type RUNNER = sig
  val name : string
  val summary : string
  val describe : unit -> string
  val check : string -> (Pex.report, (int * string) list) result
end

let runner (module D : Domain.S) : (module RUNNER) =
  (module struct
    module P = Pex.Make (D)

    let name = D.name
    let summary = D.summary
    let describe = P.T.describe
    let check text = Result.map P.check (P.read text)
  end)

let domains : (module RUNNER) list =
  [ runner (module Trip); runner (module Website) ]

let find name =
  List.find_opt
    (fun (module R : RUNNER) ->
      R.name = String.lowercase_ascii (String.trim name))
    domains

let names () = List.map (fun (module R : RUNNER) -> R.name) domains

(** The domain a plan's text names on its `domain:` line. *)
let domain_of text =
  String.split_on_char '\n' text
  |> List.find_map (fun line ->
      let line = String.trim (Source.strip_comment line) in
      if
        String.length line > 7
        && String.lowercase_ascii (String.sub line 0 7) = "domain:"
      then Some (String.trim (String.sub line 7 (String.length line - 7)))
      else None)

(** Check a plan's text. The exit code is 0 when the plan is sound, 1 when it
    has problems, 2 when it could not be read. *)
let check_text text : int * string =
  match domain_of text with
  | None ->
      ( 2,
        Printf.sprintf
          "The plan does not say what it is about. Add a line `domain: NAME`; \
           the domains are: %s.\n"
          (String.concat ", " (names ())) )
  | Some d -> (
      match find d with
      | None ->
          ( 2,
            Printf.sprintf
              "There is no domain named \"%s\". The domains are: %s.\n" d
              (String.concat ", " (names ())) )
      | Some (module R) -> (
          match R.check text with
          | Ok report ->
              ((if Pex.has_problems report then 1 else 0), Pex.render report)
          | Error errors ->
              ( 2,
                Printf.sprintf "The plan could not be read (%s).\n\n%s"
                  (Pex.plural (List.length errors) "error" "errors")
                  (String.concat ""
                     (List.map
                        (fun (l, m) -> Printf.sprintf "  line %d: %s\n" l m)
                        errors)) )))
