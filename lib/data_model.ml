(** The data model domain, iteration 1: record types, collections, keys,
    references, and example sets checked against them. A document `NAME.data`.
    OCaml types stand for the metamodel (D7). *)

let quoted = System.quoted
let lower = System.lower
let count = System.count
let starts = System.starts
let after = System.after
let colon = System.colon
let closest = System.closest

type simple = Text | Number | Date | Yes_no | One_of of string list

type ty =
  | Simple of simple
  | Record of string
      (** by the rule: pointed to if it is identified, held inside if not *)
  | Private of string  (** a private copy of a record *)
  | Frozen of ty  (** never changed once written *)
  | Back of string * string * string
      (** every record of a type whose field points to this record: the other
          way along a pointer. Not written; it follows. *)
  | List of ty
  | Set of ty
  | Map of ty * ty
  | Open of string  (** not decided, with a note *)
  | Bad

type field = {
  fname : string;
  fline : int;
  ty : ty;
  optional : bool;
  immutable : bool;
  unique : bool;
  belongs : bool;
      (** defined in terms of the record it points to, and removed with it *)
  numbered : string option;
      (** given by the model when a record is added without it: the first value,
          as `J-1` *)
}

type record = {
  rname : string;
  plural : string;
  rline : int;
  about : string;
  record_of : string option;  (** the kind of the domain it is a record of *)
  fields : field list;
  key : string list;  (** what it is identified by, and pointed to by *)
  also : string list list;  (** other ways it is identified *)
}

type value =
  | One of string
  | Inside of string * (string * value) list  (** the record's type *)
  | Many of value list
  | Pairs of (string * value) list

type row = { vline : int; values : (string * value) list }

type example = {
  ename : string;
  eline : int;
  rows : (string * row list) list;  (** by record type *)
  from : string option;  (** the example set it begins as *)
  today : string option;  (** the day it is there, if it says *)
  changes : string list;  (** what was then done, in words *)
  expects : (string * string * bool) list;
      (** a question, its answer here, and whether that was the one expected *)
  refusals : (string * string) list;
      (** a change expected to be refused, and why it was *)
}

type cmp =
  | Eq
  | Ne
  | Before
  | After
  | On_before
  | On_after
  | More
  | Less
  | At_least
  | At_most
  | Missing
  | Given
  | Empty
  | Includes

type cond =
  | Atom of string list * cmp * string * string option
      (** a path of fields, and a value; and, where a word of the language was
          taken from before a value written without quotes (`is not done`), the
          whole as it was written (`not done`) *)
  | And of cond * cond
  | Or of cond * cond
  | Not of cond

type query = {
  counting : bool;
  of_type : string;
  cond : cond option;  (** the condition, where the question is in words *)
  plain : string option;
      (** the condition as written, where the question is in the plain form *)
}

type repo = {
  pname : string;
  pline : int;
  stores : string list;  (** the record types it stores, by name *)
  offers : string list;  (** the sentences of the operations that belong to it *)
}
(** A repository as a data model defines one (D65): what a component that
    implements it stores and offers. It holds no records. *)

type meaning = {
  mfact : string;  (** a fact of the domain, as written: `{copy} is on loan` *)
  mcond : string;  (** the condition on the records it means, as written *)
  mdenial : string;  (** how the domain writes the fact denied; "" if unknown *)
  mline : int;
}
(** What a fact of the domain means in the records (D48, 5). *)

type t = {
  name : string;
  domain : string option;
  summary : string;
  records : record list;
  repos : repo list;
  questions : (string * string * query) list;  (** name, as written, read *)
  meanings : meaning list;
  operations : Source.node list;
      (** the operations it defines, each a sentence with its lines beneath, as
          written (D56). They are read by the reader of operations, which for
          now is in [System] (debt H14). *)
  examples : example list;
}

type checked = {
  data : t;
  problems : string list;
  opens : string list;
  suggestions : string list;
}

let undecided s =
  let s = String.trim s in
  List.find_map
    (fun w ->
      if not (starts w s) then None
      else
        let rest = after w s in
        let n = String.length rest in
        if rest = "" then Some ""
        else if n >= 2 && rest.[0] = '(' && rest.[n - 1] = ')' then
          Some (String.trim (String.sub rest 1 (n - 2)))
        else if rest.[0] = ':' then Some (after ":" rest)
        else None)
    [ "unknown"; "to be decided"; "to-be-decided"; "tbd" ]

(** Cut at each comma that stands outside quotes (D49). *)
let commas s =
  let parts = ref [] and b = Buffer.create 32 and quote = ref false in
  String.iter
    (fun c ->
      if c = '"' then (
        quote := not !quote;
        Buffer.add_char b c)
      else if c = ',' && not !quote then (
        parts := Buffer.contents b :: !parts;
        Buffer.clear b)
      else Buffer.add_char b c)
    s;
  List.rev (Buffer.contents b :: !parts)
  |> List.map String.trim
  |> List.filter (fun x -> x <> "")

let ends_with w s =
  let n = String.length s and k = String.length w in
  n >= k && lower (String.sub s (n - k) k) = w

let article w =
  if w <> "" && String.contains "aeiou" (Char.lowercase_ascii w.[0]) then
    "an " ^ w
  else "a " ^ w

let strip_article s =
  if starts "a " s then after "a " s
  else if starts "an " s then after "an " s
  else if starts "the " s then after "the " s
  else s

let and_list = function
  | [] -> ""
  | [ a ] -> a
  | l ->
      let r = List.rev l in
      String.concat ", " (List.rev (List.tl r)) ^ " and " ^ List.hd r

let is_date s =
  String.length s = 10
  && s.[4] = '-'
  && s.[7] = '-'
  && String.for_all (fun c -> c = '-' || (c >= '0' && c <= '9')) s
  && try Day.date (Day.number s) = s with _ -> false

let find_record records n =
  let n = lower (String.trim n) in
  List.find_opt (fun r -> lower r.rname = n || lower r.plural = n) records

let keyed records n =
  match find_record records n with Some r -> r.key <> [] | None -> false

(** A type's words as an operation of a system gives them back, read against the
    records of the model. *)
let rec type_words (d : t) (s : string) : (string, string) result =
  let s = String.trim s in
  let opt, s =
    if ends_with ", if any" s then
      (", if any", String.trim (String.sub s 0 (String.length s - 8)))
    else ("", s)
  in
  let s = strip_article s in
  let many word rest =
    match type_words d rest with
    | Ok t ->
        let t =
          match find_record d.records (strip_article t) with
          | Some r -> r.plural
          | None -> strip_article t
        in
        Ok (Printf.sprintf "a %s of %s%s" word t opt)
    | Error m -> Error m
  in
  if List.mem (lower s) [ "text"; "number"; "date"; "yes or no" ] then
    Ok
      ((match lower s with
         | "number" -> "a number"
         | "date" -> "a date"
         | w -> w)
      ^ opt)
  else if starts "list of " s then many "list" (after "list of" s)
  else if starts "set of " s then many "set" (after "set of" s)
  else
    match find_record d.records s with
    | Some r -> Ok (article r.rname ^ opt)
    | None ->
        Error
          (Printf.sprintf
             "%s is not a type. What an operation gives is text, number, date, \
              yes or no, a record of %s (%s), or a list or a set of one of \
              these; `, if any` may follow.%s"
             (quoted s) d.name
             (String.concat ", " (List.map (fun r -> r.rname) d.records))
             (closest s (List.map (fun r -> r.rname) d.records)))

let plain s = if starts "a " s then after "a " s ^ "s" else s

(** A type without what is said of changing it. *)
let rec bare = function
  | Frozen t -> bare t
  | List t -> List (bare t)
  | Set t -> Set (bare t)
  | Map (k, v) -> Map (bare k, bare v)
  | t -> t

let rec names = function
  | Record n | Private n -> [ n ]
  | Frozen t | List t | Set t -> names t
  | Map (k, v) -> names k @ names v
  | _ -> []

(** How a field's value is held, in words. *)
let rec held records ty =
  match ty with
  | Simple Text -> "text"
  | Simple Number -> "a number"
  | Simple Date -> "a date"
  | Simple Yes_no -> "yes or no"
  | Simple (One_of ws) -> "one of " ^ String.concat ", " ws
  | Record n when keyed records n -> (
      match find_record records n with
      | Some r ->
          Printf.sprintf "points to %s, by its %s" (article r.rname)
            (and_list r.key)
      | None -> article n)
  | Record n -> article n ^ ", held inside"
  | Private n -> "a private copy of " ^ article n ^ ", held inside"
  | Frozen t -> held records t ^ ", never changed once written"
  | Back (n, f, _) ->
      let plural =
        match find_record records n with Some r -> r.plural | None -> n
      in
      Printf.sprintf
        "every %s whose %s is this one; not written here, it follows from the \
         %s"
        n f plural
  | List (Simple _ as t) -> "a list of " ^ plain (held records t)
  | Set (Simple _ as t) -> "a set of " ^ plain (held records t)
  | List t -> "a list; each " ^ held records t
  | Set t -> "a set; each " ^ held records t
  | Map (k, v) ->
      Printf.sprintf "a map from %s to %s" (held records k) (held records v)
  | Open "" -> "to be decided"
  | Open note -> "to be decided (" ^ note ^ ")"
  | Bad -> "not read"

let norm_key s =
  String.concat " / " (List.map String.trim (String.split_on_char '/' s))

let key_text (r : record) values =
  String.concat " / "
    (List.map
       (fun k ->
         match List.assoc_opt k values with Some (One s) -> s | _ -> "?")
       r.key)

(** [s] cut at every [sep] that stands outside brackets and quotes. *)
let split_top sep s =
  let n = String.length s and k = String.length sep in
  let l = lower s in
  let at i w =
    i + String.length w <= n && String.sub l i (String.length w) = w
  in
  let parts = ref [] and start = ref 0 in
  let depth = ref 0 and quote = ref false in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = '"' then quote := not !quote
    else if not !quote then (
      if c = '(' then incr depth;
      if c = ')' then decr depth);
    let on_or =
      sep = " or " && !i >= 3
      && String.sub l (!i - 3) 3 = " on"
      && (at (!i + k) "before" || at (!i + k) "after")
    in
    if (not !quote) && !depth = 0 && at !i sep && not on_or then (
      parts := String.sub s !start (!i - !start) :: !parts;
      start := !i + k;
      i := !i + k)
    else incr i
  done;
  List.rev_map String.trim (String.sub s !start (n - !start) :: !parts)

let unquote s =
  let s = String.trim s in
  let n = String.length s in
  if n >= 2 && s.[0] = '"' && s.[n - 1] = '"' then String.sub s 1 (n - 2) else s

(** The field a path of names ends at, from a record. *)
let rec resolve records (r : record) path : (field, string) result =
  match path with
  | [] -> Error "A field is missing before `is`."
  | f :: rest -> (
      match List.find_opt (fun g -> lower g.fname = lower f) r.fields with
      | None ->
          Error
            (Printf.sprintf "%s has no field %s.%s Its fields: %s."
               (String.capitalize_ascii (article r.rname))
               (quoted f)
               (closest f (List.map (fun g -> g.fname) r.fields))
               (String.concat ", " (List.map (fun g -> g.fname) r.fields)))
      | Some g -> (
          if rest = [] then Ok g
          else
            match bare g.ty with
            | Record n | Private n ->
                resolve records (Option.get (find_record records n)) rest
            | t ->
                Error
                  (Printf.sprintf
                     "%s is %s, so there is nothing of its own to ask about \
                      (`%s\'s %s`)."
                     (quoted g.fname) (held records t) g.fname (List.hd rest))))

let literal_fault what t v =
  match t with
  | Simple Number when float_of_string_opt v = None ->
      Some (Printf.sprintf "%s is a number, and %s is not one." what (quoted v))
  | Simple Date when not (is_date v) ->
      Some
        (Printf.sprintf "%s is a date, written YYYY-MM-DD, and %s is not one."
           what (quoted v))
  | Simple Yes_no when lower v <> "yes" && lower v <> "no" ->
      Some (Printf.sprintf "%s is yes or no, not %s." what (quoted v))
  | Simple (One_of ws) when not (List.mem (lower v) (List.map lower ws)) ->
      Some
        (Printf.sprintf "%s is one of %s, not %s.%s" what
           (String.concat ", " ws) (quoted v) (closest v ws))
  | _ -> None

let rec fetch records lookup (r : record) values path : value option =
  match path with
  | [] -> None
  | f :: rest -> (
      match List.find_opt (fun g -> lower g.fname = lower f) r.fields with
      | None -> None
      | Some g -> (
          let written =
            match g.ty with
            | Back (n, bf, _) ->
                (* The other way along a pointer: who points here. *)
                let o = Option.get (find_record records n) in
                let me = key_text r values in
                Some
                  (Many
                     (List.filter_map
                        (fun (row : row) ->
                          let hit =
                            match List.assoc_opt bf row.values with
                            | Some (One k) -> k = me
                            | Some (Many ks) -> List.mem (One me) ks
                            | _ -> false
                          in
                          if hit then Some (One (key_text o row.values))
                          else None)
                        (lookup n)))
            | _ -> List.assoc_opt g.fname values
          in
          match written with
          | None -> None
          | Some v -> (
              if rest = [] then Some v
              else
                match (bare g.ty, v) with
                | (Record n | Private n), Inside (_, fs) ->
                    fetch records lookup
                      (Option.get (find_record records n))
                      fs rest
                | Record n, One k -> (
                    let o = Option.get (find_record records n) in
                    match
                      List.find_opt
                        (fun (row : row) -> key_text o row.values = k)
                        (lookup n)
                    with
                    | Some row -> fetch records lookup o row.values rest
                    | None -> None)
                | _ -> None)))

(** Every pointer in a record's values: the field, the record pointed to and
    what identifies it. *)
let rec pointers records (r : record) values : (string * string * string) list =
  let rec of_value f t v =
    match (bare t, v) with
    | Record n, One k when keyed records n -> [ (f, n, k) ]
    | (Record n | Private n), Inside (_, fs) ->
        (* A pointer further in is named by the way to it. *)
        List.map
          (fun (g, n, k) -> (f ^ "'s " ^ g, n, k))
          (pointers records (Option.get (find_record records n)) fs)
    | (List e | Set e), Many vs -> List.concat_map (of_value f e) vs
    | Map (_, e), Pairs ps -> List.concat_map (fun (_, v) -> of_value f e v) ps
    | _ -> []
  in
  List.concat_map
    (fun (f, v) ->
      match List.find_opt (fun g -> g.fname = f) r.fields with
      | Some g -> of_value f g.ty v
      | None -> [])
    values

(** {1 The engine}

    Records kept and changed by the model's rules. Nothing here reads text: an
    example set and a scenario are both run on it. *)

type state = (string * row list) list
(** The records kept, by record type. *)

(** The record types whoever is changing the records stores, where that is
    known. A field that points to a record of a type stored elsewhere is then
    not looked up: that record is known only by what identifies it (D62). *)
let stored : string list option ref = ref None

let rows_in (st : state) rn : row list =
  Option.value ~default:[] (List.assoc_opt rn st)

let put (st : state) rn rs : state = (rn, rs) :: List.remove_assoc rn st

let name_of (r : record) (row : row) =
  if r.key = [] then article r.rname
  else "the " ^ r.rname ^ " " ^ key_text r row.values

(** Remove a record. What belongs to it goes too; anything else that points to
    it refuses the removal. Gives the state after, and what else was removed. *)
let remove records (st : state) (r : record) (row : row) :
    (state * string list, string) result =
  let also = ref [] in
  let rec take st seen (r : record) (row : row) : (state, string) result =
    if List.memq row seen then Ok st
    else
      let k = key_text r row.values in
      let blockers = ref [] and dependents = ref [] in
      List.iter
        (fun (rn, rows) ->
          let o = Option.get (find_record records rn) in
          List.iter
            (fun (u : row) ->
              if u != row then
                List.iter
                  (fun (f, n, key) ->
                    if n = r.rname && key = k then
                      match List.find_opt (fun g -> g.fname = f) o.fields with
                      | Some { belongs = true; _ } ->
                          dependents := !dependents @ [ (o, u) ]
                      | _ ->
                          blockers :=
                            !blockers
                            @ [
                                Printf.sprintf "%s of %s" (quoted f)
                                  (name_of o u);
                              ])
                  (pointers records o u.values))
            rows)
        st;
      if !blockers <> [] then
        Error
          (Printf.sprintf
             "The %s %s cannot be removed: it is pointed to by %s. Remove or \
              change those first."
             r.rname (quoted k) (and_list !blockers))
      else
        let rec each st = function
          | [] -> Ok st
          | (o, u) :: rest -> (
              if List.memq u (rows_in st o.rname) then
                also := !also @ [ "removed " ^ name_of o u ];
              match take st (row :: seen) o u with
              | Ok st -> each st rest
              | Error m -> Error m)
        in
        match each st !dependents with
        | Error m -> Error m
        | Ok st ->
            Ok
              (put st r.rname
                 (List.filter (fun (o : row) -> o != row) (rows_in st r.rname)))
  in
  match take st [] r row with Ok st -> Ok (st, !also) | Error m -> Error m

(** Why a field of a record that exists may not be given a new value. *)
let change_fault (r : record) (x : field) : string option =
  if x.immutable || match x.ty with Frozen _ -> true | _ -> false then
    Some
      (Printf.sprintf "%s of %s is immutable: it is never changed once written."
         (quoted x.fname) (article r.rname))
  else if List.mem x.fname r.key then
    Some
      (Printf.sprintf
         "%s is what identifies %s, and other records may point to it by that. \
          Remove the %s and add it again under its new %s."
         (quoted x.fname) (article r.rname) r.rname x.fname)
  else None

(** What is wrong with one record as it stands among the others: a field it
    lacks or should not have, a value of the wrong type, a pointer to nothing,
    another record identified the same way. *)
let row_faults records (st : state) (r : record) (row : row) : string list =
  let faults = ref [] in
  let fault m = faults := !faults @ [ m ] in
  List.iter
    (fun (f, v) ->
      match List.find_opt (fun x -> x.fname = f) r.fields with
      | None ->
          fault
            (Printf.sprintf "%s has no field %s.%s"
               (String.capitalize_ascii (article r.rname))
               (quoted f)
               (closest f (List.map (fun x -> x.fname) r.fields)))
      | Some x -> (
          match (bare x.ty, v) with
          | (Simple _ as t), One s -> (
              match literal_fault (quoted f) t s with
              | Some m -> fault m
              | None -> ())
          | (List _ | Set _), One _ | Map _, One _ ->
              fault
                (Printf.sprintf
                   "%s of %s is %s, and it was given a single value." (quoted f)
                   (article r.rname) (held records x.ty))
          | (Record n | Private n), One _ when not (keyed records n) ->
              fault
                (Printf.sprintf
                   "%s of %s holds %s inside, and it was given a single value."
                   (quoted f) (article r.rname) (article n))
          | Simple _, (Inside _ | Many _ | Pairs _) ->
              fault
                (Printf.sprintf "%s of %s is a single value." (quoted f)
                   (article r.rname))
          | _ -> ()))
    row.values;
  List.iter
    (fun x ->
      match bare x.ty with
      | Back _ | Open _ | Bad | List _ | Set _ | Map _ -> ()
      | _ ->
          if (not x.optional) && not (List.mem_assoc x.fname row.values) then
            fault
              (Printf.sprintf "%s has no %s, which is never missing."
                 (String.capitalize_ascii (name_of r row))
                 (quoted x.fname)))
    r.fields;
  List.iter
    (fun (f, n, k) ->
      let o = Option.get (find_record records n) in
      if
        (match !stored with None -> true | Some kept -> List.mem n kept)
        && not
             (List.exists
                (fun (u : row) -> key_text o u.values = k)
                (rows_in st n))
      then
        fault
          (Printf.sprintf "%s points to the %s %s, and there is no such %s."
             (quoted f) n (quoted k) n))
    (pointers records r row.values);
  List.iter
    (fun key ->
      if key <> [] && List.for_all (fun k -> List.mem_assoc k row.values) key
      then
        let mine = key_text { r with key } row.values in
        if
          List.exists
            (fun (u : row) ->
              u != row
              && List.for_all (fun k -> List.mem_assoc k u.values) key
              && key_text { r with key } u.values = mine)
            (rows_in st r.rname)
        then
          fault
            (Printf.sprintf
               "There is already %s whose %s is %s. What a record is \
                identified by must differ."
               (article r.rname) (and_list key) (quoted mine)))
    (r.key :: r.also);
  !faults

(** Add a record, if it is sound among those already kept. *)
let next_number (st : state) (r : record) (x : field) first =
  let digits s =
    let n = String.length s in
    let rec go i =
      if i > 0 && s.[i - 1] >= '0' && s.[i - 1] <= '9' then go (i - 1) else i
    in
    let i = go n in
    (String.sub s 0 i, String.sub s i (n - i))
  in
  let prefix, num = digits first in
  let top =
    List.fold_left
      (fun top (row : row) ->
        match List.assoc_opt x.fname row.values with
        | Some (One v) -> (
            let p, k = digits v in
            match int_of_string_opt k with
            | Some k when lower p = lower prefix -> max top (k + 1)
            | _ -> top)
        | _ -> top)
      (Option.value (int_of_string_opt num) ~default:1)
      (rows_in st r.rname)
  in
  Printf.sprintf "%s%0*d" prefix (String.length num) top

(** The values with every numbered field that was not written given its next
    number. *)
let numbered (st : state) (r : record) values =
  List.filter_map
    (fun x ->
      match (List.assoc_opt x.fname values, x.numbered) with
      | Some v, _ -> Some (x.fname, v)
      | None, Some first -> Some (x.fname, One (next_number st r x first))
      | None, None -> None)
    r.fields
  @ List.filter
      (fun (f, _) -> not (List.exists (fun x -> x.fname = f) r.fields))
      values

let add records (st : state) (r : record) values : (state * row, string) result
    =
  let values = numbered st r values in
  let ordered =
    List.filter_map
      (fun x ->
        Option.map (fun v -> (x.fname, v)) (List.assoc_opt x.fname values))
      r.fields
    @ List.filter
        (fun (f, _) -> not (List.exists (fun x -> x.fname = f) r.fields))
        values
  in
  let row = { vline = 0; values = ordered } in
  let st' = put st r.rname (rows_in st r.rname @ [ row ]) in
  match row_faults records st' r row with
  | m :: _ -> Error m
  | [] -> Ok (st', row)

(** Change fields of a record that is kept; [None] takes a field away. *)
let change records (st : state) (r : record) (row : row)
    (updates : (string * value option) list) : (state * row, string) result =
  let rec go values = function
    | [] -> Ok values
    | (f, v) :: rest -> (
        match List.find_opt (fun x -> lower x.fname = lower f) r.fields with
        | None ->
            Error
              (Printf.sprintf "%s has no field %s.%s"
                 (String.capitalize_ascii (article r.rname))
                 (quoted f)
                 (closest f (List.map (fun x -> x.fname) r.fields)))
        | Some x -> (
            match (change_fault r x, v) with
            | Some m, _ -> Error m
            | None, None when not x.optional ->
                Error
                  (Printf.sprintf
                     "%s is never missing: its type does not say `if any`."
                     (quoted x.fname))
            | None, None -> go (List.remove_assoc x.fname values) rest
            | None, Some v ->
                go (List.remove_assoc x.fname values @ [ (x.fname, v) ]) rest))
  in
  match go row.values updates with
  | Error m -> Error m
  | Ok values -> (
      let ordered =
        List.filter_map
          (fun x ->
            Option.map (fun v -> (x.fname, v)) (List.assoc_opt x.fname values))
          r.fields
      in
      let row' = { row with values = ordered } in
      let st' =
        put st r.rname
          (List.map
             (fun (o : row) -> if o == row then row' else o)
             (rows_in st r.rname))
      in
      match row_faults records st' r row' with
      | m :: _ -> Error m
      | [] -> Ok (st', row'))
