(** The domains this build knows, and the commands that work on any of them. *)

type question =
  | Check
  | Status
  | Next
  | Order
  | Waits of string
  | Holds of string
  | Story of string
  | Propose of string  (** a new version of the plan, by its file *)

let unreadable what errors =
  ( 2,
    Printf.sprintf "The %s could not be read (%s).\n\n%s" what
      (Pex.plural (List.length errors) "error" "errors")
      (String.concat ""
         (List.map (fun (l, m) -> Printf.sprintf "  line %d: %s\n" l m) errors))
  )

module type RUNNER = sig
  val name : string
  val summary : string
  val describe : unit -> string

  val answer :
    question ->
    as_of:string option ->
    read:(string -> (string, string) result) ->
    dir:string ->
    plan:string ->
    history:string option ->
    int * string
end

let runner (module D : Domain.S) : (module RUNNER) =
  (module struct
    module P = Pex.Make (D)

    let name = D.name
    let summary = D.summary
    let describe = P.T.describe

    let answer q ~as_of ~read ~dir ~plan ~history =
      (* A version of the plan, from the file that names it. *)
      let load path =
        match read path with
        | Error m ->
            Error (Printf.sprintf "The plan %s could not be opened: %s" path m)
        | Ok text -> (
            match P.read text with
            | Ok p -> Ok p
            | Error ((line, m) :: rest) ->
                Error
                  (Printf.sprintf "The plan %s could not be read. Line %d: %s%s"
                     path line m
                     (if rest = [] then ""
                      else
                        Printf.sprintf " (and %s more; run `vivace check %s`)"
                          (Pex.plural (List.length rest) "error" "errors")
                          path))
            | Error [] -> Error "The plan could not be read.")
      in
      let version name =
        load
          (if Filename.is_relative name then Filename.concat dir name else name)
      in
      match (P.read plan, as_of) with
      | _, Some d when not (P.is_date d) ->
          ( 2,
            Printf.sprintf
              "`--as-of` takes a date as YYYY-MM-DD; \"%s\" is not one.\n" d )
      | _, Some _ when history = None ->
          ( 2,
            "`--as-of` needs a history: a plan alone has no dates. Give the \
             history file.\n" )
      | Error errors, _ -> unreadable "plan" errors
      | Ok p, _ -> (
          let state =
            match history with
            | None -> Ok (P.initial p)
            | Some text -> (
                match P.read_history p.things text with
                | Error errors -> Error (errors, true)
                | Ok h ->
                    Result.map_error
                      (fun e -> (e, false))
                      (P.replay ?as_of ~version p h))
          in
          match state with
          | Error (errors, more) ->
              let code, text = unreadable "history" errors in
              ( code,
                if more then
                  text
                  ^ "\n\
                     The names of ways and the order of events are checked \
                     once every line can be read, so more may follow.\n"
                else text )
          | Ok st -> (
              (* With a history, questions are asked of the plan in force
                 and of what is now true. *)
              let now = if history = None then p else P.plan_now st in
              let said = function
                | Ok text -> (0, text)
                | Error m -> (2, m ^ "\n")
              in
              let undecided = P.undecided st in
              match q with
              | Check ->
                  let r = P.check ~undecided now in
                  let r =
                    {
                      r with
                      items =
                        List.map
                          (fun m -> (Pex.Problem, m))
                          (P.stranded_notes st)
                        @ List.map (fun m -> (Pex.Happened, m)) st.broken
                        @ List.map (fun m -> (Pex.Open, m)) (P.decisions st)
                        @ r.items
                        @ List.map (fun m -> (Pex.Suggestion, m)) st.remarks;
                    }
                  in
                  ((if Pex.has_problems r then 1 else 0), Pex.render r)
              | Status ->
                  ( (if st.broken = [] && P.stranded st = [] then 0 else 1),
                    P.status st )
              | Next -> (0, P.next st)
              | Order -> (0, P.order ~finished:(P.finished st) ~undecided now)
              | Waits name -> said (P.waits ~undecided now name)
              | Holds name -> said (P.holds ~undecided now name)
              | Story name -> said (P.story st name)
              | Propose _ when history = None ->
                  ( 2,
                    "`propose` tries a new version of the plan against what \
                     has happened: give the history first, then the new plan.\n"
                  )
              | Propose path -> (
                  match load path with
                  | Error m -> (2, m ^ "\n")
                  | Ok b ->
                      let after, text = P.propose st ~version:path b in
                      let r =
                        P.check ~undecided:(P.undecided after)
                          (P.plan_now after)
                      in
                      ( (if Pex.has_problems r || P.stranded after <> [] then 1
                         else 0),
                        text ^ "\nThe plan as it would then stand\n\n"
                        ^ Pex.render r ))))
  end)

let domains : (module RUNNER) list =
  [ runner (module Trip); runner (module Website) ]

let find name =
  List.find_opt
    (fun (module R : RUNNER) ->
      R.name = String.lowercase_ascii (String.trim name))
    domains

let names () = List.map (fun (module R : RUNNER) -> R.name) domains

let starts_with prefix line =
  let n = String.length prefix in
  String.length line > n
  && String.lowercase_ascii (String.sub line 0 n) = prefix

let line_after prefix text =
  String.split_on_char '\n' text
  |> List.find_map (fun line ->
      let line = String.trim (Source.strip_comment line) in
      if starts_with prefix line then
        let n = String.length prefix in
        Some (String.trim (String.sub line n (String.length line - n)))
      else None)

(** Answer a question about the plan or the history in a file. A history names
    its plan, which is read from beside it. The exit code is 0 when all is well,
    1 when there are problems, 2 when something could not be read. *)
let run ~(read_file : string -> (string, string) result) ?as_of q path :
    int * string =
  match read_file path with
  | Error m -> (2, m ^ "\n")
  | Ok text -> (
      let loaded =
        if line_after "history of " text = None then Ok (text, None)
        else
          match line_after "plan:" text with
          | None ->
              Error
                "The history does not name its plan. Add a line `plan: FILE`."
          | Some file -> (
              let file =
                if Filename.is_relative file then
                  Filename.concat (Filename.dirname path) file
                else file
              in
              match read_file file with
              | Ok plan -> Ok (plan, Some text)
              | Error m ->
                  Error
                    (Printf.sprintf
                       "The history names the plan %s, which could not be \
                        opened: %s"
                       file m))
      in
      match loaded with
      | Error m -> (2, m ^ "\n")
      | Ok (plan, history) -> (
          match line_after "domain:" plan with
          | None ->
              ( 2,
                Printf.sprintf
                  "The plan does not say what it is about. Add a line `domain: \
                   NAME`; the domains are: %s.\n"
                  (String.concat ", " (names ())) )
          | Some d -> (
              match find d with
              | None ->
                  ( 2,
                    Printf.sprintf
                      "There is no domain named \"%s\". The domains are: %s.\n"
                      d
                      (String.concat ", " (names ())) )
              | Some (module R) ->
                  R.answer q ~as_of ~read:read_file ~dir:(Filename.dirname path)
                    ~plan ~history)))
