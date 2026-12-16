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
}

type env = { slots : (string * string) list; today : string option }
(** What a body is run with: the slots of the operation, and the day. *)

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

let slot_key env name =
  match List.assoc_opt (lower (String.trim name)) env.slots with
  | Some k -> Ok k
  | None ->
      Error
        (Printf.sprintf "{%s} is not a slot of this operation. Its slots: %s."
           name
           (if env.slots = [] then "none"
            else
              String.concat ", "
                (List.map (fun (s, _) -> "{" ^ s ^ "}") env.slots)))

(** A field of the record a slot holds: [{member}.address]. *)
let slot_field (d : Data.t) (st : Data.state) env name rest :
    (Data.value option * int, string) Stdlib.result =
  (* [rest] begins after the dot; the field is the longest name it begins. *)
  let* key = slot_key env name in
  match Data.find_record d.records (String.trim name) with
  | None -> Error (Printf.sprintf "{%s} is not a record." name)
  | Some r -> (
      let fields =
        List.sort
          (fun (a : Data.field) b ->
            compare (String.length b.fname) (String.length a.fname))
          r.fields
      in
      match
        List.find_opt
          (fun (f : Data.field) -> starts (lower f.fname) (lower rest))
          fields
      with
      | None ->
          Error
            (Printf.sprintf "%s has no field that %s begins with."
               (String.capitalize_ascii (Data.article r.rname))
               (quoted rest))
      | Some f -> (
          match
            List.find_opt
              (fun (row : Data.row) -> Data.key_text r row.values = key)
              (Data.rows_in st r.rname)
          with
          | None ->
              Error (Printf.sprintf "There is no %s %s." r.rname (quoted key))
          | Some row ->
              Ok (List.assoc_opt f.fname row.values, String.length f.fname)))

(** The text with every slot, field of a slot and [today] written out. *)
let subst (d : Data.t) st env text : (string, string) Stdlib.result =
  let b = Buffer.create 64 in
  let n = String.length text in
  let rec go i =
    if i >= n then Ok ()
    else if text.[i] = '{' then (
      match String.index_from_opt text i '}' with
      | None -> Error "A slot is written `{RECORD}`, and one is not closed."
      | Some j ->
          let name = String.sub text (i + 1) (j - i - 1) in
          if j + 1 < n && text.[j + 1] = '.' then
            let rest = String.sub text (j + 2) (n - j - 2) in
            let* v, used = slot_field d st env name rest in
            match v with
            | Some (Data.One s) ->
                Buffer.add_string b s;
                go (j + 2 + used)
            | None ->
                Buffer.add_string b "missing";
                go (j + 2 + used)
            | Some _ ->
                Error
                  (Printf.sprintf
                     "{%s}.%s is not a single value, so it cannot stand inside \
                      a longer expression."
                     name (String.sub rest 0 used))
          else
            let* k = slot_key env name in
            Buffer.add_string b k;
            go (j + 1))
    else if
      i + 5 <= n
      && String.sub text i 5 = "today"
      && (i = 0
         || not
              (Char.lowercase_ascii text.[i - 1] >= 'a'
              && Char.lowercase_ascii text.[i - 1] <= 'z'))
      && (i + 5 = n
         || not
              (Char.lowercase_ascii text.[i + 5] >= 'a'
              && Char.lowercase_ascii text.[i + 5] <= 'z'))
    then
      match env.today with
      | Some t ->
          Buffer.add_string b t;
          go (i + 5)
      | None ->
          Error
            "This speaks of `today`, and the scenario does not say what day it \
             is. Add `today: YYYY-MM-DD` to the scenario."
    else (
      Buffer.add_char b text.[i];
      go (i + 1))
  in
  let* () = go 0 in
  Ok (Buffer.contents b)

let query (d : Data.t) st text :
    (Data.row list * Data.record, string) Stdlib.result =
  let* q = Data.parse_query d.records text in
  let r = Option.get (Data.find_record d.records q.of_type) in
  Ok (Data.run d.records st q, r)

(** The last [+] or [-] with a space each side, outside brackets. *)
let last_sign s =
  let n = String.length s in
  let depth = ref 0 and found = ref None in
  for i = 0 to n - 3 do
    if s.[i] = '(' then incr depth;
    if s.[i] = ')' then decr depth;
    if
      !depth = 0
      && s.[i] = ' '
      && (s.[i + 1] = '+' || s.[i + 1] = '-')
      && s.[i + 2] = ' '
    then found := Some (i, s.[i + 1])
  done;
  !found

let rec eval (d : Data.t) st env expr :
    (Data.value option, string) Stdlib.result =
  let e = String.trim expr in
  let n = String.length e in
  if lower e = "missing" then Ok None
  else if n >= 2 && e.[0] = '"' && e.[n - 1] = '"' then
    Ok (Some (Data.One (String.sub e 1 (n - 2))))
  else
    let whole_field =
      if n > 2 && e.[0] = '{' then
        match String.index_opt e '}' with
        | Some j when j + 1 < n && e.[j + 1] = '.' -> (
            let name = String.sub e 1 (j - 1) in
            let rest = String.sub e (j + 2) (n - j - 2) in
            match slot_field d st env name rest with
            | Ok (v, used) when used = String.length rest -> Some v
            | _ -> None)
        | _ -> None
      else None
    in
    match whole_field with
    | Some v -> Ok v
    | None -> (
        let* s = subst d st env e in
        let s = String.trim s in
        let m = String.length s in
        if starts "count(" s && m > 0 && s.[m - 1] = ')' then
          let* rows, _ = query d st (String.sub s 6 (m - 7)) in
          Ok (Some (Data.One (string_of_int (List.length rows))))
        else
          match last_sign s with
          | Some (i, sign) -> (
              let left = String.sub s 0 i in
              let right = String.trim (String.sub s (i + 3) (m - i - 3)) in
              let* l = eval d st { env with slots = [] } left in
              let l = match l with Some (Data.One x) -> x | _ -> "" in
              let days =
                List.find_map
                  (fun w ->
                    if Data.ends_with w right then
                      int_of_string_opt
                        (String.trim
                           (String.sub right 0
                              (String.length right - String.length w)))
                    else None)
                  [ " days"; " day" ]
              in
              match
                (days, float_of_string_opt l, float_of_string_opt right)
              with
              | Some k, _, _ when Data.is_date l ->
                  Ok
                    (Some
                       (Data.One (Day.shift l (if sign = '+' then k else -k))))
              | None, Some a, Some c ->
                  let v = if sign = '+' then a +. c else a -. c in
                  Ok
                    (Some
                       (Data.One
                          (if Float.is_integer v then
                             string_of_int (int_of_float v)
                           else string_of_float v)))
              | _ ->
                  Error
                    (Printf.sprintf
                       "%s cannot be worked out: `+` and `-` move a date by \
                        days (`today + 21 days`) or join two numbers."
                       (quoted e)))
          | None ->
              if String.contains s '"' || String.contains s '(' then
                Error
                  (Printf.sprintf
                     "%s cannot be worked out. A value is a slot, a field of a \
                      slot, `today`, `count(...)`, a date moved by days, a sum \
                      of two numbers, or one value written out."
                     (quoted e))
              else Ok (Some (Data.One s)))

(** A condition of the plain form: two values and a sign between them. *)
let test d st env text : (bool, string) Stdlib.result =
  let signs = [ " >= "; " <= "; " != "; " > "; " < "; " = " ] in
  match
    List.find_map
      (fun sg ->
        (* Outside the brackets of a count. *)
        let close =
          match String.rindex_opt text ')' with Some i -> i | None -> 0
        in
        match find_sub text sg close with
        | Some i -> Some (sg, i)
        | None -> (
            match find_sub text sg 0 with
            | Some i when String.index_opt text '(' = None -> Some (sg, i)
            | Some i
              when match String.index_opt text '(' with
                   | Some p -> i < p
                   | None -> true ->
                Some (sg, i)
            | _ -> None))
      signs
  with
  | None ->
      Error
        (Printf.sprintf
           "%s is not a condition. Write two values with one of =, !=, <, <=, \
            >, >= between them, as `count(loans where copy is {copy}) > 0`."
           (quoted text))
  | Some (sg, i) ->
      let k = String.length sg in
      let* l = eval d st env (String.sub text 0 i) in
      let* r =
        eval d st env (String.sub text (i + k) (String.length text - i - k))
      in
      let str = function Some (Data.One x) -> lower x | _ -> "missing" in
      let l = str l and r = str r in
      let c =
        match (float_of_string_opt l, float_of_string_opt r) with
        | Some a, Some b -> compare a b
        | _ -> compare l r
      in
      Ok
        (match String.trim sg with
        | ">=" -> c >= 0
        | "<=" -> c <= 0
        | "!=" -> c <> 0
        | ">" -> c > 0
        | "<" -> c < 0
        | _ -> c = 0)

(** One line of a body, taken apart: what is done, to which record, how it is
    found, and the fields set. *)
type statement =
  | Add of Data.record * (string * string) list
  | Change of Data.record * string * (string * string) list  (** by key *)
  | Change_every of string * (string * string) list  (** by a question *)
  | Remove of Data.record * string
  | Remove_every of string
  | Give of string

let statement (d : Data.t) (n : Source.node) : (statement, string) Stdlib.result
    =
  let t = String.trim n.text in
  let head, inline =
    match String.index_opt t ':' with
    | Some i ->
        ( String.trim (String.sub t 0 i),
          String.trim (String.sub t (i + 1) (String.length t - i - 1)) )
    | None -> (t, "")
  in
  let sets =
    List.filter
      (fun x -> x <> "")
      (Data.split_top "," inline
      @ List.map (fun (c : Source.node) -> String.trim c.text) n.children)
  in
  let rec assigns acc = function
    | [] -> Ok (List.rev acc)
    | a :: rest -> (
        match find_sub a " = " 0 with
        | Some i ->
            assigns
              (( String.trim (String.sub a 0 i),
                 String.trim (String.sub a (i + 3) (String.length a - i - 3)) )
              :: acc)
              rest
        | None ->
            Error
              (Printf.sprintf "%s does not set a field. Write `FIELD = VALUE`."
                 (quoted a)))
  in
  let fields (r : Data.record) sets =
    match
      List.find_opt
        (fun (f, _) ->
          not
            (List.exists
               (fun (x : Data.field) -> lower x.fname = lower f)
               r.fields))
        sets
    with
    | Some (f, _) ->
        Error
          (Printf.sprintf "%s has no field %s.%s"
             (String.capitalize_ascii (Data.article r.rname))
             (quoted f)
             (System.closest f
                (List.map (fun (x : Data.field) -> x.fname) r.fields)))
    | None -> Ok sets
  in
  let no_record what =
    Error
      (Printf.sprintf "%s does not begin with a record of %s. Its records: %s."
         (quoted what) d.name
         (String.concat ", "
            (List.map (fun (r : Data.record) -> r.rname) d.records)))
  in
  if starts "give " t then Ok (Give (after "give" t))
  else if starts "add " head then
    match record_of_prefix d (after "add" head) with
    | Some (r, "") ->
        let* sets = assigns [] sets in
        let* sets = fields r sets in
        Ok (Add (r, sets))
    | _ -> no_record (after "add" head)
  else if starts "change every " head then
    let q = after "change every" head in
    let* parsed = Data.parse_query d.records q in
    let r = Option.get (Data.find_record d.records parsed.of_type) in
    let* sets = assigns [] sets in
    let* sets = fields r sets in
    Ok (Change_every (q, sets))
  else if starts "change " head then
    match record_of_prefix d (after "change" head) with
    | Some (r, key) when key <> "" ->
        let* sets = assigns [] sets in
        let* sets = fields r sets in
        Ok (Change (r, key, sets))
    | _ -> no_record (after "change" head)
  else if starts "remove every " t then
    let q = after "remove every" t in
    let* _ = Data.parse_query d.records q in
    Ok (Remove_every q)
  else if starts "remove " t then
    match record_of_prefix d (after "remove" t) with
    | Some (r, key) when key <> "" -> Ok (Remove (r, key))
    | _ -> no_record (after "remove" t)
  else
    Error
      (Printf.sprintf
         "%s is not a line of a body. A body has `add RECORD: FIELD = VALUE, \
          ...`, `change RECORD KEY: FIELD = VALUE`, `change every RECORDS \
          where CONDITION: FIELD = VALUE`, `remove RECORD KEY`, `remove every \
          RECORDS where CONDITION` and `give VALUE`."
         (quoted t))

(** The record a statement touches, for what its component may keep. *)
let touched (d : Data.t) = function
  | Add (r, _) -> Some ("adds", r)
  | Change (r, _, _) -> Some ("changes", r)
  | Remove (r, _) -> Some ("removes", r)
  | Change_every (q, _) | Remove_every q -> (
      match Data.parse_query d.records q with
      | Ok p ->
          Some ("changes", Option.get (Data.find_record d.records p.of_type))
      | Error _ -> None)
  | Give _ -> None

let set_to vs =
  ": "
  ^ String.concat ", "
      (List.map
         (fun (f, v) ->
           f ^ " = "
           ^
           match v with
           | Some (Data.One s) -> s
           | None -> "missing"
           | Some _ -> "...")
         vs)

(** Run one line of a body. Gives the state after, what was done in words, and
    what the operation gives back if this line says. *)
let exec (d : Data.t) st env (n : Source.node) :
    (Data.state * string list * string option, string) Stdlib.result =
  let* stmt = statement d n in
  let values sets =
    let rec go acc = function
      | [] -> Ok (List.rev acc)
      | (f, e) :: rest ->
          let* v = eval d st env e in
          go ((f, v) :: acc) rest
    in
    go [] sets
  in
  let real (r : Data.record) f =
    match
      List.find_opt (fun (x : Data.field) -> lower x.fname = lower f) r.fields
    with
    | Some x -> x.fname
    | None -> f
  in
  let key_of e =
    let* v = eval d st env e in
    match v with
    | Some (Data.One k) -> Ok (Data.norm_key k)
    | _ -> Error (Printf.sprintf "%s does not name a record." (quoted e))
  in
  let find (r : Data.record) k =
    match
      List.find_opt
        (fun (row : Data.row) -> Data.key_text r row.values = k)
        (Data.rows_in st r.rname)
    with
    | Some row -> Ok row
    | None -> Error (Printf.sprintf "There is no %s %s." r.rname (quoted k))
  in
  match stmt with
  | Give e -> (
      let* v = eval d st env e in
      match v with
      | Some (Data.One s) -> Ok (st, [], Some s)
      | _ ->
          Error (Printf.sprintf "%s is not a single value to give." (quoted e)))
  | Add (r, sets) ->
      let* vs = values sets in
      let vs =
        List.filter_map (fun (f, v) -> Option.map (fun v -> (real r f, v)) v) vs
      in
      let* st, row = Data.add d.records st r vs in
      Ok
        ( st,
          [ "added " ^ Data.name_of r row ],
          if r.key = [] then None else Some (Data.key_text r row.values) )
  | Change (r, key, sets) ->
      let* k = key_of key in
      let* row = find r k in
      let* vs = values sets in
      let* st, row = Data.change d.records st r row vs in
      Ok (st, [ "changed " ^ Data.name_of r row ^ set_to vs ], None)
  | Change_every (q, sets) ->
      let* q = subst d st env q in
      let* rows, r = query d st q in
      let* vs = values sets in
      let rec each st said = function
        | [] -> Ok (st, said, None)
        | row :: rest ->
            let* st, row = Data.change d.records st r row vs in
            each st
              (said @ [ "changed " ^ Data.name_of r row ^ set_to vs ])
              rest
      in
      each st [] rows
  | Remove (r, key) ->
      let* k = key_of key in
      let* row = find r k in
      let* st, also = Data.remove d.records st r row in
      Ok (st, ("removed " ^ Data.name_of r row) :: also, None)
  | Remove_every q ->
      let* q = subst d st env q in
      let* rows, r = query d st q in
      let rec each st said = function
        | [] -> Ok (st, said, None)
        | row :: rest ->
            if not (List.memq row (Data.rows_in st r.rname)) then
              each st said rest
            else
              let* st, also = Data.remove d.records st r row in
              each st (said @ (("removed " ^ Data.name_of r row) :: also)) rest
      in
      each st [] rows

(** What can be seen wrong in the bodies before anything is run. *)
let static (s : System.t) (d : Data.t) : (int * string) list =
  let problems = ref [] in
  let problem line m = problems := !problems @ [ (line, m) ] in
  List.iter
    (fun (p : System.participant) ->
      List.iter
        (fun (o : System.operation) ->
          List.iter
            (fun (e, line, _) ->
              if not (List.exists (fun x -> lower x = lower e) o.oends) then
                problem line
                  (Printf.sprintf
                     "`%s when:` names an ending that `%s` does not have%s." e
                     o.oname
                     (if o.oends = [] then ": it has no `ends:`"
                      else " (" ^ String.concat ", " o.oends ^ ")")))
            o.guards;
          List.iter
            (fun (_, line, cond) ->
              if
                not
                  (List.exists
                     (fun sg -> find_sub cond sg 0 <> None)
                     [ " >= "; " <= "; " != "; " > "; " < "; " = " ])
              then
                problem line
                  (Printf.sprintf
                     "%s is not a condition. Write two values with one of =, \
                      !=, <, <=, >, >= between them, as `count(loans where \
                      copy is {copy}) > 0`."
                     (quoted cond)))
            o.guards;
          List.iter
            (fun (n : Source.node) ->
              match statement d n with
              | Error m -> problem n.line m
              | Ok stmt -> (
                  match touched d stmt with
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
  let activity =
    Option.bind activity_name (fun a ->
        List.find_opt
          (fun (x : System.activity) -> lower x.aname = lower a)
          s.activities)
  in
  let example =
    Option.bind from_name (fun e ->
        List.find_opt
          (fun (x : Data.example) -> lower x.ename = lower e)
          d.examples)
  in
  (match (activity_name, activity) with
  | None, _ ->
      problem n.line "A scenario says which activity it runs: `of: ACTIVITY`."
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
  let trace = ref [] in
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
                  problem c.line
                    (Printf.sprintf
                       "%s is not something %s concerns at its start%s."
                       (quoted k) (quoted a.aname)
                       (if a.concerns = [] then ""
                        else
                          " (it concerns "
                          ^ String.concat ", "
                              (List.map
                                 (fun (x : Domain.thing) -> x.name)
                                 a.concerns)
                          ^ ")"))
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
                      else things := !things @ [ (lower k, key) ])))
      | k, Some v when String.length k > 8 && Data.ends_with " chooses" k ->
          choices :=
            !choices
            @ [
                ( lower (String.trim (String.sub k 0 (String.length k - 8))),
                  v,
                  c.line );
              ]
      | k, _ when List.mem (lower k) [ "of"; "from"; "today"; "expect" ] -> ()
      | _ ->
          problem c.line
            (Printf.sprintf
               "I can't read %s in a scenario. Its lines are `of: ACTIVITY`, \
                `from: EXAMPLE SET`, `today: DATE`, `the THING: KEY` for each \
                thing the activity concerns, `WHO chooses: WAY`, and \
                `expect:`."
               (quoted c.text)))
    n.children;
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
        let the_op =
          match stp.op with
          | None -> None
          | Some name ->
              Option.bind
                (List.find_opt
                   (fun (p : System.participant) -> p.pname = stp.towards)
                   s.participants)
                (fun p ->
                  List.find_opt
                    (fun (o : System.operation) -> o.oname = name)
                    p.can)
        in
        match the_op with
        | None ->
            say (head ^ "  (words: nothing is run)");
            (* With nothing to run, a step ends in its ordinary way. *)
            ()
        | Some o -> (
            let fail m =
              problem stp.sline
                (Printf.sprintf "In the scenario %s, step %d: %s" (quoted sname)
                   num m);
              say (head ^ "  !! " ^ m);
              raise (Over "not run to its end")
            in
            let keys =
              List.map
                (fun fill ->
                  match List.assoc_opt fill !things with
                  | Some k -> k
                  | None ->
                      fail
                        (Printf.sprintf
                           "the scenario does not say which record %s is. Add \
                            `%s: KEY`."
                           (quoted fill) fill))
                stp.fills
            in
            let env =
              {
                slots =
                  List.rev
                    (List.fold_left2
                       (fun acc sl k ->
                         if List.mem_assoc (lower sl) acc then acc
                         else (lower sl, k) :: acc)
                       [] o.slots keys);
                today;
              }
            in
            let ordinary = match o.oends with e :: _ -> Some e | [] -> None in
            let ending =
              List.find_map
                (fun (e, _, cond) ->
                  match test d !st env cond with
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
            let done_ = ref [] and gave = ref None in
            if is_ordinary then (
              let before = !st in
              List.iter
                (fun (b : Source.node) ->
                  match exec d !st env b with
                  | Ok (st', said, g) ->
                      st := st';
                      done_ := !done_ @ said;
                      if g <> None then gave := g
                  | Error m ->
                      st := before;
                      fail (Printf.sprintf "`%s` was refused. %s" o.oname m))
                o.body;
              match stp.given with
              | Some name -> (
                  match !gave with
                  | Some k ->
                      things := (name, k) :: List.remove_assoc name !things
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
      try
        items a.body;
        ended := "done"
      with Over how -> ended := how)
  | _ -> ended := "not run");
  (* What was expected. Of a run that did not get to its end, the cause is
     the one problem. *)
  let broken = !ended = "not run" || !ended = "not run to its end" in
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
                         "In the scenario %s, the activity was expected to end \
                          %s, and it ended: %s."
                         (quoted sname) (quoted want) !ended);
                  Some
                    ( "ends",
                      (if ok then !ended
                       else Printf.sprintf "%s  (expected: %s)" !ended want),
                      ok )
              | qtext, Some want when want <> "" && !ended <> "not run" -> (
                  let q =
                    match
                      List.find_opt
                        (fun (name, _, _) -> lower name = lower qtext)
                        d.questions
                    with
                    | Some (_, _, q) -> Ok q
                    | None -> Data.parse_query d.records qtext
                  in
                  match q with
                  | Error m ->
                      problem g.line m;
                      None
                  | Ok q ->
                      let got = Data.answer d.records !st q in
                      let norm x =
                        List.sort compare
                          (List.map Data.norm_key (Data.commas (lower x)))
                      in
                      let ok = norm got = norm want in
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
  }

let all (s : System.t) (d : Data.t) : (int * string) list * result list =
  let results = List.map (scenario s d) s.scenarios in
  (static s d @ List.concat_map (fun r -> r.problems) results, results)

let show (r : result) : string =
  let b = Buffer.create 256 in
  Printf.bprintf b "%s (a scenario of %s, from %s)\n" r.sname
    (quoted r.activity) (quoted r.from);
  if r.trace <> [] then (
    Printf.bprintf b "\nWhat happened\n";
    List.iter (fun l -> Printf.bprintf b "  %s\n" l) r.trace);
  Printf.bprintf b "\nEnded: %s\n" r.ended;
  if r.expects <> [] && r.ended <> "not run" && r.ended <> "not run to its end"
  then (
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
