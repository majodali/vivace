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
  entered : int list;  (** the `when` blocks gone into, by their line *)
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

(** What a field is set to: a value, or a record held inside made of its own
    fields, in brackets (D53, 1): `address = (street = {street}, town =
    {town})`. Of the second, the text as written is kept: where the field holds
    no record, one part in brackets is a condition. *)
type setv = V of Expr.t | Made of string * (string * Expr.t) list

type sets = (string * setv) list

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
          | Some i -> (
              let rhs =
                String.trim (String.sub a (i + 3) (String.length a - i - 3))
              in
              let m = String.length rhs in
              let inner =
                if m > 2 && rhs.[0] = '(' && rhs.[m - 1] = ')' then
                  let parts =
                    List.map String.trim
                      (Data.split_top "," (String.sub rhs 1 (m - 2)))
                  in
                  let cut p =
                    match find_sub p " = " 0 with
                    | Some j ->
                        let f = String.trim (String.sub p 0 j) in
                        if
                          f <> ""
                          && not
                               (List.exists (String.contains f)
                                  [ '('; ')'; '{'; '.'; '"' ])
                        then
                          Some
                            (f, String.sub p (j + 3) (String.length p - j - 3))
                        else None
                    | None -> None
                  in
                  let cuts = List.map cut parts in
                  if List.mem None cuts then None
                  else Some (List.map Option.get cuts)
                else None
              in
              match inner with
              | Some fs ->
                  let rec each acc' = function
                    | [] -> Ok (List.rev acc')
                    | (f, t) :: more ->
                        let* e = Expr.parse t in
                        each ((f, e) :: acc') more
                  in
                  let* fs = each [] fs in
                  go
                    ((String.trim (String.sub a 0 i), Made (rhs, fs)) :: acc)
                    rest
              | None ->
                  let* e = Expr.parse rhs in
                  go ((String.trim (String.sub a 0 i), V e) :: acc) rest)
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
  (* A record held inside, or else what the brackets otherwise are. *)
  let inside (r : Data.record) f =
    match Expr.find_field r f with
    | Some x -> (
        match Data.bare x.ty with
        | (Data.Record n | Data.Private n) when not (Data.keyed d.records n) ->
            Data.find_record d.records n
        | _ -> None)
    | None -> None
  in
  let rec set_faults what (r : Data.record) ~adding (sets : sets) =
    List.iter
      (fun (f, v) ->
        match (v, inside r f) with
        | Made (_, fs), Some held ->
            set_faults
              (Printf.sprintf "%s = (...)" f)
              held ~adding:true
              (List.map (fun (g, e) -> (g, V e)) fs)
        | Made (text, _), None when Expr.find_field r f <> None -> (
            match Expr.parse text with
            | Ok e -> set_faults what r ~adding:false [ (f, V e) ]
            | Error _ ->
                fault
                  (Printf.sprintf
                     "%s of %s does not hold a record inside, so it is not set \
                      to fields in brackets."
                     (quoted f) (Data.article r.rname)))
        | Made _, None -> fault (Expr.no_field r f)
        | V e, _ -> (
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
                         (Expr.written e) (quoted x.fname)
                         (Data.article r.rname))
                | Some x -> (
                    (if not adding then
                       match Data.change_fault r x with
                       | Some m -> fault m
                       | None -> ());
                    match Expr.fits d r x e s with
                    | Some m -> fault m
                    | None -> ()))))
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

let rec set_to vs =
  ": "
  ^ String.concat ", "
      (List.map
         (fun (f, v) ->
           f ^ " = "
           ^
           match v with
           | Some (Data.One s) -> if String.contains s ',' then quoted s else s
           | None -> "missing"
           | Some (Data.Inside (_, fs)) ->
               let t = set_to (List.map (fun (g, v) -> (g, Some v)) fs) in
               "(" ^ String.sub t 2 (String.length t - 2) ^ ")"
           | Some _ -> "...")
         vs)

(** Run one line of a body. Gives the state after, what was done in words, and
    what the operation gives back if this line says. *)
let exec (d : Data.t) (env : Expr.env) (n : Source.node) :
    (Data.state * string list * Expr.bound option, string) Stdlib.result =
  let st = env.st in
  let* stmt = statement d n in
  let rec values (r : Data.record) (sets : sets) =
    let rec go acc = function
      | [] -> Ok (List.rev acc)
      | (f, v) :: rest -> (
          match Expr.find_field r f with
          | None -> Error (Expr.no_field r f)
          | Some x -> (
              let held =
                match Data.bare x.ty with
                | (Data.Record n | Data.Private n)
                  when not (Data.keyed d.records n) ->
                    Data.find_record d.records n
                | _ -> None
              in
              match (v, held) with
              | V e, _ ->
                  let* v = Expr.eval_value env e in
                  go ((x.fname, v) :: acc) rest
              | Made (_, fs), Some h ->
                  let* vs = values h (List.map (fun (g, e) -> (g, V e)) fs) in
                  let vs =
                    List.filter_map
                      (fun (g, v) -> Option.map (fun v -> (g, v)) v)
                      vs
                  in
                  go ((x.fname, Some (Data.Inside (h.rname, vs))) :: acc) rest
              | Made (text, _), None ->
                  let* e = Expr.parse text in
                  let* v = Expr.eval_value env e in
                  go ((x.fname, v) :: acc) rest))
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

let expand = Expr.expand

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
                  after `where`, `this` is the record at hand (`repair jobs \
                  where this is finished`)."
             else
               Printf.sprintf
                 "%s is not a condition of the plain form, and the data model \
                  gives no fact written so a meaning. If it is a fact of the \
                  domain, say what it means under `facts:` in the data model; \
                  then it can stand here by its words."
                 (quoted text))
      | r -> r)

(** The data model of each component that names its own (D62), by the
    component's name in small letters. Set by whoever read the system. *)
let models : (string * Data.t) list ref = ref []

let model_of (d : Data.t) pname : Data.t =
  Option.value (List.assoc_opt (lower pname) !models) ~default:d

(** Of what an activity holds, what a data model can speak of: a record of
    another model is not among them. *)
let known (d : Data.t) (slots : (string * Expr.bound) list) =
  List.filter
    (fun (_, ((t : Data.ty), _)) ->
      match Data.bare t with
      | Data.Record n | Data.Private n -> Data.find_record d.records n <> None
      | _ -> true)
    slots

(** What can be seen wrong in the bodies before anything is run. *)
let static (s : System.t) (d : Data.t) : (int * string) list =
  let problems = ref [] in
  let problem line m = problems := !problems @ [ (line, m) ] in
  List.iter
    (fun (a : System.activity) ->
      (* A condition under `needs:` or `achieves:`: it can be read, and each
         name in it is a thing of the activity or a value a step names
         (D53, 6). What a step gives is there at the end, not at the start. *)
      let bare n = lower (if starts "the " n then after "the " n else n) in
      let concerned =
        List.map (fun (t : Domain.thing) -> bare t.name) a.concerns
      in
      let given =
        List.filter_map
          (fun (st : System.step) -> Option.map bare st.given)
          a.steps
      in
      let named =
        List.concat_map
          (fun (st : System.step) ->
            List.filter_map
              (fun f ->
                let f = String.trim f in
                if starts "the " (lower f) then Some (bare f) else None)
              st.fills)
          a.steps
      in
      let check key allowed (line, text) =
        match expand d text with
        | Error m -> problem line m
        | Ok c -> (
            match Expr.parse c with
            | Error _ -> (
                match read_cond d text with
                | Error m -> problem line m
                | Ok _ -> ())
            | Ok _ ->
                let n = String.length c in
                let rec names i acc =
                  match String.index_from_opt c i '{' with
                  | None -> acc
                  | Some j -> (
                      match String.index_from_opt c j '}' with
                      | None -> acc
                      | Some k ->
                          names
                            (min n (k + 1))
                            (String.trim (String.sub c (j + 1) (k - j - 1))
                            :: acc))
                in
                List.iter
                  (fun x ->
                    if
                      (not (starts "this " (lower x)))
                      && not (List.mem (lower x) allowed)
                    then
                      problem line
                        (Printf.sprintf
                           "Under `%s` of %s, {%s} is neither a thing the \
                            activity concerns%s nor a value one of its steps \
                            names (`the %s`)%s."
                           key (quoted a.aname) x
                           (if key = "achieves:" then ", nor what a step gives"
                            else "")
                           x
                           (if key = "needs:" && List.mem (lower x) given then
                              ". A step gives it, so it is not there at the \
                               start"
                            else "")))
                  (List.sort_uniq compare (names 0 [])))
      in
      List.iter
        (check "needs:"
           (concerned @ List.filter (fun x -> not (List.mem x given)) named))
        a.needs_plain;
      List.iter (check "achieves:" (concerned @ named @ given)) a.achieves_plain)
    s.activities;
  List.iter
    (fun (p : System.participant) ->
      let d = model_of d p.pname in
      List.iter
        (fun (o : System.operation) ->
          let slots = slot_types d o in
          (* A component works on what it stores (D62): what an operation
             reads beyond that is said once. *)
          let told = ref [] in
          let within line (f : unit -> unit) =
            let (), seen = Expr.reads_of f in
            List.iter
              (fun rn ->
                if
                  (not (List.mem rn p.keeps))
                  && (not (List.mem rn !told))
                  && List.exists
                       (fun (q : System.participant) -> q.keeps <> [])
                       s.participants
                then (
                  told := rn :: !told;
                  let plural =
                    match Data.find_record d.records rn with
                    | Some r -> r.plural
                    | None -> rn
                  in
                  problem line
                    (Printf.sprintf
                       "`%s` reads %s, and %s does not store them. A component \
                        works on what it stores: have it store them (`keeps: \
                        %s`), or have the activity ask whoever does and pass \
                        on what is needed."
                       o.oname plural (quoted p.pname) plural)))
              seen
          in
          List.iter
            (fun (e, line, cond) ->
              within line @@ fun () ->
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
              within n.line @@ fun () ->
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
                      if r.key <> [] && not (List.mem r.rname p.keeps) then
                        problem n.line
                          (Printf.sprintf
                             "`%s` %s %s, and %s does not store them (`keeps: \
                              %s` beneath it)."
                             o.oname verb r.plural (quoted p.pname) r.plural)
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
  (* What each component begins with, where the scenario says it of each
     (D62): `from:` and beneath it `COMPONENT: EXAMPLE SET`. *)
  let from_block =
    List.find_opt
      (fun (c : Source.node) ->
        lower (String.trim c.text) = "from:" && c.children <> [])
      n.children
  in
  let from_name =
    match from_block with
    | Some _ -> None
    | None -> Option.map snd (line_of "from")
  in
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
            from_as = None;
            towards_as = None;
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
              needs_plain = [];
              achieves_plain = [];
              held = [];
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
  | None, _ when from_block <> None -> ()
  | None, _ ->
      problem n.line
        "A scenario says which records it begins with: `from: EXAMPLE SET`, an \
         example set of the data model; or `from:` and beneath it a line for \
         each component that stores records, `COMPONENT: EXAMPLE SET`."
  | Some e, None ->
      problem n.line
        (Printf.sprintf "`from: %s` names no example set of %s.%s" e d.name
           (System.closest e
              (List.map (fun (x : Data.example) -> x.ename) d.examples)))
  | _ -> ());
  (* Each participant that stores records has its own (D62). A record type
     no one stores yet is held apart, for a system still unfinished. *)
  let keepers =
    List.filter (fun (p : System.participant) -> p.keeps <> []) s.participants
  in
  (* A component that names its own data model is apart: its records are
     not among those seen from outside (D62). *)
  let home (p : System.participant) = model_of d p.pname == d in
  let keepers_of rn =
    List.filter
      (fun (p : System.participant) -> home p && List.mem rn p.keeps)
      keepers
  in
  let only kept (rows : Data.state) : Data.state =
    List.filter (fun (rn, _) -> List.mem rn kept) rows
  in
  let orphan_types =
    List.filter_map
      (fun (r : Data.record) ->
        if keepers_of r.rname = [] then Some r.rname else None)
      d.records
  in
  let set_named ?(d = d) line e =
    match
      List.find_opt
        (fun (x : Data.example) -> lower x.ename = lower e)
        d.examples
    with
    | Some x -> x.rows
    | None ->
        problem line
          (Printf.sprintf "`%s` names no example set of %s.%s" e d.name
             (System.closest e
                (List.map (fun (x : Data.example) -> x.ename) d.examples)));
        []
  in
  let whole = match example with Some e -> e.rows | None -> [] in
  let states =
    ref
      (List.map
         (fun (p : System.participant) ->
           ( lower p.pname,
             match from_block with
             | None when home p -> only p.keeps whole
             | None -> (
                 match from_name with
                 | Some e ->
                     only p.keeps (set_named ~d:(model_of d p.pname) n.line e)
                 | None -> [])
             | Some b -> (
                 match
                   List.find_map
                     (fun (c : Source.node) ->
                       match System.colon c.text with
                       | k, Some v when lower k = lower p.pname ->
                           Some (c.line, v)
                       | _ -> None)
                     b.children
                 with
                 | Some (line, v) ->
                     only p.keeps (set_named ~d:(model_of d p.pname) line v)
                 | None -> []) ))
         keepers)
  in
  (match from_block with
  | Some b ->
      List.iter
        (fun (c : Source.node) ->
          match System.colon c.text with
          | k, Some _
            when List.exists
                   (fun (p : System.participant) -> lower p.pname = lower k)
                   keepers ->
              ()
          | k, _ ->
              problem c.line
                (Printf.sprintf
                   "Beneath `from:` each line is `COMPONENT: EXAMPLE SET`, and \
                    %s is not a participant that stores records.%s"
                   (quoted k)
                   (if keepers = [] then ""
                    else
                      " Those that do: "
                      ^ String.concat ", "
                          (List.map
                             (fun (p : System.participant) -> p.pname)
                             keepers)
                      ^ ".")))
        b.children
  | None -> ());
  let orphans = ref (only orphan_types whole) in
  let own pname : Data.state =
    Option.value (List.assoc_opt (lower pname) !states) ~default:[]
    @ if model_of d pname == d then !orphans else []
  in
  (* The records as seen from outside any one component: of each type, those
     of the one that stores it. A type several store is not among them: which
     is meant must be said. *)
  let several =
    List.filter_map
      (fun (r : Data.record) ->
        match keepers_of r.rname with _ :: _ :: _ -> Some r.rname | _ -> None)
      d.records
  in
  let view () : Data.state =
    !orphans
    @ List.concat_map
        (fun (p : System.participant) ->
          List.filter
            (fun (rn, _) -> not (List.mem rn several))
            (Option.value (List.assoc_opt (lower p.pname) !states) ~default:[]))
        (List.filter home keepers)
  in
  let anywhere rn : Data.row list =
    Data.rows_in !orphans rn
    @ List.concat_map
        (fun (p : System.participant) ->
          Data.rows_in
            (Option.value (List.assoc_opt (lower p.pname) !states) ~default:[])
            rn)
        (List.filter
           (fun (p : System.participant) -> List.mem rn p.keeps)
           keepers)
  in
  let st = ref (view ()) in
  (* While one participant's operation runs, the records at hand are its
     own. *)
  let inside = ref None in
  let enter pname =
    let kept =
      match
        List.find_opt
          (fun (p : System.participant) -> lower p.pname = lower pname)
          s.participants
      with
      | Some p -> p.keeps
      | None -> []
    in
    inside := Some (lower pname, kept);
    Data.stored := Some (kept @ orphan_types);
    st := own pname
  in
  let leave () =
    match !inside with
    | None -> ()
    | Some (pname, kept) ->
        if List.mem_assoc pname !states then
          states := (pname, only kept !st) :: List.remove_assoc pname !states;
        if model_of d pname == d then orphans := only orphan_types !st;
        inside := None;
        Data.stored := None;
        st := view ()
  in
  (* What is asked from outside any component is asked of one participant's
     records (D67): the one that stores every record type read. Where
     several do, whose are meant is not said; where none does, the line
     reads across stores, and nothing joins them. The mark says which: true
     where naming a component would settle it. *)
  let asked_of (seen : string list) :
      (Data.state option, string * bool) Stdlib.result =
    let plural rn =
      match Data.find_record d.records rn with Some r -> r.plural | None -> rn
    in
    let seen = List.filter (fun rn -> keepers_of rn <> []) seen in
    if seen = [] then Ok None
    else
      match
        List.filter
          (fun (p : System.participant) ->
            home p && List.for_all (fun rn -> List.mem rn p.keeps) seen)
          keepers
      with
      | [ p ] -> Ok (Some (own p.pname))
      | _ :: _ :: _ ->
          let rn =
            match List.filter (fun rn -> List.mem rn several) seen with
            | rn :: _ -> rn
            | [] -> List.hd seen
          in
          Error
            ( Printf.sprintf
                "%s are stored by %s, each its own: this does not say whose \
                 are meant."
                (String.capitalize_ascii (plural rn))
                (String.concat " and "
                   (List.map
                      (fun (p : System.participant) -> quoted p.pname)
                      (keepers_of rn))),
              true )
      | [] ->
          Error
            ( Printf.sprintf
                "This reads %s, and no one component stores them all: %s. What \
                 is asked from outside is asked of one component's records, \
                 and a record stored elsewhere is known there only by what \
                 identifies it."
                (String.concat " and " (List.map plural seen))
                (String.concat "; "
                   (List.filter_map
                      (fun (p : System.participant) ->
                        match
                          List.filter (fun rn -> List.mem rn p.keeps) seen
                        with
                        | [] -> None
                        | theirs ->
                            Some
                              (Printf.sprintf "%s stores %s" (quoted p.pname)
                                 (String.concat " and " (List.map plural theirs))))
                      (List.filter home keepers))),
              false )
  in
  let unclear (f : unit -> 'a) :
      'a * (Data.state option, string * bool) Stdlib.result =
    let x, seen = Expr.reads_of f in
    (x, asked_of seen)
  in
  (* A condition joined with `and`, `or` and `not` is asked part by part:
     each part of the one component that stores what that part reads. *)
  let rec truth_outside slots (e : Expr.t) : (bool, string * bool) Stdlib.result
      =
    let two f a b =
      match (truth_outside slots a, truth_outside slots b) with
      | Error m, _ | _, Error m -> Error m
      | Ok x, Ok y -> Ok (f x y)
    in
    match e with
    | Expr.And (a, b) -> two ( && ) a b
    | Expr.Or (a, b) -> two ( || ) a b
    | Expr.Not a -> Result.map not (truth_outside slots a)
    | _ -> (
        match
          snd
            (unclear (fun () ->
                 ignore
                   (Expr.check d
                      (List.map (fun (k, (t, _)) -> (k, t)) slots)
                      None e)))
        with
        | Error m -> Error m
        | Ok state ->
            Result.map_error
              (fun m -> (m, false))
              (Expr.eval_truth
                 {
                   d;
                   st = Option.value state ~default:!st;
                   slots;
                   today;
                   row = None;
                 }
                 e))
  in
  let truly slots (e : Expr.t) =
    Result.map_error fst (truth_outside (known d slots) e)
  in
  let outside_hint (m, whose) =
    m
    ^
    if whose then " Put the line beneath `in COMPONENT:`."
    else " Ask each component of its own, in a line for each."
  in
  let things = ref [] in
  let snaps : (string * (Data.t * Data.state)) list ref = ref [] in
  let choices = ref [] in
  (* How a step with nothing to run ends, where the scenario says (D53, 2). *)
  let said_ends = ref [] in
  let later = ref [] in
  let plain_ref = ref (fun (_ : string) -> (None : string option)) in
  let trace = ref [] in
  let ran = ref [] in
  let reached = ref [] in
  let entered = ref [] in
  let say m = trace := !trace @ [ m ] in
  let record_for kind =
    List.find_opt
      (fun (r : Data.record) ->
        (match r.record_of with
          | Some k -> lower k = lower kind
          | None -> false)
        || lower r.rname = lower kind)
      (* The system's own data model first, then those its components
         name. *)
      (d.records
      @ List.concat_map (fun ((_ : string), (m : Data.t)) -> m.records) !models
      )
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
                          (anywhere r.rname)
                      in
                      if
                        (example <> None || from_block <> None)
                        && not (List.mem key have)
                      then
                        problem c.line
                          (Printf.sprintf "There is no %s %s in %s.%s%s" r.rname
                             (quoted key)
                             (match from_name with
                             | Some f -> quoted f
                             | None -> "what the scenario begins with")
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
      | k, Some v
        when String.length k > 5 && Data.ends_with " ends" k && v <> "" ->
          said_ends :=
            !said_ends
            @ [
                ( lower (String.trim (String.sub k 0 (String.length k - 5))),
                  String.trim v,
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
                WAY`, `STEP'S WORDS ends: WAY` for a step with nothing to run, \
                and `expect:`."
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
  | Some a when (example <> None || from_block <> None) && !problems = [] -> (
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
          Printf.sprintf "%d. %s %s %s: %s" num
            (Option.value stp.from_as ~default:stp.from)
            (System.verb_word stp.verb)
            (Option.value stp.towards_as ~default:stp.towards)
            stp.content
        in
        let the_op = op_of stp in
        (* What follows an ending: its `when` block, if it has one. *)
        let after_end ending is_ordinary =
          match ending with
          | None -> ()
          | Some e -> (
              match
                List.find_opt
                  (fun (b : System.branch) -> lower b.bname = lower e)
                  stp.whens
              with
              | Some b ->
                  entered := b.bline :: !entered;
                  items b.body;
                  finish b e
              | None ->
                  if not is_ordinary then (
                    problem stp.sline
                      (Printf.sprintf
                         "Step %d ended %s, and nothing says what happens then \
                          (`when %s:` beneath the step)."
                         num (quoted e) e);
                    raise (Over ("stopped, " ^ e))))
        in
        (* The ending the scenario gives this step, if it is one of its own. *)
        let told ways =
          match
            List.find_opt
              (fun (c, _, _) -> c = lower (String.trim stp.content))
              !said_ends
          with
          | None -> None
          | Some (_, way, line) -> (
              match List.find_opt (fun w -> lower w = lower way) ways with
              | Some w -> Some (w, line)
              | None ->
                  problem line
                    (Printf.sprintf
                       "In the scenario %s, step %d is said to end %s, and its \
                        endings are: %s."
                       (quoted sname) num (quoted way)
                       (if ways = [] then "none said (`ends:` beneath it)"
                        else String.concat ", " ways));
                  raise (Over "not run to its end"))
        in
        match the_op with
        | None -> (
            (* With nothing to run, a step ends in its ordinary way, unless
               the scenario says how. *)
            match told stp.ends with
            | None -> say (head ^ "  (words: nothing is run)")
            | Some (w, _) ->
                say
                  (Printf.sprintf
                     "%s  -> %s  (words: nothing is run; the scenario says how \
                      it ends)"
                     head w);
                after_end (Some w)
                  (match stp.ends with
                  | x :: _ -> lower x = lower w
                  | [] -> true))
        | Some o ->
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
                  (* `the hold's member`: a field of a thing, followed. Of
                     an answer, in the giver's records as they were when it
                     was given; of any other thing, in the records of the
                     one addressed where it stores that record, or else as
                     seen from outside (D67). *)
                  let from_d, from_st =
                    let root =
                      let n = String.length fill in
                      let rec first i =
                        if i + 3 > n then fill
                        else if String.sub fill i 3 = "'s " then
                          String.trim (String.sub fill 0 i)
                        else first (i + 1)
                      in
                      first 0
                    in
                    match
                      (List.assoc_opt root !snaps, List.assoc_opt root !things)
                    with
                    | Some x, _ -> x
                    | None, Some ((Data.Record rn | Data.Private rn), _)
                      when List.exists
                             (fun (p : System.participant) ->
                               lower p.pname = lower stp.towards
                               && home p && List.mem rn p.keeps)
                             keepers ->
                        (d, own stp.towards)
                    | _ -> (d, !st)
                  in
                  let rec path fill : Expr.bound option =
                    match List.assoc_opt fill !things with
                    | Some b -> Some b
                    | None -> (
                        let n = String.length fill in
                        let rec cut i =
                          if i < 0 then None
                          else if i + 3 <= n && String.sub fill i 3 = "'s " then
                            Some i
                          else cut (i - 1)
                        in
                        match cut (n - 3) with
                        | None -> None
                        | Some i -> (
                            match path (String.trim (String.sub fill 0 i)) with
                            | None -> None
                            | Some base -> (
                                let field =
                                  String.trim
                                    (String.sub fill (i + 3) (n - i - 3))
                                in
                                match
                                  Expr.eval
                                    {
                                      d = from_d;
                                      st = from_st;
                                      slots = [ ("it", base) ];
                                      today;
                                      row = None;
                                    }
                                    (Expr.Dot (Expr.Slot "it", field))
                                with
                                | Ok (Expr.V (t, (Some _ as v))) -> Some (t, v)
                                | Ok _ ->
                                    fail
                                      (Printf.sprintf "%s is missing."
                                         (quoted fill))
                                | Error m -> fail m)))
                  in
                  match (path fill, List.assoc_opt slot o.plains) with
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
            (* A component that names its own data model works in it (D62).
               A record handed to it is known there by what identifies it, as
               the record its slot names. *)
            let system_d = d in
            let d = model_of system_d stp.towards in
            let slots =
              if d == system_d then slots
              else
                let theirs = slot_types d o in
                List.map
                  (fun (sl, ((_, v) as b)) ->
                    match
                      List.find_opt (fun (n, _) -> lower n = lower sl) theirs
                    with
                    | Some (_, (Data.Record _ as t)) -> (sl, (t, v))
                    | _ -> (sl, b))
                  slots
            in
            enter stp.towards;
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
            let ending, is_ordinary, by_scenario =
              match told o.oends with
              | None -> (ending, is_ordinary, false)
              | Some (_, line) when o.body <> [] || o.guards <> [] ->
                  problem line
                    (Printf.sprintf
                       "In the scenario %s, step %d is said to end a certain \
                        way, and `%s` decides that itself: it has a body or a \
                        `WAY when:`. A scenario says how a step ends only \
                        where nothing is run."
                       (quoted sname) num o.oname);
                  raise (Over "not run to its end")
              | Some (w, _) ->
                  ( Some w,
                    (match ordinary with
                    | Some x -> lower x = lower w
                    | None -> false),
                    true )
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
                      (match b with
                      | _, Some (Data.One k) ->
                          done_ := !done_ @ [ name ^ ": " ^ k ]
                      | _ -> ());
                      things := (name, b) :: List.remove_assoc name !things;
                      (* The answer is the giver's records as they are now:
                         what is read of it later is read as it was (D67). *)
                      snaps := (name, (d, !st)) :: List.remove_assoc name !snaps
                  | None ->
                      fail
                        (Printf.sprintf
                           "the step names its answer %s, and the body of `%s` \
                            gives nothing: it adds no identified record and \
                            has no `give`."
                           (quoted name) o.oname))
              | None -> ());
            leave ();
            say
              (head
              ^ (match ending with Some e -> "  -> " ^ e | None -> "")
              ^ (if by_scenario then
                   "  (no body: nothing is run; the scenario says how it ends)"
                 else if o.body = [] && o.guards = [] then
                   "  (no body: nothing is run)"
                 else "")
              ^
              if !done_ = [] then ""
              else "\n       " ^ String.concat "; " !done_);
            after_end ending is_ordinary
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
            match Result.bind (Expr.parse c) (truly slots) with
            | Ok true -> say (Printf.sprintf "  %s, and so: %s" when_ f.said)
            | Ok false when when_ = "needed" ->
                (* An unmet need: the activity does not start, and nothing
                   changes. A scenario can expect that (D52, 1). *)
                say
                  (Printf.sprintf "  needed, and NOT so: %s  (so not started)"
                     f.said);
                raise
                  (Over (Printf.sprintf "refused, since `%s` is not so" f.said))
            | Ok false ->
                say (Printf.sprintf "  %s, and NOT so: %s" when_ f.said);
                problem n.line
                  (Printf.sprintf
                     "In the scenario %s, %s `%s`, and in the records %s that \
                      is not so."
                     (quoted sname)
                     (quoted a.aname ^ " achieves")
                     f.said "at its end")
            | Error _ ->
                (* A thing not yet known at the start: nothing to work out. *)
                ())
        | _ -> ()
      in
      List.iter
        (fun (c, _, line) ->
          if
            not
              (List.exists
                 (fun (st : System.step) -> lower (String.trim st.content) = c)
                 a.steps)
          then
            problem line
              (Printf.sprintf
                 "In the scenario %s, no step of %s has the words %s, so \
                  nothing is said to end that way. Write the step's words as \
                  the activity has them, then ` ends: WAY`."
                 (quoted sname) (quoted a.aname) (quoted c)))
        !said_ends;
      try
        List.iter (holds "needed") a.needs;
        (* What it needs, said in the plain form, of what it starts with. *)
        List.iter
          (fun (line, text) ->
            let slots =
              List.map
                (fun (k, b) ->
                  ((if starts "the " k then after "the " k else k), b))
                !things
            in
            match Result.bind (read_cond d text) (truly slots) with
            | Ok true -> say (Printf.sprintf "  needed, and so: %s" text)
            | Ok false ->
                say
                  (Printf.sprintf "  needed, and NOT so: %s  (so not started)"
                     text);
                raise
                  (Over (Printf.sprintf "refused, since `%s` is not so" text))
            | Error m ->
                problem line
                  (Printf.sprintf
                     "In the scenario %s, of what %s needs: %s Under `needs:` \
                      each `{NAME}` is a thing of `concerns:` or a value the \
                      scenario gives (`the NAME: VALUE`)."
                     (quoted sname) (quoted a.aname) m);
                raise (Over "not run to its end"))
          a.needs_plain;
        items a.body;
        ended := "done";
        List.iter (holds "achieved") a.achieves;
        List.iter
          (fun (line, text) ->
            let slots =
              List.map
                (fun (k, b) ->
                  ((if starts "the " k then after "the " k else k), b))
                !things
            in
            match Result.bind (read_cond d text) (truly slots) with
            | Ok true -> say (Printf.sprintf "  achieved, and so: %s" text)
            | Ok false ->
                say (Printf.sprintf "  achieved, and NOT so: %s" text);
                problem n.line
                  (Printf.sprintf
                     "In the scenario %s, %s achieves `%s`, and in the records \
                      at its end that is not so."
                     (quoted sname) (quoted a.aname) text)
            | Error m ->
                problem line
                  (Printf.sprintf "In the scenario %s, of what %s achieves: %s"
                     (quoted sname) (quoted a.aname) m))
          a.achieves_plain
      with Over how ->
        leave ();
        ended := how)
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
  (* Refused, and the scenario does not say how it ends: not as expected.
     Of a refusal the scenario did not expect, that is the one problem. *)
  let refused = starts "refused, since" !ended in
  (* How an ending said is matched: whole, or its first part before a comma;
     of a refusal, with the need that refused it (`refused, since FACT`), the
     backticks and `is not so` of the trace being optional (D53, 5). *)
  let ends_as want =
    let plainly x =
      let x =
        String.concat "" (String.split_on_char '`' (lower (String.trim x)))
      in
      let tail = " is not so" in
      if String.ends_with ~suffix:tail x then
        String.sub x 0 (String.length x - String.length tail)
      else x
    in
    let w = plainly want and e = plainly !ended in
    w = e || starts (w ^ ",") e
  in
  let ends_said =
    List.concat_map
      (fun (c : Source.node) ->
        if lower (String.trim c.text) <> "expect:" then []
        else
          List.filter_map
            (fun (g : Source.node) ->
              match System.colon g.text with
              | k, Some w when lower k = "ends" -> Some (lower w)
              | _ -> None)
            c.children)
      n.children
  in
  let unexpected_refusal = refused && not (List.exists ends_as ends_said) in
  if refused then
    if ends_said = [] then
      problem n.line
        (Printf.sprintf
           "In the scenario %s, %s was %s, so it did not start and nothing \
            changed. If that is what the scenario is for, expect it: `ends: \
            refused` beneath `expect:`, or `ends: refused, since FACT` to say \
            which need."
           (quoted sname)
           (quoted (Option.value activity_name ~default:""))
           !ended);
  (* Beneath `expect:`, `in COMPONENT:` and lines under it are asked of
     what that component stores (D62). *)
  let scoped (cs : Source.node list) =
    List.concat_map
      (fun (g : Source.node) ->
        let t = String.trim g.text in
        let k = String.length t in
        if
          starts "in " (lower t) && k > 4 && t.[k - 1] = ':' && g.children <> []
        then
          let x = String.trim (String.sub t 3 (k - 4)) in
          if
            List.exists
              (fun (p : System.participant) -> lower p.pname = lower x)
              keepers
          then List.map (fun h -> (Some x, h)) g.children
          else (
            problem g.line
              (Printf.sprintf
                 "`in %s:` names no participant that stores records.%s" x
                 (System.closest x
                    (List.map (fun (p : System.participant) -> p.pname) keepers)));
            [])
        else [ (None, g) ])
      cs
  in
  let expects =
    List.concat_map
      (fun (c : Source.node) ->
        if lower (String.trim c.text) <> "expect:" then []
        else
          List.filter_map
            (fun ((scope : string option), (g : Source.node)) ->
              let saved = !st in
              (match scope with Some x -> st := own x | None -> ());
              let d = match scope with Some x -> model_of d x | None -> d in
              Fun.protect ~finally:(fun () -> st := saved) @@ fun () ->
              match System.colon g.text with
              | k, Some want when lower k = "ends" ->
                  let ok = ends_as want in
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
              | _ when unexpected_refusal -> None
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
                    | Some (_, _, (q : Data.query))
                      when scope = None && List.mem q.of_type several ->
                        Error
                          (Printf.sprintf
                             "The question %s is of %s, which %s each store: \
                              this does not say whose are meant. Put the line \
                              beneath `in COMPONENT:`."
                             (quoted qtext) q.of_type
                             (String.concat " and "
                                (List.map
                                   (fun (p : System.participant) ->
                                     quoted p.pname)
                                   (keepers_of q.of_type))))
                    | Some (_, _, q) ->
                        (* Asked of the one that stores what it is of. *)
                        let state =
                          match (scope, asked_of [ q.of_type ]) with
                          | None, Ok (Some state) -> state
                          | _ -> !st
                        in
                        Ok (Data.answer ?today d.records state q)
                    | None -> (
                        let slots =
                          List.map
                            (fun (k, b) ->
                              ( (if starts "the " k then after "the " k else k),
                                b ))
                            (known d !things)
                        in
                        let* qtext' =
                          Data.with_questions d.records d.questions qtext
                        in
                        let* e = read_cond d qtext' in
                        let e =
                          match e with
                          | Expr.Word p when Expr.plural_record d p <> None ->
                              Expr.Rows (p, None)
                          | e -> e
                        in
                        let outside = ref !st in
                        (* What is joined with `and`, `or` and `not` is
                           asked part by part. *)
                        let joined =
                          match (e, scope) with
                          | (Expr.And _ | Expr.Or _ | Expr.Not _), None -> true
                          | _ -> false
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
                          | _ -> (
                              let fs = ref [] in
                              let (), why =
                                unclear (fun () ->
                                    fs :=
                                      snd
                                        (Expr.check d
                                           (List.map
                                              (fun (k, (t, _)) -> (k, t))
                                              slots)
                                           None e))
                              in
                              match (why, scope) with
                              | Error m, None when not joined ->
                                  [ outside_hint m ]
                              | Ok (Some state), None ->
                                  outside := state;
                                  !fs
                              | _ -> !fs)
                        in
                        match faults with
                        | m :: _ -> Error m
                        | [] when joined -> (
                            match truth_outside slots e with
                            | Ok b -> Ok (if b then "yes" else "no")
                            | Error m -> Error (outside_hint m))
                        | [] -> (
                            let* r =
                              Expr.eval
                                { d; st = !outside; slots; today; row = None }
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
                        ( (match scope with
                          | Some x -> "in " ^ x ^ ": " ^ qtext
                          | None -> qtext),
                          (if ok then got
                           else Printf.sprintf "%s  (expected: %s)" got want),
                          ok ))
              | _ -> None)
            (scoped c.children))
      n.children
  in
  {
    sname;
    sline = n.line;
    activity = Option.value activity_name ~default:"";
    from =
      (match from_block with
      | Some b ->
          String.concat "; "
            (List.map (fun (c : Source.node) -> String.trim c.text) b.children)
      | None -> Option.value from_name ~default:"");
    trace = !trace;
    ended = !ended;
    expects;
    problems = !problems;
    ran = !ran;
    reached = !reached;
    entered = !entered;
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
      (fun (line, m) -> Printf.bprintf b "  - %s [%s]\n" m (System.where line))
      r.problems);
  Buffer.contents b
