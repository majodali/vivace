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
  | Show of string option  (** a system, or one of its elements *)
  | Ask of string * string  (** an example set, and a question of it *)

let unreadable what errors =
  ( 2,
    Printf.sprintf "The %s could not be read (%s).\n\n%s" what
      (Pex.plural (List.length errors) "error" "errors")
      (String.concat ""
         (List.map
            (fun (l, m) -> Printf.sprintf "  %s: %s\n" (System.where l) m)
            errors)) )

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
              (* With a history, questions are asked of the state; without
                 one, of the plan alone. *)
              let plain = history = None in
              let said = function
                | Ok text -> (0, text)
                | Error m -> (2, m ^ "\n")
              in
              match q with
              | Check ->
                  let r = if plain then P.check p else P.check_now st in
                  let r =
                    if plain then
                      {
                        r with
                        items =
                          List.map
                            (fun m -> (Pex.Problem, m))
                            (P.limits_that_wait p)
                          @ r.items;
                      }
                    else r
                  in
                  let r =
                    if plain then r
                    else { r with title = r.title ^ ", " ^ P.as_of st }
                  in
                  let r =
                    {
                      r with
                      items =
                        List.map
                          (fun m -> (Pex.Problem, m))
                          (P.stranded_notes st)
                        @ List.map
                            (fun m -> (Pex.Problem, m))
                            (P.limits_to_fix st)
                        @ List.map (fun m -> (Pex.Happened, m)) st.broken
                        @ List.map
                            (fun m -> (Pex.Happened, m))
                            (P.limits st).done_late
                        @ List.map (fun m -> (Pex.Open, m)) (P.decisions st)
                        @ r.items
                        @ List.map
                            (fun m -> (Pex.Suggestion, m))
                            (P.limits st).wishes
                        @ List.map
                            (fun m -> (Pex.Suggestion, m))
                            (P.unseen_work st)
                        @ List.map
                            (fun m -> (Pex.Suggestion, m))
                            (st.remarks @ P.near_texts st);
                    }
                  in
                  ((if Pex.has_problems r then 1 else 0), Pex.render r)
              | Status ->
                  ( (if P.stranded st = [] && P.limits_to_fix st = [] then 0
                     else 1),
                    P.status st )
              | Next -> (0, P.next st)
              | Order -> (0, if plain then P.order p else P.order_now st)
              | Waits name ->
                  said (if plain then P.waits p name else P.waits_now st name)
              | Holds name ->
                  said (if plain then P.holds p name else P.holds_now st name)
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
                      let r = P.check_now after in
                      ( (if Pex.has_problems r || P.stranded after <> [] then 1
                         else 0),
                        text ^ "\nThe plan as it would then stand\n\n"
                        ^ Pex.render r ))
              | Ask _ ->
                  ( 2,
                    "`ask` puts a question to an example set of a data model.\n"
                  )
              | Show _ ->
                  ( 2,
                    "`show` is asked of a system. Of a plan, ask `status`, \
                     `next`, `order`, `waits`, `holds` or `story`.\n" )))
  end)

type resolver =
  read:(string -> (string, string) result) ->
  dir:string ->
  string ->
  (string * string) option
(** Where a domain's document comes from. A resolver is given the folder of the
    plan and the name the plan uses, and answers with the document's text and a
    word on where it was found. Resolvers are tried in order. This is the seam
    of D18: a configured resolver (a registry, a repository, a service) is one
    more entry in the list. *)

let beside : resolver =
 fun ~read ~dir name ->
  (* The file's name is matched without regard to capitals, as the name is. *)
  let want = String.lowercase_ascii name ^ ".domain" in
  let files =
    try
      List.filter
        (fun f -> String.lowercase_ascii f = want)
        (Array.to_list (Sys.readdir dir))
    with Sys_error _ -> []
  in
  let file = match files with [ f ] -> f | _ -> name ^ ".domain" in
  let path = Filename.concat dir file in
  match read path with Ok text -> Some (text, path) | Error _ -> None

let shipped : resolver =
 fun ~read:_ ~dir:_ name ->
  Option.map
    (fun text -> (text, "shipped with the tool"))
    (List.assoc_opt name Shipped.all)

let resolvers : resolver list ref = ref [ beside; shipped ]
let names () = List.map fst Shipped.all

(** The model of the domain a name stands for. *)
let model ?(extra = "") ~read ~dir name :
    (Model.checked * string, string) result =
  let name = String.lowercase_ascii (String.trim name) in
  match List.find_map (fun (r : resolver) -> r ~read ~dir name) !resolvers with
  | None ->
      Error
        (Printf.sprintf
           "There is no domain named \"%s\". The domains shipped with the tool \
            are: %s. A domain of your own is a file %s.domain beside the file \
            that names it.\n"
           name
           (String.concat ", " (names ()))
           name)
  | Some (text, where) -> (
      match Model.read (text ^ extra) with
      | Error errors ->
          Error
            (snd
               (unreadable (Printf.sprintf "domain %s (%s)" name where) errors))
      | Ok c when String.lowercase_ascii c.model.name <> name ->
          Error
            (Printf.sprintf
               "The domain found for \"%s\" (%s) calls itself \"%s\". The name \
                in its `domain:` line and the name a plan uses must be the \
                same.\n"
               name where c.model.name)
      | Ok c -> Ok (c, where))

let find ~read ~dir name : ((module RUNNER), string) result =
  match model ~read ~dir name with
  | Error m -> Error m
  | Ok (c, where) when c.problems <> [] ->
      Error
        (Printf.sprintf
           "The domain %s (%s) has %s, so a plan about it cannot be read. The \
            first: %s%s\n"
           c.model.name where
           (Pex.plural (List.length c.problems) "problem" "problems")
           (List.hd c.problems)
           (if Sys.file_exists where then
              Printf.sprintf " Run `vivace check %s` for all of them." where
            else ""))
  | Ok (c, _) -> Ok (runner (Model.domain c.model))

let system_domain ~read_file ~dir name ~extra =
  (* The system's own facts are read as more facts of its domain. *)
  let own_fault () =
    extra <> ""
    &&
    match model ~read:read_file ~dir name with
    | Ok (c, _) -> c.problems = []
    | Error _ -> false
  in
  let strip m =
    match String.rindex_opt m '[' with
    | Some i when i > 0 -> String.trim (String.sub m 0 i)
    | _ -> m
  in
  match model ~extra ~read:read_file ~dir name with
  | Error m when own_fault () ->
      Error ("The system's own `facts:` could not be read with its domain. " ^ m)
  | Error m -> Error m
  | Ok (c, _) when c.problems <> [] && own_fault () ->
      Error
        (Printf.sprintf "The system's own `facts:` do not fit its domain %s: %s"
           c.model.name
           (strip (List.hd c.problems)))
  | Ok (c, where) when c.problems <> [] ->
      Error
        (Printf.sprintf
           "The domain %s (%s) has problems, so a system about it cannot be \
            read. The first: %s"
           c.model.name where (List.hd c.problems))
  | Ok (c, _) -> Ok (Model.domain c.model)

(* What a system is given of the data model it names. *)
let store_of ?(k = 1) (d : Data.t) : System.store =
  System.
    {
      dname = d.name;
      records =
        List.map
          (fun (r : Data.record) -> (r.rname, r.plural, r.record_of))
          d.records;
      repos =
        List.map
          (fun (p : Data.repo) ->
            ( p.pname,
              List.map
                (fun n ->
                  match Data.find_record d.records n with
                  | Some r -> r.plural
                  | None -> n)
                p.stores,
              p.offers ))
          d.repos;
      loose =
        List.filter_map
          (fun (r : Data.record) -> if r.key = [] then Some r.rname else None)
          d.records;
      typed = Data.type_words d;
      meanings =
        List.map
          (fun (m : Data.meaning) -> (m.mfact, m.mcond, m.mline))
          d.meanings;
      points =
        List.map
          (fun (r : Data.record) ->
            ( r.rname,
              List.filter_map
                (fun (f : Data.field) ->
                  match Data.bare f.ty with
                  | Data.Record n | Data.Private n ->
                      Some (f.fname, n, f.optional)
                  | _ -> None)
                r.fields ))
          d.records;
      operations = List.map (System.in_model k) d.operations;
    }

(* A data model's operations are checked by the reader of a system's (debt
   H14): as those of one component that stores every record and offers
   every operation. What is said of a line of the data model is the data
   model's problem; the rest is of the stand-in and is dropped. *)
let operation_problems ~read_file ~dir ~domain_name (d : Data.t) : string list =
  if d.operations = [] then []
  else
    let text =
      String.concat "\n"
        ([ "system Check" ]
        @ (match domain_name with Some n -> [ "domain: " ^ n ] | None -> [])
        @ [
            "data: " ^ d.name;
            "components:";
            "  the data model: stands for whoever keeps it";
            "    keeps: "
            ^ String.concat ", "
                (List.filter_map
                   (fun (r : Data.record) ->
                     if r.key = [] then None else Some r.plural)
                   d.records);
            "    can:";
          ]
        @ List.filter_map
            (fun (o : Source.node) ->
              let s = String.trim o.text in
              let k = String.length s in
              let s =
                if k > 0 && s.[k - 1] = ':' then
                  String.trim (String.sub s 0 (k - 1))
                else s
              in
              if
                List.exists (fun (p : Data.repo) -> List.mem s p.offers) d.repos
              then None
              else Some ("      " ^ s))
            d.operations
        (* Each repository it defines, as a component that implements it:
           its operations are held to what it stores (D65). *)
        @ List.concat_map
            (fun (p : Data.repo) ->
              [
                "  " ^ p.pname ^ ": a repository of the data model";
                "    implements: " ^ p.pname;
              ])
            d.repos)
      ^ "\n"
    in
    let mine line = line > System.data_lines in
    let said line m =
      Printf.sprintf "%s [line %d]" m (line - System.data_lines)
    in
    match
      System.read
        ~domain:(system_domain ~read_file ~dir)
        ~data:(fun _ -> Ok (store_of d))
        text
    with
    | Error errors ->
        List.filter_map
          (fun (l, m) -> if mine l then Some (said l m) else None)
          (List.sort compare errors)
    | Ok c ->
        let tail = " of the data model]" in
        let ends_with m =
          let n = String.length m and k = String.length tail in
          n >= k && String.sub m (n - k) k = tail
        in
        List.filter_map
          (fun m ->
            if ends_with m then
              Some (String.sub m 0 (String.length m - String.length tail) ^ "]")
            else None)
          c.problems
        @ List.filter_map
            (fun (l, m) -> if mine l then Some (said l m) else None)
            (List.sort compare (fst (Run.all c.system d)))

let starts_with prefix line =
  let n = String.length prefix in
  String.length line > n
  && String.lowercase_ascii (String.sub line 0 n) = prefix

(** What follows [prefix] on the first line of the file's top level that begins
    with it. A line indented under another is not at the top. *)
let line_after prefix text =
  String.split_on_char '\n' text
  |> List.find_map (fun raw ->
      let line = String.trim (Source.strip_comment raw) in
      if raw <> "" && (raw.[0] = ' ' || raw.[0] = '\t') then None
      else if starts_with prefix line then
        let n = String.length prefix in
        Some (String.trim (String.sub line n (String.length line - n)))
      else None)

(** A history is a file whose first line begins `history of`. *)
let is_history text =
  String.split_on_char '\n' text
  |> List.find_map (fun raw ->
      let line = String.trim (Source.strip_comment raw) in
      if line = "" then None else Some (starts_with "history of " line))
  |> Option.value ~default:false

(** A domain document has kinds or facts at its top and is not a plan. *)
let is_domain text =
  let has p =
    List.exists
      (fun line ->
        starts_with p (Source.strip_comment line) || String.trim line = p)
      (String.split_on_char '\n' text)
  in
  (has "facts:" || has "kinds:") && not (has "plan ")

(** A system document begins `system NAME`. *)
let is_system text =
  List.exists
    (fun line -> starts_with "system " (Source.strip_comment line))
    (String.split_on_char '\n' text)
  && line_after "plan " text = None

(** A data model begins `data NAME`. *)
let is_data text =
  List.exists
    (fun line -> starts_with "data " (Source.strip_comment line))
    (String.split_on_char '\n' text)
  && line_after "plan " text = None
  && not (is_system text)

(** Answer a question about a plan, a history or a domain in a file. A history
    names its plan, which is read from beside it. The exit code is 0 when all is
    well, 1 when there are problems that can be fixed, 2 when something could
    not be read. *)
let run ~(read_file : string -> (string, string) result) ?as_of q path :
    int * string =
  match read_file path with
  | Error m -> (2, m ^ "\n")
  | Ok text -> (
      let loaded =
        if not (is_history text) then Ok (text, None)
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
      | Ok (text, None) when is_data text -> (
          let dir = Filename.dirname path in
          let kinds =
            Option.map
              (fun name ->
                match model ~read:read_file ~dir name with
                | Error m -> Error (String.trim m)
                | Ok (c, _) ->
                    let (module D : Domain.S) = Model.domain c.model in
                    Ok D.kinds)
              (line_after "domain:" text)
          in
          let fact =
            Option.bind (line_after "domain:" text) (fun name ->
                match model ~read:read_file ~dir name with
                | Error _ -> None
                | Ok (c, _) -> Some (System.fact_form (Model.domain c.model)))
          in
          (* The facts of the domain the data model gives no meaning. *)
          let unmeant (d : Data.t) =
            match (fact, line_after "domain:" text) with
            | Some form, Some name -> (
                match model ~read:read_file ~dir name with
                | Error _ -> ""
                | Ok (c, _) ->
                    let (module D : Domain.S) = Model.domain c.model in
                    let key t = Result.to_option (Result.map fst (form t)) in
                    let meant =
                      List.filter_map
                        (fun (m : Data.meaning) -> key m.mfact)
                        d.meanings
                    in
                    let without =
                      List.filter_map
                        (fun (f : D.fact Domain.form) ->
                          if not f.shown then None
                          else
                            match key f.yes with
                            | Some k when not (List.mem k meant) -> Some f.yes
                            | _ -> None)
                        D.forms
                    in
                    if without = [] then ""
                    else
                      "\n\
                       Facts of the domain with no meaning here, so never \
                       checked on the records\n"
                      ^ String.concat ""
                          (List.map (fun f -> "  " ^ f ^ "\n") without))
            | _ -> ""
          in
          match (q, Data.read ?kinds ?fact text) with
          | (Check | Show _), Error errors -> unreadable "data model" errors
          | Check, Ok c ->
              let c =
                if c.problems <> [] then c
                else
                  {
                    c with
                    problems =
                      operation_problems ~read_file ~dir
                        ~domain_name:(line_after "domain:" text)
                        c.data;
                  }
              in
              ((if c.problems = [] then 0 else 1), Data.report c)
          | Show None, Ok c -> (0, Data.show c.data ^ unmeant c.data)
          | Show (Some name), Ok c -> (
              match Data.show_one c.data name with
              | Ok text -> (0, text)
              | Error m -> (2, m ^ "\n"))
          | Ask _, Error errors -> unreadable "data model" errors
          | Ask (set, text), Ok c -> (
              match Data.ask c.data set text with
              | Ok text -> (0, text)
              | Error m -> (2, m ^ "\n"))
          | _ ->
              ( 2,
                "This file is a data model. `vivace check` checks it, and \
                 `vivace show FILE [NAME]` shows it or one of its records or \
                 example sets; the other commands are asked of a plan or a \
                 history.\n" ))
      | Ok (text, None) when is_system text -> (
          let dir = Filename.dirname path in
          let domain = system_domain ~read_file ~dir in
          (* The data model a system names is a file beside it that calls
             itself that. *)
          let found_data : Data.t option ref = ref None in
          (* Every data model read for this system, in order: the system's
             own and those its components name (D62). *)
          let loaded : Data.t list ref = ref [] in
          System.model_names := [];
          let data name : (System.store, string) result =
            let want = String.lowercase_ascii (String.trim name) in
            let files =
              try
                List.sort compare
                  (List.filter
                     (fun f -> Filename.check_suffix f ".data")
                     (Array.to_list (Sys.readdir dir)))
              with Sys_error _ -> []
            in
            let named f =
              match read_file (Filename.concat dir f) with
              | Ok text when is_data text -> (
                  match line_after "data " text with
                  | Some n when String.lowercase_ascii n = want -> Some (f, text)
                  | _ -> None)
              | _ -> None
            in
            match
              match List.filter_map named files with
              | _ :: _ :: _ as several -> `Several (List.map fst several)
              | [ one ] -> `One one
              | [] -> `None
            with
            | `Several fs ->
                Error
                  (Printf.sprintf
                     "%d files beside this system call themselves the data \
                      model \"%s\": %s. A name is one model's; rename one."
                     (List.length fs) name (String.concat ", " fs))
            | `None ->
                Error
                  (Printf.sprintf
                     "There is no data model named \"%s\" beside this system. \
                      A data model is a file ending in .data that begins `data \
                      %s`.%s"
                     name name
                     (match
                        List.filter_map
                          (fun f ->
                            match read_file (Filename.concat dir f) with
                            | Ok text -> line_after "data " text
                            | Error _ -> None)
                          files
                      with
                     | [] -> ""
                     | l -> " Found here: " ^ String.concat ", " l ^ "."))
            | `One (f, text) -> (
                let kinds =
                  Option.map
                    (fun name ->
                      match model ~read:read_file ~dir name with
                      | Error m -> Error (String.trim m)
                      | Ok (c, _) ->
                          let (module D : Domain.S) = Model.domain c.model in
                          Ok D.kinds)
                    (line_after "domain:" text)
                in
                let fact =
                  Option.bind (line_after "domain:" text) (fun name ->
                      match model ~read:read_file ~dir name with
                      | Error _ -> None
                      | Ok (c, _) ->
                          Some (System.fact_form (Model.domain c.model)))
                in
                let where = Filename.concat dir f in
                match Data.read ?kinds ?fact text with
                | Error _ ->
                    Error
                      (Printf.sprintf
                         "The data model %s could not be read. Run `vivace \
                          check %s`."
                         name where)
                | Ok c when c.problems <> [] ->
                    Error
                      (Printf.sprintf
                         "The data model %s has problems, so a system that \
                          keeps it cannot be read. Run `vivace check %s`."
                         c.data.name where)
                | Ok c -> (
                    let rec index i = function
                      | [] -> None
                      | (x : Data.t) :: _ when x.name = c.data.name -> Some i
                      | _ :: rest -> index (i + 1) rest
                    in
                    match index 1 !loaded with
                    | Some k -> Ok (store_of ~k c.data)
                    | None ->
                        loaded := !loaded @ [ c.data ];
                        System.model_names :=
                          List.map (fun (x : Data.t) -> x.name) !loaded;
                        if !found_data = None then found_data := Some c.data;
                        Ok (store_of ~k:(List.length !loaded) c.data)))
          in
          (* Scenarios are run once the system and its data are read. *)
          let read =
            match System.read ~domain ~data text with
            | Error e -> Error e
            | Ok c -> (
                match !found_data with
                | None ->
                    Ok
                      ( (if c.system.scenarios = [] then c
                         else
                           {
                             c with
                             problems =
                               c.problems
                               @ [
                                   "A scenario runs against the records of a \
                                    data model, and the system names none. Add \
                                    `data: NAME` near the top.";
                                 ];
                           }),
                        [] )
                | Some d ->
                    let d =
                      (* The system's own, where it names one. *)
                      match
                        List.find_opt
                          (fun (x : Data.t) -> Some x.name = c.system.data)
                          !loaded
                      with
                      | Some x -> x
                      | None -> d
                    in
                    Run.models :=
                      List.filter_map
                        (fun (p : System.participant) ->
                          Option.bind p.model (fun m ->
                              Option.map
                                (fun x -> (String.lowercase_ascii p.pname, x))
                                (List.find_opt
                                   (fun (x : Data.t) -> x.name = m)
                                   !loaded)))
                        c.system.participants;
                    let problems, results = Run.all c.system d in
                    Ok
                      ( {
                          c with
                          problems =
                            c.problems
                            @ List.map
                                (fun (line, m) ->
                                  Printf.sprintf "%s [%s]" m (System.where line))
                                (List.sort compare problems);
                        },
                        results ))
          in
          match (q, read) with
          | (Check | Show _), Error errors -> unreadable "system" errors
          | Check, Ok (c, results) ->
              ( (if c.problems = [] then 0 else 1),
                System.report c
                ^
                if results = [] then ""
                else if
                  List.exists
                    (fun (r : Run.result) -> System.starts "not run:" r.ended)
                    results
                then
                  Printf.sprintf
                    "Scenarios: %d, not run while a condition or a body has a \
                     problem.\n"
                    (List.length results)
                else
                  Printf.sprintf "Scenarios: %d run, %d as expected.\n"
                    (List.length results)
                    (List.length
                       (List.filter
                          (fun (r : Run.result) ->
                            r.problems = []
                            && not (System.starts "not run" r.ended))
                          results))
                  ^
                  (* What no scenario ran is not tested, and is said. *)
                  let never =
                    List.concat_map
                      (fun (p : System.participant) ->
                        List.filter_map
                          (fun (o : System.operation) ->
                            if
                              o.body <> []
                              && not
                                   (List.exists
                                      (fun (r : Run.result) ->
                                        List.mem (p.pname, o.oname) r.ran)
                                      results)
                            then
                              Some
                                (Printf.sprintf "`%s` of %s" o.oname
                                   (System.quoted p.pname))
                            else None)
                          p.can)
                      c.system.participants
                  in
                  let each f =
                    List.concat_map
                      (fun (p : System.participant) ->
                        List.concat_map (f p) p.can)
                      c.system.participants
                  in
                  let unreached =
                    each (fun p (o : System.operation) ->
                        if o.guards = [] then []
                        else
                          List.filter_map
                            (fun e ->
                              if
                                List.exists
                                  (fun (r : Run.result) ->
                                    List.mem
                                      (p.pname, o.oname, System.lower e)
                                      r.reached)
                                  results
                              then None
                              else
                                Some
                                  (Printf.sprintf "%s of `%s`" (System.quoted e)
                                     o.oname))
                            o.oends)
                  in
                  let unmeant =
                    each (fun _ (o : System.operation) ->
                        List.filter_map
                          (fun (line, text) ->
                            if
                              List.exists
                                (fun (l, t, _, _, _) -> l = line && t = text)
                                o.checks
                            then None
                            else
                              Some (Printf.sprintf "`%s` of `%s`" text o.oname))
                          o.makes)
                  in
                  (* A meaning, and no body to bring it about. *)
                  let bodiless =
                    each (fun _ (o : System.operation) ->
                        if o.body <> [] then []
                        else
                          List.map
                            (fun (_, text, _, _, _) ->
                              Printf.sprintf "`%s` of `%s`" text o.oname)
                            o.checks)
                  in
                  let line what l =
                    if l = [] then ""
                    else Printf.sprintf "%s: %s.\n" what (String.concat "; " l)
                  in
                  (* Of an activity some scenario runs: the `when` blocks
                     beneath its steps that none went into (D52, 6). *)
                  let run_of (a : System.activity) =
                    List.exists
                      (fun (r : Run.result) ->
                        System.lower r.activity = System.lower a.aname)
                      results
                  in
                  let no_scenario =
                    List.filter_map
                      (fun (a : System.activity) ->
                        if run_of a then None else Some (System.quoted a.aname))
                      c.system.activities
                  in
                  let blocks =
                    List.concat_map
                      (fun (a : System.activity) ->
                        if not (run_of a) then []
                        else
                          List.concat_map
                            (fun (st : System.step) ->
                              List.filter_map
                                (fun (b : System.branch) ->
                                  if
                                    List.exists
                                      (fun (r : Run.result) ->
                                        List.mem b.bline r.entered)
                                      results
                                  then None
                                  else
                                    Some
                                      (Printf.sprintf
                                         "`when %s:` of %s (line %d)" b.bname
                                         (System.quoted a.aname) b.bline))
                                st.whens)
                            a.steps)
                      c.system.activities
                  in
                  if
                    List.exists
                      (fun (r : Run.result) -> r.problems <> [])
                      results
                    || c.problems <> []
                  then
                    "What the scenarios leave untested is said once nothing is \
                     a problem and each is as expected.\n"
                  else
                    line "Activities no scenario runs" no_scenario
                    ^ line "`when` blocks no scenario went into" blocks
                    ^ line "Run by no scenario, so what they do is not tested"
                        never
                    ^ line "Endings no scenario reached" unreached
                    ^ line
                        "Made true with no meaning in the data model, so not \
                         checked"
                        unmeant
                    ^ line
                        "Made true by an operation with no body, so taken on \
                         its word and not checked"
                        bodiless )
          | Show None, Ok (c, results) ->
              ( 0,
                System.show c.system
                ^
                if results = [] then ""
                else
                  "\nScenarios\n"
                  ^ String.concat ""
                      (List.map
                         (fun (r : Run.result) ->
                           Printf.sprintf "  %s: of %s, from %s; ended %s%s\n"
                             r.sname r.activity r.from r.ended
                             (if r.problems = [] then ""
                              else ", not as expected"))
                         results) )
          | Show (Some name), Ok (c, results) -> (
              match
                List.find_opt
                  (fun (r : Run.result) ->
                    String.lowercase_ascii r.sname
                    = String.lowercase_ascii (String.trim name))
                  results
              with
              | Some r -> ((if r.problems = [] then 0 else 1), Run.show r)
              | None -> (
                  match System.show_one c.system name with
                  | Ok text -> (0, text)
                  | Error m -> (2, m ^ "\n")))
          | _ ->
              ( 2,
                "This file is a system. `vivace check` checks it, and `vivace \
                 show FILE [NAME]` shows it or one of its participants or \
                 activities; the other commands are asked of a plan or a \
                 history.\n" ))
      | Ok (text, None) when is_domain text -> (
          match (q, Model.read text) with
          | Check, Error errors -> unreadable "domain" errors
          | Check, Ok c -> ((if c.problems = [] then 0 else 1), Model.report c)
          | _ ->
              ( 2,
                "This file is a domain. `vivace check` checks it, and `vivace \
                 domain NAME` shows it; the other commands are asked of a plan \
                 or a history.\n" ))
      | Ok (plan, history) -> (
          let dir = Filename.dirname path in
          match line_after "domain:" plan with
          | None ->
              ( 2,
                Printf.sprintf
                  "The plan does not say what it is about. Add a line `domain: \
                   NAME`; the domains shipped with the tool are: %s.\n"
                  (String.concat ", " (names ())) )
          | Some d -> (
              match find ~read:read_file ~dir d with
              | Error m -> (2, m)
              | Ok (module R) ->
                  R.answer q ~as_of ~read:read_file ~dir ~plan ~history)))
