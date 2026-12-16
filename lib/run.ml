(** Scenarios: an activity of a system run against an example set of its data
    model, step by step, with what is expected afterwards. The first functional
    test of a system (D33, D45). Operation bodies are written in a plain form
    for now (D46): the semantics first, the words later. *)

let lower = String.lowercase_ascii
let quoted = System.quoted
let starts = System.starts
let after = System.after

type result = {
  sname : string;
  sline : int;
  activity : string;
  from : string;
  trace : string list;  (** what happened, a line to a step *)
  ended : string;  (** how the activity ended *)
  expects : (string * string * bool) list;
      (** what was expected, what it was, and whether they agree *)
  problems : (int * string) list;
  ran : (string * string) list;
      (** the operations whose body ran: the participant and the sentence *)
  reached : (string * string * string) list;
      (** the endings operations came to: participant, sentence, ending *)
}

let ( let* ) = Result.bind

let find_sub s w from =
  let n = String.length s and k = String.length w in
  let rec go i =
    if i + k > n then None
    else if String.sub s i k = w then Some i
    else go (i + 1)
  in
  go from

let record_of_prefix (d : Data.t) text =
  (* The record a text begins with, longest name first. *)
  let t = lower (Data.strip_article (String.trim text)) in
  List.find_map
    (fun (r : Data.record) ->
      List.find_map
        (fun n ->
          let n = lower n in
          if t = n then Some (r, "")
          else if starts (n ^ " ") t then
            Some
              ( r,
                String.trim
                  (String.sub
                     (Data.strip_article (String.trim text))
                     (String.length n)
                     (String.length t - String.length n)) )
          else None)
        [ r.plural; r.rname ])
    (List.sort
       (fun (a : Data.record) b ->
         compare (String.length b.rname) (String.length a.rname))
       d.records)

(** How one record is named in a body: by the slot that holds it, or by its
    record and what identifies it. *)
type target = Held of Expr.t | Keyed of Data.record * Expr.t

type sets = (string * Expr.t) list

(** One line of a body, read. *)
type statement =
  | Add of Data.record * sets
  | Add_to of Data.record * Expr.t * string * sets
      (** to a list held inside another record *)
  | Change of target * sets
  | Change_every of Expr.t * sets
  | Remove of target
  | Remove_every of Expr.t
  | Give of Expr.t

let statement (d : Data.t) (n : Source.node) : (statement, string) Stdlib.result
    =
  let t = String.trim n.text in
  let head, inline =
    (* The colon that ends the head stands outside slots and quotes. *)
    let depth = ref 0 and quote = ref false and at = ref None in
    String.iteri
      (fun i c ->
        if c = '"' then quote := not !quote
        else if not !quote then
          if c = '{' then incr depth
          else if c = '}' then decr depth
          else if c = ':' && !depth = 0 && !at = None then at := Some i)
      t;
    match !at with
    | Some i ->
        ( String.trim (String.sub t 0 i),
          String.trim (String.sub t (i + 1) (String.length t - i - 1)) )
    | None -> (t, "")
  in
  let sets () =
    let rec go acc = function
      | [] -> Ok (List.rev acc)
      | a :: rest -> (
          match find_sub a " = " 0 with
          | Some i ->
              let* e =
                Expr.parse (String.sub a (i + 3) (String.length a - i - 3))
              in
              go ((String.trim (String.sub a 0 i), e) :: acc) rest
          | None ->
              Error
                (Printf.sprintf
                   "%s does not set a field. Write `FIELD = VALUE`." (quoted a))
          )
    in
    go []
      (List.filter
         (fun x -> x <> "")
         (Data.split_top "," inline
         @ List.map (fun (c : Source.node) -> String.trim c.text) n.children))
  in
  let no_record what =
    Error
      (Printf.sprintf "%s does not begin with a record of %s. Its records: %s."
         (quoted what) d.name
         (String.concat ", "
            (List.map (fun (r : Data.record) -> r.rname) d.records)))
  in
  let target what =
    let what = String.trim what in
    if starts "{" what then
      let* e = Expr.parse what in
      Ok (Held e)
    else
      match record_of_prefix d what with
      | Some (r, key) when key <> "" ->
          let* e = Expr.parse key in
          Ok (Keyed (r, e))
      | Some (r, _) ->
          Error
            (Printf.sprintf
               "%s does not say which %s. Name it by the slot that holds it \
                (`{%s}`) or by what identifies it (`%s KEY`)."
               (quoted what) r.rname r.rname r.rname)
      | None -> no_record what
  in
  let rows what =
    let* e = Expr.parse what in
    match e with
    | Expr.Word p -> Ok (Expr.Rows (p, None))
    | Expr.Rows _ -> Ok e
    | _ ->
        Error
          (Printf.sprintf
             "%s does not say which records: `every RECORDS where CONDITION`."
             (quoted what))
  in
  if starts "give " t then
    let* e = Expr.parse (after "give" t) in
    Ok (Give e)
  else if starts "add " head then
    match record_of_prefix d (after "add" head) with
    | Some (r, "") ->
        let* sets = sets () in
        Ok (Add (r, sets))
    | Some (r, rest) when starts "to " rest -> (
        let* e = Expr.parse (after "to" rest) in
        let* sets = sets () in
        match e with
        | Expr.Dot (base, f) -> Ok (Add_to (r, base, f, sets))
        | _ ->
            Error
              (Printf.sprintf
                 "`add %s to` is followed by the list it is added to, a field \
                  of a record: `add %s to {RECORD}.FIELD: ...`."
                 r.rname r.rname))
    | _ -> no_record (after "add" head)
  else if starts "change every " head then
    let* r = rows (after "change every" head) in
    let* sets = sets () in
    Ok (Change_every (r, sets))
  else if starts "change " head then
    let* tg = target (after "change" head) in
    let* sets = sets () in
    Ok (Change (tg, sets))
  else if starts "remove every " t then
    let* r = rows (after "remove every" t) in
    Ok (Remove_every r)
  else if starts "remove " t then
    let* tg = target (after "remove" t) in
    Ok (Remove tg)
  else
    Error
      (Printf.sprintf
         "%s is not a line of a body. A body has `add RECORD: FIELD = VALUE, \
          ...`, `add RECORD to {RECORD}.FIELD: ...`, `change {RECORD}: FIELD = \
          VALUE`, `change RECORD KEY: ...`, `change every RECORDS where \
          CONDITION: ...`, `remove {RECORD}`, `remove RECORD KEY`, `remove \
          every RECORDS where CONDITION` and `give VALUE`."
         (quoted t))

(** What is wrong with a line of a body, with nothing run, and the record it
    touches. *)
let statement_faults ?(maybe = []) (d : Data.t) slots (stmt : statement) :
    (string * Data.record) option * string list =
  let faults = ref [] in
  let fault m = if not (List.mem m !faults) then faults := !faults @ [ m ] in
  let check row e =
    let s, fs = Expr.check d slots row e in
    List.iter fault fs;
    s
  in
  let set_faults what (r : Data.record) ~adding (sets : sets) =
    List.iter
      (fun (f, e) ->
        (* A value that is also words of the language: said once, alone. *)
        let both =
          match Expr.find_field r f with
          | Some x -> (
              match Expr.fits d r x e Expr.Unknown with
              | Some m when Expr.reads_two_ways m -> Some m
              | _ -> None)
          | None -> None
        in
        match both with
        | Some m -> fault m
        | None -> (
            let s = check None e in
            match Expr.find_field r f with
            | None -> fault (Expr.no_field r f)
            | Some x
              when (not x.optional)
                   &&
                   match e with
                   | Expr.Slot sl -> List.mem (lower sl) maybe
                   | _ -> false ->
                fault
                  (Printf.sprintf
                     "%s may be left out of a step, and %s of %s is never \
                      missing: its type does not say `if any`."
                     (Expr.written e) (quoted x.fname) (Data.article r.rname))
            | Some x -> (
                (if not adding then
                   match Data.change_fault r x with
                   | Some m -> fault m
                   | None -> ());
                match Expr.fits d r x e s with Some m -> fault m | None -> ())))
      sets;
    if adding then
      List.iter
        (fun (x : Data.field) ->
          match Data.bare x.ty with
          | Data.Back _ | Data.Open _ | Data.Bad | Data.List _ | Data.Set _
          | Data.Map _ ->
              ()
          | _ ->
              if
                (not x.optional) && x.numbered = None
                && not
                     (List.exists (fun (f, _) -> lower f = lower x.fname) sets)
              then
                fault
                  (Printf.sprintf
                     "`%s` does not set %s, which is never missing." what
                     (quoted x.fname)))
        r.fields
  in
  let target = function
    | Held e -> (
        match check None e with
        | Expr.Ty t -> (
            match Data.bare t with
            | Data.Record n when Data.keyed d.records n ->
                Data.find_record d.records n
            | _ ->
                fault
                  (Printf.sprintf
                     "%s does not hold a record that is identified, so it \
                      cannot be changed or removed by name."
                     (quoted (Expr.written e)));
                None)
        | _ -> None)
    | Keyed (r, e) ->
        ignore (check None e);
        if r.key = [] then
          fault
            (Printf.sprintf
               "%s is not identified by anything, so one cannot be named. Use \
                `every %s where CONDITION`."
               (String.capitalize_ascii (Data.article r.rname))
               r.plural);
        Some r
  in
  let rows e = match check None e with Expr.Recs r -> Some r | _ -> None in
  let touched =
    match stmt with
    | Give e ->
        ignore (check None e);
        None
    | Add (r, sets) ->
        set_faults ("add " ^ r.rname) r ~adding:true sets;
        Some ("adds", r)
    | Add_to (r, base, f, sets) -> (
        set_faults ("add " ^ r.rname) r ~adding:true sets;
        (match check None (Expr.Dot (base, f)) with
        | Expr.Ty t -> (
            match Data.bare t with
            | Data.List (Data.Record m | Data.Private m)
            | Data.Set (Data.Record m | Data.Private m)
              when lower m = lower r.rname ->
                ()
            | t ->
                fault
                  (Printf.sprintf
                     "%s is %s, not a list of %s, so %s cannot be added to it."
                     (quoted (Expr.written (Expr.Dot (base, f))))
                     (Data.held d.records t) r.plural (Data.article r.rname)))
        | _ -> ());
        match check None base with
        | Expr.Ty t -> (
            match Data.bare t with
            | Data.Record n ->
                Option.map
                  (fun r -> ("changes", r))
                  (Data.find_record d.records n)
            | _ -> None)
        | _ -> None)
    | Change (tg, sets) ->
        let r = target tg in
        Option.iter (fun r -> set_faults "change" r ~adding:false sets) r;
        Option.map (fun r -> ("changes", r)) r
    | Change_every (e, sets) ->
        let r = rows e in
        Option.iter (fun r -> set_faults "change" r ~adding:false sets) r;
        Option.map (fun r -> ("changes", r)) r
    | Remove tg -> Option.map (fun r -> ("removes", r)) (target tg)
    | Remove_every e -> Option.map (fun r -> ("removes", r)) (rows e)
  in
  (touched, !faults)

let set_to vs =
  ": "
  ^ String.concat ", "
      (List.map
         (fun (f, v) ->
           f ^ " = "
           ^
           match v with
           | Some (Data.One s) -> if String.contains s ',' then quoted s else s
           | None -> "missing"
           | Some _ -> "...")
         vs)

(** Run one line of a body. Gives the state after, what was done in words, and
    what the operation gives back if this line says. *)
let exec (d : Data.t) (env : Expr.env) (n : Source.node) :
    (Data.state * string list * Expr.bound option, string) Stdlib.result =
  let st = env.st in
  let* stmt = statement d n in
  let values (r : Data.record) (sets : sets) =
    let rec go acc = function
      | [] -> Ok (List.rev acc)
      | (f, e) :: rest -> (
          match Expr.find_field r f with
          | None -> Error (Expr.no_field r f)
          | Some x ->
              let* v = Expr.eval_value env e in
              go ((x.fname, v) :: acc) rest)
    in
    go [] sets
  in
  let find = function
    | Held e -> (
        let* r = Expr.eval env e in
        match r with
        | Expr.V (t, Some (Data.One k)) -> (
            match Data.bare t with
            | Data.Record n -> (
                let r = Option.get (Data.find_record d.records n) in
                match Expr.find_row env r k with
                | Some row -> Ok (r, row)
                | None ->
                    Error
                      (Printf.sprintf "There is no %s %s." r.rname (quoted k)))
            | _ ->
                Error
                  (Printf.sprintf "%s does not hold a record."
                     (quoted (Expr.written e))))
        | _ ->
            Error
              (Printf.sprintf "%s does not hold a record."
                 (quoted (Expr.written e))))
    | Keyed (r, e) -> (
        let* v = Expr.eval_value env e in
        match v with
        | Some (Data.One k) -> (
            match Expr.find_row env r k with
            | Some row -> Ok (r, row)
            | None ->
                Error
                  (Printf.sprintf "There is no %s %s." r.rname
                     (quoted (Data.norm_key k))))
        | _ ->
            Error
              (Printf.sprintf "%s does not name a record."
                 (quoted (Expr.written e))))
  in
  let rows e =
    let* r = Expr.eval env e in
    match r with
    | Expr.R (r, rows) -> Ok (r, rows)
    | _ -> Error (Printf.sprintf "%s is not records." (quoted (Expr.written e)))
  in
  let present vs =
    List.filter_map (fun (f, v) -> Option.map (fun v -> (f, v)) v) vs
  in
  match stmt with
  | Give e -> (
      let* r = Expr.eval env e in
      match r with
      | Expr.V (t, v) -> Ok (st, [], Some (t, v))
      | Expr.B b ->
          Ok
            ( st,
              [],
              Some
                ( Data.Simple Data.Yes_no,
                  Some (Data.One (if b then "yes" else "no")) ) )
      | Expr.R _ ->
          Error
            (Printf.sprintf "%s is records; an operation gives one value."
               (quoted (Expr.written e))))
  | Add (r, sets) ->
      let* vs = values r sets in
      let* st, row = Data.add d.records st r (present vs) in
      Ok
        ( st,
          [ "added " ^ Data.name_of r row ^ set_to vs ],
          if r.key = [] then None
          else
            Some
              (Data.Record r.rname, Some (Data.One (Data.key_text r row.values)))
        )
  | Add_to (r, base, f, sets) -> (
      let* o, row = find (Held base) in
      let* vs = values r sets in
      let vs = present vs in
      (* What is held inside is checked as it is written. *)
      let fault =
        List.find_map
          (fun (x : Data.field) ->
            match (Data.bare x.ty, List.assoc_opt x.fname vs) with
            | (Data.Simple _ as t), Some (Data.One s) ->
                Data.literal_fault (quoted x.fname) t s
            | ( ( Data.Back _ | Data.Open _ | Data.Bad | Data.List _
                | Data.Set _ | Data.Map _ ),
                _ ) ->
                None
            | _, None when not x.optional ->
                Some
                  (Printf.sprintf "%s has no %s, which is never missing."
                     (String.capitalize_ascii (Data.article r.rname))
                     (quoted x.fname))
            | _ -> None)
          r.fields
      in
      match (fault, Expr.find_field o f) with
      | Some m, _ -> Error m
      | None, None -> Error (Expr.no_field o f)
      | None, Some x ->
          let had =
            match List.assoc_opt x.fname row.values with
            | Some (Data.Many l) -> l
            | _ -> []
          in
          let* st, row =
            Data.change d.records st o row
              [
                (x.fname, Some (Data.Many (had @ [ Data.Inside (r.rname, vs) ])));
              ]
          in
          Ok
            ( st,
              [
                Printf.sprintf "added %s to %s of %s%s" (Data.article r.rname)
                  (quoted x.fname) (Data.name_of o row)
                  (set_to (List.map (fun (f, v) -> (f, Some v)) vs));
              ],
              None ))
  | Change (tg, sets) ->
      let* r, row = find tg in
      let* vs = values r sets in
      let* st, row = Data.change d.records st r row vs in
      Ok (st, [ "changed " ^ Data.name_of r row ^ set_to vs ], None)
  | Change_every (e, sets) ->
      let* r, found = rows e in
      let* vs = values r sets in
      let rec each st said = function
        | [] -> Ok (st, said, None)
        | row :: rest ->
            let* st, row = Data.change d.records st r row vs in
            each st
              (said @ [ "changed " ^ Data.name_of r row ^ set_to vs ])
              rest
      in
      each st [] found
  | Remove tg ->
      let* r, row = find tg in
      let* st, also = Data.remove d.records st r row in
      Ok (st, ("removed " ^ Data.name_of r row) :: also, None)
  | Remove_every e ->
      let* r, found = rows e in
      let rec each st said = function
        | [] -> Ok (st, said, None)
        | row :: rest ->
            if not (List.memq row (Data.rows_in st r.rname)) then
              each st said rest
            else
              let* st, also = Data.remove d.records st r row in
              each st (said @ (("removed " ^ Data.name_of r row) :: also)) rest
      in
      each st [] found

(** A value on one line: a record held inside by its fields. *)
let rec plainly = function
  | Data.One x -> x
  | Data.Many [] | Data.Pairs [] -> "none"
  | Data.Many vs -> String.concat ", " (List.map plainly vs)
  | Data.Inside (_, fs) ->
      "("
      ^ String.concat "; " (List.map (fun (f, v) -> f ^ " = " ^ plainly v) fs)
      ^ ")"
  | Data.Pairs ps ->
      String.concat ", " (List.map (fun (k, v) -> k ^ " = " ^ plainly v) ps)

let simple_of = function
  | "number" -> Data.Simple Data.Number
  | "date" -> Data.Simple Data.Date
  | "yes or no" -> Data.Simple Data.Yes_no
  | _ -> Data.Simple Data.Text

(** The type of each slot of an operation. *)
let slot_types (d : Data.t) (o : System.operation) =
  List.map
    (fun sl ->
      ( lower sl,
        match List.assoc_opt sl o.plains with
        | Some (_ as w) -> simple_of w
        | None -> (
            match Data.find_record d.records sl with
            | Some r -> Data.Record r.rname
            | None -> Data.Bad) ))
    o.slots

(** A fact of the domain written by its words where a condition stands: the
    condition the data model says it means, in its place (D51). Each thing the
    fact speaks of is a slot (`{copy}`) or, in a scenario, a thing by its name
    (`the copy`). A text with no fact in it comes back as it is. *)
let expand (d : Data.t) text : (string, string) Stdlib.result =
  if d.meanings = [] then Ok text
  else
    let n = String.length text in
    let low = lower text in
    (* Cut at `and` and `or` outside quotes and brackets. *)
    let cuts =
      let depth = ref 0 and quoted_now = ref false in
      let out = ref [] in
      let i = ref 0 in
      while !i < n do
        (match text.[!i] with
        | '"' -> quoted_now := not !quoted_now
        | ('(' | '{') when not !quoted_now -> incr depth
        | (')' | '}') when not !quoted_now -> decr depth
        | ' ' when (not !quoted_now) && !depth = 0 ->
            List.iter
              (fun w ->
                let k = String.length w in
                if !i + k <= n && String.sub low !i k = w then
                  out := (!i, k) :: !out)
              [ " and "; " or " ]
        | _ -> ());
        incr i
      done;
      List.rev !out
    in
    let pieces =
      let rec go from = function
        | [] -> [ (String.sub text from (n - from), "") ]
        | (i, k) :: rest ->
            (String.sub text from (i - from), String.sub text i k)
            :: go (i + k) rest
      in
      go 0 cuts
    in
    let slot_of fill =
      let f = String.trim fill in
      let m = String.length f in
      if m > 2 && f.[0] = '{' && f.[m - 1] = '}' then
        Some (String.trim (String.sub f 1 (m - 2)))
      else if starts "the " f then Some (after "the " f)
      else None
    in
    let read piece =
      List.concat_map
        (fun (m : Data.meaning) ->
          List.concat_map
            (fun (tpl, so) ->
              if tpl = "" then []
              else
                match System.template tpl with
                | Error _ -> []
                | Ok (words, kinds) ->
                    List.filter_map
                      (fun fills ->
                        let names = List.map slot_of fills in
                        if List.mem None names then None
                        else
                          Some
                            ( m,
                              so,
                              List.combine (List.map lower kinds)
                                (List.map Option.get names) ))
                      (System.all_cuts words piece))
            [ (m.mfact, true); (m.mdenial, false) ])
        d.meanings
      |> List.sort_uniq compare
    in
    let put (m : Data.meaning) pairs =
      (* Each `{KIND}` of the meaning becomes the slot that stands for it. *)
      let c = m.mcond in
      let b = Buffer.create (String.length c) in
      let k = String.length c in
      let rec go i =
        if i < k then
          match (c.[i], String.index_from_opt c i '}') with
          | '{', Some j -> (
              let name =
                lower (String.trim (String.sub c (i + 1) (j - i - 1)))
              in
              match List.assoc_opt name pairs with
              | Some slot ->
                  Buffer.add_string b ("{" ^ slot ^ "}");
                  go (j + 1)
              | None ->
                  Buffer.add_char b c.[i];
                  go (i + 1))
          | ch, _ ->
              Buffer.add_char b ch;
              go (i + 1)
      in
      go 0;
      Buffer.contents b
    in
    let rec each acc = function
      | [] -> Ok (String.concat "" (List.rev acc))
      | (piece, sep) :: rest -> (
          let body = String.trim piece in
          let denied, body =
            if starts "not " body then (true, after "not " body)
            else (false, body)
          in
          match read body with
          | [] -> each ((piece ^ sep) :: acc) rest
          | [ (m, so, pairs) ] ->
              if
                match Expr.parse body with
                | Ok (Expr.Word _) | Error _ -> false
                | Ok _ -> true
              then
                Error
                  (Printf.sprintf
                     "%s can be read two ways: as the fact `%s`, and as a \
                      condition of the plain form. Nothing is chosen between \
                      them."
                     (quoted body) m.mfact)
              else
                let c = "(" ^ put m pairs ^ ")" in
                let c = if so then c else "not " ^ c in
                let c = if denied then "not " ^ c else c in
                each ((" " ^ c ^ " " ^ sep) :: acc) rest
          | (m, _, _) :: (m2, _, _) :: _ ->
              Error
                (Printf.sprintf
                   "%s can be read as more than one fact: `%s`, `%s`. Nothing \
                    is chosen between them."
                   (quoted body) m.mfact m2.mfact))
    in
    Result.map String.trim (each [] pieces)

(** A condition as written, with any fact in it given its meaning, read. *)
let read_cond (d : Data.t) text : (Expr.t, string) Stdlib.result =
  match expand d text with
  | Error m -> Error m
  | Ok c -> (
      match Expr.parse c with
      | Error m when c = text ->
          let plain =
            List.exists (String.contains text) [ '='; '<'; '>'; '('; '!' ]
          in
          Error
            (if plain then
               m
               ^ " A fact of the domain stands by its words only between `and` \
                  and `or`, with a slot or a thing for each kind it speaks of; \
                  not after `where`."
             else
               Printf.sprintf
                 "%s is not a condition of the plain form, and the data model \
                  gives no fact written so a meaning. If it is a fact of the \
                  domain, say what it means under `facts:` in the data model; \
                  then it can stand here by its words."
                 (quoted text))
      | r -> r)

(** What can be seen wrong in the bodies before anything is run. *)
let static (s : System.t) (d : Data.t) : (int * string) list =
  let problems = ref [] in
  let problem line m = problems := !problems @ [ (line, m) ] in
  List.iter
    (fun (p : System.participant) ->
      List.iter
        (fun (o : System.operation) ->
          let slots = slot_types d o in
          List.iter
            (fun (e, line, cond) ->
              if not (List.exists (fun x -> lower x = lower e) o.oends) then
                problem line
                  (Printf.sprintf
                     "`%s when:` names an ending that `%s` does not have%s." e
                     o.oname
                     (if o.oends = [] then ": it has no `ends:`"
                      else " (" ^ String.concat ", " o.oends ^ ")"));
              match read_cond d cond with
              | Error m -> problem line m
              | Ok c -> (
                  let sort, faults = Expr.check d slots None c in
                  List.iter (problem line) faults;
                  match sort with
                  | Expr.Truth | Expr.Unknown -> ()
                  | _ ->
                      problem line
                        (Printf.sprintf
                           "%s is not a condition. A condition compares two \
                            values (`=`, `!=`, `<`, `<=`, `>`, `>=`), or is \
                            `... is empty`, `... is missing`, `... includes \
                            ...` or `exists(...)`, as `exists(loans where copy \
                            = {copy})`."
                           (quoted cond))))
            o.guards;
          List.iter
            (fun (n : Source.node) ->
              match statement d n with
              | Error m -> problem n.line m
              | Ok stmt -> (
                  let touched, faults =
                    statement_faults
                      ~maybe:(List.map lower o.optional)
                      d slots stmt
                  in
                  List.iter (problem n.line) faults;
                  match touched with
                  | Some (verb, r) ->
                      let repo =
                        List.find_opt
                          (fun (x : Data.repo) -> List.mem r.rname x.keeps)
                          d.repos
                      in
                      if
                        not
                          (match repo with
                          | Some x ->
                              List.exists
                                (fun k -> lower k = lower x.pname)
                                p.keeps
                          | None -> false)
                      then
                        problem n.line
                          (Printf.sprintf
                             "`%s` %s %s, and %s does not keep the repository \
                              they are in%s."
                             o.oname verb r.plural (quoted p.pname)
                             (match repo with
                             | Some x -> " (" ^ quoted x.pname ^ ")"
                             | None -> ": no repository keeps them"))
                  | None -> ()))
            o.body)
        p.can)
    s.participants;
  !problems

exception Over of string

(** Run one scenario. *)
let scenario (s : System.t) (d : Data.t) (n : Source.node) : result =
  let sname = after "scenario" n.text in
  let sname =
    let k = String.length sname in
    if k > 0 && sname.[k - 1] = ':' then
      String.trim (String.sub sname 0 (k - 1))
    else sname
  in
  let sname = if starts ":" sname then after ":" sname else sname in
  let problems = ref [] in
  let problem line m = problems := !problems @ [ (line, m) ] in
  let line_of key =
    List.find_map
      (fun (c : Source.node) ->
        match System.colon c.text with
        | k, Some v when lower k = key -> Some (c.line, v)
        | _ -> None)
      n.children
  in
  let activity_name = Option.map snd (line_of "of") in
  let from_name = Option.map snd (line_of "from") in
  let today = Option.map snd (line_of "today") in
  (match today with
  | Some t when not (Data.is_date t) ->
      problem n.line
        (Printf.sprintf
           "`today:` is a date, written YYYY-MM-DD, and %s is not one."
           (quoted t))
  | _ -> ());
  (* A scenario of one operation: the unit beneath an activity (D48, 4). *)
  let single =
    Option.bind (line_of "of operation") (fun (line, sentence) ->
        let norm x =
          String.concat " "
            (List.filter
               (fun w -> w <> "")
               (String.split_on_char ' ' (lower x)))
        in
        match
          List.concat_map
            (fun (p : System.participant) ->
              List.filter_map
                (fun (o : System.operation) ->
                  if norm o.oname = norm sentence then Some (p, o) else None)
                p.can)
            s.participants
        with
        | [ found ] -> Some (line, found)
        | [] ->
            problem line
              (Printf.sprintf
                 "`of operation: %s` names nothing a participant of this \
                  system can do. Write the sentence as it stands under `can:`, \
                  slots and all.%s"
                 sentence
                 (System.closest sentence
                    (List.concat_map
                       (fun (p : System.participant) ->
                         List.map (fun (o : System.operation) -> o.oname) p.can)
                       s.participants)));
            None
        | many ->
            problem line
              (Printf.sprintf
                 "`%s` is something %s can do, each in its own way. A scenario \
                  of one operation cannot yet say whose is meant."
                 sentence
                 (String.concat " and "
                    (List.map
                       (fun ((p : System.participant), _) -> quoted p.pname)
                       many)));
            None)
  in
  (match (single, activity_name) with
  | Some (line, _), Some _ ->
      problem line
        "A scenario runs an activity (`of:`) or one operation (`of \
         operation:`), not both."
  | _ -> ());
  let activity =
    match single with
    | Some (line, (p, o)) ->
        let record sl = not (List.mem_assoc sl o.plains) in
        let stp : System.step =
          {
            sline = line;
            from = "the scenario";
            verb = System.Asks;
            towards = p.pname;
            content =
              (let rec join ws xs =
                 match (ws, xs) with
                 | w :: ws, x :: xs -> w ^ "the " ^ lower x ^ join ws xs
                 | [ w ], [] -> w
                 | _ -> ""
               in
               join o.words o.slots);
            formal = false;
            op = Some o.oname;
            fills = List.map (fun sl -> "the " ^ lower sl) o.slots;
            given = None;
            carries = [];
            ends = o.oends;
            whens =
              List.map
                (fun e ->
                  System.{ bname = e; bline = line; body = []; finish = Stops })
                (match o.oends with _ :: rest -> rest | [] -> []);
          }
        in
        Some
          System.
            {
              aname = o.oname;
              aline = line;
              note = "";
              starter = None;
              goal = "";
              body = [ Step stp ];
              steps = [ stp ];
              concerns =
                List.filter_map
                  (fun sl ->
                    if record sl then
                      Some Domain.{ kind = sl; name = "the " ^ lower sl }
                    else None)
                  o.slots;
              bound = [];
              needs = [];
              achieves = [];
            }
    | None ->
        Option.bind activity_name (fun a ->
            List.find_opt
              (fun (x : System.activity) -> lower x.aname = lower a)
              s.activities)
  in
  let activity_name =
    match (single, activity) with
    | Some _, Some a -> Some a.aname
    | _ -> activity_name
  in
  let example =
    Option.bind from_name (fun e ->
        List.find_opt
          (fun (x : Data.example) -> lower x.ename = lower e)
          d.examples)
  in
  (match (activity_name, activity) with
  | None, _ ->
      if line_of "of operation" = None then
        problem n.line
          "A scenario says what it runs: `of: ACTIVITY`, or `of operation: \
           SENTENCE` for one thing a participant can do."
  | Some a, None ->
      problem n.line
        (Printf.sprintf "`of: %s` names no activity of this system.%s" a
           (System.closest a
              (List.map (fun (x : System.activity) -> x.aname) s.activities)))
  | _ -> ());
  (match (from_name, example) with
  | None, _ ->
      problem n.line
        "A scenario says which records it begins with: `from: EXAMPLE SET`, an \
         example set of the data model."
  | Some e, None ->
      problem n.line
        (Printf.sprintf "`from: %s` names no example set of %s.%s" e d.name
           (System.closest e
              (List.map (fun (x : Data.example) -> x.ename) d.examples)))
  | _ -> ());
  let st = ref (match example with Some e -> e.rows | None -> []) in
  let things = ref [] in
  let choices = ref [] in
  let later = ref [] in
  let plain_ref = ref (fun (_ : string) -> (None : string option)) in
  let trace = ref [] in
  let ran = ref [] in
  let reached = ref [] in
  let say m = trace := !trace @ [ m ] in
  let record_for kind =
    List.find_opt
      (fun (r : Data.record) ->
        (match r.record_of with
          | Some k -> lower k = lower kind
          | None -> false)
        || lower r.rname = lower kind)
      d.records
  in
  (* What the scenario says of the things and of the choices. *)
  List.iter
    (fun (c : Source.node) ->
      match System.colon c.text with
      | k, Some v when starts "the " k -> (
          match activity with
          | None -> ()
          | Some a -> (
              match
                List.find_opt
                  (fun (x : Domain.thing) -> lower x.name = lower k)
                  a.concerns
              with
              | None ->
                  (* Not a thing: a plain value some step speaks of. *)
                  later :=
                    (fun () ->
                      match !plain_ref k with
                      | Some w -> (
                          let v = Data.unquote v in
                          match
                            Data.literal_fault (quoted k) (simple_of w) v
                          with
                          | _ when lower v = "missing" ->
                              (* No value: for a field that is `if any`. *)
                              things :=
                                !things @ [ (lower k, (simple_of w, None)) ]
                          | Some m -> problem c.line m
                          | None ->
                              things :=
                                !things
                                @ [
                                    (lower k, (simple_of w, Some (Data.One v)));
                                  ])
                      | None ->
                          problem c.line
                            (Printf.sprintf
                               "%s is not something %s concerns at its \
                                start%s, nor a plain value one of its steps \
                                gives an operation."
                               (quoted k) (quoted a.aname)
                               (if a.concerns = [] then ""
                                else
                                  " (it concerns "
                                  ^ String.concat ", "
                                      (List.map
                                         (fun (x : Domain.thing) -> x.name)
                                         a.concerns)
                                  ^ ")")))
                    :: !later
              | Some x -> (
                  match record_for x.kind with
                  | None ->
                      problem c.line
                        (Printf.sprintf
                           "No record of %s is a record of the kind %s, so %s \
                            cannot be one of its records."
                           d.name (quoted x.kind) (quoted k))
                  | Some r ->
                      let key = Data.norm_key v in
                      let have =
                        List.map
                          (fun (row : Data.row) -> Data.key_text r row.values)
                          (Data.rows_in !st r.rname)
                      in
                      if example <> None && not (List.mem key have) then
                        problem c.line
                          (Printf.sprintf "There is no %s %s in %s.%s%s" r.rname
                             (quoted key)
                             (quoted (Option.value from_name ~default:""))
                             (if have = [] then ""
                              else
                                " There are: " ^ String.concat ", " have ^ ".")
                             (System.closest key have))
                      else
                        things :=
                          !things
                          @ [
                              ( lower k,
                                (Data.Record r.rname, Some (Data.One key)) );
                            ])))
      | k, Some v when String.length k > 8 && Data.ends_with " chooses" k ->
          choices :=
            !choices
            @ [
                ( lower (String.trim (String.sub k 0 (String.length k - 8))),
                  v,
                  c.line );
              ]
      | k, _
        when List.mem (lower k)
               [ "of"; "of operation"; "from"; "today"; "expect" ] ->
          ()
      | _ ->
          problem c.line
            (Printf.sprintf
               "I can't read %s in a scenario. Its lines are `of: ACTIVITY` or \
                `of operation: SENTENCE`, `from: EXAMPLE SET`, `today: DATE`, \
                `the THING: KEY` for each thing the activity concerns, `the \
                NAME: VALUE` for a plain value a step gives, `WHO chooses: \
                WAY`, and `expect:`."
               (quoted c.text)))
    n.children;
  let op_of (stp : System.step) =
    match stp.op with
    | None -> None
    | Some name ->
        Option.bind
          (List.find_opt
             (fun (p : System.participant) -> p.pname = stp.towards)
             s.participants)
          (fun p ->
            List.find_opt (fun (o : System.operation) -> o.oname = name) p.can)
  in
  (* A plain value the steps speak of by name, and its type. *)
  let plain_named k =
    match activity with
    | None -> None
    | Some a ->
        List.find_map
          (fun (stp : System.step) ->
            match op_of stp with
            | Some o when List.length o.slots = List.length stp.fills ->
                List.find_map
                  (fun (slot, fill) ->
                    match List.assoc_opt slot o.plains with
                    | Some w when fill = lower k -> Some w
                    | _ -> None)
                  (List.combine o.slots stp.fills)
            | _ -> None)
          a.steps
  in
  plain_ref := plain_named;
  List.iter (fun f -> f ()) (List.rev !later);
  let ended = ref "" in
  (match activity with
  | Some a when example <> None && !problems = [] -> (
      let number (stp : System.step) =
        let rec go i = function
          | [] -> 0
          | (x : System.step) :: rest ->
              if x.sline = stp.sline then i else go (i + 1) rest
        in
        go 1 a.steps
      in
      let finish (b : System.branch) why =
        match b.finish with
        | System.Stops -> raise (Over ("stopped, " ^ why))
        | System.Goes_to name -> raise (Over ("goes to " ^ name))
        | System.Continues -> ()
        | System.Unsaid -> raise (Over ("stopped, " ^ why))
      in
      let rec items l = List.iter item l
      and item = function
        | System.Step stp -> step stp
        | System.Choice (line, who, ways) -> (
            match List.find_opt (fun (w, _, _) -> w = lower who) !choices with
            | None ->
                problem n.line
                  (Printf.sprintf
                     "%s chooses at line %d, and the scenario does not say \
                      which way: add `%s chooses: WAY` (%s)."
                     who line who
                     (String.concat ", "
                        (List.map (fun (b : System.branch) -> b.bname) ways)));
                raise (Over "not run to its end")
            | Some ((_, way, cline) as c) -> (
                choices := List.filter (fun x -> x != c) !choices;
                match
                  List.find_opt
                    (fun (b : System.branch) -> lower b.bname = lower way)
                    ways
                with
                | None ->
                    problem cline
                      (Printf.sprintf "%s cannot choose %s here. The ways: %s."
                         who (quoted way)
                         (String.concat ", "
                            (List.map (fun (b : System.branch) -> b.bname) ways)));
                    raise (Over "not run to its end")
                | Some b ->
                    say (Printf.sprintf "%s chooses: %s" who b.bname);
                    items b.body;
                    if b.finish <> System.Unsaid then finish b b.bname))
        | System.Repeat (_, who, until, body) ->
            say (Printf.sprintf "%s repeats until %s (run once)" who until);
            items body
        | System.Any_order (_, body) -> items body
        | System.Does (_, name) -> (
            match
              List.find_opt
                (fun (x : System.activity) -> lower x.aname = lower name)
                s.activities
            with
            | Some x ->
                say ("does: " ^ x.aname);
                items x.body
            | None -> ())
      and step (stp : System.step) =
        let num = number stp in
        let head =
          Printf.sprintf "%d. %s %s %s: %s" num stp.from
            (System.verb_word stp.verb)
            stp.towards stp.content
        in
        let the_op = op_of stp in
        match the_op with
        | None ->
            say (head ^ "  (words: nothing is run)");
            (* With nothing to run, a step ends in its ordinary way. *)
            ()
        | Some o -> (
            (* Said, and the run goes on. *)
            let wrong m =
              problem stp.sline
                (Printf.sprintf "In the scenario %s, step %d: %s" (quoted sname)
                   num m)
            in
            let fail m =
              problem stp.sline
                (Printf.sprintf "In the scenario %s, step %d: %s" (quoted sname)
                   num m);
              say (head ^ "  !! " ^ m);
              raise (Over "not run to its end")
            in
            if List.length o.slots <> List.length stp.fills then
              fail
                (Printf.sprintf
                   "the step's words do not fill the slots of `%s`." o.oname);
            let bounds =
              List.map2
                (fun slot fill ->
                  let left_out () =
                    match List.assoc_opt slot o.plains with
                    | Some w -> (simple_of w, None)
                    | None -> (
                        match Data.find_record d.records slot with
                        | Some r -> (Data.Record r.rname, None)
                        | None -> (Data.Bad, None))
                  in
                  match
                    (List.assoc_opt fill !things, List.assoc_opt slot o.plains)
                  with
                  | _ when fill = "" -> left_out ()
                  | None, _
                    when single <> None && List.mem slot o.optional
                         && Data.unquote fill = fill ->
                      (* Of one operation, an optional slot with no line. *)
                      left_out ()
                  | Some b, _ -> b
                  | None, Some w ->
                      (* A plain value may be written in the step itself. *)
                      let v = Data.unquote fill in
                      let t = simple_of w in
                      if
                        (w = "text" && v <> fill)
                        || (w <> "text" && Data.literal_fault "" t v = None)
                      then (t, Some (Data.One v))
                      else if starts "the " fill then
                        fail
                          (Printf.sprintf
                             "the scenario does not say what %s is. Add `%s: \
                              VALUE`."
                             (quoted fill) fill)
                      else
                        fail
                          (Printf.sprintf
                             "{%s} of `%s` takes %s, and %s is not one. Write \
                              the value in the step%s, or name it (`the %s`) \
                              and give it in the scenario (`the %s: VALUE`)."
                             slot o.oname
                             (if w = "text" then "text" else Data.article w)
                             (quoted fill)
                             (if w = "text" then ", in quotes" else "")
                             slot slot)
                  | None, None ->
                      fail
                        (Printf.sprintf
                           "the scenario does not say which record %s is. Add \
                            `%s: KEY`."
                           (quoted fill) fill))
                o.slots stp.fills
            in
            let slots =
              List.rev
                (List.fold_left2
                   (fun acc sl b ->
                     if List.mem_assoc (lower sl) acc then acc
                     else (lower sl, b) :: acc)
                   [] o.slots bounds)
            in
            let env () : Expr.env = { d; st = !st; slots; today; row = None } in
            let ordinary = match o.oends with e :: _ -> Some e | [] -> None in
            let ending =
              List.find_map
                (fun (e, _, cond) ->
                  match
                    Result.bind (read_cond d cond) (Expr.eval_truth (env ()))
                  with
                  | Ok true -> Some e
                  | Ok false -> None
                  | Error m -> fail m)
                o.guards
            in
            let is_ordinary =
              match (ending, ordinary) with
              | None, _ -> true
              | Some e, Some x -> lower e = lower x
              | Some _, None -> false
            in
            let ending =
              match ending with Some e -> Some e | None -> ordinary
            in
            (match ending with
            | Some e -> reached := (stp.towards, o.oname, lower e) :: !reached
            | None -> ());
            let done_ = ref [] and gave = ref None in
            if is_ordinary then (
              if o.body <> [] then ran := (stp.towards, o.oname) :: !ran;
              let before = !st in
              List.iter
                (fun (b : Source.node) ->
                  match exec d (env ()) b with
                  | Ok (st', said, g) ->
                      st := st';
                      done_ := !done_ @ said;
                      if g <> None then gave := g
                  | Error m ->
                      st := before;
                      fail (Printf.sprintf "`%s` was refused. %s" o.oname m))
                o.body;
              (* What it says it makes true, where the data model says what
                 that means in the records. *)
              let spoken text =
                List.fold_left2
                  (fun t sl fill ->
                    let w = "{" ^ sl ^ "}" in
                    let rec go t =
                      match find_sub (lower t) (lower w) 0 with
                      | None -> t
                      | Some i ->
                          String.sub t 0 i ^ fill
                          ^ go
                              (String.sub t
                                 (i + String.length w)
                                 (String.length t - i - String.length w))
                    in
                    go t)
                  text o.slots stp.fills
              in
              List.iter
                (fun (_, text, so, cond, pairs) ->
                  let text = spoken text in
                  (* A slot the sentence has not: the record the body gave. *)
                  let text =
                    match (stp.given, String.index_opt text '{') with
                    | Some name, Some i -> (
                        match String.index_from_opt text i '}' with
                        | Some j ->
                            String.sub text 0 i ^ name
                            ^ String.sub text (j + 1)
                                (String.length text - j - 1)
                        | None -> text)
                    | _ -> text
                  in
                  let slots =
                    List.filter_map
                      (fun (k, x) ->
                        match (List.assoc_opt x slots, !gave) with
                        | Some b, _ -> Some (k, b)
                        | None, Some ((t, _) as b)
                          when match Data.bare t with
                               | Data.Record n -> lower n = x
                               | _ -> false ->
                            (* What the body gave: the record it added. *)
                            Some (k, b)
                        | None, _ -> None)
                      pairs
                  in
                  match
                    Result.bind (Expr.parse cond)
                      (Expr.eval_truth
                         { d; st = !st; slots; today; row = None })
                  with
                  | Ok b when b = so -> done_ := !done_ @ [ "so: " ^ text ]
                  | Ok _ ->
                      wrong
                        (Printf.sprintf
                           "`%s` says it makes true `%s`, and after what it \
                            does that is not so in the records: `%s` is %s."
                           o.oname text cond
                           (if so then "not so" else "so"))
                  | Error m -> wrong m)
                (if o.body = [] then [] else o.checks);
              match stp.given with
              | Some name -> (
                  match !gave with
                  | Some b ->
                      things := (name, b) :: List.remove_assoc name !things
                  | None ->
                      fail
                        (Printf.sprintf
                           "the step names its answer %s, and the body of `%s` \
                            gives nothing: it adds no identified record and \
                            has no `give`."
                           (quoted name) o.oname))
              | None -> ());
            say
              (head
              ^ (match ending with Some e -> "  -> " ^ e | None -> "")
              ^ (if o.body = [] && o.guards = [] then
                   "  (no body: nothing is run)"
                 else "")
              ^
              if !done_ = [] then ""
              else "\n       " ^ String.concat "; " !done_);
            match ending with
            | None -> ()
            | Some e -> (
                match
                  List.find_opt
                    (fun (b : System.branch) -> lower b.bname = lower e)
                    stp.whens
                with
                | Some b ->
                    items b.body;
                    finish b e
                | None ->
                    if not is_ordinary then (
                      problem stp.sline
                        (Printf.sprintf
                           "Step %d ended %s, and nothing says what happens \
                            then (`when %s:` beneath the step)."
                           num (quoted e) e);
                      raise (Over ("stopped, " ^ e)))))
      in
      (* What the activity needs and achieves, where the data model says
         what those facts mean in the records (D51). *)
      let holds when_ (f : System.fact) =
        match expand d f.said with
        | Ok c when c <> f.said -> (
            let slots =
              List.map
                (fun (k, b) ->
                  ((if starts "the " k then after "the " k else k), b))
                !things
            in
            match
              Result.bind (Expr.parse c)
                (Expr.eval_truth { d; st = !st; slots; today; row = None })
            with
            | Ok true -> say (Printf.sprintf "  %s, and so: %s" when_ f.said)
            | Ok false ->
                say (Printf.sprintf "  %s, and NOT so: %s" when_ f.said);
                problem n.line
                  (Printf.sprintf
                     "In the scenario %s, %s `%s`, and in the records %s that \
                      is not so."
                     (quoted sname)
                     (if when_ = "needed" then quoted a.aname ^ " needs"
                      else quoted a.aname ^ " achieves")
                     f.said
                     (if when_ = "needed" then "it begins with"
                      else "at its end"))
            | Error _ ->
                (* A thing not yet known at the start: nothing to work out. *)
                ())
        | _ -> ()
      in
      try
        List.iter (holds "needed") a.needs;
        items a.body;
        ended := "done";
        List.iter (holds "achieved") a.achieves
      with Over how -> ended := how)
  | _ -> ended := "not run");
  (* Of one operation, the ending is the operation's own. *)
  (match single with
  | Some (_, (_, o)) ->
      let pre = "stopped, " in
      if !ended = "done" then
        ended := match o.oends with e :: _ -> e | [] -> "done"
      else if starts pre !ended then
        ended :=
          String.sub !ended (String.length pre)
            (String.length !ended - String.length pre)
  | None -> ());
  (* What was expected. Of a run that did not get to its end, the cause is
     the one problem. *)
  let broken = starts "not run" !ended in
  let problem line m = if not broken then problem line m in
  let expects =
    List.concat_map
      (fun (c : Source.node) ->
        if lower (String.trim c.text) <> "expect:" then []
        else
          List.filter_map
            (fun (g : Source.node) ->
              match System.colon g.text with
              | k, Some want when lower k = "ends" ->
                  let ok =
                    lower want = lower !ended
                    || starts (lower want ^ ",") (lower !ended)
                  in
                  if not ok then
                    problem g.line
                      (Printf.sprintf
                         "In the scenario %s, the %s was expected to end %s, \
                          and it ended: %s."
                         (quoted sname)
                         (if single = None then "activity" else "operation")
                         (quoted want) !ended);
                  Some
                    ( "ends",
                      (if ok then !ended
                       else Printf.sprintf "%s  (expected: %s)" !ended want),
                      ok )
              | qtext, Some want when want <> "" && !ended <> "not run" -> (
                  (* A question of the data model by its name, or anything
                     of the plain form. *)
                  (* How the answer is compared: one value whole, a list in
                     order, anything else without order (D51, 2). *)
                  let shape = ref `Cut in
                  let got =
                    match
                      List.find_opt
                        (fun (name, _, _) -> lower name = lower qtext)
                        d.questions
                    with
                    | Some (_, _, (q : Data.query))
                      when today = None && Data.asks_today q ->
                        Error
                          (Printf.sprintf
                             "The question %s speaks of `today`, and the \
                              scenario does not say what day it is. Add \
                              `today: YYYY-MM-DD` to the scenario."
                             (quoted qtext))
                    | Some (_, _, q) -> Ok (Data.answer ?today d.records !st q)
                    | None -> (
                        let slots =
                          List.map
                            (fun (k, b) ->
                              ( (if starts "the " k then after "the " k else k),
                                b ))
                            !things
                        in
                        let* e = read_cond d qtext in
                        let e =
                          match e with
                          | Expr.Word p when Expr.plural_record d p <> None ->
                              Expr.Rows (p, None)
                          | e -> e
                        in
                        let faults =
                          match e with
                          | Expr.Word _ ->
                              [
                                Printf.sprintf
                                  "%s is neither a question of %s nor \
                                   something of the plain form, as \
                                   `count(loans)` or `loans where member = \
                                   {member}`."
                                  (quoted qtext) d.name;
                              ]
                          | _ ->
                              snd
                                (Expr.check d
                                   (List.map (fun (k, (t, _)) -> (k, t)) slots)
                                   None e)
                        in
                        match faults with
                        | m :: _ -> Error m
                        | [] -> (
                            let* r =
                              Expr.eval
                                { d; st = !st; slots; today; row = None }
                                e
                            in
                            match r with
                            | Expr.R (_, []) -> Ok "none"
                            | Expr.R (r, rows) ->
                                Ok
                                  (String.concat ", "
                                     (List.map
                                        (fun (row : Data.row) ->
                                          Data.key_text r row.values)
                                        rows))
                            | Expr.B b -> Ok (if b then "yes" else "no")
                            | Expr.V (_, Some (Data.One x)) ->
                                shape := `One;
                                Ok x
                            | Expr.V (_, None) -> Ok "missing"
                            | Expr.V (t, Some (Data.Many vs)) ->
                                let each = List.map plainly vs in
                                (shape :=
                                   match Data.bare t with
                                   | Data.List _ -> `Ordered each
                                   | _ -> `Loose each);
                                Ok
                                  (if each = [] then "none"
                                   else
                                     String.concat ", "
                                       (List.map
                                          (fun x ->
                                            if String.contains x ',' then
                                              quoted x
                                            else x)
                                          each))
                            | Expr.V (_, Some v) -> Ok (plainly v)))
                  in
                  match got with
                  | Error m ->
                      problem g.line m;
                      None
                  | Ok got ->
                      (* A value in quotes is one value; what it is
                         compared with is cut the same way. *)
                      let norm x =
                        List.sort compare
                          (List.concat_map
                             (fun v ->
                               List.map Data.norm_key
                                 (Data.commas (Data.unquote v)))
                             (Data.commas (lower x)))
                      in
                      let one x = Data.norm_key (lower (Data.unquote x)) in
                      let cut x =
                        if lower (String.trim x) = "none" then []
                        else List.map one (Data.commas x)
                      in
                      let ok =
                        match !shape with
                        | `One -> one want = one got || norm got = norm want
                        | `Ordered vs -> List.map one vs = cut want
                        | `Loose vs ->
                            List.sort compare (List.map one vs)
                            = List.sort compare (cut want)
                        | `Cut -> norm got = norm want
                      in
                      if not ok then
                        problem g.line
                          (Printf.sprintf
                             "In the scenario %s, %s was expected to be %s, \
                              and it is: %s."
                             (quoted sname) (quoted qtext) want got);
                      Some
                        ( qtext,
                          (if ok then got
                           else Printf.sprintf "%s  (expected: %s)" got want),
                          ok ))
              | _ -> None)
            c.children)
      n.children
  in
  {
    sname;
    sline = n.line;
    activity = Option.value activity_name ~default:"";
    from = Option.value from_name ~default:"";
    trace = !trace;
    ended = !ended;
    expects;
    problems = !problems;
    ran = !ran;
    reached = !reached;
  }

let all (s : System.t) (d : Data.t) : (int * string) list * result list =
  let fixed = static s d in
  (* While a condition or a body has a problem, nothing is run: what a
     scenario would then say is noise. *)
  let results =
    List.map
      (fun n ->
        let r = scenario s d n in
        if fixed = [] then r
        else
          {
            r with
            trace = [];
            ended = "not run: a condition or a body has a problem";
            expects = [];
            problems =
              List.filter
                (fun (_, m) -> find_sub m "In the scenario" 0 = None)
                r.problems;
          })
      s.scenarios
  in
  (* What a body has wrong is said once, not again by each scenario that
     runs into it. *)
  let again (_, m) = List.exists (fun (_, f) -> find_sub m f 0 <> None) fixed in
  ( fixed
    @ List.filter
        (fun x -> not (again x))
        (List.concat_map (fun r -> r.problems) results),
    results )

let show (r : result) : string =
  let b = Buffer.create 256 in
  Printf.bprintf b "%s (a scenario of %s, from %s)\n" r.sname
    (quoted r.activity) (quoted r.from);
  if r.trace <> [] then (
    Printf.bprintf b "\nWhat happened\n";
    List.iter (fun l -> Printf.bprintf b "  %s\n" l) r.trace);
  Printf.bprintf b "\nEnded: %s\n" r.ended;
  if r.expects <> [] && not (starts "not run" r.ended) then (
    Printf.bprintf b "\nAfterwards\n";
    List.iter
      (fun (q, got, ok) ->
        ignore ok;
        Printf.bprintf b "  %s: %s\n" q got)
      r.expects);
  if r.problems <> [] then (
    Printf.bprintf b "\nProblems\n";
    List.iter
      (fun (line, m) -> Printf.bprintf b "  - %s [line %d]\n" m line)
      r.problems);
  Buffer.contents b
