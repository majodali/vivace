(** The one expression language of the plain form (D47). A condition is the same
    after [where], in [WAY when:] and in a scenario; a field is reached one way,
    with a dot. An expression is read once into a tree, checked against the data
    model without being run, and worked out against the records kept. *)

module Data = Data_model

let lower = String.lowercase_ascii
let quoted = System.quoted
let ( let* ) = Result.bind
let starts = System.starts
let after = System.after

(** The slot the record at hand is bound to after `RECORDS where`: how a fact
    about it reaches it from inside a further `where`. *)
let this_slot rname = "this " ^ lower rname

type t =
  | Word of string
      (** a field of the record at hand, or else a value written out *)
  | Text of string  (** a value in quotes: never a field *)
  | Missing
  | Today
  | Slot of string
  | Dot of t * string  (** a field of a record *)
  | Days of int
  | Key of t list  (** what identifies a record by several fields *)
  | Rows of string * t option  (** records, and which of them *)
  | Where of t * t
      (** those of a list of records for which a condition holds *)
  | Count of t
  | Exists of t
  | Sum of t  (** of a list of numbers *)
  | First of t * string
      (** of records, the one with the least of a field: the earliest *)
  | Plus of t * t
  | Minus of t * t
  | Cmp of string * t * t
  | Is_empty of t
  | Is_missing of t
  | Includes of t * t
  | And of t * t
  | Or of t * t
  | Not of t

(** {1 Reading} *)

type tok = W of string | Q of string | S of string | P of string

let is_letter c =
  let c = Char.lowercase_ascii c in
  c >= 'a' && c <= 'z'

let tokens (s : string) : (tok list, string) result =
  let n = String.length s in
  let space i = i < 0 || i >= n || s.[i] = ' ' || s.[i] = '\t' in
  let rec go i acc =
    if i >= n then Ok (List.rev acc)
    else
      match s.[i] with
      | ' ' | '\t' -> go (i + 1) acc
      | '"' -> (
          match String.index_from_opt s (i + 1) '"' with
          | None -> Error "A value in quotes is not closed."
          | Some j -> go (j + 1) (Q (String.sub s (i + 1) (j - i - 1)) :: acc))
      | '{' -> (
          match String.index_from_opt s i '}' with
          | None -> Error "A slot is written `{NAME}`, and one is not closed."
          | Some j ->
              go (j + 1)
                (S (String.trim (String.sub s (i + 1) (j - i - 1))) :: acc))
      | ('(' | ')' | ',') as c -> go (i + 1) (P (String.make 1 c) :: acc)
      | ('!' | '<' | '>') when i + 1 < n && s.[i + 1] = '=' ->
          go (i + 2) (P (String.sub s i 2) :: acc)
      | ('<' | '>' | '=') as c -> go (i + 1) (P (String.make 1 c) :: acc)
      | ('+' | '-' | '/') as c when space (i - 1) && space (i + 1) ->
          go (i + 1) (P (String.make 1 c) :: acc)
      | '.'
        when i > 0
             && (s.[i - 1] = '}' || s.[i - 1] = ')')
             && i + 1 < n
             && is_letter s.[i + 1] ->
          go (i + 1) (P "." :: acc)
      | _ ->
          (* A word runs to a space or a sign. A dot between two letters cuts
             it: the field of a field. *)
          let rec word j at =
            if j >= n then j
            else
              match s.[j] with
              | ' ' | '\t' | '"' | '{' | '}' | '(' | ')' | ',' | '=' | '<' | '>'
                ->
                  j
              | '!' when j + 1 < n && s.[j + 1] = '=' -> j
              | '.'
                when (not at) && j > i
                     && is_letter s.[j - 1]
                     && j + 1 < n
                     && is_letter s.[j + 1] ->
                  j
              | c -> word (j + 1) (at || c = '@')
          in
          let j = word i false in
          let j = if j = i then i + 1 else j in
          let acc = W (String.sub s i (j - i)) :: acc in
          if j < n && s.[j] = '.' && j + 1 < n && is_letter s.[j + 1] then
            go (j + 1) (P "." :: acc)
          else go j acc
  in
  go 0 []

let stop w =
  List.mem (lower w) [ "and"; "or"; "not"; "is"; "includes"; "where" ]

let shown = function
  | W w -> w
  | Q q -> "\"" ^ q ^ "\""
  | S s -> "{" ^ s ^ "}"
  | P p -> p

let of_phrase p =
  match String.split_on_char ' ' (lower p) with
  | [ "today" ] -> Today
  | [ "missing" ] -> Missing
  | [ n; ("days" | "day") ] when int_of_string_opt n <> None ->
      Days (int_of_string n)
  | _ -> Word p

let parse (text : string) : (t, string) result =
  let* toks = tokens text in
  let toks = ref toks in
  let peek () = match !toks with x :: _ -> Some x | [] -> None in
  let next () = match !toks with _ :: r -> toks := r | [] -> () in
  let word w =
    match peek () with Some (W x) when lower x = w -> true | _ -> false
  in
  let exception Bad of string in
  let bad m = raise (Bad m) in
  let phrase () =
    let rec go acc =
      match peek () with
      | Some (W w) when not (stop w) ->
          next ();
          go (w :: acc)
      | _ -> List.rev acc
    in
    String.concat " " (go [])
  in
  let rec expr () =
    let l = conj () in
    if word "or" then (
      next ();
      Or (l, expr ()))
    else l
  and conj () =
    let l = neg () in
    if word "and" then (
      next ();
      And (l, conj ()))
    else l
  and neg () =
    if word "not" then (
      next ();
      Not (neg ()))
    else cmp ()
  and cmp () =
    let l = sum () in
    match peek () with
    | Some (P (("=" | "!=" | "<" | "<=" | ">" | ">=") as op)) ->
        next ();
        Cmp (op, l, sum ())
    | Some (W w) when lower w = "is" -> (
        next ();
        let no =
          if word "not" then (
            next ();
            true)
          else false
        in
        let wrap e = if no then Not e else e in
        match peek () with
        | Some (W w) when lower w = "empty" ->
            next ();
            wrap (Is_empty l)
        | Some (W w) when lower w = "missing" ->
            next ();
            wrap (Is_missing l)
        | _ ->
            bad
              "`is` is followed by `empty`, `missing`, `not empty` or `not \
               missing`. To compare two values write `=` or `!=`.")
    | Some (W w) when lower w = "includes" ->
        next ();
        Includes (l, sum ())
    | _ -> l
  and sum () =
    let rec go l =
      match peek () with
      | Some (P "+") ->
          next ();
          go (Plus (l, key ()))
      | Some (P "-") ->
          next ();
          go (Minus (l, key ()))
      | _ -> l
    in
    go (key ())
  and key () =
    let first = post () in
    let rec go acc =
      match peek () with
      | Some (P "/") ->
          next ();
          go (post () :: acc)
      | _ -> List.rev acc
    in
    match go [ first ] with [ one ] -> one | several -> Key several
  and post () =
    let rec go e =
      match peek () with
      | Some (P ".") ->
          next ();
          let f = phrase () in
          if f = "" then bad "A dot is followed by the name of a field.";
          go (Dot (e, f))
      | Some (W w)
        when lower w = "where" && match e with Dot _ -> true | _ -> false ->
          (* Those of a list held by a record: `{job}.work done where ...`. *)
          next ();
          Where (e, expr ())
      | _ -> e
    in
    go (prim ())
  and records () =
    (* Inside the brackets of [count] and [exists]. *)
    match expr () with
    | Word p -> Rows (p, None)
    | e -> e
  and prim () =
    match peek () with
    | Some (P "(") ->
        next ();
        let e = expr () in
        close ();
        e
    | Some (Q q) ->
        next ();
        Text q
    | Some (S s) ->
        next ();
        Slot s
    | Some (W w) when not (stop w) -> (
        let p = phrase () in
        match (lower p, peek ()) with
        | ("count" | "exists" | "sum"), Some (P "(") ->
            next ();
            let r = records () in
            close ();
            if lower p = "count" then Count r
            else if lower p = "sum" then Sum r
            else Exists r
        | "first", Some (P "(") ->
            next ();
            let r = records () in
            (match peek () with
            | Some (P ",") -> next ()
            | _ ->
                bad
                  "`first(...)` says by which field: `first(holds where title \
                   = {title}, by placed on)`.");
            (match peek () with
            | Some (W w) when lower w = "by" -> next ()
            | _ ->
                bad
                  "`first(...)` says by which field: `first(holds where title \
                   = {title}, by placed on)`.");
            let f = phrase () in
            if f = "" then bad "After `by` comes the name of a field.";
            close ();
            First (r, f)
        | _, Some (W w) when lower w = "where" ->
            next ();
            Rows (p, Some (expr ()))
        | _ -> of_phrase p)
    | Some t ->
        bad (Printf.sprintf "A value was expected where %s stands." (shown t))
    | None -> bad "A value was expected at the end."
  and close () =
    match peek () with
    | Some (P ")") -> next ()
    | _ -> bad "A bracket is not closed."
  in
  match expr () with
  | exception Bad m ->
      Error (Printf.sprintf "I can't read %s. %s" (quoted text) m)
  | e -> (
      match !toks with
      | [] -> Ok e
      | t :: _ ->
          Error
            (Printf.sprintf
               "I can't read %s from %s on. A value with `and`, `or`, `is`, \
                `not`, a comma or a sign in it is written in quotes."
               (quoted text)
               (quoted (shown t))))

(** {1 Checking, with nothing run} *)

(** The record types an expression checked since this was emptied reads: named
    after `where` or reached through a field that points to one. A component
    works on what it stores (D62), so its operations are held to that. *)
let read_log : string list ref = ref []

let reads_of (f : unit -> 'a) : 'a * string list =
  let before = !read_log in
  read_log := [];
  let x = f () in
  let seen = List.sort_uniq compare !read_log in
  read_log := before;
  (x, seen)

type sort =
  | Ty of Data.ty  (** of a known type *)
  | Lit of string  (** a value written out *)
  | Nil  (** [missing] *)
  | Truth
  | Recs of Data.record
  | Span
  | Unknown

let find_field (r : Data.record) f =
  List.find_opt (fun (x : Data.field) -> lower x.fname = lower f) r.fields

let no_field (r : Data.record) f =
  Printf.sprintf "%s has no field %s.%s Its fields: %s."
    (String.capitalize_ascii (Data.article r.rname))
    (quoted f)
    (System.closest f (List.map (fun (x : Data.field) -> x.fname) r.fields))
    (String.concat ", " (List.map (fun (x : Data.field) -> x.fname) r.fields))

let plural_record (d : Data.t) p =
  List.find_opt
    (fun (r : Data.record) ->
      lower r.plural = lower p || lower r.rname = lower p)
    d.records

let no_records (d : Data.t) p =
  Printf.sprintf "%s names no records%s. Its records: %s.%s" (quoted p)
    (if d.name = "" then "" else " of " ^ d.name)
    (String.concat ", "
       (List.map (fun (r : Data.record) -> r.plural) d.records))
    (System.closest p (List.map (fun (r : Data.record) -> r.plural) d.records))

let many = function
  | Data.List _ | Data.Set _ | Data.Map _ | Data.Back _ -> true
  | _ -> false

let element = function
  | Data.List e | Data.Set e -> e
  | Data.Back (n, _, _) -> Data.Record n
  | _ -> Data.Bad

(** Whether two simple types can be compared or one written to the other. *)
let tag = function
  | Data.Text | Data.One_of _ -> 0
  | Data.Number -> 1
  | Data.Date -> 2
  | Data.Yes_no -> 3

let rec written = function
  | Word p -> p
  | Text s -> "\"" ^ s ^ "\""
  | Missing -> "missing"
  | Today -> "today"
  | Slot s -> "{" ^ s ^ "}"
  | Dot (e, f) -> written e ^ "." ^ f
  | Days n -> string_of_int n ^ " days"
  | Key es -> String.concat " / " (List.map written es)
  | Rows (p, None) -> p
  | Rows (p, Some c) -> p ^ " where " ^ written c
  | Where (e, c) -> written e ^ " where " ^ written c
  | Sum e -> "sum(" ^ written e ^ ")"
  | First (e, f) -> "first(" ^ written e ^ ", by " ^ f ^ ")"
  | Count e -> "count(" ^ written e ^ ")"
  | Exists e -> "exists(" ^ written e ^ ")"
  | Plus (a, b) -> written a ^ " + " ^ written b
  | Minus (a, b) -> written a ^ " - " ^ written b
  | Cmp (op, a, b) -> written a ^ " " ^ op ^ " " ^ written b
  | Is_empty e -> written e ^ " is empty"
  | Is_missing e -> written e ^ " is missing"
  | Includes (a, b) -> written a ^ " includes " ^ written b
  | And (a, b) -> inner a ^ " and " ^ inner b
  | Or (a, b) -> inner a ^ " or " ^ inner b
  | Not e -> "not " ^ inner e

(* Beneath `and`, `or` and `not`, a part that is itself one of them keeps its
   brackets: what is written reads back to the same tree. *)
and inner e =
  match e with
  | And _ | Or _ | Rows (_, Some _) | Where _ -> "(" ^ written e ^ ")"
  | _ -> written e

(** The sort of an expression and what is wrong with it. [slots] gives the type
    of each slot; [row] the record at hand, after a [where]. *)
let check (d : Data.t) (slots : (string * Data.ty) list)
    (row : Data.record option) (e : t) : sort * string list =
  let slots =
    ref
      (match row with
      | Some r -> (this_slot r.rname, Data.Record r.rname) :: slots
      | None -> slots)
  in
  (* Slots a writer can name: not the one the record at hand is bound to. *)
  let named l = List.filter (fun (n, _) -> not (starts "this " n)) l in
  let faults = ref [] in
  let fault m = if not (List.mem m !faults) then faults := !faults @ [ m ] in
  let truth what s =
    match s with
    | Truth | Unknown | Ty (Data.Simple Data.Yes_no) -> ()
    | _ ->
        fault
          (Printf.sprintf
             "%s is not a condition. A condition compares two values (`=`, \
              `!=`, `<`, `<=`, `>`, `>=`), or is `... is empty`, `... is \
              missing`, `... includes ...` or `exists(...)`."
             (quoted (written what)))
  in
  let rec go row e : sort =
    let rec of_row = function
      | Word p -> Option.bind row (fun r -> find_field r p) <> None
      | Dot (b, _) -> of_row b
      | Plus (a, b) | Minus (a, b) -> of_row a || of_row b
      | Key es -> List.exists of_row es
      | _ -> false
    in
    match e with
    | Word p -> (
        match Option.bind row (fun r -> find_field r p) with
        | Some f -> Ty f.ty
        | None -> Lit p)
    | Text s -> Lit s
    | Missing -> Nil
    | Today -> Ty (Data.Simple Data.Date)
    | Days _ ->
        fault
          (Printf.sprintf
             "%s stands only after `+` or `-`, to move a date: `today + 21 \
              days`."
             (quoted (written e)));
        Unknown
    | Slot s -> (
        match List.assoc_opt (lower s) !slots with
        | Some t -> Ty t
        | None ->
            fault
              (Printf.sprintf "{%s} is not a slot here. The slots: %s." s
                 (if named !slots = [] then "none"
                  else
                    String.concat ", "
                      (List.map (fun (n, _) -> "{" ^ n ^ "}") (named !slots))));
            Unknown)
    | Dot (Word w, f)
      when lower w = "this"
           && row <> None
           && Option.bind row (fun r -> find_field r w) = None -> (
        (* `this.FIELD`: the field of the record at hand, said outright. *)
        let r = Option.get row in
        match find_field r f with
        | Some x -> Ty x.ty
        | None ->
            fault (no_field r f);
            Unknown)
    | Dot (b, f) -> (
        match go row b with
        | Ty t -> (
            match Data.bare t with
            | Data.Record n | Data.Private n -> (
                let r = Option.get (Data.find_record d.records n) in
                if r.key <> [] then read_log := r.rname :: !read_log;
                match find_field r f with
                | Some x -> Ty x.ty
                | None ->
                    fault (no_field r f);
                    Unknown)
            | Data.Bad | Data.Open _ -> Unknown
            | (Data.List e | Data.Set e)
              when match Data.bare e with
                   | Data.Record _ | Data.Private _ -> true
                   | _ -> false -> (
                (* A field of each of a list of records: a list of it. *)
                match Data.bare e with
                | Data.Record n | Data.Private n -> (
                    let r = Option.get (Data.find_record d.records n) in
                    if r.key <> [] then read_log := r.rname :: !read_log;
                    match find_field r f with
                    | Some x -> Ty (Data.List x.ty)
                    | None ->
                        fault (no_field r f);
                        Unknown)
                | _ -> Unknown)
            | t ->
                fault
                  (Printf.sprintf
                     "%s is %s, so it has no field of its own (`.%s`)."
                     (quoted (written b))
                     (Data.held d.records t) f);
                Unknown)
        | Unknown -> Unknown
        | _ ->
            fault
              (Printf.sprintf
                 "%s is not a record, so it has no field (`.%s`). A dot \
                  follows a slot or a field that holds a record."
                 (quoted (written b))
                 f);
            Unknown)
    | Key es ->
        List.iter (fun x -> ignore (go row x)) es;
        Unknown
    | Rows (p, c) -> (
        match plural_record d p with
        | None ->
            fault (no_records d p);
            Unknown
        | Some r ->
            read_log := r.rname :: !read_log;
            let outer = !slots in
            slots := (this_slot r.rname, Data.Record r.rname) :: outer;
            Option.iter (fun c -> truth c (go (Some r) c)) c;
            slots := outer;
            Recs r)
    | Where (e, c) -> (
        match go row e with
        | Ty t as it -> (
            match
              match Data.bare t with
              | Data.List e | Data.Set e -> (
                  match Data.bare e with
                  | Data.Record n | Data.Private n ->
                      Data.find_record d.records n
                  | _ -> None)
              | _ -> None
            with
            | Some r ->
                truth c (go (Some r) c);
                it
            | None ->
                fault
                  (Printf.sprintf
                     "%s is not a list of records, so `where` cannot choose \
                      among them."
                     (quoted (written e)));
                Unknown)
        | Unknown -> Unknown
        | _ ->
            fault
              (Printf.sprintf
                 "%s is not a list of records, so `where` cannot choose among \
                  them."
                 (quoted (written e)));
            Unknown)
    | First (x, f) -> (
        match go row x with
        | Recs r ->
            (match find_field r f with
            | None -> fault (no_field r f)
            | Some _ -> ());
            Ty (Data.Record r.rname)
        | Unknown -> Unknown
        | _ ->
            fault
              (Printf.sprintf
                 "`first(...)` takes records (`first(holds where title = \
                  {title}, by placed on)`), and %s is not records."
                 (quoted (written x)));
            Unknown)
    | Sum x ->
        (match go row x with
        | Unknown -> ()
        | Ty t
          when match Data.bare t with
               | Data.List e | Data.Set e ->
                   Data.bare e = Data.Simple Data.Number
               | _ -> false ->
            ()
        | _ ->
            fault
              (Printf.sprintf
                 "`sum(...)` takes a list of numbers (`sum({job}.work \
                  done.minutes)`), and %s is not one."
                 (quoted (written x))));
        Ty (Data.Simple Data.Number)
    | Count x ->
        (match go row x with
        | Recs _ | Unknown -> ()
        | Ty t when many (Data.bare t) -> ()
        | _ ->
            fault
              "`count(...)` takes records (`count(loans where ...)`) or a \
               list, a set or what points here (`count({job}.work done)`).");
        Ty (Data.Simple Data.Number)
    | Exists x ->
        (match go row x with
        | Recs _ | Unknown -> ()
        | Ty t when many (Data.bare t) -> ()
        | _ ->
            fault
              "`exists(...)` takes records (`exists(loans where ...)`) or a \
               list.");
        Truth
    | Plus (l, Days _) | Minus (l, Days _) ->
        (match go row l with
        | Ty t when Data.bare t = Data.Simple Data.Date -> ()
        | Lit v when Data.is_date v -> ()
        | Unknown -> ()
        | _ ->
            fault
              (Printf.sprintf "%s is not a date, so it cannot be moved by days."
                 (quoted (written l))));
        Ty (Data.Simple Data.Date)
    | Plus (l, r) | Minus (l, r) ->
        List.iter
          (fun x ->
            match go row x with
            | Ty t when Data.bare t = Data.Simple Data.Number -> ()
            | Lit v when float_of_string_opt v <> None -> ()
            | Unknown -> ()
            | _ ->
                fault
                  (Printf.sprintf
                     "%s is not a number. `+` and `-` join two numbers, or \
                      move a date by days (`today + 21 days`)."
                     (quoted (written x))))
          [ l; r ];
        Ty (Data.Simple Data.Number)
    | Cmp (_, l, r) ->
        let sl = go row l and sr = go row r in
        let against what t v =
          match Data.bare t with
          | Data.Simple _ as t -> (
              match Data.literal_fault (quoted (written what)) t v with
              | Some m -> fault m
              | None -> ())
          | t when many t ->
              fault
                (Printf.sprintf
                   "%s is %s, not one value. Write `%s includes %s`, or `%s is \
                    empty`."
                   (quoted (written what))
                   (Data.held d.records t) (written what) v (written what))
          | _ -> ()
        in
        (* A word that is a field of the record and also one of the values
           the other side can take, or a word of the language that is: both
           readings are possible here, and neither is taken (D49). *)
        let two_ways a sb =
          match sb with
          | Ty t -> (
              match Data.bare t with
              | Data.Simple (Data.One_of ws) -> (
                  let has w = List.mem (lower w) (List.map lower ws) in
                  match a with
                  | Word p
                    when has p
                         && Option.bind row (fun r -> find_field r p) <> None ->
                      fault
                        (Printf.sprintf
                           "%s can be read two ways here: it is a field of %s, \
                            and one of the values of %s. Nothing is chosen \
                            between them. For the value write \"%s\"; for the \
                            field write `this.%s`."
                           (quoted p)
                           (Data.article (Option.get row).rname)
                           (Data.held d.records t) p p)
                  | (Today | Missing | Days _) when has (written a) ->
                      fault
                        (Printf.sprintf
                           "%s can be read two ways here: it is a word of the \
                            language, and one of the values of %s. Nothing is \
                            chosen between them. For the value write \"%s\"."
                           (quoted (written a))
                           (Data.held d.records t) (written a))
                  | _ -> ())
              | _ -> ())
          | _ -> ()
        in
        two_ways l sr;
        two_ways r sl;
        (match (sl, sr) with
        | (Truth | Recs _ | Span), _ | _, (Truth | Recs _ | Span) ->
            fault
              (Printf.sprintf
                 "%s compares something that is not a value. Records are \
                  counted first: `count(loans where ...) > 0`."
                 (quoted (written e)))
        | Lit _, _ when row <> None && not (of_row r) -> (
            (* After a `where`, one side at least is a field of the record. *)
            match (l, row) with
            | Word p, Some r -> fault (no_field r p)
            | _ -> ())
        | Ty t, Lit v -> against l t v
        | Lit v, Ty t -> against r t v
        | Ty a, Ty b -> (
            match (Data.bare a, Data.bare b) with
            | (Data.Record n | Data.Private n), (Data.Record m | Data.Private m)
              when lower n <> lower m ->
                fault
                  (Printf.sprintf "%s is %s and %s is %s: they are never equal."
                     (quoted (written l))
                     (Data.article n)
                     (quoted (written r))
                     (Data.article m))
            | Data.Simple x, Data.Simple y when tag x <> tag y ->
                fault
                  (Printf.sprintf
                     "%s is %s and %s is %s: they cannot be compared."
                     (quoted (written l))
                     (Data.held d.records a)
                     (quoted (written r))
                     (Data.held d.records b))
            | x, _ when many x -> against l x (written r)
            | _ -> ())
        | _ -> ());
        Truth
    | Is_empty x ->
        (match go row x with
        | Ty t when many (Data.bare t) -> ()
        | Unknown -> ()
        | Ty t ->
            fault
              (Printf.sprintf
                 "%s is %s: one value, which is missing or not, never empty. \
                  Write `%s is missing`."
                 (quoted (written x))
                 (Data.held d.records t) (written x))
        | _ -> (
            match (x, row) with
            | Word p, Some r -> fault (no_field r p)
            | _ ->
                fault
                  (Printf.sprintf "%s is not a field, so it cannot be empty."
                     (quoted (written x)))));
        Truth
    | Is_missing x ->
        (* A field of the record at hand that is never missing. *)
        (match (x, row) with
        | Word w, Some r -> (
            match find_field r w with
            | Some f when not f.optional ->
                fault
                  (Printf.sprintf
                     "%s is never missing: its type does not say `if any`."
                     (quoted f.fname))
            | _ -> ())
        | _ -> ());
        (match go row x with
        | Ty t when many (Data.bare t) ->
            fault
              (Printf.sprintf
                 "%s is %s, which is never missing: with nothing in it, it is \
                  empty. Write `%s is empty`."
                 (quoted (written x))
                 (Data.held d.records t) (written x))
        | Ty _ | Unknown -> ()
        | _ -> (
            match (x, row) with
            | Word p, Some r -> fault (no_field r p)
            | _ ->
                fault
                  (Printf.sprintf "%s is not a field, so it cannot be missing."
                     (quoted (written x)))));
        Truth
    | Includes (l, r) ->
        let sr = go row r in
        (match go row l with
        | Ty t when many (Data.bare t) -> (
            match (Data.bare (element (Data.bare t)), sr) with
            | (Data.Simple _ as et), Lit v -> (
                match Data.literal_fault (quoted (written l)) et v with
                | Some m -> fault m
                | None -> ())
            | (Data.Record n | Data.Private n), _
              when not (Data.keyed d.records n) ->
                fault
                  (Printf.sprintf
                     "%s holds %s inside, with nothing to identify them, so \
                      `includes` can find none. What can be asked of it: `is \
                      empty`, `count(...)`."
                     (quoted (written l))
                     ( Data.article n ^ "s" |> fun x ->
                       match Data.find_record d.records n with
                       | Some r -> r.plural
                       | None -> x ))
            | _ -> ())
        | Unknown -> ()
        | Ty t ->
            fault
              (Printf.sprintf
                 "%s is %s: one value, which includes nothing. Write `=`."
                 (quoted (written l))
                 (Data.held d.records t))
        | _ -> (
            match (l, row) with
            | Word p, Some r -> fault (no_field r p)
            | _ ->
                fault
                  (Printf.sprintf "%s is not a list or a set."
                     (quoted (written l)))));
        Truth
    | And (a, b) | Or (a, b) ->
        truth a (go row a);
        truth b (go row b);
        Truth
    | Not a ->
        truth a (go row a);
        Truth
  in
  let s = go row e in
  (s, !faults)

(** Whether a message of [fits] says that a value has two readings. *)
let reads_two_ways m =
  let key = "can be read two ways" in
  let n = String.length m and k = String.length key in
  let rec go i = i + k <= n && (String.sub m i k = key || go (i + 1)) in
  go 0

(** What is wrong with writing a value of this sort to a field. *)
let fits (d : Data.t) (r : Data.record) (f : Data.field) (e : t) (s : sort) :
    string option =
  let what = quoted f.fname in
  let single () =
    Some
      (Printf.sprintf "%s of %s is %s, and %s is a single value." what
         (Data.article r.rname) (Data.held d.records f.ty)
         (quoted (written e)))
  in
  match (s, Data.bare f.ty) with
  | _, Data.Simple (Data.One_of ws)
    when (match e with Word _ | Text _ -> false | _ -> true)
         && List.mem (lower (written e)) (List.map lower ws) ->
      Some
        (Printf.sprintf
           "%s can be read two ways here: it has a word of the language in it, \
            and it is one of the values of %s. Nothing is chosen between them. \
            For the value write \"%s\"."
           (quoted (written e))
           what (written e))
  | Unknown, _ -> None
  | Truth, Data.Simple Data.Yes_no -> None
  | Truth, _ ->
      Some
        (Printf.sprintf "%s is a condition, yes or no, and %s of %s is %s."
           (quoted (written e))
           what (Data.article r.rname) (Data.held d.records f.ty))
  | (Recs _ | Span), _ ->
      Some
        (Printf.sprintf "%s is not a value that %s can be set to."
           (quoted (written e))
           what)
  | Nil, _ when not f.optional ->
      Some
        (Printf.sprintf "%s is never missing: its type does not say `if any`."
           what)
  | Nil, _ -> None
  | Lit v, (Data.Simple _ as t) -> Data.literal_fault what t v
  | Lit _, t when many t -> single ()
  | Lit _, (Data.Record n | Data.Private n) when not (Data.keyed d.records n) ->
      Some
        (Printf.sprintf
           "%s of %s holds %s inside, and %s is a single value. In a body, \
            write its fields in brackets, as `address = (street = {street}, \
            town = {town})`, or copy one whole from another record."
           what (Data.article r.rname) (Data.article n)
           (quoted (written e)))
  | Lit _, _ -> None
  | Ty t, ft -> (
      match (Data.bare t, ft) with
      | (Data.Record n | Data.Private n), (Data.Record m | Data.Private m)
        when lower n <> lower m ->
          Some
            (Printf.sprintf "%s of %s is %s, and %s is %s." what
               (Data.article r.rname) (Data.article m)
               (quoted (written e))
               (Data.article n))
      | Data.Simple x, Data.Simple y when tag x <> tag y ->
          Some
            (Printf.sprintf "%s of %s is %s, and %s is %s." what
               (Data.article r.rname) (Data.held d.records ft)
               (quoted (written e))
               (Data.held d.records t))
      | Data.Simple _, (Data.Record n | Data.Private n)
        when not (Data.keyed d.records n) ->
          Some
            (Printf.sprintf
               "%s of %s holds %s inside, and %s is a single value. In a body, \
                write its fields in brackets, as `address = (street = \
                {street}, town = {town})`, or copy one whole from another \
                record."
               what (Data.article r.rname) (Data.article n)
               (quoted (written e)))
      | x, y when many x <> many y ->
          if many y then single ()
          else
            Some
              (Printf.sprintf "%s of %s is a single value, and %s is %s." what
                 (Data.article r.rname)
                 (quoted (written e))
                 (Data.held d.records t))
      | _ -> None)

(** {1 Working out} *)

type bound = Data.ty * Data.value option
(** What a slot holds: a record by what identifies it, or a plain value. *)

type env = {
  d : Data.t;
  st : Data.state;
  slots : (string * bound) list;
  today : string option;
  row : (Data.record * (string * Data.value) list) option;
}

type result =
  | V of Data.ty * Data.value option  (** the type is [Bad] when not known *)
  | B of bool
  | R of Data.record * Data.row list

let find_row env (r : Data.record) k =
  let k = lower (Data.norm_key k) in
  List.find_opt
    (fun (row : Data.row) -> lower (Data.key_text r row.values) = k)
    (Data.rows_in env.st r.rname)

let text_of = function Some (Data.One s) -> Some s | _ -> None

let same (ta, a) (tb, b) : int option =
  (* How two single values compare; [None] if either is not one. *)
  match (text_of a, text_of b) with
  | Some x, Some y -> (
      let number t = Data.bare t = Data.Simple Data.Number in
      let unknown t = t = Data.Bad in
      match (float_of_string_opt x, float_of_string_opt y) with
      | Some p, Some q when number ta || number tb || (unknown ta && unknown tb)
        ->
          Some (compare p q)
      | _ -> Some (compare (lower (Data.norm_key x)) (lower (Data.norm_key y))))
  | _ -> None

(** Whether an expression speaks of `today`. *)
let rec mentions_today = function
  | Today -> true
  | Word _ | Text _ | Missing | Slot _ | Days _ -> false
  | Dot (a, _)
  | Count a
  | Exists a
  | Sum a
  | First (a, _)
  | Is_empty a
  | Is_missing a
  | Not a ->
      mentions_today a
  | Key l -> List.exists mentions_today l
  | Rows (_, c) -> Option.fold ~none:false ~some:mentions_today c
  | Where (a, b)
  | Plus (a, b)
  | Minus (a, b)
  | Cmp (_, a, b)
  | Includes (a, b)
  | And (a, b)
  | Or (a, b) ->
      mentions_today a || mentions_today b

(** The record a list or a set holds, if it holds records. *)
let held_records records t =
  match Data.bare t with
  | Data.List e | Data.Set e -> (
      match Data.bare e with
      | Data.Record n | Data.Private n -> Data.find_record records n
      | _ -> None)
  | _ -> None

(** The fields of each record of a list: held inside, or pointed to. *)
let each env (r : Data.record) v =
  let rec go acc = function
    | [] -> Ok (List.rev acc)
    | Data.Inside (_, fs) :: rest -> go (fs :: acc) rest
    | Data.One k :: rest -> (
        match find_row env r k with
        | Some (row : Data.row) -> go (row.values :: acc) rest
        | None -> Error (Printf.sprintf "There is no %s %s." r.rname (quoted k))
        )
    | _ :: _ -> Error "A list of records was expected."
  in
  match v with
  | None -> Ok []
  | Some (Data.Many l) -> go [] l
  | Some _ -> Error "A list of records was expected."

let rec eval (env : env) (e : t) : (result, string) Stdlib.result =
  let records = env.d.records in
  let lookup n = Data.rows_in env.st n in
  let value e =
    let* r = eval env e in
    match r with
    | V (t, v) -> Ok (t, v)
    | B b ->
        Ok (Data.Simple Data.Yes_no, Some (Data.One (if b then "yes" else "no")))
    | R _ ->
        Error
          (Printf.sprintf
             "%s is records, not a value. Count them: `count(...)`."
             (quoted (written e)))
  in
  let truth e =
    let* r = eval env e in
    match r with
    | B b -> Ok b
    | V (_, Some (Data.One s)) when lower s = "yes" -> Ok true
    | V (_, Some (Data.One s)) when lower s = "no" -> Ok false
    | _ -> Error (Printf.sprintf "%s is not a condition." (quoted (written e)))
  in
  match e with
  | Word p -> (
      match env.row with
      | Some (r, values) -> (
          match find_field r p with
          | Some f ->
              Ok (V (f.ty, Data.fetch records lookup r values [ f.fname ]))
          | None -> Ok (V (Data.Bad, Some (Data.One p))))
      | None -> Ok (V (Data.Bad, Some (Data.One p))))
  | Text s -> Ok (V (Data.Bad, Some (Data.One s)))
  | Missing -> Ok (V (Data.Bad, None))
  | Today -> (
      match env.today with
      | Some t -> Ok (V (Data.Simple Data.Date, Some (Data.One t)))
      | None ->
          Error
            "This speaks of `today`, and the scenario does not say what day it \
             is. Add `today: YYYY-MM-DD` to the scenario.")
  | Days _ ->
      Error
        (Printf.sprintf "%s stands only after `+` or `-`." (quoted (written e)))
  | Slot s -> (
      match List.assoc_opt (lower s) env.slots with
      | Some (t, v) -> Ok (V (t, v))
      | None ->
          Error
            (Printf.sprintf "{%s} is not a slot here. The slots: %s." s
               (let named =
                  List.filter (fun (n, _) -> not (starts "this " n)) env.slots
                in
                if named = [] then "none"
                else
                  String.concat ", "
                    (List.map (fun (n, _) -> "{" ^ n ^ "}") named))))
  | Dot (Word w, f)
    when lower w = "this"
         &&
         match env.row with
         | Some (r, _) -> find_field r w = None
         | None -> false -> (
      let r, values = Option.get env.row in
      match find_field r f with
      | Some x -> Ok (V (x.ty, Data.fetch records lookup r values [ x.fname ]))
      | None -> Error (no_field r f))
  | Dot (b, f)
    when match eval env b with
         | Ok (V (t, _)) -> held_records records t <> None
         | _ -> false -> (
      (* A field of each of a list of records. *)
      let* t, v = value b in
      let r = Option.get (held_records records t) in
      match find_field r f with
      | None -> Error (no_field r f)
      | Some x ->
          let* items = each env r v in
          Ok
            (V
               ( Data.List x.ty,
                 Some
                   (Data.Many
                      (List.filter_map
                         (fun fs -> Data.fetch records lookup r fs [ x.fname ])
                         items)) )))
  | Where (e, c) -> (
      let* t, v = value e in
      match held_records records t with
      | None ->
          Error
            (Printf.sprintf "%s is not a list of records." (quoted (written e)))
      | Some r ->
          let* items = each env r v in
          let rec go acc = function
            | [] -> Ok (List.rev acc)
            | fs :: rest ->
                let* b = eval_truth { env with row = Some (r, fs) } c in
                go (if b then fs :: acc else acc) rest
          in
          let* kept = go [] items in
          Ok
            (V
               ( t,
                 Some
                   (Data.Many
                      (List.map (fun fs -> Data.Inside (r.rname, fs)) kept)) )))
  | First (x, f) -> (
      let* r = eval env x in
      match r with
      | R (r, rows) -> (
          let by (row : Data.row) =
            ( (match find_field r f with Some fd -> fd.ty | None -> Data.Bad),
              Data.fetch records lookup r row.values [ f ] )
          in
          let least =
            List.fold_left
              (fun best row ->
                match best with
                | None -> Some row
                | Some b -> (
                    match same (by row) (by b) with
                    | Some c when c < 0 -> Some row
                    | _ -> best))
              None rows
          in
          match least with
          | Some row ->
              Ok
                (V
                   ( Data.Record r.rname,
                     Some (Data.One (Data.key_text r row.values)) ))
          | None ->
              Error
                (Printf.sprintf "There is none: %s finds no %s."
                   (quoted (written x))
                   r.rname))
      | _ -> Error (Printf.sprintf "%s is not records." (quoted (written x))))
  | Sum x ->
      let* _, v = value x in
      let items = match v with Some (Data.Many l) -> l | _ -> [] in
      let rec go acc = function
        | [] -> Ok acc
        | Data.One s :: rest -> (
            match float_of_string_opt s with
            | Some n -> go (acc +. n) rest
            | None -> Error (Printf.sprintf "%s is not a number." (quoted s)))
        | _ :: _ -> Error "`sum(...)` takes a list of numbers."
      in
      let* total = go 0. items in
      Ok
        (V
           ( Data.Simple Data.Number,
             Some
               (Data.One
                  (if Float.is_integer total then
                     string_of_int (int_of_float total)
                   else string_of_float total)) ))
  | Dot (b, f) -> (
      let* t, v = value b in
      match Data.bare t with
      | Data.Record n | Data.Private n -> (
          let r = Option.get (Data.find_record records n) in
          match find_field r f with
          | None -> Error (no_field r f)
          | Some x -> (
              match v with
              | None -> Ok (V (x.ty, None))
              | Some (Data.Inside (_, fs)) ->
                  Ok (V (x.ty, Data.fetch records lookup r fs [ x.fname ]))
              | Some (Data.One k) -> (
                  match find_row env r k with
                  | Some row ->
                      Ok
                        (V
                           ( x.ty,
                             Data.fetch records lookup r row.values [ x.fname ]
                           ))
                  | None ->
                      Error
                        (Printf.sprintf "There is no %s %s." r.rname (quoted k))
                  )
              | Some _ ->
                  Error
                    (Printf.sprintf
                       "%s is several records, and `.%s` is asked of one."
                       (quoted (written b))
                       f)))
      | _ ->
          Error
            (Printf.sprintf "%s is not a record, so it has no field (`.%s`)."
               (quoted (written b))
               f))
  | Key es ->
      let rec go acc = function
        | [] ->
            Ok
              (V (Data.Bad, Some (Data.One (String.concat " / " (List.rev acc)))))
        | x :: rest -> (
            let* _, v = value x in
            match text_of v with
            | Some s -> go (s :: acc) rest
            | None ->
                Error
                  (Printf.sprintf
                     "%s is not a single value, so it identifies nothing."
                     (quoted (written x))))
      in
      go [] es
  | Rows (p, c) -> (
      match plural_record env.d p with
      | None -> Error (no_records env.d p)
      | Some r ->
          let rec go acc = function
            | [] -> Ok (R (r, List.rev acc))
            | (row : Data.row) :: rest -> (
                match c with
                | None -> go (row :: acc) rest
                | Some c ->
                    let* b =
                      eval_truth
                        {
                          env with
                          row = Some (r, row.values);
                          slots =
                            ( this_slot r.rname,
                              ( Data.Record r.rname,
                                Some (Data.One (Data.key_text r row.values)) )
                            )
                            :: env.slots;
                        }
                        c
                    in
                    go (if b then row :: acc else acc) rest)
          in
          go [] (lookup r.rname))
  | Count x -> (
      let* r = eval env x in
      match r with
      | R (_, rows) ->
          Ok
            (V
               ( Data.Simple Data.Number,
                 Some (Data.One (string_of_int (List.length rows))) ))
      | V (_, v) -> (
          let n k =
            Ok (V (Data.Simple Data.Number, Some (Data.One (string_of_int k))))
          in
          match v with
          | None -> n 0
          | Some (Data.Many l) -> n (List.length l)
          | Some (Data.Pairs l) -> n (List.length l)
          | Some _ -> Error "`count(...)` takes records or a list.")
      | B _ -> Error "`count(...)` takes records or a list.")
  | Exists x -> (
      let* r = eval env x in
      match r with
      | R (_, rows) -> Ok (B (rows <> []))
      | V (_, (None | Some (Data.Many []) | Some (Data.Pairs []))) ->
          Ok (B false)
      | V (_, Some (Data.Many _ | Data.Pairs _)) -> Ok (B true)
      | _ -> Error "`exists(...)` takes records or a list.")
  | Plus (l, Days k) | Minus (l, Days k) -> (
      let k = match e with Minus _ -> -k | _ -> k in
      let* _, v = value l in
      match text_of v with
      | Some s when Data.is_date s ->
          Ok (V (Data.Simple Data.Date, Some (Data.One (Day.shift s k))))
      | None when v = None -> Ok (V (Data.Simple Data.Date, None))
      | _ ->
          Error
            (Printf.sprintf "%s is not a date, so it cannot be moved by days."
               (quoted (written l))))
  | Plus (l, r) | Minus (l, r) -> (
      let* _, a = value l in
      let* _, b = value r in
      match
        ( Option.bind (text_of a) float_of_string_opt,
          Option.bind (text_of b) float_of_string_opt )
      with
      | Some x, Some y ->
          let v = match e with Minus _ -> x -. y | _ -> x +. y in
          Ok
            (V
               ( Data.Simple Data.Number,
                 Some
                   (Data.One
                      (if Float.is_integer v then string_of_int (int_of_float v)
                       else string_of_float v)) ))
      | _ ->
          Error
            (Printf.sprintf
               "%s cannot be worked out: `+` and `-` join two numbers, or move \
                a date by days (`today + 21 days`)."
               (quoted (written e))))
  | Cmp (op, l, r) -> (
      let* a = value l in
      let* b = value r in
      match (snd a, snd b) with
      | None, None -> Ok (B (op = "=" || op = "<=" || op = ">="))
      | None, _ | _, None -> Ok (B (op = "!="))
      | _ -> (
          match same a b with
          | Some c ->
              Ok
                (B
                   (match op with
                   | "=" -> c = 0
                   | "!=" -> c <> 0
                   | "<" -> c < 0
                   | "<=" -> c <= 0
                   | ">" -> c > 0
                   | _ -> c >= 0))
          | None ->
              Ok
                (B
                   (if op = "!=" then snd a <> snd b
                    else snd a = snd b && op = "="))))
  | Is_empty x -> (
      let* _, v = value x in
      match v with
      | None | Some (Data.Many []) | Some (Data.Pairs []) -> Ok (B true)
      | _ -> Ok (B false))
  | Is_missing x ->
      let* _, v = value x in
      Ok (B (v = None))
  | Includes (l, r) -> (
      let* t, v = value l in
      let* b = value r in
      match v with
      | Some (Data.Many vs) ->
          let et = element (Data.bare t) in
          Ok
            (B
               (List.exists
                  (function
                    | Data.One _ as x -> same (et, Some x) b = Some 0
                    | _ -> false)
                  vs))
      | _ -> Ok (B false))
  | And (a, b) ->
      let* x = truth a in
      if not x then Ok (B false)
      else
        let* y = truth b in
        Ok (B y)
  | Or (a, b) ->
      let* x = truth a in
      if x then Ok (B true)
      else
        let* y = truth b in
        Ok (B y)
  | Not a ->
      let* x = truth a in
      Ok (B (not x))

and eval_truth env e : (bool, string) Stdlib.result =
  let* r = eval env e in
  match r with
  | B b -> Ok b
  | V (_, Some (Data.One s)) when lower s = "yes" -> Ok true
  | V (_, Some (Data.One s)) when lower s = "no" -> Ok false
  | _ -> Error (Printf.sprintf "%s is not a condition." (quoted (written e)))

(** A value to keep in a field. *)
let eval_value env e : (Data.value option, string) Stdlib.result =
  let* r = eval env e in
  match r with
  | V (_, v) -> Ok v
  | B b -> Ok (Some (Data.One (if b then "yes" else "no")))
  | R _ ->
      Error
        (Printf.sprintf "%s is records, not a value. Count them: `count(...)`."
           (quoted (written e)))

(** A fact of the domain written by its words where a condition stands: the
    condition the data model says it means, in its place (D51). Each thing the
    fact speaks of is a slot (`{copy}`) or, in a scenario, a thing by its name
    (`the copy`). A text with no fact in it comes back as it is. *)
let rec expand_at (d : Data.t) (at_hand : string option) text :
    (string, string) Stdlib.result =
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
      else if lower f = "this" then
        (* The record at hand, after `where` (D52, 3). *)
        Option.map (fun r -> this_slot r) at_hand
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
          | [] ->
              let* piece = inside d at_hand piece in
              each ((piece ^ sep) :: acc) rest
          | [ (m, _, pairs) ]
            when List.exists
                   (fun (kind, slot) ->
                     match at_hand with
                     | Some r when slot = this_slot r -> (
                         lower r <> kind
                         &&
                         match Data.find_record d.records r with
                         | Some x -> Option.map lower x.record_of <> Some kind
                         | None -> true)
                     | _ -> false)
                   pairs ->
              Error
                (Printf.sprintf
                   "In %s, `this` is %s, the record at hand, and the fact `%s` \
                    does not speak of one there."
                   (quoted body)
                   (Data.article (Option.value at_hand ~default:""))
                   m.mfact)
          | [ (m, so, pairs) ] ->
              if
                match parse body with
                | Ok (Word _) | Error _ -> false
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
    (* `RECORDS where CONDITION`: the condition is about each of them. *)
    let where_at =
      let depth = ref 0 and quoted_now = ref false and found = ref None in
      String.iteri
        (fun i ch ->
          match ch with
          | '"' -> quoted_now := not !quoted_now
          | ('(' | '{') when not !quoted_now -> incr depth
          | (')' | '}') when not !quoted_now -> decr depth
          | ' '
            when (not !quoted_now) && !depth = 0 && !found = None
                 && i + 7 <= n
                 && String.sub low i 7 = " where " ->
              found := Some i
          | _ -> ())
        text;
      !found
    in
    match where_at with
    | Some i ->
        let head = String.sub text 0 i in
        let tail = String.sub text (i + 7) (n - i - 7) in
        let hand =
          Option.map
            (fun (r : Data.record) -> r.rname)
            (plural_record d (String.trim head))
        in
        let* tail = expand_at d hand tail in
        Ok (head ^ " where " ^ tail)
    | None -> Result.map String.trim (each [] pieces)

(** What stands in brackets, each read in its turn. *)
and inside d at_hand piece =
  match String.index_opt piece '(' with
  | None -> Ok piece
  | Some i -> (
      let n = String.length piece in
      let rec close j depth =
        if j >= n then None
        else
          match piece.[j] with
          | '(' -> close (j + 1) (depth + 1)
          | ')' -> if depth = 0 then Some j else close (j + 1) (depth - 1)
          | _ -> close (j + 1) depth
      in
      match close (i + 1) 0 with
      | None -> Ok piece
      | Some j ->
          let* mid =
            expand_at d at_hand (String.sub piece (i + 1) (j - i - 1))
          in
          let* rest = inside d at_hand (String.sub piece (j + 1) (n - j - 1)) in
          Ok (String.sub piece 0 (i + 1) ^ mid ^ ")" ^ rest))

let expand d text = expand_at d None text
