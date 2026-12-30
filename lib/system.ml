(** The software system model, top level: who and what takes part in a system,
    and the activities between them. Read, checked, and shown one participant at
    a time. See docs/domains/system.md. *)

(** Something said in the terms of the system's domain: how it reads, and the
    form of fact it is one of. *)
type sort =
  | User
  | Component
  | External
  | Entity
      (** a record type of the data model whose records take part as themselves,
          and that is none of the other sorts (D61) *)
  | Role
      (** an abstract type of participant: users, components and external
          systems may belong to it, and a step may be written with it *)

type fact = { said : string; form : string }

type operation = {
  oname : string;  (** as written: `lend {copy} to {member}` *)
  oline : int;
  oabout : string;
  words : string list;  (** the words around the slots, one more than slots *)
  slots : string list;  (** the record each slot takes *)
  short : (string list * int list) option;
      (** where the sentence has an optional part
          (`[with phone {phone: text}]`): its words without that part, and which
          slots are left *)
  optional : string list;  (** the slots of the optional part *)
  plains : (string * string) list;
      (** the slots that take a plain value, and its type in words *)
  gives : string;  (** the type of what it gives back; empty when nothing *)
  gives_when : string option;
      (** the ending with which it gives it, where the operation says so: only
          then is there an answer *)
  oends : string list;  (** the ways it can end; the first is the ordinary *)
  effects : (string * string) list;
      (** what it does to the records kept: adds, changes, removes, reads *)
  makes : (int * string) list;
      (** the facts of the domain true once it has ended in the ordinary way,
          each written with the operation's slots *)
  checks : (int * string * bool * string * (string * string) list) list;
      (** of what it makes true, what the data model gives a meaning: the fact,
          whether it is to be so, the condition, and the slot of the sentence
          that stands for each kind in the condition *)
  guards : (string * int * string) list;
      (** an ending, and the condition on which it ends that way, as written *)
  body : Source.node list;  (** what it does to the records, as written *)
}
(** Something a participant can be asked to do: a sentence with slots, each a
    record of the system's data model. *)

type participant = {
  pname : string;
  sort : sort;
  about : string;
  pline : int;
  holds : fact list;  (** the facts a component keeps, each as a form *)
  keeps : string list;
      (** the record types it stores, each by its name in the data model: a
          repository is a component that stores records (D62) *)
  can : operation list;  (** what it can be asked to do, where that is said *)
  is : string list;  (** the roles it belongs to *)
  implements : string list;
      (** the repositories of the data model it implements *)
  model : string option;
      (** the data model it names for itself (`data: NAME` beneath it), where
          that is not the system's (D62) *)
  each : string option;
      (** the record of the data model each one of this sort is, where the
          system says so (`member (each a member)`): a thing of that type may
          then take part in a step as itself (D59) *)
}

type store = {
  dname : string;
  records : (string * string * string option) list;
      (** a record, its plural, and the kind of the domain it is a record of *)
  repos : (string * string list * string list) list;
      (** the repositories the data model defines (D65): of each, its name, the
          records it stores as they are written, and the sentences of its
          operations *)
  loose : string list;
      (** the records nothing identifies: each lives inside the record that
          holds it, and is stored with that *)
  typed : string -> (string, string) result;  (** a type's words, read *)
  meanings : (string * string * int) list;
      (** a fact of the domain, and the condition on the records it means *)
  points : (string * (string * string * bool) list) list;
      (** of each record, its fields that are one other record: the field, the
          record, and whether it may be missing *)
  operations : Source.node list;
      (** the operations the data model defines, as written there, with their
          lines moved beyond [data_lines] so that a message can say where *)
}

(** Lines of the data model, as a system speaks of them, are numbered from here.
*)
let data_lines = 1_000_000

let rec in_model k (n : Source.node) : Source.node =
  {
    n with
    line = n.line + (k * data_lines);
    children = List.map (in_model k) n.children;
  }

let in_data = in_model 1

(** The data models read for the system at hand, in the order they were: the
    lines of the first are numbered from [data_lines], of the second from twice
    that, and so on. *)
let model_names : string list ref = ref []

(** A line as a message says it. *)
let where line =
  if line > data_lines then
    let k = line / data_lines in
    match (!model_names, List.nth_opt !model_names (k - 1)) with
    | _ :: _ :: _, Some name ->
        Printf.sprintf "line %d of the data model %s" (line mod data_lines) name
    | _ -> Printf.sprintf "line %d of the data model" (line mod data_lines)
  else Printf.sprintf "line %d" line
(** What a data model tells a system that names it. *)

type verb = Asks | Tells | Calls | Gets | Sets | Updates

type step = {
  sline : int;
  from : string;
  verb : verb;
  towards : string;
  from_as : string option;
      (** the thing that begins it, where the step names one (`the hold's
          member`) and not the participant's sort *)
  towards_as : string option;  (** likewise, the thing it addresses *)
  content : string;  (** empty while it is not said *)
  formal : bool;  (** its words were read as facts of the domain *)
  op : string option;  (** the operation of the receiver its words name *)
  fills : string list;  (** what stands in each slot of that operation *)
  given : string option;  (** the name it gives the operation's answer *)
  carries : fact list;  (** what it carries, in the domain's terms *)
  ends : string list;  (** the ways it can end, where they are said *)
  whens : branch list;  (** what happens for an ending *)
}

and branch = { bname : string; bline : int; body : item list; finish : finish }
(** What happens in one way of a choice, or for one ending of a step. *)

(** What the activity does once a branch is through. *)
and finish = Unsaid | Stops | Continues | Goes_to of string

(** What an activity is made of: steps, and the blocks that order them. *)
and item =
  | Step of step
  | Choice of int * string * branch list  (** who chooses, and each named way *)
  | Repeat of int * string * string * item list
      (** who decides when it is over, and until what *)
  | Any_order of int * item list
  | Does of int * string  (** another activity, used here and come back from *)

let rec flat items =
  List.concat_map
    (function
      | Step s -> s :: List.concat_map (fun b -> flat b.body) s.whens
      | Choice (_, _, ways) -> List.concat_map (fun b -> flat b.body) ways
      | Repeat (_, _, _, body) | Any_order (_, body) -> flat body
      | Does _ -> [])
    items

type activity = {
  aname : string;
  aline : int;
  note : string;
  starter : string option;
  goal : string;  (** in words; empty while it is not said *)
  body : item list;
  steps : step list;  (** every step of the body, in the order written *)
  concerns : Domain.thing list;  (** the things it is about, each of a kind *)
  bound : (string * string) list;
      (** a thing that is also a participant: the thing, the participant *)
  held : (string * string list) list;
      (** who has a thing when the activity starts, where `concerns:` says (`a
          copy (with the borrower)`); whoever starts it, otherwise (D68) *)
  needs : fact list;  (** what holds before it *)
  needs_plain : (int * string) list;
      (** what holds before it, said in the plain form (D52, 2) *)
  achieves : fact list;  (** what holds after it: the goal's formal part *)
  achieves_plain : (int * string) list;
      (** what holds after it, said as a condition (D53, 4) *)
}

type t = {
  name : string;
  domain : string option;  (** the metamodel of its domain, by name *)
  data : string option;  (** the data model its components keep, by name *)
  scenarios : Source.node list;  (** runs of an activity, as written *)
  own : string list;  (** the facts the system defines for itself *)
  summary : string;
  participants : participant list;
  activities : activity list;
  plurals : (string * string) list;
      (** of each record of the data model, how many of them are written *)
  pointers : (string * (string * string) list) list;
      (** of each record of the data model, its fields that point to another
          record kept in its own right: the field, and the record *)
}

(** The records a participant stores, as they are written. *)
let kept_words (s : t) (p : participant) =
  List.map
    (fun r -> Option.value (List.assoc_opt r s.plurals) ~default:r)
    p.keeps

type checked = {
  system : t;
  problems : string list;
  opens : string list;
  flags : string list;  (** goals nothing guarantees; the model stays valid *)
  suggestions : string list;
}

let quoted s = "\"" ^ s ^ "\""
let lower = String.lowercase_ascii
let count n one many = Printf.sprintf "%d %s" n (if n = 1 then one else many)

let sort_word = function
  | User -> "user"
  | Component -> "component"
  | External -> "external system"
  | Role -> "role"
  | Entity -> "entity"

(** How each verb is written in a step, and the headings of what comes to a
    participant and what goes from it. *)
let verbs =
  [
    (Asks, "asks", "Is asked", "Asks");
    (Tells, "tells", "Is told", "Tells");
    (Calls, "calls", "Is called", "Calls");
    (Gets, "gets from", "Is read", "Gets");
    (Sets, "sets in", "Is set", "Sets");
    (Updates, "updates", "Is updated", "Updates");
  ]

let verb_word v =
  let _, w, _, _ = List.find (fun (x, _, _, _) -> x = v) verbs in
  w

let step_forms =
  "`WHO asks WHOM: WHAT`, `WHO tells WHOM: WHAT`, `WHO calls WHOM: WHAT`, `WHO \
   gets from WHOM: WHAT`, `WHO sets in WHOM: WHAT` or `WHO updates WHOM: WHAT`"

let starts p s =
  String.length s >= String.length p
  && lower (String.sub s 0 (String.length p)) = p

let after p s =
  String.trim
    (String.sub s (String.length p) (String.length s - String.length p))

(** [NAME: REST] split at the first colon. *)
let colon s =
  match String.index_opt s ':' with
  | None -> (String.trim s, None)
  | Some i ->
      ( String.trim (String.sub s 0 i),
        Some (String.trim (String.sub s (i + 1) (String.length s - i - 1))) )

(** How far apart two names are, for "did you mean". *)
let distance a b =
  let a = lower a and b = lower b in
  let m = String.length a and n = String.length b in
  let d = Array.make_matrix (m + 1) (n + 1) 0 in
  for i = 0 to m do
    d.(i).(0) <- i
  done;
  for j = 0 to n do
    d.(0).(j) <- j
  done;
  for i = 1 to m do
    for j = 1 to n do
      let c = if a.[i - 1] = b.[j - 1] then 0 else 1 in
      d.(i).(j) <-
        min (min (d.(i - 1).(j) + 1) (d.(i).(j - 1) + 1)) (d.(i - 1).(j - 1) + c)
    done
  done;
  d.(m).(n)

let closest name names =
  match List.sort compare (List.map (fun n -> (distance name n, n)) names) with
  | (d, n) :: _ when d <= max 2 (String.length name / 3) ->
      Printf.sprintf " Did you mean %s?" (quoted n)
  | _ -> ""

(** Every place the word [w] stands in [s] with a space on each side. *)
let places w s =
  let w = " " ^ w ^ " " and l = lower s in
  let n = String.length w in
  let rec go i acc =
    if i + n > String.length l then List.rev acc
    else if String.sub l i n = w then go (i + 1) (i :: acc)
    else go (i + 1) acc
  in
  go 0 []

(** Words an author may reach for in place of the two a step is written with. *)
let other_verbs =
  [
    ("sends", "tells");
    ("notifies", "tells");
    ("informs", "tells");
    ("shows", "tells");
    ("gives", "tells");
    ("returns", "tells");
    ("answers", "tells");
    ("requests", "asks");
    ("reads", "gets from");
    ("gets", "gets from");
    ("fetches", "gets from");
    ("writes", "sets in");
    ("stores", "sets in");
    ("sets", "sets in");
    ("saves", "sets in");
    ("queries", "asks");
    ("ask", "asks");
    ("tell", "tells");
  ]

(** A place left open on purpose: `unknown` or `to be decided`, with a note in
    brackets or after a colon. Gives the note. *)
let questions : (string * string) list ref = ref []

let undecided s =
  let s = String.trim s in
  let bare = if starts "the " s then after "the " s else s in
  match
    List.find_opt
      (fun (q, _) ->
        let q = lower q in
        q = lower s || q = lower bare || q = "the " ^ lower s)
      !questions
  with
  | Some (q, _) -> Some ("\000" ^ q)
  | None ->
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

(** How a participant not yet decided is shown. *)
let open_place note =
  let note =
    if note <> "" && note.[0] = '\000' then
      String.sub note 1 (String.length note - 1)
    else note
  in
  if note = "" then "(to be decided)" else "(to be decided: " ^ note ^ ")"

let is_open_place s = starts "(to be decided" s

(** The note of a field that is empty or left open on purpose. *)
let gap s = if s = "" then Some "" else undecided s

let noted note =
  if note = "" then "."
  else
    ": " ^ note
    ^
    match note.[String.length note - 1] with
    | '.' | '?' | '!' -> ""
    | _ -> "."

let in_order items =
  List.map snd
    (List.stable_sort (fun (a, _) (b, _) -> compare a b) (List.rev items))

(** How facts are read against a domain: given the things that may be named, a
    text becomes a fact or a message. *)
let reader (module D : Domain.S) =
  let module T = Domain.Tools (D) in
  fun ~undeclared things text ->
    let key ((f, positive) : T.literal) =
      let form =
        List.find_map
          (fun (form : D.fact Domain.form) ->
            if form.args f <> None then Some form.yes else None)
          D.forms
      in
      Option.value form ~default:"" ^ if positive then "" else " (denied)"
    in
    match T.parse ~undeclared things text with
    | Ok l -> Ok { said = T.show l; form = key l }
    | Error m -> (
        (* A value named alone: what is carried or held is the value. *)
        match T.parse ~undeclared things (text ^ " is known") with
        | Ok l -> Ok { said = String.trim text; form = key l }
        | Error _ -> Error m)

(** A fact written with its kinds in braces (`{copy} is on loan`): which fact of
    the domain it is, or why it is none. *)
let fact_form (module D : Domain.S) text : (string * string, string) result =
  let module T = Domain.Tools (D) in
  let read = reader (module D) in
  let n = String.length text in
  let b = Buffer.create n and things = ref [] in
  let rec go i =
    if i < n then
      match (text.[i], String.index_from_opt text i '}') with
      | '{', Some j ->
          let k = String.trim (String.sub text (i + 1) (j - i - 1)) in
          things := Domain.{ kind = lower k; name = "the " ^ k } :: !things;
          Buffer.add_string b ("the " ^ k);
          go (j + 1)
      | c, _ ->
          Buffer.add_char b c;
          go (i + 1)
  in
  go 0;
  let spoken = Buffer.contents b in
  match read ~undeclared:(fun _ _ _ -> "") !things spoken with
  | Error m -> Error m
  | Ok f when String.ends_with ~suffix:" (denied)" f.form ->
      Error
        "This is a fact denied. Say what the fact itself means; its denial is \
         then the opposite."
  | Ok f ->
      (* The denial, with the kinds back in braces. *)
      let denial =
        match T.parse !things spoken with
        | Ok (l, true) ->
            let said = T.show (l, false) in
            List.fold_left
              (fun t (x : Domain.thing) ->
                let w = lower x.name in
                let k = String.length w in
                let rec go t from =
                  let n = String.length t in
                  let rec find i =
                    if i + k > n then None
                    else if lower (String.sub t i k) = w then Some i
                    else find (i + 1)
                  in
                  match find from with
                  | None -> t
                  | Some i ->
                      let put = "{" ^ x.kind ^ "}" in
                      go
                        (String.sub t 0 i ^ put
                        ^ String.sub t (i + k) (n - i - k))
                        (i + String.length put)
                in
                go t 0)
              said
              (List.sort
                 (fun (a : Domain.thing) b ->
                   compare (String.length b.name) (String.length a.name))
                 !things)
        | _ -> ""
      in
      Ok (f.form, denial)

(** A fact's denial, or a denial's fact, as the domain writes it. *)
let opposer (module D : Domain.S) =
  let module T = Domain.Tools (D) in
  fun things text ->
    match T.parse things text with
    | Ok (f, positive) -> Some (T.show (f, not positive))
    | Error _ -> None

(** The fact form some words are one word away from, if any. *)
let nearer (module D : Domain.S) =
  let module T = Domain.Tools (D) in
  fun things text -> T.near things text

(** An operation's sentence, cut into the words around its slots and the slots.
*)
let template s : (string list * string list, string) result =
  let n = String.length s in
  let rec go i words slots =
    match String.index_from_opt s i '{' with
    | None -> Ok (List.rev (String.sub s i (n - i) :: words), List.rev slots)
    | Some j -> (
        match String.index_from_opt s j '}' with
        | None -> Error "A slot is written `{RECORD}`, and one is not closed."
        | Some k ->
            go (k + 1)
              (String.sub s i (j - i) :: words)
              (String.trim (String.sub s (j + 1) (k - j - 1)) :: slots))
  in
  go 0 [] []

(** Every way these words are that sentence: what stands in each slot, for each
    place the words between slots can be found. *)
let all_cuts (words : string list) (text : string) : string list list =
  let raw = String.trim text in
  let text = lower raw in
  let words = List.map lower words in
  let n = String.length text in
  (* Words in quotes are a value, never the sentence's own words. *)
  let quoted_at =
    let q = Array.make (n + 1) false and inside = ref false in
    String.iteri
      (fun i c ->
        if c = '"' then (
          q.(i) <- !inside;
          inside := not !inside)
        else q.(i) <- !inside)
      text;
    q
  in
  let at i w =
    let k = String.length w in
    i + k <= n && String.sub text i k = w && not quoted_at.(i)
  in
  let filled a b =
    let f = String.trim (String.sub text a (b - a)) in
    (* A value written in quotes keeps its capitals. *)
    if f = "" then None
    else if f.[0] = '"' then Some (String.trim (String.sub raw a (b - a)))
    else Some f
  in
  let rec go pos = function
    | [] -> if pos = n then [ [] ] else []
    | [ last ] ->
        let last = String.trim last in
        let k = String.length last in
        if n - k >= pos && at (n - k) last then
          match filled pos (n - k) with Some f -> [ [ f ] ] | None -> []
        else []
    | w :: more ->
        let rec seek i =
          if i + String.length w > n then []
          else if at i w then
            (match filled pos i with
              | Some f ->
                  List.map (fun fs -> f :: fs) (go (i + String.length w) more)
              | None -> [])
            @ seek (i + 1)
          else seek (i + 1)
        in
        seek (pos + 1)
  in
  match words with
  | [] -> []
  | [ only ] -> if String.trim only = text then [ [] ] else []
  | first :: rest ->
      let first = if String.trim first = "" then "" else lower first in
      if at 0 first then go (String.length first) rest else []

(** The word lists a sentence can be written as: whole, and without its optional
    part. *)
let forms (o : operation) =
  o.words :: (match o.short with Some (ws, _) -> [ ws ] | None -> [])

(** Every way these words are that operation's sentence. Where the words of its
    optional part are there, they are that part; a slot left out is "". *)
let cuts_of (o : operation) text : string list list =
  match all_cuts o.words text with
  | _ :: _ as whole -> whole
  | [] -> (
      match o.short with
      | None -> []
      | Some (ws, kept) ->
          List.map
            (fun fs ->
              List.mapi
                (fun i _ ->
                  let rec at j = function
                    | [] -> ""
                    | k :: _ when k = i -> List.nth fs j
                    | _ :: rest -> at (j + 1) rest
                  in
                  at 0 kept)
                o.slots)
            (all_cuts ws text))

(** What stands in each slot, if these words are that sentence: the first way to
    cut them. *)
let fit words text =
  match all_cuts words text with f :: _ -> Some f | [] -> None

let read ?domain ?data text : (checked, (int * string) list) result =
  let errors = ref [] in
  let err line m = errors := (line, m) :: !errors in
  let problems = ref [] and opens = ref [] and suggestions = ref [] in
  let flags = ref [] in
  (* A line number only where a line is at fault: 0 for what is missing. *)
  let at line m =
    if line <= 0 then m else Printf.sprintf "%s [%s]" m (where line)
  in
  let problem line m = problems := (line, at line m) :: !problems in
  (* A line that may stand once is a problem when it stands twice: the last
     is not taken over the first. *)
  let once (nodes : Source.node list) keys =
    List.iter
      (fun key ->
        match
          List.filter
            (fun (n : Source.node) ->
              let t = lower (String.trim n.text) in
              let k = String.length key in
              String.length t >= k && String.sub t 0 k = key)
            nodes
        with
        | first :: second :: _ ->
            problem second.line
              (Printf.sprintf
                 "`%s` is written twice here (also on %s). It is said once: \
                  neither line is taken over the other."
                 key (where first.line))
        | _ -> ())
      keys
  in
  let waits = ref [] in
  let still line m =
    (* A place that waits on a named question is counted under it. *)
    match String.index_opt m '\000' with
    | Some i ->
        let q = String.sub m (i + 1) (String.length m - i - 2) in
        waits := (q, line) :: !waits
    | None -> opens := (line, at line m) :: !opens
  in
  let suggest line m = suggestions := (line, at line m) :: !suggestions in
  let nodes =
    try Source.parse text
    with Source.Error (line, m) ->
      err line m;
      []
  in
  questions := [];
  let asked = ref [] in
  List.iter
    (fun (n : Source.node) ->
      if lower (String.trim n.text) = "to be decided:" then
        List.iter
          (fun (k : Source.node) ->
            let q, note = colon k.text in
            if q = "" then err k.line "A name is missing before the colon."
            else (
              questions := !questions @ [ (q, Option.value note ~default:"") ];
              asked := !asked @ [ (q, k.line) ]))
          n.children)
    nodes;
  let name = ref None and summary = ref "" in
  once nodes [ "about:"; "data:" ];
  (* The domain is found first: every other line may speak in its terms. *)
  let domain_name = ref None and kinds = ref [] and read_fact = ref None in
  let near_fact = ref (fun _ _ -> None) in
  let opposite = ref (fun _ _ -> None) in
  let own = ref [] in
  let extra =
    let b = Buffer.create 64 in
    List.iter
      (fun (n : Source.node) ->
        if lower n.text = "facts:" then (
          Buffer.add_string b "\nfacts:\n";
          let rec put pad (k : Source.node) =
            Printf.bprintf b "%s%s\n" pad k.text;
            List.iter (put (pad ^ "  ")) k.children
          in
          List.iter
            (fun (k : Source.node) ->
              own := !own @ [ k.text ];
              put "  " k)
            n.children))
      nodes;
    Buffer.contents b
  in
  if
    !own <> []
    && not
         (List.exists (fun (n : Source.node) -> starts "domain:" n.text) nodes)
  then
    err 1
      "A system's own `facts:` are added to the facts of its domain, and this \
       system names none. Add `domain: NAME` near the top.";
  List.iter
    (fun (n : Source.node) ->
      if starts "domain:" n.text then (
        if !domain_name <> None then err n.line "A system has one domain."
        else
          let d = lower (after "domain:" n.text) in
          domain_name := Some d;
          match domain with
          | None -> err n.line "No domain can be looked up here."
          | Some find -> (
              match find d ~extra with
              | Error m ->
                  err n.line (String.trim m);
                  (* One fault, said once: the lines in its terms pass. *)
                  read_fact :=
                    Some (fun ~undeclared:_ _ t -> Ok { said = t; form = "" })
              | Ok ((module D : Domain.S) as m) ->
                  kinds := D.kinds;
                  near_fact := nearer m;
                  opposite := opposer m;
                  read_fact := Some (reader m))))
    nodes;
  (* The data model is found next: components keep its repositories. *)
  let data_name = ref None and store : store option ref = ref None in
  List.iter
    (fun (n : Source.node) ->
      if starts "data:" n.text then (
        if !data_name <> None then err n.line "A system has one data model."
        else
          let d = after "data:" n.text in
          data_name := Some d;
          match data with
          | None -> err n.line "No data model can be looked up here."
          | Some find -> (
              match find d with
              | Error m -> err n.line (String.trim m)
              | Ok st ->
                  data_name := Some st.dname;
                  store := Some st)))
    nodes;
  let list_of s =
    List.filter
      (fun t -> t <> "")
      (List.map String.trim (String.split_on_char ',' s))
  in
  let bare s =
    if starts "a " s then after "a " s
    else if starts "an " s then after "an " s
    else if starts "the " s then after "the " s
    else s
  in
  let an w =
    (if w <> "" && String.contains "aeiou" (lower w).[0] then "an " else "a ")
    ^ w
  in
  let overlapping : (string * string) list ref = ref [] in
  let record_named n =
    match !store with
    | None -> None
    | Some st ->
        List.find_opt
          (fun (one, many, _) -> lower n = lower one || lower n = lower many)
          st.records
  in
  let no_data line what =
    if !data_name = None then
      err line
        (Printf.sprintf
           "%s speaks of the records of a data model, and the system names \
            none. Add `data: NAME` near the top."
           what)
  in
  (* A fact written with an operation's slots, with something put in each:
     each `{RECORD}` takes the next unused slot of that record. *)
  let filled (o : operation) (put : int -> string -> string) text :
      (string, string) result =
    let used = ref [] in
    match template text with
    | Error m -> Error m
    | Ok (words, slots) -> (
        let parts =
          List.map
            (fun sl ->
              let want =
                match record_named sl with
                | Some (one, _, _) -> lower one
                | None -> lower sl
              in
              let rec pick i = function
                | [] -> None
                | r :: rest ->
                    if lower r = want && not (List.mem i !used) then (
                      used := i :: !used;
                      Some (put i r))
                    else pick (i + 1) rest
              in
              match pick 0 o.slots with
              | Some t -> Ok t
              | None -> (
                  (* Not a slot: the record the operation gives. *)
                  match record_named (bare o.gives) with
                  | Some (one, _, _) when lower one = want -> (
                      try Ok (put (-1) one) with Not_found -> Error sl)
                  | _ -> Error sl))
            slots
        in
        match List.find_opt Result.is_error parts with
        | Some (Error sl) when String.contains sl '.' ->
            Error
              (Printf.sprintf
                 "`makes true:` speaks of {%s}, and a fact here names a slot \
                  alone: a field of one (`.FIELD`) cannot be named in a fact \
                  yet."
                 sl)
        | Some (Error sl) ->
            Error
              (Printf.sprintf
                 "`makes true:` speaks of {%s}, which is neither a slot of \
                  `%s` nor the record it gives. A fact here is written with \
                  the operation's slots, and `{RECORD}` for what it `gives:`."
                 sl o.oname)
        | _ ->
            let b = Buffer.create 64 in
            let rec weave ws ps =
              match (ws, ps) with
              | w :: ws, Ok p :: ps ->
                  Buffer.add_string b w;
                  Buffer.add_string b p;
                  weave ws ps
              | w :: _, [] -> Buffer.add_string b w
              | _ -> ()
            in
            weave words parts;
            Ok (Buffer.contents b))
  in
  (* What a participant can be asked to do. *)
  let operation ~who ~keeps (k : Source.node) : operation option =
    let sentence =
      let t = String.trim k.text in
      let n = String.length t in
      if n > 0 && t.[n - 1] = ':' then String.trim (String.sub t 0 (n - 1))
      else t
    in
    (* An optional part, in square brackets: the step is written with it or
       without (D50). *)
    let written = sentence in
    let part =
      match (String.index_opt written '[', String.rindex_opt written ']') with
      | Some i, Some j when i < j ->
          let inner = String.sub written (i + 1) (j - i - 1) in
          if String.contains inner '[' || String.contains inner ']' then (
            problem k.line
              "A sentence has one optional part in square brackets for now.";
            None)
          else
            Some
              ( String.sub written 0 i,
                inner,
                String.sub written (j + 1) (String.length written - j - 1) )
      | None, None -> None
      | _ ->
          err k.line
            "An optional part of a sentence is written in square brackets, \
             opened and closed: `[with phone {phone: text}]`.";
          None
    in
    let squeeze t =
      String.concat " "
        (List.filter (fun w -> w <> "") (String.split_on_char ' ' t))
    in
    let sentence =
      match part with
      | Some (a, inner, b) -> squeeze (a ^ inner ^ b)
      | None ->
          String.concat ""
            (String.split_on_char '['
               (String.concat "" (String.split_on_char ']' written)))
    in
    let short, optional =
      match part with
      | None -> (None, [])
      | Some (a, inner, b) -> (
          let count t =
            match template t with Ok (_, sl) -> List.length sl | Error _ -> 0
          in
          let before = count a and inside = count inner in
          match (template (squeeze (a ^ b)), template inner) with
          | Ok (ws, sl), Ok (_, opt) ->
              if
                squeeze (a ^ b) = ""
                || List.for_all (fun w -> String.trim w = "") ws
              then (
                problem k.line
                  "Without its optional part this sentence has no words of its \
                   own left.";
                (None, []))
              else
                ( Some
                    ( ws,
                      List.filter
                        (fun i -> i < before || i >= before + inside)
                        (List.init (List.length sl + inside) Fun.id) ),
                  opt )
          | _ -> (None, []))
    in
    let sentence_shown = written in
    match template sentence with
    | Error m ->
        err k.line m;
        None
    | Ok (words, slots) ->
        (* A slot takes a record, or a plain value: `{date}`, or `{NAME:
           TYPE}` to name it. *)
        let simple w =
          List.mem (lower w) [ "text"; "number"; "date"; "yes or no" ]
        in
        let plains =
          List.filter_map
            (fun sl ->
              match String.index_opt sl ':' with
              | Some i ->
                  let name = String.trim (String.sub sl 0 i) in
                  let ty =
                    lower
                      (String.trim
                         (String.sub sl (i + 1) (String.length sl - i - 1)))
                  in
                  if not (simple ty) then
                    problem k.line
                      (Printf.sprintf
                         "The slot {%s} takes a plain value, and %s is not a \
                          type of one. The types: text, number, date, yes or \
                          no. A slot for a record is the record's name alone."
                         sl (quoted ty));
                  Some (sl, (name, ty))
              | None ->
                  if simple sl then Some (sl, (lower sl, lower sl)) else None)
            slots
        in
        if List.length plains < List.length slots then
          no_data k.line "A slot (`{RECORD}`)";
        let slots =
          List.map
            (fun sl ->
              match (List.assoc_opt sl plains, record_named sl, !store) with
              | Some (name, _), _, _ -> name
              | None, Some (one, _, _), _ -> one
              | None, None, Some st ->
                  problem k.line
                    (Printf.sprintf
                       "A slot names a record of the data model, and %s is not \
                        one. Its records: %s.%s For a plain value write \
                        `{NAME: TYPE}`, as `{fault: text}`."
                       (quoted sl)
                       (String.concat ", "
                          (List.map (fun (one, _, _) -> one) st.records))
                       (closest sl
                          (List.map (fun (one, _, _) -> one) st.records)));
                  sl
              | None, None, None -> sl)
            slots
        in
        let optional =
          List.map
            (fun sl ->
              match List.assoc_opt sl plains with
              | Some (name, _) -> name
              | None -> sl)
            optional
        in
        let optional =
          List.map
            (fun sl ->
              match List.assoc_opt sl plains with
              | Some (name, _) -> name
              | None -> sl)
            optional
        in
        let plains = List.map snd plains in
        (* Two slots of one name could not be told apart in a body (D49). *)
        List.iteri
          (fun i sl ->
            if
              List.exists
                (fun x -> lower x = lower sl)
                (List.filteri (fun j _ -> j < i) slots)
            then
              problem k.line
                (Printf.sprintf
                   "`%s` has two slots {%s}: what it does could not say which \
                    it means. %s"
                   sentence sl
                   (if List.mem_assoc sl plains then
                      "Name each: `{NAME: TYPE}`."
                    else
                      "Two records of one type in one sentence are not in the \
                       notation yet.")))
          slots;
        let about = ref "" and gives = ref "" and oends = ref [] in
        let gives_when = ref None in
        let effects = ref [] and makes = ref [] in
        let guards = ref [] and body = ref [] in
        once k.children [ "about:"; "does:"; "ends:"; "gives:" ];
        List.iter
          (fun (g : Source.node) ->
            (match g.children with
            | x :: _ when lower (String.trim g.text) <> "does:" ->
                err x.line "Nothing belongs under this line."
            | _ -> ());
            let when_at =
              let l = lower g.text in
              let n = String.length l in
              let rec go i =
                if i + 6 > n then None
                else if String.sub l i 6 = " when:" then Some i
                else go (i + 1)
              in
              go 0
            in
            if starts "about:" g.text then about := after "about:" g.text
            else if lower (String.trim g.text) = "does:" then
              body := !body @ g.children
            else if when_at <> None then
              let i = Option.get when_at in
              guards :=
                !guards
                @ [
                    ( String.trim (String.sub g.text 0 i),
                      g.line,
                      String.trim
                        (String.sub g.text (i + 6)
                           (String.length g.text - i - 6)) );
                  ]
            else if starts "ends:" g.text then
              oends := list_of (after "ends:" g.text)
            else if starts "makes true:" g.text then
              makes :=
                !makes
                @ List.map
                    (fun f -> (g.line, f))
                    (list_of (after "makes true:" g.text))
            else if starts "gives:" g.text then (
              no_data g.line "`gives:`";
              let w = after "gives:" g.text in
              (* `a hold when it is held`: with which ending it is given. *)
              let w =
                match places "when" w with
                | i :: _ ->
                    gives_when :=
                      Some
                        ( String.trim
                            (String.sub w (i + 6) (String.length w - i - 6)),
                          g.line );
                    String.trim (String.sub w 0 i)
                | [] -> w
              in
              match !store with
              | None -> gives := w
              | Some st -> (
                  match st.typed w with
                  | Ok shown -> gives := shown
                  | Error m ->
                      problem g.line m;
                      gives := w))
            else
              match
                List.find_opt
                  (fun v -> starts (v ^ ":") g.text)
                  [ "adds"; "changes"; "removes"; "reads" ]
              with
              | Some v ->
                  no_data g.line (Printf.sprintf "`%s:`" v);
                  List.iter
                    (fun w ->
                      match (record_named (bare w), !store) with
                      | Some (one, many, _), Some st ->
                          effects :=
                            !effects
                            @ [ (v, if v = "reads" then many else an one) ];
                          if List.mem one st.loose then
                            problem g.line
                              (Printf.sprintf
                                 "Nothing identifies %s, so nothing can %s one \
                                  on its own. It is kept inside the record \
                                  that holds it: name that record."
                                 (an one)
                                 (String.sub v 0 (String.length v - 1)))
                          else if
                            not
                              (List.exists (fun x -> lower x = lower one) keeps)
                          then
                            problem g.line
                              (Printf.sprintf
                                 "`%s` %s %s, and %s does not store %s. Leave \
                                  them to whoever does and ask it, or have %s \
                                  store them (`keeps: %s`)."
                                 sentence v
                                 (if v = "reads" then many else an one)
                                 (quoted who) many (quoted who) many)
                      | None, Some st ->
                          problem g.line
                            (Printf.sprintf
                               "%s is not a record of %s. Its records: %s.%s"
                               (quoted w) st.dname
                               (String.concat ", "
                                  (List.map (fun (one, _, _) -> one) st.records))
                               (closest (bare w)
                                  (List.map (fun (one, _, _) -> one) st.records)))
                      | _ -> ())
                    (list_of (after (v ^ ":") g.text))
              | None ->
                  err g.line
                    "Under an operation belong `about:`, `gives: TYPE`, `ends: \
                     WAY, WAY`, `WAY when: CONDITION`, `does:`, `makes true: \
                     FACT`, and what it does to the records kept: `adds:`, \
                     `changes:`, `removes:`, `reads:`.")
          k.children;
        (* Of what it makes true, what the data model gives a meaning in the
           records: checked after the body runs. *)
        let checks =
          match (!store, !read_fact) with
          | Some st, Some read when st.meanings <> [] ->
              let base (f : fact) =
                let d = " (denied)" in
                if String.ends_with ~suffix:d f.form then
                  ( String.sub f.form 0 (String.length f.form - String.length d),
                    false )
                else (f.form, true)
              in
              (* A fact with `the NAME` for each slot, and the things named. *)
              let spoken kind_of text =
                match template text with
                | Error _ -> None
                | Ok (words, sl) -> (
                    let kinds = List.map kind_of sl in
                    if List.mem None kinds then None
                    else
                      let things =
                        List.map2
                          (fun x k ->
                            Domain.{ kind = Option.get k; name = "the " ^ x })
                          sl kinds
                      in
                      let rec join ws xs =
                        match (ws, xs) with
                        | w :: ws, x :: xs -> w ^ "the " ^ x ^ join ws xs
                        | [ w ], [] -> w
                        | _ -> ""
                      in
                      match
                        read
                          ~undeclared:(fun _ _ _ -> "")
                          things (join words sl)
                      with
                      | Ok f when f.form <> "" ->
                          Some
                            ( base f,
                              List.map2 (fun x k -> (Option.get k, x)) sl kinds
                            )
                      | _ -> None)
              in
              let kind_of_slot sl =
                if List.mem_assoc sl plains then None
                else
                  List.find_map
                    (fun (r, _, k) -> if lower r = lower sl then k else None)
                    st.records
              in
              let kind_of_kind k =
                List.find_map
                  (fun (x : Domain.kind) ->
                    if lower x.singular = lower k then Some x.singular else None)
                  !kinds
              in
              List.filter_map
                (fun (line, text) ->
                  match spoken kind_of_slot text with
                  | None -> None
                  | Some ((form, so), pairs) ->
                      List.find_map
                        (fun (mfact, cond, _) ->
                          match spoken kind_of_kind mfact with
                          | Some ((mform, true), _) when mform = form ->
                              Some
                                ( line,
                                  text,
                                  so,
                                  cond,
                                  List.map
                                    (fun (k, x) -> (lower k, lower x))
                                    pairs )
                          | _ -> None)
                        st.meanings)
                !makes
          | _ -> []
        in
        Some
          {
            oname = sentence_shown;
            oline = k.line;
            oabout = !about;
            words;
            slots;
            short;
            optional;
            plains;
            gives = !gives;
            gives_when =
              (match !gives_when with
              | None -> None
              | Some (way, line) -> (
                  match !oends with
                  | first :: _ when lower first = lower way ->
                      let gives_one =
                        List.exists
                          (fun (b : Source.node) ->
                            let t = lower (String.trim b.text) in
                            starts "give " t
                            || starts ("add " ^ lower (bare !gives) ^ ":") t)
                          !body
                      in
                      if !body <> [] && not gives_one then
                        problem line
                          (Printf.sprintf
                             "`%s` gives %s when it ends %s, and what it does \
                              gives none: under `does:` there is no `give` and \
                              no `add %s`."
                             sentence_shown !gives (quoted first) (bare !gives));
                      Some first
                  | ends when List.exists (fun e -> lower e = lower way) ends ->
                      problem line
                        (Printf.sprintf
                           "`%s` gives its answer when it ends %s, and what an \
                            operation does is done only when it ends in the \
                            ordinary way, the first of `ends:` (%s). Put %s \
                            first, or give the answer with that ending."
                           sentence_shown (quoted way)
                           (quoted (List.hd ends))
                           (quoted way));
                      None
                  | ends ->
                      problem line
                        (Printf.sprintf
                           "`gives: ... when %s` names an ending that `%s` \
                            does not have (%s). Say the ways it ends under \
                            `ends:`."
                           way sentence_shown
                           (if ends = [] then "it says none"
                            else String.concat ", " ends));
                      None));
            oends = !oends;
            effects = !effects;
            makes = !makes;
            checks;
            guards = !guards;
            body = !body;
          }
  in
  (* Words that are all facts of the domain, or nothing. *)
  let as_facts things text : fact list option =
    match !read_fact with
    | None -> None
    | Some _ when !kinds = [] -> None
    | Some read ->
        let parts =
          List.filter
            (fun t -> t <> "")
            (List.map String.trim (String.split_on_char ',' text))
        in
        let found =
          List.filter_map
            (fun t ->
              match read ~undeclared:(fun _ _ _ -> "") things t with
              | Ok f -> Some f
              | Error _ -> None)
            parts
        in
        if parts <> [] && List.length found = List.length parts then Some found
        else None
  in
  (* A line of facts, separated by commas. *)
  let facts line ~undeclared things text : fact list =
    match !read_fact with
    | None ->
        err line
          "This line speaks in the terms of a domain, and the system names \
           none. Add `domain: NAME` near the top.";
        []
    | Some read ->
        List.filter_map
          (fun t ->
            let t = String.trim t in
            if t = "" then None
            else
              match read ~undeclared things t with
              | Ok f -> Some f
              | Error m ->
                  problem line m;
                  None)
          (String.split_on_char ',' text)
  in
  let article k =
    (match (lower k).[0] with
      | 'a' | 'e' | 'i' | 'o' | 'u' -> "an "
      | _ -> "a ")
    ^ k
  in
  let any_of_a_kind () =
    List.map
      (fun (k : Domain.kind) ->
        Domain.{ kind = k.singular; name = article k.singular })
      !kinds
  in
  let carried : (int, fact list) Hashtbl.t = Hashtbl.create 16 in
  let given_of : (int, int * string) Hashtbl.t = Hashtbl.create 16 in
  let given_now = ref [] in
  let plain_of : (int * string, (int * string) list) Hashtbl.t =
    Hashtbl.create 8
  in
  let said_of : (int, Domain.thing list * fact list * fact list) Hashtbl.t =
    Hashtbl.create 8
  in
  let things_now = ref [] and bound_now = ref [] in
  (* Every thing an activity has at some step, with the plain values its
     steps are given: for working out who knows what (D67). *)
  let scoped_ever : Domain.thing list ref = ref [] in
  let things_of :
      ( int,
        Domain.thing list * string list * (string * string list) list )
      Hashtbl.t =
    Hashtbl.create 8
  in
  (* Who has a thing at the start, where `concerns:` says: `a copy (with the
     borrower)` (D68). *)
  let with_now : (string * string list) list ref = ref [] in
  let bound_of : (int, (string * string) list) Hashtbl.t = Hashtbl.create 8 in
  let not_concerned written kind declared =
    Printf.sprintf
      "%s is not something this activity concerns%s. Name each thing in \
       `concerns:`, as `%s`, and then write `the %s`."
      (quoted written)
      (if declared = [] then ""
       else " (it concerns " ^ String.concat ", " declared ^ ")")
      (article kind) kind
  in
  let participants = ref [] in
  let belongs : (int * string * string) list ref = ref [] in
  let pending = ref [] in
  let find n =
    let pick n =
      List.find_opt (fun p -> lower p.pname = lower n) !participants
    in
    match pick n with
    | Some p -> Some p
    | None -> if starts "the " n then pick (after "the " n) else None
  in
  (* `member (each a member)`: the name, and the record each one is. *)
  let each_of (n : string) : string * string option =
    let n = String.trim n in
    match String.index_opt n '(' with
    | Some i when n <> "" && n.[String.length n - 1] = ')' ->
        let inside =
          String.trim (String.sub n (i + 1) (String.length n - i - 2))
        in
        if starts "each " inside then
          (String.trim (String.sub n 0 i), Some (bare (after "each " inside)))
        else (n, None)
    | _ -> (n, None)
  in
  let pname_of text = fst (each_of (fst (colon text))) in
  let declare sort line s =
    let n, about = colon s in
    let n, each = each_of n in
    (* Under `entities:` the name is the record's. *)
    let each =
      if sort <> Entity then each
      else (
        if each <> None then
          problem line
            (Printf.sprintf
               "Under `entities:` the name is the record's own, so `(each \
                ...)` is not written: `%s: ...`."
               n);
        Some (bare n))
    in
    let about = Option.value about ~default:"" in
    let each, kept =
      match (each, !store) with
      | None, _ -> (None, [])
      | Some r, None ->
          (* A data model that is named and could not be read has its own
             error; this one is for a system that names none. *)
          if !data_name = None then
            err line
              (if sort = Entity then
                 Printf.sprintf
                   "An entity is a record of a data model, and the system \
                    names none. Add `data: NAME` near the top."
               else
                 Printf.sprintf
                   "`(each %s)` speaks of the records of a data model, and the \
                    system names none. Add `data: NAME` near the top."
                   (an r));
          (None, [])
      | Some r, Some st -> (
          match
            List.find_opt
              (fun (one, many, _) ->
                lower r = lower one || lower r = lower many)
              st.records
          with
          | None ->
              problem line
                (Printf.sprintf "%s is not a record of %s. Its records: %s."
                   (quoted r) st.dname
                   (String.concat ", "
                      (List.map (fun (o, _, _) -> o) st.records)));
              (None, [])
          | Some (one, _, _) ->
              (* A component or an entity that is each a record stores those
                 records. *)
              ( Some one,
                if sort <> Component && sort <> Entity then [] else [ one ] ))
    in
    if n = "" then err line "A name is missing before the colon."
    else if undecided n <> None then
      err line
        (Printf.sprintf
           "%s says that something is not decided, so it cannot be a \
            participant's name."
           (quoted n))
    else
      match find n with
      | Some p ->
          problem line
            (Printf.sprintf
               "%s is named twice: it is already a %s (line %d). Each \
                participant needs its own name."
               (quoted n) (sort_word p.sort) p.pline)
      | None ->
          participants :=
            !participants
            @ [
                {
                  pname = n;
                  sort;
                  about;
                  pline = line;
                  holds = [];
                  keeps = kept;
                  can = [];
                  is = [];
                  implements = [];
                  model = None;
                  each;
                };
              ]
  in
  (* `implements: REPOSITORY` beneath a component (D65) stands for what that
     repository stores and offers: it is read as `keeps:` and `can:` lines. *)
  let implemented : (int * string) list ref = ref [] in
  let own_models : (int * store) list ref = ref [] in
  (* The system's own data model, as the first step read finds it. *)
  let base_store : store option option ref = ref None in
  let implementing sort (c : Source.node) : Source.node =
    let named, rest =
      List.partition
        (fun (g : Source.node) -> starts "implements:" g.text)
        c.children
    in
    if named = [] then c
    else
      let keeps = ref [] and offers = ref [] in
      List.iter
        (fun (g : Source.node) ->
          if sort <> Component then
            problem g.line
              "Only a component implements a repository of the data model."
          else
            match !store with
            | None ->
                err g.line
                  "`implements:` names a repository of a data model, and the \
                   system names none. Add `data: NAME` near the top."
            | Some st ->
                List.iter
                  (fun w ->
                    match
                      List.find_opt
                        (fun (r, _, _) -> lower r = lower (bare w))
                        st.repos
                    with
                    | Some (r, stores, ops) ->
                        implemented := !implemented @ [ (c.line, r) ];
                        keeps := !keeps @ stores;
                        offers :=
                          !offers
                          @ List.map
                              (fun o ->
                                Source.
                                  { line = g.line; text = o; children = [] })
                              ops
                    | None ->
                        problem g.line
                          (Printf.sprintf "%s is not a repository of %s.%s%s"
                             (quoted w) st.dname
                             (if st.repos = [] then
                                " It defines none (`repositories:` there)."
                              else
                                " Its repositories: "
                                ^ String.concat ", "
                                    (List.map (fun (r, _, _) -> r) st.repos)
                                ^ ".")
                             (closest w
                                (List.map (fun (r, _, _) -> r) st.repos))))
                  (list_of (after "implements:" g.text)))
        named;
      let line = (List.hd named).line in
      let rest =
        if !keeps = [] then rest
        else if
          List.exists (fun (g : Source.node) -> starts "keeps:" g.text) rest
        then
          List.map
            (fun (g : Source.node) ->
              if starts "keeps:" g.text then
                { g with text = g.text ^ ", " ^ String.concat ", " !keeps }
              else g)
            rest
        else
          Source.
            {
              line;
              text = "keeps: " ^ String.concat ", " !keeps;
              children = [];
            }
          :: rest
      in
      let rest =
        if !offers = [] then rest
        else if
          List.exists
            (fun (g : Source.node) -> lower (String.trim g.text) = "can:")
            rest
        then
          List.map
            (fun (g : Source.node) ->
              if lower (String.trim g.text) = "can:" then
                { g with children = !offers @ g.children }
              else g)
            rest
        else rest @ [ Source.{ line; text = "can:"; children = !offers } ]
      in
      { c with children = rest }
  in
  let listed sort (n : Source.node) rest =
    if rest <> "" then
      List.iter
        (fun s -> declare sort n.line s)
        (List.filter
           (fun s -> s <> "")
           (List.map String.trim (String.split_on_char ',' rest)));
    List.iter
      (fun (c : Source.node) ->
        (* A component may name a data model of its own (D62): what is
           beneath it is then read in that model. *)
        let system_store = !store and system_data = !data_name in
        let own, others =
          List.partition
            (fun (g : Source.node) -> starts "data:" g.text)
            c.children
        in
        let c = { c with children = others } in
        (match own with
        | [] -> ()
        | g :: more -> (
            List.iter
              (fun (m : Source.node) ->
                problem m.line "A component names one data model.")
              more;
            if sort <> Component then
              problem g.line "Only a component names a data model of its own."
            else
              match data with
              | None -> err g.line "No data model can be looked up here."
              | Some find -> (
                  match find (after "data:" g.text) with
                  | Error m -> err g.line (String.trim m)
                  | Ok st ->
                      own_models := !own_models @ [ (c.line, st) ];
                      data_name := Some st.dname;
                      store := Some st)));
        Fun.protect ~finally:(fun () ->
            store := system_store;
            data_name := system_data)
        @@ fun () ->
        let c = implementing sort c in
        declare sort c.line c.text;
        List.iter
          (fun (g : Source.node) ->
            if sort = Role then
              err g.line
                "Nothing is written beneath a role yet: what one does is what \
                 the steps written with it say. A participant belongs to it by \
                 `is: ROLE` beneath its own line."
            else if starts "is:" g.text then (
              let pname = pname_of c.text in
              let roles =
                List.filter
                  (fun t -> t <> "")
                  (List.map
                     (fun t -> bare (String.trim t))
                     (String.split_on_char ',' (after "is:" g.text)))
              in
              belongs := !belongs @ List.map (fun r -> (g.line, pname, r)) roles;
              participants :=
                List.map
                  (fun p ->
                    if lower p.pname = lower pname && p.pline = c.line then
                      { p with is = p.is @ roles }
                    else p)
                  !participants)
            else if starts "holds:" g.text && sort = User then
              problem g.line
                "A user is told things and does not keep them for the system: \
                 `holds:` belongs beneath a component or an external system. A \
                 fact that a step carries to a user has reached them, with \
                 nothing more to say."
            else if starts "holds:" g.text then
              (* A kind stands for every fact about it; a fact for itself. *)
              let a_kind t =
                List.find_opt
                  (fun (k : Domain.kind) ->
                    lower t = lower k.plural || lower t = lower k.singular)
                  !kinds
              in
              let items =
                List.filter
                  (fun t -> t <> "")
                  (List.map String.trim
                     (String.split_on_char ',' (after "holds:" g.text)))
              in
              let held =
                List.concat_map
                  (fun t ->
                    match a_kind t with
                    | Some k ->
                        [
                          {
                            said = "every fact about " ^ k.plural;
                            form = "kind:" ^ k.singular;
                          };
                        ]
                    | None when (not (String.contains t ' ')) && !kinds <> [] ->
                        err g.line
                          (Printf.sprintf
                             "Under `holds:`, %s is no kind of the domain. Its \
                              kinds: %s. Write one for every fact about it, or \
                              write one fact (`a KIND ...`)."
                             (quoted t)
                             (String.concat ", "
                                (List.map
                                   (fun (k : Domain.kind) -> k.plural)
                                   !kinds)));
                        []
                    | None ->
                        facts g.line
                          ~undeclared:(fun written kind _ ->
                            Printf.sprintf
                              "Under `holds:` write a kind (`%s`) for every \
                               fact about it, or one fact of any thing of its \
                               kind (`%s ...`), not %s."
                              Domain.(
                                match
                                  List.find_opt
                                    (fun k -> k.singular = kind)
                                    !kinds
                                with
                                | Some k -> k.plural
                                | None -> kind)
                              (article kind) (quoted written))
                          (any_of_a_kind ()) t)
                  items
              in
              let pname = pname_of c.text in
              participants :=
                List.map
                  (fun p ->
                    if lower p.pname = lower pname && p.pline = c.line then
                      { p with holds = p.holds @ held }
                    else p)
                  !participants
            else if starts "keeps:" g.text then (
              let pname = pname_of c.text in
              no_data g.line "`keeps:`";
              if sort = Entity then
                problem g.line
                  (Printf.sprintf
                     "An entity is its own record and stores no other: nothing \
                      is written under `keeps:` for %s. Where a component also \
                      stores it, a step of the activity tells that component."
                     (quoted pname))
              else if sort <> Component then
                problem g.line
                  (Printf.sprintf
                     "Only a component stores the system's records: %s is %s. \
                      What a user knows or an external system stores is not in \
                      the system's data model."
                     (quoted pname)
                     (if sort = User then "a user" else "an external system"));
              let kept =
                List.filter_map
                  (fun w ->
                    let w = bare w in
                    match (!store, record_named w) with
                    | None, _ -> Some w
                    | Some st, None ->
                        problem g.line
                          (Printf.sprintf
                             "%s is not a record of %s. Beneath `keeps:` stand \
                              the records a component stores, as `keeps: \
                              %s`.%s"
                             (quoted w) st.dname
                             (String.concat ", "
                                (List.filteri
                                   (fun i _ -> i < 2)
                                   (List.filter_map
                                      (fun (one, many, _) ->
                                        if List.mem one st.loose then None
                                        else Some many)
                                      st.records)))
                             (closest w
                                (List.map (fun (_, many, _) -> many) st.records)));
                        None
                    | Some st, Some (one, many, _) ->
                        if List.mem one st.loose then (
                          problem g.line
                            (Printf.sprintf
                               "%s cannot store %s on their own: nothing \
                                identifies %s, so it lives inside the record \
                                that holds it and is stored with that."
                               (quoted pname) many (an one));
                          None)
                        else Some one)
                  (list_of (after "keeps:" g.text))
              in
              participants :=
                List.map
                  (fun p ->
                    if
                      lower p.pname = lower pname
                      && p.pline = c.line && sort = Component
                    then
                      (* To keep the records of a kind is to hold every fact
                         about it. *)
                      let follows =
                        match !store with
                        | None -> []
                        | Some st ->
                            ignore st;
                            List.filter_map
                              (fun one ->
                                let kind =
                                  match record_named one with
                                  | Some (_, _, Some k) -> k
                                  | _ -> one
                                in
                                Option.map
                                  (fun (k : Domain.kind) ->
                                    {
                                      said = "every fact about " ^ k.plural;
                                      form = "kind:" ^ k.singular;
                                    })
                                  (List.find_opt
                                     (fun (k : Domain.kind) ->
                                       lower k.singular = lower kind)
                                     !kinds))
                              kept
                      in
                      let fresh =
                        List.filter
                          (fun f ->
                            not (List.exists (fun h -> h.form = f.form) p.holds))
                          follows
                      in
                      {
                        p with
                        keeps =
                          p.keeps
                          @ List.filter (fun k -> not (List.mem k p.keeps)) kept;
                        holds = p.holds @ fresh;
                      }
                    else p)
                  !participants)
            else if lower (String.trim g.text) = "can:" then (
              let pname = pname_of c.text in
              let keeps, sort =
                match
                  List.find_opt
                    (fun p -> lower p.pname = lower pname && p.pline = c.line)
                    !participants
                with
                | Some p -> (p.keeps, p.sort)
                | None -> ([], Component)
              in
              (* An operation is defined in the data model (D56); here a
                 component says which it offers, by their sentences. *)
              let sentence (k : Source.node) =
                let t = String.trim k.text in
                let n = String.length t in
                lower
                  (Phrase.normalise
                     (if n > 0 && t.[n - 1] = ':' then String.sub t 0 (n - 1)
                      else t))
              in
              let defined (k : Source.node) : Source.node option =
                match !store with
                (* What a user or an external system can be asked is not an
                   operation of the system's data model: it is said here. *)
                | _ when sort = User || sort = External -> Some k
                | None ->
                    problem k.line
                      "An operation is defined in a data model, and this \
                       system names none. Add `data: NAME` near the top, and \
                       define the operation under `operations:` there.";
                    None
                | Some st -> (
                    if k.children <> [] then (
                      problem k.line
                        (Printf.sprintf
                           "An operation is defined in the data model, under \
                            `operations:`. Beneath `can:` only its sentence is \
                            written: move the lines under `%s` to the data \
                            model %s."
                           (String.trim k.text) st.dname);
                      None)
                    else
                      match
                        List.find_opt
                          (fun d -> sentence d = sentence k)
                          st.operations
                      with
                      | Some d -> Some d
                      | None ->
                          problem k.line
                            (Printf.sprintf
                               "`%s` is not an operation of the data model %s. \
                                %s"
                               (String.trim k.text) st.dname
                               (if st.operations = [] then
                                  "It defines none: add `operations:` there."
                                else
                                  "It defines: "
                                  ^ String.concat "; "
                                      (List.map
                                         (fun (d : Source.node) ->
                                           "`" ^ String.trim d.text ^ "`")
                                         st.operations)
                                  ^ "."));
                          None)
              in
              (* Where each is listed here: what is wrong between two of a
                 component's sentences is said of this line, not of the
                 definition. *)
              let listed = ref [] in
              let ops =
                List.filter_map
                  (fun (k : Source.node) ->
                    if List.mem_assoc (sentence k) !listed then (
                      problem k.line
                        (Printf.sprintf "%s is said twice of %s."
                           (quoted (String.trim k.text))
                           (quoted pname));
                      None)
                    else (
                      listed := (sentence k, k.line) :: !listed;
                      Option.bind (defined k) (operation ~who:pname ~keeps)))
                  g.children
              in
              let listed_at (o : operation) =
                match
                  List.assoc_opt (lower (Phrase.normalise o.oname)) !listed
                with
                | Some l -> l
                | None -> o.oline
              in
              List.iteri
                (fun i o ->
                  List.iteri
                    (fun j x ->
                      (* One sentence with a mark in each slot: if the other
                         sentence fits it, every step that is the one can be
                         read as the other (D49). *)
                      let marked words =
                        let b = Buffer.create 64 in
                        List.iteri
                          (fun k w ->
                            if k > 0 then Buffer.add_string b "\001";
                            Buffer.add_string b w)
                          words;
                        Buffer.contents b
                      in
                      let clash =
                        List.exists
                          (fun a ->
                            List.exists
                              (fun b ->
                                all_cuts a (marked b) <> []
                                || all_cuts b (marked a) <> [])
                              (forms o))
                          (forms x)
                      in
                      if j < i && clash then (
                        overlapping := (x.oname, o.oname) :: !overlapping;
                        problem (listed_at o)
                          (Printf.sprintf
                             "`%s` and `%s` are two things %s can do, and a \
                              step that is one can be read as the other: a \
                              slot of the shorter takes the rest of the \
                              longer. Reword one so that its own words differ; \
                              or make them one sentence, with the words only \
                              one has in square brackets."
                             x.oname o.oname (quoted pname))))
                    ops)
                ops;
              let made = ref [] in
              List.iter
                (fun o ->
                  List.iter
                    (fun (line, text) ->
                      let kind_of r =
                        match record_named r with
                        | Some (_, _, Some k) -> k
                        | _ -> r
                      in
                      match filled o (fun _ r -> article (kind_of r)) text with
                      | Error m -> problem line m
                      | Ok t ->
                          made :=
                            !made
                            @ facts line
                                ~undeclared:(fun written _ _ ->
                                  Printf.sprintf
                                    "Under `makes true:` a fact is written \
                                     with the operation's slots in braces, not \
                                     %s."
                                    (quoted written))
                                (any_of_a_kind ()) t)
                    o.makes)
                ops;
              if ops = [] then
                still g.line
                  (Printf.sprintf "`can:` under %s lists nothing yet."
                     (quoted pname));
              participants :=
                List.map
                  (fun p ->
                    if lower p.pname = lower pname && p.pline = c.line then
                      (* What it can make true, it holds. *)
                      let fresh =
                        List.filter
                          (fun f ->
                            not (List.exists (fun h -> h.form = f.form) p.holds))
                          !made
                      in
                      { p with can = p.can @ ops; holds = p.holds @ fresh }
                    else p)
                  !participants)
            else
              err g.line
                "Under a participant belong `implements:` with the \
                 repositories of the data model it implements, `keeps:` with \
                 the records it stores, `can:` with what it can be asked to \
                 do, `holds:` with the facts it keeps, and `is:` with the \
                 roles it belongs to.")
          c.children)
      n.children
  in
  let names () = List.map (fun p -> p.pname) !participants in
  let who line what n =
    match (find n, undecided n) with
    | Some p, _ -> Some p.pname
    | None, Some note ->
        still line (Printf.sprintf "To be decided: %s%s" what (noted note));
        Some (open_place note)
    | None, None ->
        problem line
          (Printf.sprintf
             "%s is not a participant of this system (it is given as %s).%s \
              Name it under `users:`, `components:` or `external systems:`, or \
              write `unknown` if it is not decided."
             (quoted n) what
             (closest n (names ())));
        None
  in
  (* A thing reached through a field that points: `the hold's member` (D57,
     b). What stands before `'s` is a thing of the activity, or reached so;
     what follows is a field of its record that is one other record. *)
  let rec reached (fill : string) : (Domain.thing, string) result option =
    let cut =
      let n = String.length fill in
      let rec go i =
        if i < 0 then None
        else if i + 3 <= n && String.sub fill i 3 = "'s " then Some i
        else go (i - 1)
      in
      go (n - 3)
    in
    match (cut, !store) with
    | None, _ | _, None -> None
    | Some i, Some st -> (
        let base = String.trim (String.sub fill 0 i) in
        let field =
          String.trim (String.sub fill (i + 3) (String.length fill - i - 3))
        in
        let base_thing =
          match
            List.find_opt
              (fun (x : Domain.thing) -> lower x.name = lower base)
              !things_now
          with
          | Some x -> Some (Ok x)
          | None -> reached base
        in
        match base_thing with
        | None ->
            Some
              (Error
                 (Printf.sprintf
                    "%s is not a thing of this activity here, so %s cannot be \
                     reached from it."
                    (quoted base) (quoted fill)))
        | Some (Error m) -> Some (Error m)
        | Some (Ok x) -> (
            let record =
              match
                List.find_opt
                  (fun (one, _, _) -> lower one = lower x.kind)
                  st.records
              with
              | Some r -> Some r
              | None ->
                  List.find_opt
                    (fun (_, _, k) -> Option.map lower k = Some (lower x.kind))
                    st.records
            in
            match record with
            | None ->
                Some
                  (Error
                     (Printf.sprintf
                        "%s is not a record of %s, so it has no fields to \
                         reach through."
                        (quoted base) st.dname))
            | Some (one, _, _) -> (
                let fields =
                  Option.value (List.assoc_opt one st.points) ~default:[]
                in
                match
                  List.find_opt (fun (f, _, _) -> lower f = lower field) fields
                with
                | Some (_, _, true) ->
                    Some
                      (Error
                         (Printf.sprintf
                            "%s of %s may be missing, so %s cannot be relied \
                             on to be there."
                            (quoted field) (article one) (quoted fill)))
                | Some (_, target, false) ->
                    let kind =
                      match
                        List.find_opt
                          (fun (o, _, _) -> lower o = lower target)
                          st.records
                      with
                      | Some (o, _, k) -> Option.value k ~default:o
                      | None -> target
                    in
                    (* The record a field points to may always be named: it
                       is known at least by what identifies it. Whether its
                       own fields can be read is a matter of who knows what,
                       worked out once the activity is read (D67). *)
                    Some (Ok Domain.{ kind; name = lower fill })
                | None ->
                    Some
                      (Error
                         (Printf.sprintf
                            "%s has no field %s that is another record.%s"
                            (String.capitalize_ascii (article one))
                            (quoted field)
                            (if fields = [] then ""
                             else
                               " Its fields that are: "
                               ^ String.concat ", "
                                   (List.map (fun (f, _, _) -> f) fields)
                               ^ "."))))))
  in
  (* The name a step gives an answer, and the kind in brackets after it where
     it says who the answer is: `the newcomer (a member)`. *)
  let answer_name (text : string) : string * string option =
    let t = lower (String.trim text) in
    match String.index_opt t '(' with
    | Some i when t <> "" && t.[String.length t - 1] = ')' ->
        ( String.trim (String.sub t 0 i),
          Some
            (bare
               (String.trim (String.sub t (i + 1) (String.length t - i - 2))))
        )
    | _ -> (t, None)
  in
  (* A thing by the name a step gives it: one the activity has, or one
     reached from it. *)
  let thing_named fill : Domain.thing option =
    match
      List.find_opt
        (fun (x : Domain.thing) -> lower x.name = lower fill)
        !things_now
    with
    | Some x -> Some x
    | None -> ( match reached fill with Some (Ok x) -> Some x | _ -> None)
  in
  (* What a step names of an answer that is given with one ending only: a
     thing inside that `when` block and nowhere else (D57, a). *)
  let scoped_of : (int, string * Domain.thing) Hashtbl.t = Hashtbl.create 8 in
  (* A plain value a step names of an answer: its name and type (D57, d). *)
  let values_now : (string * string) list ref = ref [] in
  let forwards = ref [] in
  let uses = ref [] in
  let rec step (c : Source.node) : step option =
    (* A step to a component that names its own data model is read in that
       model: its operation, and the records its slots take (D62). *)
    let head, _ = colon c.text in
    let theirs =
      List.find_map
        (fun (line, st) ->
          match List.find_opt (fun p -> p.pline = line) !participants with
          | Some p
            when String.ends_with
                   ~suffix:(" " ^ lower p.pname)
                   (lower (String.trim head)) ->
              Some st
          | _ -> None)
        !own_models
    in
    let base =
      match !base_store with
      | Some b -> b
      | None ->
          base_store := Some !store;
          !store
    in
    let before = !store in
    (store := match theirs with Some st -> Some st | None -> base);
    Fun.protect ~finally:(fun () -> store := before) (fun () -> step_here c)
  and step_here (c : Source.node) : step option =
    let head, content = colon c.text in
    let content = Option.value content ~default:"" in
    let cuts =
      List.concat_map
        (fun (w, v) -> List.map (fun i -> (i, w, v)) (places w head))
        (List.map (fun (v, w, _, _) -> (w, v)) verbs)
    in
    let cut (i, w, v) =
      ( String.trim (String.sub head 0 i),
        v,
        after ""
          (String.sub head
             (i + String.length w + 2)
             (String.length head - i - String.length w - 2)) )
    in
    (* A thing of the activity that is one of a sort of participant takes
       part as itself (D59). *)
    let as_entity n : (participant, string) result option =
      let sort_named =
        (* The bare name of a sort, or one with nothing said of each. *)
        match find n with
        | Some p -> p.each = None || not (starts "the " (lower n))
        | None -> false
      in
      if sort_named || undecided n <> None then None
      else
        let of_thing (x : Domain.thing) =
          let fits (p : participant) =
            match (p.each, !store) with
            | Some r, Some st -> (
                lower r = lower x.kind
                ||
                match
                  List.find_opt (fun (o, _, _) -> lower o = lower r) st.records
                with
                | Some (_, _, Some k) -> lower k = lower x.kind
                | _ -> false)
            | _ -> false
          in
          match List.filter fits !participants with
          | [ p ] -> Ok p
          | p :: q :: _ ->
              (* Two readings: neither is taken (D49). *)
              Error
                (Printf.sprintf
                   "%s is %s, and two participants are each %s: %s and %s. \
                    Which of them it takes part as is not chosen. Let one \
                    participant be each %s."
                   (quoted n) (article x.kind) (article x.kind) (quoted p.pname)
                   (quoted q.pname) (article x.kind))
          | [] ->
              Error
                (Printf.sprintf
                   "%s is %s, and no participant of this system is each %s. \
                    Say so on a participant's line, as `NAME (each %s): ...`; \
                    or, where it is none of the users, components or external \
                    systems, name the record under `entities:`."
                   (quoted n) (article x.kind) (article x.kind) (article x.kind))
        in
        match
          List.find_opt
            (fun (x : Domain.thing) -> lower x.name = lower n)
            !things_now
        with
        | Some x -> Some (of_thing x)
        | None when find n <> None -> None
        | None -> (
            match reached (lower n) with
            | Some (Ok x) -> Some (of_thing x)
            | Some (Error m) -> Some (Error m)
            | None -> None)
    in
    let known (a, _, b) =
      (find a <> None || undecided a <> None || as_entity a <> None)
      && (find b <> None || undecided b <> None || as_entity b <> None)
    in
    match List.map cut cuts with
    | [] ->
        let other =
          List.find_map
            (fun (w, use) ->
              match places w head with [] -> None | _ -> Some (w, use))
            other_verbs
        in
        err c.line
          (match other with
          | Some (w, use) ->
              Printf.sprintf
                "A step is not written with %s. Here, probably `%s`: `WHO %s \
                 WHOM: WHAT`. A step is %s."
                (quoted w) use use step_forms
          | None ->
              Printf.sprintf
                "I can't read %s as a step. A step is %s. Steps may sit under \
                 `WHO chooses:` (in named branches), `WHO repeats until \
                 WORDS:` or `in any order:`; the other lines of an activity \
                 are `started by:`, `goal:` and `about:`."
                (quoted c.text) step_forms);
        None
    | all ->
        let a, verb, b =
          match List.filter known all with x :: _ -> x | [] -> List.hd all
        in
        let reported = ref false in
        let party what n =
          match as_entity n with
          | Some (Ok p) -> (Some p.pname, Some (lower n))
          | Some (Error m) ->
              if not !reported then problem c.line m;
              reported := true;
              (None, None)
          | None -> (who c.line what n, None)
        in
        let from, from_as = party "who begins the step" a in
        let towards, towards_as = party "whom the step addresses" b in
        (match (from, towards) with
        | Some f, Some t
          when f = t && from_as = towards_as && not (is_open_place f) ->
            problem c.line
              (Printf.sprintf
                 "%s %s itself. A step is between two participants; what one \
                  does alone is not a step."
                 (quoted (Option.value from_as ~default:f))
                 (verb_word verb))
        | _ -> ());
        let st : step =
          {
            sline = c.line;
            from = Option.value from ~default:a;
            verb;
            towards = Option.value towards ~default:b;
            from_as;
            towards_as;
            content;
            formal = false;
            op = None;
            fills = [];
            given = None;
            carries = [];
            ends = [];
            whens = [];
          }
        in
        (* An answer given with one ending only is named before the `when`
           blocks are read: it is a thing inside that block. *)
        (match
           ( List.find_opt
               (fun (k : Source.node) -> starts "gives:" k.text)
               c.children,
             Option.bind towards find )
         with
        | Some k, Some p when content <> "" -> (
            let name, _ = answer_name (after "gives:" k.text) in
            match List.find_opt (fun o -> cuts_of o content <> []) p.can with
            | Some ({ gives_when = Some way; _ } as o) when starts "the " name
              -> (
                match record_named (bare o.gives) with
                | Some (one, _, kd) ->
                    let x =
                      Domain.{ kind = Option.value kd ~default:one; name }
                    in
                    scoped_ever := !scoped_ever @ [ x ];
                    Hashtbl.replace scoped_of c.line (lower way, x)
                | None -> ())
            | _ -> ())
        | _ -> ());
        let ends, whens = endings c st in
        let op =
          match Option.bind towards find with
          | Some p when p.can <> [] && content <> "" && undecided content = None
            -> (
              (* Of the sentences these words could be, the one whose slots
                 all hold things the activity concerns. *)
              let fits =
                List.concat_map
                  (fun o ->
                    List.map (fun fills -> (o, fills)) (cuts_of o content))
                  p.can
              in
              (* The sentence with the most words of its own comes first,
                 whatever the order they were written in: a slot does not
                 swallow the words of a longer sentence. *)
              let own (o : operation) =
                List.fold_left
                  (fun n w -> n + String.length (String.trim w))
                  0 o.words
              in
              let fits =
                List.stable_sort
                  (fun (a, _) (b, _) -> compare (own b) (own a))
                  fits
              in
              let read_as o =
                match
                  List.filter_map
                    (fun (x, _) ->
                      if x.oname = o.oname then None
                      else Some ("`" ^ x.oname ^ "`"))
                    fits
                  |> List.sort_uniq compare
                with
                | [] -> ""
                | others ->
                    Printf.sprintf
                      " The step was read as `%s`; its words also fit %s."
                      o.oname
                      (String.concat ", " others)
              in
              (* A reading stands if each record slot holds a thing of the
                 activity. With more than one that stands, nothing is chosen
                 in silence (D49): it is a problem. *)
              let stands ((o : operation), fills) =
                List.for_all2
                  (fun slot fill ->
                    fill = ""
                    || List.mem_assoc slot o.plains
                    || thing_named fill <> None)
                  o.slots fills
              in
              let reading ((o : operation), fills) =
                Printf.sprintf "`%s`%s" o.oname
                  (if fills = [] then ""
                   else
                     " with "
                     ^ String.concat ", "
                         (List.map2
                            (fun sl f -> Printf.sprintf "{%s} = %s" sl f)
                            o.slots fills))
              in
              let said_where_declared several =
                let names =
                  List.sort_uniq compare
                    (List.map (fun ((o : operation), _) -> o.oname) several)
                in
                List.length names > 1
                && List.for_all
                     (fun a ->
                       List.for_all
                         (fun b ->
                           a = b
                           || List.mem (a, b) !overlapping
                           || List.mem (b, a) !overlapping)
                         names)
                     names
              in
              (match
                 List.sort_uniq compare
                   (List.map
                      (fun ((o : operation), fills) -> (o.oname, fills))
                      (List.filter stands fits))
               with
              | _ :: _ :: _ as several
                when not (said_where_declared (List.filter stands fits)) ->
                  let several =
                    List.filter_map
                      (fun (n, f) ->
                        List.find_opt
                          (fun ((o : operation), g) -> o.oname = n && g = f)
                          fits)
                      several
                  in
                  problem c.line
                    (Printf.sprintf
                       "%s can be read in %d ways: as %s. Nothing is chosen \
                        between them. Reword a sentence of %s so that only one \
                        fits, or put a value that holds the sentence's own \
                        words in quotes."
                       (quoted content) (List.length several)
                       (String.concat "; or as " (List.map reading several))
                       (quoted p.pname))
              | _ -> ());
              match
                match List.find_opt stands fits with
                | Some f -> Some f
                | None -> ( match fits with f :: _ -> Some f | [] -> None)
              with
              | None ->
                  problem c.line
                    (Printf.sprintf
                       "%s is not something %s can do. It can: %s. Write the \
                        step in one of those sentences, or add this one under \
                        its `can:`."
                       (quoted content) (quoted p.pname)
                       (String.concat "; "
                          (List.map (fun o -> "`" ^ o.oname ^ "`") p.can)));
                  None
              | Some (o, fills) ->
                  List.iter2
                    (fun slot fill ->
                      if fill = "" then ()
                      else if List.mem_assoc slot o.plains then
                        match
                          List.find_opt
                            (fun (x : Domain.thing) -> lower x.name = fill)
                            !things_now
                        with
                        | Some x ->
                            problem c.line
                              (Printf.sprintf
                                 "`%s` takes %s for {%s}, a plain value, where \
                                  this step gives it %s, which is %s. Name the \
                                  value otherwise, or write it in the step."
                                 o.oname (List.assoc slot o.plains) slot
                                 (quoted fill) (article x.kind)
                              ^ read_as o)
                        | None -> (
                            match List.assoc_opt fill !values_now with
                            | Some ty
                              when lower (bare ty)
                                   <> lower (bare (List.assoc slot o.plains)) ->
                                problem c.line
                                  (Printf.sprintf
                                     "`%s` takes %s for {%s}, and %s is %s."
                                     o.oname (List.assoc slot o.plains) slot
                                     (quoted fill) ty)
                            | _ -> ())
                      else
                        let kind =
                          match record_named slot with
                          | Some (one, _, k) -> Option.value k ~default:one
                          | None -> slot
                        in
                        let is_kind =
                          List.exists
                            (fun (k : Domain.kind) ->
                              lower k.singular = lower kind)
                            !kinds
                        in
                        match thing_named fill with
                        | Some x when lower x.kind <> lower kind ->
                            problem c.line
                              (Printf.sprintf
                                 "`%s` takes %s where this step gives it %s, \
                                  which is %s."
                                 o.oname (article slot) (quoted fill)
                                 (article x.kind)
                              ^ read_as o)
                        | Some _ -> ()
                        | None
                          when match reached fill with
                               | Some (Error _) -> true
                               | _ -> false -> (
                            match reached fill with
                            | Some (Error m) -> problem c.line m
                            | _ -> ())
                        | None when List.mem_assoc fill !values_now ->
                            problem c.line
                              (Printf.sprintf
                                 "`%s` takes %s where this step gives it %s, \
                                  which is %s: a plain value an earlier step \
                                  was given."
                                 o.oname (article slot) (quoted fill)
                                 (List.assoc fill !values_now))
                        | None when is_kind ->
                            problem c.line
                              (not_concerned fill kind
                                 (List.map
                                    (fun (x : Domain.thing) -> x.name)
                                    !things_now)
                              ^ read_as o)
                        | None -> ())
                    o.slots fills;
                  (* A step to one record asks it something of itself: the
                     one addressed stands in the slot of its own type. *)
                  (match (towards_as, p.each) with
                  | Some name, Some r ->
                      let own =
                        List.filter
                          (fun (slot, _) -> lower slot = lower r)
                          (List.combine o.slots fills)
                      in
                      if own = [] then
                        problem c.line
                          (Printf.sprintf
                             "`%s` has no slot {%s}, so it is not asked of one \
                              %s. Address the step to a component that offers \
                              it, or ask %s something with {%s} in it."
                             o.oname r r (quoted name) r)
                      else if not (List.exists (fun (_, f) -> f = name) own)
                      then
                        problem c.line
                          (Printf.sprintf
                             "This step is to %s, and asks about %s: what is \
                              asked of one %s is asked about that one. Write \
                              %s in {%s}, or address the step to the other."
                             (quoted name)
                             (quoted (snd (List.hd own)))
                             r (quoted name) r)
                  | _ -> ());
                  (* How the step ends, against how the operation can. *)
                  if o.oends <> [] then (
                    let known e =
                      List.exists (fun x -> lower x = lower e) o.oends
                    in
                    let said =
                      if ends <> [] then ends
                      else List.map (fun (b : branch) -> b.bname) whens
                    in
                    List.iter
                      (fun e ->
                        if not (known e) then
                          problem c.line
                            (Printf.sprintf
                               "`%s` does not end %s. It ends: %s.%s" o.oname
                               (quoted e)
                               (String.concat ", " o.oends)
                               (closest e o.oends)))
                      said;
                    match o.oends with
                    | _ :: others when said = [] && others <> [] ->
                        suggest c.line
                          (Printf.sprintf
                             "`%s` can also end %s, and this step does not say \
                              what happens then. Add `ends:` and a `when` \
                              block for each."
                             o.oname
                             (String.concat " or " (List.map quoted others)))
                    | _ -> ());
                  let writes =
                    List.exists (fun (v, _) -> v <> "reads") o.effects
                  in
                  (match verb with
                  | Gets when writes ->
                      problem c.line
                        (Printf.sprintf
                           "`gets from` only reads, and `%s` %s. Write `asks` \
                            or `tells`, or `updates`."
                           o.oname
                           (String.concat " and "
                              (List.filter_map
                                 (fun (v, r) ->
                                   if v = "reads" then None
                                   else Some (v ^ " " ^ r))
                                 o.effects)))
                  | (Sets | Updates) when o.effects <> [] && not writes ->
                      problem c.line
                        (Printf.sprintf
                           "`%s` changes what is kept, and `%s` only reads. \
                            Write `asks` or `gets from`."
                           (verb_word verb) o.oname)
                  | _ -> ());
                  Some o.oname)
          | _ -> None
        in
        let the_op =
          match (op, Option.bind towards find) with
          | Some name, Some p -> List.find_opt (fun o -> o.oname = name) p.can
          | _ -> None
        in
        let fills =
          match the_op with
          | Some o -> ( match cuts_of o content with f :: _ -> f | [] -> [])
          | None -> []
        in
        (* The answer, named: a thing of the activity from here on. *)
        let given =
          match Hashtbl.find_opt given_of c.line with
          | None -> None
          | Some (line, name) -> (
              let name, who_is = answer_name name in
              (* `the newcomer (a member)`: the answer is who a participant
                 is from here on (D57, c). *)
              (match who_is with
              | None -> ()
              | Some kind -> (
                  (match find name with
                  | Some _ -> ()
                  | None ->
                      problem line
                        (Printf.sprintf
                           "`%s (%s)` says that a participant is the record \
                            given, and %s is not a participant of this system. \
                            For a new thing, write only its name: `gives: %s`."
                           name (an kind) (quoted name) name));
                  match
                    Option.bind the_op (fun o -> record_named (bare o.gives))
                  with
                  | Some (one, _, k)
                    when lower kind <> lower one
                         && Some (lower kind) <> Option.map lower k ->
                      problem line
                        (Printf.sprintf
                           "The operation gives %s, and the step says %s is %s."
                           (an one) (quoted name) (an kind))
                  | _ -> ()));
              match the_op with
              | None ->
                  problem line
                    "`gives:` beneath a step names the answer of an operation, \
                     and this step names none: its receiver says nothing under \
                     `can:`, or these words are not one of its sentences.";
                  None
              | Some o when o.gives = "" ->
                  problem line
                    (Printf.sprintf
                       "`%s` gives nothing back. Say what under the operation: \
                        `gives: TYPE`."
                       o.oname);
                  None
              | Some o -> (
                  let taken () =
                    List.exists
                      (fun (x : Domain.thing) -> lower x.name = name)
                      !things_now
                    || List.mem_assoc name !values_now
                  in
                  let plain =
                    List.mem
                      (lower (bare o.gives))
                      [ "text"; "number"; "date"; "yes or no" ]
                  in
                  match record_named (bare o.gives) with
                  | None when plain ->
                      (* A plain value: used where a value stands. *)
                      if not (starts "the " name) then (
                        problem line
                          "Name the answer as later steps will write it: \
                           `gives: the NAME`.";
                        None)
                      else if taken () then (
                        problem line
                          (Printf.sprintf
                             "%s is already named in this activity. What a \
                              step gives is new from that step on: give it \
                              another name."
                             (quoted name));
                        None)
                      else (
                        values_now := !values_now @ [ (name, o.gives) ];
                        Some name)
                  | None ->
                      let one_if_any =
                        let w = lower (bare o.gives) in
                        let tail = ", if any" in
                        let n = String.length w and k = String.length tail in
                        if n > k && String.sub w (n - k) k = tail then
                          record_named (String.trim (String.sub w 0 (n - k)))
                        else None
                      in
                      problem line
                        (match one_if_any with
                        | Some (one, _, _) ->
                            Printf.sprintf
                              "`%s` gives %s: there may be none, so a step \
                               cannot rely on one. Say under the operation \
                               with which ending it gives one (`gives: %s when \
                               WAY`); the step may then name it, and use it \
                               inside its `when WAY:` block."
                              o.oname o.gives (article one)
                        | None ->
                            Printf.sprintf
                              "`%s` gives %s; a single record or a plain value \
                               can be named and used in later steps so far, \
                               not a list."
                              o.oname o.gives);
                      None
                  | Some (one, _, _) when o.gives_when <> None ->
                      (* Given with one ending: a thing inside that block,
                         where it was put before the block was read. *)
                      let way = Option.get o.gives_when in
                      if not (starts "the " name) then (
                        problem line
                          (Printf.sprintf
                             "Name the answer as later steps will write it: \
                              `gives: the %s`."
                             one);
                        None)
                      else if taken () then (
                        problem line
                          (Printf.sprintf
                             "%s is already a thing of this activity. What a \
                              step gives is new from that step on: take it out \
                              of `concerns:`, or give it another name."
                             (quoted name));
                        None)
                      else (
                        if
                          not
                            (List.exists
                               (fun (b : branch) -> lower b.bname = lower way)
                               whens)
                        then
                          suggest line
                            (Printf.sprintf
                               "`%s` gives %s only when it ends %s, so %s can \
                                be used only inside a `when %s:` block beneath \
                                this step, and there is none."
                               o.oname o.gives (quoted way) (quoted name) way);
                        Some name)
                  | Some (one, _, k) ->
                      if not (starts "the " name) then (
                        problem line
                          (Printf.sprintf
                             "Name the answer as later steps will write it: \
                              `gives: the %s`."
                             one);
                        None)
                      else if
                        List.exists
                          (fun (x : Domain.thing) -> lower x.name = name)
                          !things_now
                      then (
                        problem line
                          (Printf.sprintf
                             "%s is already a thing of this activity. What a \
                              step gives is new from that step on: take it out \
                              of `concerns:`, or give it another name."
                             (quoted name));
                        None)
                      else (
                        things_now :=
                          !things_now
                          @ [
                              Domain.
                                { kind = Option.value k ~default:one; name };
                            ];
                        given_now := !given_now @ [ name ];
                        Some name)))
        in
        (* What the operation makes true, of the things this step names. *)
        let made =
          match (op, Option.bind towards find) with
          | Some name, Some p -> (
              match List.find_opt (fun o -> o.oname = name) p.can with
              | None -> []
              | Some o -> (
                  match cuts_of o content with
                  | [] -> []
                  | fills :: _ ->
                      List.concat_map
                        (fun (_, text) ->
                          match
                            filled o
                              (fun i _ ->
                                if i >= 0 then List.nth fills i
                                else
                                  match given with
                                  | Some g -> g
                                  | None -> raise Not_found)
                              text
                          with
                          | Ok t ->
                              Option.value
                                (as_facts
                                   (!things_now
                                   @ List.filter_map
                                       (fun f ->
                                         match reached f with
                                         | Some (Ok x) -> Some x
                                         | _ -> None)
                                       fills)
                                   t)
                                ~default:[]
                          | Error _ -> [])
                        o.makes))
          | _ -> []
        in
        (* Words only, said so: in quotes nothing is read. *)
        let said_words =
          let t = String.trim content in
          String.length t >= 2 && t.[0] = '"' && t.[String.length t - 1] = '"'
        in
        let as_facts things text =
          if said_words then None else as_facts things text
        in
        (* Neither a fact nor clearly free words: both readings are possible,
           and none is chosen. *)
        (if op = None && (not said_words) && !read_fact <> None && !kinds <> []
         then
           let parts =
             List.filter
               (fun t -> t <> "")
               (List.map String.trim (String.split_on_char ',' content))
           in
           let reads t = as_facts !things_now t <> None in
           let facts, others = List.partition reads parts in
           match
             List.find_map
               (fun t ->
                 Option.map (fun f -> (t, f)) (!near_fact !things_now t))
               others
           with
           | Some (t, form) ->
               problem c.line
                 (Printf.sprintf
                    "`%s` can be read two ways: as free words, or as the fact \
                     `%s` with a word wrong or words added. Neither is chosen. \
                     Write the fact as it is declared; or put the words in \
                     quotes to say they are only words."
                    t form)
           | None ->
               if facts <> [] && others <> [] then
                 problem c.line
                   (Printf.sprintf
                      "`%s` is a fact and `%s` is not, on one line: the line \
                       can be read as facts with one wrong, or as free words. \
                       Neither is chosen. Give them a line each; or put the \
                       whole in quotes to say it is only words."
                      (List.hd facts) (List.hd others)));
        Some
          {
            st with
            ends;
            whens;
            op;
            fills;
            given;
            formal = as_facts !things_now content <> None;
            carries =
              Option.value (as_facts !things_now content) ~default:[]
              @ made
              @ Option.value (Hashtbl.find_opt carried c.line) ~default:[];
          }
  (* The steps beneath a line, and how the block finishes if it says. *)
  and block (c : Source.node) what : item list * finish =
    let last_word (k : Source.node) =
      let t = lower k.text in
      if t = "stops" || t = "and stops" then Some Stops
      else if t = "continues" || t = "and continues" then Some Continues
      else if starts "goes to:" k.text then
        Some (Goes_to (after "goes to:" k.text))
      else None
    in
    let rec split = function
      | [] -> ([], Unsaid)
      | [ k ] when last_word k <> None ->
          let f = Option.get (last_word k) in
          (match f with
          | Goes_to name -> forwards := (k.line, name) :: !forwards
          | _ -> ());
          ([], f)
      | k :: rest when last_word k <> None ->
          err k.line
            (Printf.sprintf
               "%s says how a block finishes, so it is the block's last line."
               (quoted k.text));
          split rest
      | k :: rest ->
          let nodes, f = split rest in
          (k :: nodes, f)
    in
    let nodes, finish = split c.children in
    let items = List.filter_map item nodes in
    if nodes = [] && finish = Unsaid then
      still c.line (Printf.sprintf "%s has no steps yet." what);
    (items, finish)
  (* What is said beneath a step: how it can end, and what happens then. *)
  and endings (c : Source.node) (st : step) : string list * branch list =
    let said = ref None and whens = ref [] in
    once c.children [ "gives:"; "ends:"; "does:" ];
    let about =
      Printf.sprintf "%s %s %s" (quoted st.from) (verb_word st.verb)
        (quoted st.towards)
    in
    List.iter
      (fun (k : Source.node) ->
        let n = String.length k.text in
        if starts "gives:" k.text then
          Hashtbl.replace given_of c.line (k.line, after "gives:" k.text)
        else if starts "carries:" k.text then
          Hashtbl.replace carried c.line
            (Option.value (Hashtbl.find_opt carried c.line) ~default:[]
            @ facts k.line ~undeclared:not_concerned !things_now
                (after "carries:" k.text))
        else if starts "ends:" k.text then (
          (match k.children with
          | g :: _ -> err g.line "Nothing belongs under `ends:`."
          | [] -> ());
          said :=
            Some
              (List.filter
                 (fun x -> x <> "")
                 (List.map String.trim
                    (String.split_on_char ',' (after "ends:" k.text)))))
        else if starts "when " k.text && k.text.[n - 1] = ':' then (
          let bname = String.trim (String.sub k.text 5 (n - 6)) in
          if List.exists (fun b -> lower b.bname = lower bname) !whens then
            problem k.line
              (Printf.sprintf "There are two `when %s:` under one step." bname);
          let scoped =
            match Hashtbl.find_opt scoped_of c.line with
            | Some (way, x) when way = lower bname -> Some x
            | _ -> None
          in
          Option.iter (fun x -> things_now := !things_now @ [ x ]) scoped;
          let body, finish =
            block k (Printf.sprintf "The block `when %s:` under %s" bname about)
          in
          Option.iter
            (fun (x : Domain.thing) ->
              things_now :=
                List.filter
                  (fun (y : Domain.thing) -> y.name <> x.name)
                  !things_now)
            scoped;
          whens := !whens @ [ { bname; bline = k.line; body; finish } ])
        else
          err k.line
            "Under a step belong `gives: the NAME` naming what an operation \
             answers with, `carries:` with what it carries as facts, `ends: \
             WAY, WAY` naming the ways it can end, and `when WAY:` with what \
             happens then.")
      c.children;
    let listed = Option.value !said ~default:[] in
    if !said <> None then
      List.iter
        (fun b ->
          if not (List.exists (fun e -> lower e = lower b.bname) listed) then
            problem b.bline
              (Printf.sprintf
                 "`when %s:` names an ending that `ends:` does not list (%s).%s"
                 b.bname
                 (String.concat ", " listed)
                 (closest b.bname listed)))
        !whens;
    (* Only where every ending has its block, and there is more than one, is
       going on the plain reading (D27). *)
    let must_say = !said <> None || List.length !whens < 2 in
    let whens =
      List.map
        (fun b ->
          if b.finish <> Unsaid then b
          else if must_say then (
            still b.bline
              (Printf.sprintf
                 "When %s ends %s, nothing says whether the activity goes on. \
                  End the block with `stops`, `continues` or `goes to: \
                  ACTIVITY`."
                 about (quoted b.bname));
            b)
          else { b with finish = Continues })
        !whens
    in
    (match listed with
    | _ :: others ->
        List.iter
          (fun e ->
            if not (List.exists (fun b -> lower b.bname = lower e) whens) then
              still c.line
                (Printf.sprintf
                   "%s can end %s, and nothing says what happens then (`when \
                    %s:`)."
                   about (quoted e) e))
          others
    | [] -> ());
    (listed, whens)
  (* A step, or a block of them. *)
  and item (c : Source.node) : item option =
    let t = c.text in
    let n = String.length t in
    let body_of (c : Source.node) what =
      let items, finish = block c what in
      if finish <> Unsaid then
        err c.line
          "`stops`, `continues` and `goes to:` end a `when` block or a way of \
           a choice, not this kind of block.";
      items
    in
    let headed = n > 0 && t.[n - 1] = ':' in
    let head = if headed then String.trim (String.sub t 0 (n - 1)) else t in
    let plain = not (String.contains head ':') in
    let ends_with w =
      let l = lower head and k = String.length w in
      String.length l > k && String.sub l (String.length l - k) k = w
    in
    if starts "does:" t then (
      (match c.children with
      | g :: _ -> err g.line "Nothing belongs under `does:`."
      | [] -> ());
      let target = after "does:" t in
      uses := (c.line, target) :: !uses;
      Some (Does (c.line, target)))
    else if plain && lower head = "in any order" then
      Some (Any_order (c.line, body_of c "The block `in any order:`"))
    else if plain && ends_with " chooses" then (
      let name = String.trim (String.sub head 0 (String.length head - 8)) in
      let by =
        Option.value ~default:name (who c.line "who makes the choice" name)
      in
      let branches =
        List.filter_map
          (fun (b : Source.node) ->
            let m = String.length b.text in
            if b.text.[m - 1] <> ':' then (
              err b.line
                (Printf.sprintf
                   "Under `%s chooses:` each way is a name ending in a colon, \
                    with its steps beneath: `pay now:`."
                   name);
              None)
            else
              let bname = String.trim (String.sub b.text 0 (m - 1)) in
              let body, finish =
                block b
                  (Printf.sprintf "The way %s of the choice by %s"
                     (quoted bname) (quoted by))
              in
              Some
                {
                  bname;
                  bline = b.line;
                  body;
                  finish = (if finish = Unsaid then Continues else finish);
                })
          c.children
      in
      if List.length branches < 2 && !errors = [] then
        still c.line
          (Printf.sprintf
             "The choice by %s has %s. A choice is between at least two ways."
             (quoted by)
             (count (List.length branches) "way" "ways"));
      Some (Choice (c.line, by, branches)))
    else
      match places "repeats until" (" " ^ head) with
      | i :: _ when plain && headed ->
          let name = String.trim (String.sub head 0 i) in
          let until =
            after "" (String.sub head (i + 14) (String.length head - i - 14))
          in
          let by =
            Option.value ~default:name
              (who c.line "who decides when the repeat is over" name)
          in
          Some
            (Repeat
               ( c.line,
                 by,
                 until,
                 body_of c (Printf.sprintf "The repeat by %s" (quoted by)) ))
      | _ -> Option.map (fun s -> Step s) (step c)
  in
  let activities = ref [] in
  let activity (n : Source.node) aname =
    if List.exists (fun (_, a, _, _, _, _) -> lower a = lower aname) !pending
    then
      problem n.line
        (Printf.sprintf "There are two activities named %s." (quoted aname));
    let note = ref "" and starter = ref None and goal = ref "" in
    let body = ref [] in
    (* What the activity concerns is read first: the other lines name it. *)
    things_now := [];
    values_now := [];
    given_now := [];
    scoped_ever := [];
    with_now := [];
    bound_now := [];
    List.iter
      (fun (c : Source.node) ->
        if starts "concerns:" c.text then
          List.iter
            (fun t ->
              let t = String.trim t in
              (* `the borrower (a member)`: a participant who is also a thing
                 of the domain; the kind may be left out where the two share
                 a name. *)
              (* `a copy (with the borrower)`: who has it at the start,
                 where that is not whoever starts the activity (D68). *)
              let t, holders =
                match (String.rindex_opt t '(', String.length t) with
                | Some i, n
                  when n > 0
                       && t.[n - 1] = ')'
                       && starts "with "
                            (String.trim (String.sub t (i + 1) (n - i - 2))) ->
                    let inner =
                      after "with "
                        (String.trim (String.sub t (i + 1) (n - i - 2)))
                    in
                    let rec cut acc s =
                      match places "and" s with
                      | i :: _ ->
                          cut
                            (String.trim (String.sub s 0 i) :: acc)
                            (String.sub s (i + 5) (String.length s - i - 5))
                      | [] -> List.rev (String.trim s :: acc)
                    in
                    ( String.trim (String.sub t 0 i),
                      List.filter_map
                        (fun w ->
                          match find w with
                          | Some p -> Some p.pname
                          | None ->
                              problem c.line
                                (Printf.sprintf
                                   "%s is not a participant of this system. In \
                                    `concerns:`, `(with WHO)` says who has the \
                                    thing when the activity starts.%s"
                                   (quoted w)
                                   (closest w
                                      (List.map
                                         (fun p -> p.pname)
                                         !participants)));
                              None)
                        (cut [] inner) )
                | _ -> (t, [])
              in
              let t, as_kind =
                match (String.index_opt t '(', String.length t) with
                | Some i, n when n > 0 && t.[n - 1] = ')' ->
                    let inner =
                      String.trim (String.sub t (i + 1) (n - i - 2))
                    in
                    ( String.trim (String.sub t 0 i),
                      Some
                        (if starts "a " inner then after "a " inner
                         else if starts "an " inner then after "an " inner
                         else inner) )
                | _ -> (t, None)
              in
              let role =
                if starts "the " t then find (after "the " t) else None
              in
              (if holders <> [] then
                 let bare_t =
                   match String.index_opt t '(' with
                   | Some i -> String.trim (String.sub t 0 i)
                   | None -> t
                 in
                 let name =
                   if starts "a " bare_t then "the " ^ after "a " bare_t
                   else if starts "an " bare_t then "the " ^ after "an " bare_t
                   else bare_t
                 in
                 with_now := !with_now @ [ (lower name, holders) ]);
              (match role with
              | Some p -> (
                  let kind =
                    List.find_opt
                      (fun (k : Domain.kind) ->
                        lower k.singular
                        = lower (Option.value as_kind ~default:p.pname))
                      !kinds
                  in
                  match kind with
                  | Some k ->
                      let name = "the " ^ p.pname in
                      things_now :=
                        !things_now @ [ Domain.{ kind = k.singular; name } ];
                      bound_now := !bound_now @ [ (name, p.pname) ]
                  | None ->
                      if !kinds <> [] then
                        problem c.line
                          (Printf.sprintf
                             "%s is a %s of the system, and `concerns:` needs \
                              to know what kind of thing of the domain it is \
                              (%s). Say it in brackets: `the %s (a KIND)`."
                             (quoted p.pname) (sort_word p.sort)
                             (String.concat ", "
                                (List.map
                                   (fun (k : Domain.kind) -> k.singular)
                                   !kinds))
                             p.pname))
              | None -> ());
              let t = if role <> None then "" else t in
              let rest =
                if starts "a " t then Some (after "a " t)
                else if starts "an " t then Some (after "an " t)
                else None
              in
              let kind_of rest =
                List.find_opt
                  (fun (k : Domain.kind) ->
                    let r = lower rest and s = lower k.singular in
                    r = s
                    || String.length r > String.length s
                       && String.sub r
                            (String.length r - String.length s - 1)
                            (String.length s + 1)
                          = " " ^ s)
                  !kinds
              in
              if t = "" then ()
              else if !read_fact = None then
                err c.line
                  "`concerns:` names things of the domain's kinds, and the \
                   system names no domain. Add `domain: NAME` near the top."
              else if !kinds = [] && !errors <> [] then ()
              else
                match Option.map (fun r -> (r, kind_of r)) rest with
                | Some (rest, Some k) ->
                    let name = "the " ^ rest in
                    if
                      List.exists
                        (fun (x : Domain.thing) -> x.name = name)
                        !things_now
                    then
                      problem c.line
                        (Printf.sprintf
                           "%s is named twice. Tell two of a kind apart by a \
                            word: `an old %s, a new %s`."
                           (quoted t) k.singular k.singular)
                    else
                      things_now :=
                        !things_now @ [ Domain.{ kind = k.singular; name } ]
                | _ ->
                    problem c.line
                      (Printf.sprintf
                         "%s is not `a` or `an` and then a kind of the domain \
                          (%s), with a word before the kind if two are meant: \
                          `an old stay`."
                         (quoted t)
                         (String.concat ", "
                            (List.map
                               (fun (k : Domain.kind) -> k.singular)
                               !kinds))))
            (String.split_on_char ',' (after "concerns:" c.text)))
      n.children;
    let needs = ref [] and achieves = ref [] and late = ref [] in
    (* What is needed or achieved, cut at commas outside brackets and quotes.
       A part that is one fact is read as a fact; a part with `or`, `not` in
       front or anything of the plain form is a condition, in which facts may
       stand (D53, 4). *)
    let parts text =
      let out = ref [] and from = ref 0 in
      let depth = ref 0 and q = ref false in
      String.iteri
        (fun i ch ->
          match ch with
          | '"' -> q := not !q
          | ('(' | '{') when not !q -> incr depth
          | (')' | '}') when not !q -> decr depth
          | ',' when (not !q) && !depth = 0 ->
              out := String.sub text !from (i - !from) :: !out;
              from := i + 1
          | _ -> ())
        text;
      List.rev (String.sub text !from (String.length text - !from) :: !out)
    in
    let is_condition t =
      let t' = " " ^ lower (String.trim t) ^ " " in
      let rec has i =
        i + 4 <= String.length t' && (String.sub t' i 4 = " or " || has (i + 1))
      in
      List.exists (String.contains t) [ '='; '<'; '>'; '(' ]
      || has 0
      || starts "not " (lower (String.trim t))
    in
    let keep key line t =
      Hashtbl.replace plain_of (n.line, key)
        (Option.value (Hashtbl.find_opt plain_of (n.line, key)) ~default:[]
        @ [ (line, String.trim t) ])
    in
    once n.children [ "started by:"; "about:" ];
    List.iter
      (fun (c : Source.node) ->
        if starts "concerns:" c.text then ()
        else if starts "needs:" c.text then
          List.iter
            (fun t ->
              if is_condition t then keep "needs" c.line t
              else
                needs :=
                  !needs @ facts c.line ~undeclared:not_concerned !things_now t)
            (parts (after "needs:" c.text))
        else if starts "achieves:" c.text then
          (* What a step gives may be spoken of: read once the steps are. *)
          late := !late @ [ (c.line, after "achieves:" c.text) ]
        else if starts "started by:" c.text then
          starter := Some (c.line, after "started by:" c.text)
        else if starts "goal:" c.text then
          if !goal <> "" then
            err c.line
              "An activity has one goal for now. Put both in one sentence, or \
               make two activities."
          else goal := after "goal:" c.text
        else if starts "about:" c.text then note := after "about:" c.text
        else match item c with Some s -> body := !body @ [ s ] | None -> ())
      n.children;
    List.iter
      (fun (line, text) ->
        List.iter
          (fun t ->
            if is_condition t then keep "achieves" line t
            else
              achieves :=
                !achieves @ facts line ~undeclared:not_concerned !things_now t)
          (parts text))
      !late;
    (* A fact with its denial on one list: neither is taken over the other. *)
    List.iter
      (fun (key, (fs : fact list)) ->
        List.iter
          (fun (f : fact) ->
            match !opposite !things_now f.said with
            | Some no
              when f.form <> ""
                   && (not (String.ends_with ~suffix:" (denied)" f.form))
                   && List.exists (fun (g : fact) -> g.said = no) fs ->
                problem n.line
                  (Printf.sprintf
                     "%s has both `%s` and `%s` under `%s`. Both cannot hold: \
                      neither is taken over the other. Remove one."
                     (quoted aname) f.said no key)
            | _ -> ())
          fs)
      [ ("needs:", !needs); ("achieves:", !achieves) ];
    Hashtbl.replace said_of n.line
      ( List.filter
          (fun (x : Domain.thing) -> not (List.mem x.name !given_now))
          !things_now,
        !needs,
        !achieves );
    Hashtbl.replace bound_of n.line !bound_now;
    Hashtbl.replace things_of n.line
      (!things_now @ !scoped_ever, List.map fst !values_now, !with_now);
    pending := !pending @ [ (n, aname, !note, !starter, !goal, !body) ]
  in
  (* Participants may be named after the activities that use them, so the
     activities are read once every top line has been seen. *)
  let later = ref [] and scenarios = ref [] in
  List.iter
    (fun (n : Source.node) ->
      let t = n.text in
      let childless () =
        match n.children with
        | g :: _ -> err g.line "Nothing belongs under this line."
        | [] -> ()
      in
      if starts "system " t then (
        childless ();
        if !name <> None then err n.line "A file holds one system."
        else name := Some (after "system " t))
      else if starts "domain:" t then childless ()
      else if starts "data:" t then childless ()
      else if starts "scenario " t then scenarios := !scenarios @ [ n ]
      else if lower t = "facts:" then ()
      else if lower t = "to be decided:" then ()
      else if starts "about:" t then (
        childless ();
        summary := after "about:" t)
      else if starts "users:" t then listed User n (after "users:" t)
      else if starts "components:" t then
        listed Component n (after "components:" t)
      else if starts "external systems:" t then
        listed External n (after "external systems:" t)
      else if starts "roles:" t then listed Role n (after "roles:" t)
      else if starts "entities:" t then listed Entity n (after "entities:" t)
      else if starts "activity " t then later := !later @ [ n ]
      else if
        List.exists
          (fun p -> starts p t)
          [
            "parts:"; "outside:"; "people:"; "external:"; "externals:"; "roles:";
          ]
      then
        err n.line
          "Participants are listed under `users:`, `components:` or `external \
           systems:`."
      else
        err n.line
          (Printf.sprintf
             "I can't read %s here. The top lines of a system are `system \
              NAME`, `about:`, `domain:`, `data:`, `users:`, `components:`, \
              `external systems:` and `activity NAME`."
             (quoted t)))
    nodes;
  List.iter
    (fun (n : Source.node) -> activity n (after "activity " n.text))
    !later;
  List.iter
    (fun ((n : Source.node), aname, note, starter, goal, steps) ->
      let starter =
        match starter with
        | None -> None
        | Some (line, s) ->
            who line (Printf.sprintf "who starts %s" (quoted aname)) s
      in
      let concerns, needs, achieves =
        Option.value (Hashtbl.find_opt said_of n.line) ~default:([], [], [])
      in
      activities :=
        !activities
        @ [
            {
              aname;
              aline = n.line;
              note;
              starter;
              goal;
              body = steps;
              steps = flat steps;
              concerns;
              bound =
                Option.value (Hashtbl.find_opt bound_of n.line) ~default:[];
              held =
                (match Hashtbl.find_opt things_of n.line with
                | Some (_, _, withs) -> withs
                | None -> []);
              needs;
              needs_plain =
                Option.value
                  (Hashtbl.find_opt plain_of (n.line, "needs"))
                  ~default:[];
              achieves;
              achieves_plain =
                Option.value
                  (Hashtbl.find_opt plain_of (n.line, "achieves"))
                  ~default:[];
            };
          ])
    !pending;
  List.iter
    (fun (line, target) ->
      match undecided target with
      | Some note ->
          still line
            (Printf.sprintf "To be decided: which activity this goes to%s"
               (noted note))
      | None ->
          let all = List.map (fun a -> a.aname) !activities in
          if not (List.exists (fun n -> lower n = lower target) all) then
            problem line
              (Printf.sprintf
                 "`goes to: %s` names no activity of this system.%s" target
                 (closest target all)))
    (List.rev !forwards);
  List.iter
    (fun (line, target) ->
      match undecided target with
      | Some note ->
          still line
            (Printf.sprintf "To be decided: which activity is used here%s"
               (noted note))
      | None ->
          let all = List.map (fun a -> a.aname) !activities in
          if not (List.exists (fun n -> lower n = lower target) all) then
            problem line
              (Printf.sprintf "`does: %s` names no activity of this system.%s"
                 target (closest target all))
          else if
            List.exists
              (fun a ->
                lower a.aname = lower target
                && List.exists
                     (function Does (l, _) -> l = line | _ -> false)
                     a.body)
              !activities
          then
            problem line
              (Printf.sprintf
                 "%s uses itself. Write the steps to repeat under `WHO repeats \
                  until WORDS:`."
                 (quoted target)))
    (List.rev !uses);
  List.iter
    (fun (q, line) ->
      let note = List.assoc q !questions in
      let places =
        List.sort_uniq compare
          (List.filter_map
             (fun (w, l) -> if w = q then Some l else None)
             !waits)
      in
      opens :=
        ( line,
          at line
            (Printf.sprintf "To be decided: %s%s %s" q (noted note)
               (match places with
               | [] -> "Nothing waits on it yet."
               | [ l ] -> Printf.sprintf "One place waits on it: line %d." l
               | ls ->
                   Printf.sprintf "%d places wait on it: lines %s."
                     (List.length ls)
                     (String.concat ", " (List.map string_of_int ls)))) )
        :: !opens)
    !asked;
  if !name = None && !errors = [] then
    err 1 "A system begins with its name: `system NAME`.";
  if !errors <> [] then Error (List.sort_uniq compare !errors)
  else
    let system =
      {
        name = Option.get !name;
        domain = !domain_name;
        data = !data_name;
        scenarios = !scenarios;
        own = !own;
        summary = !summary;
        participants =
          List.map
            (fun p ->
              {
                p with
                implements =
                  List.filter_map
                    (fun (l, r) -> if l = p.pline then Some r else None)
                    !implemented;
                model =
                  Option.map
                    (fun (st : store) -> st.dname)
                    (List.assoc_opt p.pline !own_models);
              })
            !participants;
        activities = !activities;
        plurals =
          List.concat_map
            (fun (st : store) ->
              List.map (fun (one, many, _) -> (one, many)) st.records)
            (Option.to_list !store @ List.map snd !own_models);
        pointers =
          List.concat_map
            (fun (st : store) ->
              List.map
                (fun (one, fields) ->
                  ( one,
                    List.filter_map
                      (fun (f, target, _) ->
                        if List.mem target st.loose then None
                        else Some (f, target))
                      fields ))
                st.points)
            (Option.to_list !store @ List.map snd !own_models);
      }
    in
    (* What a fuller model would say. *)
    (match gap system.summary with
    | Some "" when system.summary = "" ->
        still 1 "The system has no `about:`: a line on what it is for."
    | Some note ->
        still 1
          (Printf.sprintf "To be decided: what the system is for%s" (noted note))
    | None -> ());
    let none sort heading =
      if not (List.exists (fun p -> p.sort = sort) system.participants) then
        still 1
          (Printf.sprintf "No %s is named yet (`%s`)." (sort_word sort) heading)
    in
    none User "users:";
    (* A system of entities alone has what does its work (D61). *)
    if not (List.exists (fun p -> p.sort = Entity) system.participants) then
      none Component "components:";
    List.iter
      (fun (line, pname, r) ->
        match
          List.find_opt (fun p -> lower p.pname = lower r) system.participants
        with
        | Some p when p.sort = Role -> ()
        | Some p ->
            problem line
              (Printf.sprintf
                 "%s is %s of this system, not a role. `is:` names what is \
                  declared under `roles:`."
                 (quoted r)
                 (article (sort_word p.sort)))
        | None ->
            problem line
              (Printf.sprintf
                 "%s is said to be %s, and no role has that name. Declare it \
                  under `roles:`, as `%s: ...`.%s"
                 (quoted pname) (article r) r
                 (closest r
                    (List.filter_map
                       (fun p -> if p.sort = Role then Some p.pname else None)
                       system.participants))))
      !belongs;
    if system.activities = [] then
      still 1 "No activity is described yet (`activity NAME`).";
    (match !store with
    | Some st -> (
        if
          (* Where some participant stores records, a record no one stores is
           still open. *)
          List.exists (fun p -> p.keeps <> []) system.participants
        then
          match
            List.filter_map
              (fun (one, many, _) ->
                if
                  (not (List.mem one st.loose))
                  && not
                       (List.exists
                          (fun p -> List.mem one p.keeps)
                          system.participants)
                then Some many
                else None)
              st.records
          with
          | [] -> ()
          | unkept ->
              still 0
                (Printf.sprintf
                   "No component stores the %s of %s yet (`keeps: %s` beneath \
                    a component)."
                   (String.concat ", " unkept)
                   st.dname
                   (String.concat ", " unkept)))
    | None -> ());
    List.iter
      (fun p ->
        (match gap p.about with
        | Some "" when p.about = "" ->
            still p.pline
              (Printf.sprintf
                 "The %s %s has no description. Write it after the name: `%s: \
                  ...`."
                 (sort_word p.sort) (quoted p.pname) p.pname)
        | Some note ->
            still p.pline
              (Printf.sprintf "To be decided: what the %s %s is%s"
                 (sort_word p.sort) (quoted p.pname) (noted note))
        | None -> ());
        (* One that belongs to a role takes part where the role does. *)
        let names = p.pname :: p.is in
        let named n = List.exists (fun x -> lower x = lower n) names in
        if p.sort = Role then
          if
            not
              (List.exists
                 (fun q -> List.exists (fun r -> lower r = lower p.pname) q.is)
                 system.participants)
          then
            still p.pline
              (Printf.sprintf
                 "No participant is %s yet (`is: %s` beneath a user, a \
                  component or an external system)."
                 (article p.pname) p.pname);
        if
          system.activities <> []
          && not
               (List.exists
                  (fun a ->
                    (match a.starter with Some x -> named x | None -> false)
                    || List.exists
                         (fun s -> named s.from || named s.towards)
                         a.steps)
                  system.activities)
        then
          still p.pline
            (Printf.sprintf "The %s %s takes part in no activity."
               (sort_word p.sort) (quoted p.pname)))
      system.participants;
    List.iter
      (fun a ->
        let open_ m =
          still a.aline (Printf.sprintf "The activity %s %s" (quoted a.aname) m)
        in
        if a.starter = None then
          open_ "does not say who starts it (`started by: WHO`).";
        (match gap a.goal with
        | Some "" when a.goal = "" ->
            open_
              "has no goal: what its starter wants to be true at the end \
               (`goal: ...`)."
        | Some note ->
            still a.aline
              (Printf.sprintf "To be decided: the goal of %s%s" (quoted a.aname)
                 (noted note))
        | None -> ());
        if a.steps = [] && a.body = [] then open_ "has no steps yet.";
        (match a.steps with
        | [ (st : step) ]
          when not
                 (List.exists
                    (fun (_, used) -> lower used = lower a.aname)
                    !uses) ->
            suggest st.sline
              (Printf.sprintf
                 "%s is a single step. An activity usually delivers something \
                  of value to whoever starts it, from the first request to the \
                  last result; one exchange is more often a step of a larger \
                  activity."
                 (quoted a.aname))
        | _ -> ());
        (* Someone who begins a step in a branch without anything there having
           reached them: they cannot know the branch was taken. *)
        let rec told items =
          List.iter
            (function
              | Step st ->
                  List.iter
                    (within [ st.from; st.towards ] (fun b ->
                         Printf.sprintf "after %s %s %s ended %s"
                           (quoted st.from) (verb_word st.verb)
                           (quoted st.towards) (quoted b.bname)))
                    st.whens
              | Repeat (_, _, _, body) | Any_order (_, body) -> told body
              | Does _ -> ()
              | Choice (_, by, ways) ->
                  List.iter
                    (within [ by ] (fun b ->
                         Printf.sprintf "in the way %s of a choice made by %s"
                           (quoted b.bname) (quoted by)))
                    ways)
            items
        and within knowing where b =
          told b.body;
          let seen = ref knowing in
          List.iter
            (fun (st : step) ->
              if (not (List.mem st.from !seen)) && not (is_open_place st.from)
              then
                suggest st.sline
                  (Printf.sprintf
                     "In %s, %s begins a step %s, and nothing before it there \
                      reaches %s to say so."
                     (quoted a.aname) (quoted st.from) (where b)
                     (quoted st.from));
              seen := st.from :: st.towards :: !seen)
            (flat b.body)
        in
        told a.body;
        (* Who knows what (D67). A participant knows what it stores and what
           a step has passed to it; a user also knows, from the start, which
           things the activity concerns. A step whose words name what the one
           who begins it does not know is a problem. Of a thing, one has
           either the record as far as its source stores it, or only what
           identifies it. *)
        (let all_things, given_values, withs =
           Option.value
             (Hashtbl.find_opt things_of a.aline)
             ~default:([], [], [])
         in
         let st = !store in
         let nobody =
           not (List.exists (fun p -> p.keeps <> []) system.participants)
         in
         let part n =
           List.find_opt (fun p -> lower p.pname = lower n) system.participants
         in
         let record_of kind =
           match st with
           | None -> None
           | Some st -> (
               match
                 List.find_opt
                   (fun (one, _, _) -> lower one = lower kind)
                   st.records
               with
               | Some (one, _, _) -> Some one
               | None ->
                   Option.map
                     (fun (one, _, _) -> one)
                     (List.find_opt
                        (fun (_, _, k) ->
                          Option.map lower k = Some (lower kind))
                        st.records))
         in
         let kind_of_record r =
           match st with
           | None -> r
           | Some st -> (
               match
                 List.find_opt (fun (o, _, _) -> lower o = lower r) st.records
               with
               | Some (o, _, k) -> Option.value k ~default:o
               | None -> r)
         in
         let plural r =
           match st with
           | None -> r
           | Some st -> (
               match
                 List.find_opt (fun (o, _, _) -> lower o = lower r) st.records
               with
               | Some (_, many, _) -> many
               | None -> r)
         in
         let pointers kind =
           match (st, record_of kind) with
           | Some st, Some one ->
               Option.value (List.assoc_opt one st.points) ~default:[]
           | _ -> []
         in
         let loose r =
           match st with Some st -> List.mem r st.loose | None -> false
         in
         (* `the hold's member`: what stands before the last `'s`, and the
            field after it. *)
         let split_last name =
           let n = String.length name in
           let rec go i =
             if i < 0 then None
             else if i + 3 <= n && String.sub name i 3 = "'s " then
               Some
                 ( String.trim (String.sub name 0 i),
                   String.trim (String.sub name (i + 3) (n - i - 3)) )
             else go (i - 1)
           in
           go (n - 3)
         in
         let rec kind_of name =
           match
             List.find_opt
               (fun (x : Domain.thing) -> lower x.name = name)
               all_things
           with
           | Some x -> Some x.kind
           | None -> (
               match split_last name with
               | None -> None
               | Some (base, field) -> (
                   match kind_of base with
                   | None -> None
                   | Some kd ->
                       Option.map
                         (fun (_, target, _) -> kind_of_record target)
                         (List.find_opt
                            (fun (f, _, _) -> lower f = field)
                            (pointers kd))))
         in
         let target_of base field =
           match kind_of base with
           | None -> None
           | Some kd ->
               Option.map
                 (fun (_, target, _) -> target)
                 (List.find_opt
                    (fun (f, _, _) -> lower f = field)
                    (pointers kd))
         in
         (* The plain values the scenario supplies: named in a slot that takes
            one, and given by no step. *)
         let start_values =
           List.concat_map
             (fun (s : step) ->
               if s.op = None then []
               else
                 List.filter
                   (fun f ->
                     starts "the " f
                     && kind_of (lower f) = None
                     && not (List.mem (lower f) given_values))
                   s.fills
                 |> List.map lower)
             a.steps
           |> List.sort_uniq compare
         in
         (* Who has a thing of `concerns:` at the start: whoever `(with
            WHO)` names, or else whoever starts the activity (D68). While
            no starter is said, every user is taken to. *)
         let has_at_start (q : participant) n =
           List.exists (fun (x : Domain.thing) -> lower x.name = n) a.concerns
           &&
           match List.assoc_opt n withs with
           | Some holders ->
               List.exists (fun h -> lower h = lower q.pname) holders
           | None -> (
               match a.starter with
               | Some st when not (is_open_place st) ->
                   lower st = lower q.pname
                   || List.exists (fun r -> lower r = lower st) q.is
               | _ -> q.sort = User)
         in
         (* The things and values a step's words name. *)
         let mentions text =
           let t = lower text in
           let n = String.length t in
           let letter c = (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') in
           let at i w =
             let k = String.length w in
             i + k <= n
             && String.sub t i k = w
             && (i + k = n || not (letter t.[i + k]))
           in
           let longer x y = compare (String.length y) (String.length x) in
           let roots =
             List.sort longer
               (List.map (fun (x : Domain.thing) -> lower x.name) all_things
               @ given_values @ start_values)
           in
           let rec ext name j =
             if j + 3 <= n && String.sub t j 3 = "'s " then
               let fields =
                 match kind_of name with
                 | None -> []
                 | Some kd ->
                     List.sort longer
                       (List.map (fun (f, _, _) -> lower f) (pointers kd))
               in
               match List.find_opt (fun f -> at (j + 3) f) fields with
               | Some f -> ext (name ^ "'s " ^ f) (j + 3 + String.length f)
               | None -> (name, j)
             else (name, j)
           in
           let rec scan i acc =
             if i >= n then acc
             else if i > 0 && letter t.[i - 1] then scan (i + 1) acc
             else
               match List.find_opt (fun r -> at i r) roots with
               | None -> scan (i + 1) acc
               | Some r ->
                   let name, j = ext r (i + String.length r) in
                   scan j (name :: acc)
           in
           List.sort_uniq compare (scan 0 [])
         in
         let named (s : step) =
           if s.op <> None then
             List.filter
               (fun f ->
                 f <> ""
                 && (kind_of f <> None
                    || List.mem f given_values || List.mem f start_values))
               (List.map lower s.fills)
             |> List.sort_uniq compare
           else
             List.sort_uniq compare
               (mentions s.content
               @ List.concat_map (fun (f : fact) -> mentions f.said) s.carries)
         in
         (* One who takes part in a step: the thing it is, where it is one,
            or else the participant's name; and the participant. *)
         let actor name as_ =
           let key =
             match as_ with
             | Some t -> lower t
             | None -> (
                 match
                   List.find_opt (fun (_, pn) -> lower pn = lower name) a.bound
                 with
                 | Some (t, _) -> lower t
                 | None -> lower name)
           in
           (key, part name)
         in
         let keeps_of (p : participant option) =
           match p with Some p -> p.keeps | None -> []
         in
         let stores p name =
           match Option.bind (kind_of name) record_of with
           | Some r -> List.exists (fun x -> lower x = lower r) (keeps_of p)
           | None -> false
         in
         let unchecked (p : participant option) =
           match p with None -> true | Some p -> p.sort = Role
         in
         (* What one has of a name: the record as far as its source stores
            it, only what identifies it, nothing, or a record it cannot read
            because it has only what identifies the one before. *)
         let rec have k ((key, p) as who) name =
           let mine = Option.value (List.assoc_opt key k) ~default:[] in
           let lift lvl =
             match lvl with
             | (`Named | `Whole _) when stores p name -> `Whole (keeps_of p)
             | _ -> lvl
           in
           match List.assoc_opt name mine with
           | Some (Some src) -> lift (`Whole src)
           | Some None -> lift `Named
           | None -> (
               if name = key then lift `Named
               else
                 match split_last name with
                 | Some (base, field) -> (
                     match have k who base with
                     | `Not -> `Not
                     | `Blind b -> `Blind b
                     | `Named -> if nobody then lift `Named else `Blind base
                     | `Whole src -> (
                         match target_of base field with
                         | Some t
                           when loose t
                                || List.exists (fun x -> lower x = lower t) src
                           ->
                             lift (`Whole src)
                         | _ -> lift `Named))
                 | None -> (
                     match p with
                     | Some q when has_at_start q name -> lift `Named
                     | _ -> `Not))
         in
         let add k key (name, lvl) =
           let mine = Option.value (List.assoc_opt key k) ~default:[] in
           let lvl =
             match (List.assoc_opt name mine, lvl) with
             | Some (Some src), None -> Some src
             | _ -> lvl
           in
           (key, (name, lvl) :: List.remove_assoc name mine)
           :: List.remove_assoc key k
         in
         let both k1 k2 =
           List.filter_map
             (fun (key, mine) ->
               match List.assoc_opt key k2 with
               | None -> None
               | Some theirs ->
                   Some
                     ( key,
                       List.filter_map
                         (fun (name, lvl) ->
                           match List.assoc_opt name theirs with
                           | None -> None
                           | Some l2 ->
                               Some (name, if lvl = None then None else l2))
                         mine ))
             k1
         in
         let either k1 k2 =
           List.fold_left
             (fun k (key, theirs) ->
               List.fold_left (fun k e -> add k key e) k theirs)
             k1 k2
         in
         let said = ref [] in
         let fault line m =
           if not (List.mem (line, m) !said) then (
             said := (line, m) :: !said;
             problem line m)
         in
         let one_step k (s : step) =
           let ((ka, pa) as from) = actor s.from s.from_as
           and kb, pb = actor s.towards s.towards_as in
           let shown_a = Option.value s.from_as ~default:s.from
           and shown_b = Option.value s.towards_as ~default:s.towards in
           let addressed = if kb <> lower s.towards then [ kb ] else [] in
           let names = List.sort_uniq compare (addressed @ named s) in
           (* Said once: after a fault the one who spoke is taken to know. *)
           let slips = ref [] in
           let passed =
             List.concat_map
               (fun name ->
                 if unchecked pa || is_open_place s.from then [ (name, None) ]
                 else
                   match have k from name with
                   | `Whole src -> [ (name, Some src) ]
                   | `Named -> [ (name, None) ]
                   | `Not
                     when List.mem name start_values
                          && List.for_all
                               (fun (_, mine) -> not (List.mem_assoc name mine))
                               k ->
                       (* A plain value the scenario supplies is brought by
                          whoever names it first. *)
                       slips := (name, None) :: !slips;
                       [ (name, None) ]
                   | `Not ->
                       fault s.sline
                         (Printf.sprintf
                            "%s names %s here and was never given it. A \
                             participant knows only what it stores and what a \
                             step has passed to it: name %s in an earlier step \
                             to %s, or have %s ask for it.%s"
                            (quoted shown_a) (quoted name) name (quoted shown_a)
                            (quoted shown_a)
                            (if
                               List.exists
                                 (fun (x : Domain.thing) -> lower x.name = name)
                                 a.concerns
                             then
                               Printf.sprintf
                                 " Or, where %s has it when the activity \
                                  starts, say so in `concerns:`: `%s (with \
                                  %s)`."
                                 (quoted shown_a)
                                 (if
                                    List.exists
                                      (fun (t, _) -> lower t = name)
                                      a.bound
                                  then name
                                  else if starts "the " name then
                                    let rest = after "the " name in
                                    (if
                                       rest <> ""
                                       && String.contains "aeiou" rest.[0]
                                     then "an "
                                     else "a ")
                                    ^ rest
                                  else name)
                                 shown_a
                             else ""));
                       slips := (name, None) :: !slips;
                       [ (name, None) ]
                   | `Blind base ->
                       if stores pb base then
                         (* The one addressed reads it in its own store. *)
                         [ (base, None); (name, Some (keeps_of pb)) ]
                       else (
                         fault s.sline
                           (Printf.sprintf
                              "%s has %s only by what identifies it, so %s \
                               cannot be read here: neither %s nor %s stores \
                               %s. Have %s ask whoever stores them for it in \
                               an earlier step."
                              (quoted shown_a) (quoted base) (quoted name)
                              (quoted shown_a) (quoted shown_b)
                              (match Option.bind (kind_of base) record_of with
                              | Some r -> plural r
                              | None -> "it")
                              (quoted shown_a));
                         [ (name, None) ]))
               names
           in
           (* The one addressed now knows what the words named, and who
              spoke where that is a thing. *)
           let passed =
             if ka <> lower s.from then (ka, None) :: passed else passed
           in
           let k = List.fold_left (fun k e -> add k kb e) k passed in
           let k = List.fold_left (fun k e -> add k ka e) k !slips in
           (* The answer is known to the one who asked, and to the one who
              gave it. *)
           match s.given with
           | None -> k
           | Some g ->
               let g = lower g in
               let lvl =
                 if kind_of g = None then None else Some (keeps_of pb)
               in
               add (add k ka (g, lvl)) kb (g, lvl)
         in
         let rec walk k items : _ option =
           List.fold_left
             (fun k item ->
               match k with
               | None -> None
               | Some k -> (
                   match item with
                   | Step s ->
                       let k1 = one_step k s in
                       let ways =
                         List.filter_map
                           (fun (b : branch) ->
                             let kb = walk k1 b.body in
                             match b.finish with
                             | Stops | Goes_to _ -> None
                             | Unsaid | Continues -> kb)
                           s.whens
                       in
                       let ordinary =
                         s.whens = []
                         ||
                         match s.ends with
                         | [] -> false
                         | e :: _ ->
                             not
                               (List.exists
                                  (fun (b : branch) -> lower b.bname = lower e)
                                  s.whens)
                       in
                       let ways = if ordinary then k1 :: ways else ways in
                       Some
                         (match ways with
                         | [] -> k1
                         | w :: rest -> List.fold_left both w rest)
                   | Choice (_, _, ways) -> (
                       match
                         List.filter_map
                           (fun (b : branch) ->
                             let kb = walk k b.body in
                             match b.finish with
                             | Stops | Goes_to _ -> None
                             | Unsaid | Continues -> kb)
                           ways
                       with
                       | [] -> Some k
                       | w :: rest -> Some (List.fold_left both w rest))
                   | Repeat (_, _, _, body) -> (
                       match walk k body with
                       | Some k' -> Some k'
                       | None -> Some k)
                   | Any_order (_, body) ->
                       Some
                         (List.fold_left
                            (fun acc item ->
                              match walk k [ item ] with
                              | Some k' -> either acc k'
                              | None -> acc)
                            k body)
                   | Does _ -> Some k))
             (Some k) items
         in
         ignore (walk [] a.body));
        (* What the goal rests on: each fact achieved is carried to someone
           who holds it, on every way to the activity's last step. *)
        let holder (st : step) =
          let receiver = if st.verb = Gets then st.from else st.towards in
          List.find_opt (fun p -> p.pname = receiver) system.participants
        in
        List.iter
          (fun (f : fact) ->
            let carriers =
              List.filter
                (fun (st : step) ->
                  List.exists (fun (c : fact) -> c.said = f.said) st.carries)
                a.steps
            in
            let kept (st : step) =
              match holder st with
              | Some p when p.sort = User || p.sort = Role -> true
              | Some p ->
                  (* To keep a kind of fact is to keep its denial too. *)
                  let base (x : fact) =
                    let d = " (denied)" in
                    let n = String.length x.form and k = String.length d in
                    if n > k && String.sub x.form (n - k) k = d then
                      String.sub x.form 0 (n - k)
                    else x.form
                  in
                  let about_kind (h : fact) =
                    starts "kind:" h.form
                    &&
                    let slot = "{" ^ after "kind:" h.form ^ "}" in
                    let n = String.length slot and form = base f in
                    let rec at i =
                      i + n <= String.length form
                      && (String.sub form i n = slot || at (i + 1))
                    in
                    at 0
                  in
                  List.exists
                    (fun (h : fact) -> base h = base f || about_kind h)
                    p.holds
              | None -> false
            in
            let delivers st = List.memq st carriers && kept st in
            let missed = ref [] in
            let rec through already items =
              List.fold_left
                (fun already -> function
                  | Step st ->
                      let here = already || delivers st in
                      (* With no `ends:`, the blocks are all the outcomes. *)
                      let plain = st.ends = [] && st.whens <> [] in
                      let ordinary = not plain in
                      let goes_on =
                        List.filter
                          (fun (w : branch) ->
                            w.finish = Continues || w.finish = Unsaid)
                          st.whens
                      in
                      let each =
                        List.map
                          (fun (w : branch) ->
                            let ok =
                              through (if plain then here else already) w.body
                            in
                            if not ok then
                              missed :=
                                !missed
                                @ [
                                    Printf.sprintf "when %s %s %s ends %s"
                                      (quoted st.from) (verb_word st.verb)
                                      (quoted st.towards) (quoted w.bname);
                                  ];
                            ok)
                          goes_on
                      in
                      if ordinary then here && List.for_all Fun.id each
                      else if each = [] then true
                      else List.for_all Fun.id each
                  | Choice (_, by, ways) ->
                      let each =
                        List.filter_map
                          (fun (w : branch) ->
                            if w.finish <> Continues then None
                            else
                              let ok = through already w.body in
                              if not ok then
                                missed :=
                                  !missed
                                  @ [
                                      Printf.sprintf "when %s chooses %s"
                                        (quoted by) (quoted w.bname);
                                    ];
                              Some ok)
                          ways
                      in
                      each = [] || List.for_all Fun.id each
                  | Repeat (_, _, _, body) | Any_order (_, body) ->
                      through already body
                  | Does (_, used) ->
                      (* What the used activity says it achieves is taken
                         from it; it is checked where it is written. *)
                      already
                      || List.exists
                           (fun (u : activity) ->
                             lower u.aname = lower used
                             && List.exists
                                  (fun (g : fact) ->
                                    lower g.said = lower f.said)
                                  u.achieves)
                           system.activities)
                already items
            in
            (* Where the data model says what the fact means, the records
               at the end of a scenario judge it, not this (D52, 5). *)
            let judged_on_records =
              match (!store, !read_fact) with
              | Some st, Some read ->
                  let strip (form : string) =
                    let d = " (denied)" in
                    if String.ends_with ~suffix:d form then
                      String.sub form 0 (String.length form - String.length d)
                    else form
                  in
                  List.exists
                    (fun (mfact, _, _) ->
                      match template mfact with
                      | Error _ -> false
                      | Ok (words, sl) -> (
                          let kind k =
                            List.find_map
                              (fun (x : Domain.kind) ->
                                if lower x.singular = lower k then
                                  Some x.singular
                                else None)
                              !kinds
                          in
                          let ks = List.map kind sl in
                          (not (List.mem None ks))
                          &&
                          let things =
                            List.map2
                              (fun x k ->
                                Domain.
                                  { kind = Option.get k; name = "the " ^ x })
                              sl ks
                          in
                          let rec join ws xs =
                            match (ws, xs) with
                            | w :: ws, x :: xs -> w ^ "the " ^ x ^ join ws xs
                            | [ w ], [] -> w
                            | _ -> ""
                          in
                          match
                            read
                              ~undeclared:(fun _ _ _ -> "")
                              things (join words sl)
                          with
                          | Ok m -> m.form <> "" && strip m.form = strip f.form
                          | Error _ -> false))
                    st.meanings
              | _ -> false
            in
            if (not judged_on_records) && not (through false a.body) then
              flags :=
                (let line =
                   match carriers with
                   | (st : step) :: _ -> st.sline
                   | [] -> a.aline
                 in
                 ( line,
                   at line
                     (Printf.sprintf
                        "%s achieves %s, and nothing guarantees it: %s"
                        (quoted a.aname) (quoted f.said)
                        (if carriers = [] then
                           "no step carries it (`carries:` beneath a step)."
                         else if not (List.exists kept carriers) then
                           let receivers =
                             List.sort_uniq compare
                               (List.map
                                  (fun st ->
                                    if st.verb = Gets then st.from
                                    else st.towards)
                                  carriers)
                           in
                           if List.for_all is_open_place receivers then
                             "it is carried to someone not yet decided, so \
                              nothing can be said to hold it."
                           else
                             Printf.sprintf
                               "it is carried to %s, and nothing says that \
                                such a fact is held there (`holds:` beneath \
                                the participant)."
                               (String.concat ", " (List.map quoted receivers))
                         else if !missed = [] then
                           "it is not carried to where it is held on every way \
                            through."
                         else
                           "it is not carried to where it is held "
                           ^ String.concat ", or "
                               (List.sort_uniq compare !missed)
                           ^ ".")) ))
                :: !flags)
          a.achieves;
        List.iter
          (fun s ->
            match gap s.content with
            | Some "" when s.content = "" ->
                still s.sline
                  (Printf.sprintf
                     "In %s, %s %s %s, and the step does not say what. Write \
                      it after a colon."
                     (quoted a.aname) (quoted s.from) (verb_word s.verb)
                     (quoted s.towards))
            | Some note ->
                still s.sline
                  (Printf.sprintf "To be decided: what %s %s %s in %s%s"
                     (quoted s.from) (verb_word s.verb) (quoted s.towards)
                     (quoted a.aname) (noted note))
            | None -> ())
          a.steps;
        (* Someone the goal speaks of, whom no step reaches. *)
        (if gap a.goal = None && a.steps <> [] then
           let padded =
             " "
             ^ String.map
                 (fun c ->
                   match c with 'a' .. 'z' | '0' .. '9' -> c | _ -> ' ')
                 (lower a.goal)
             ^ " "
           in
           let mentions n =
             List.exists
               (fun w -> places w padded <> [])
               [ lower n; lower n ^ "s" ]
           in
           List.iter
             (fun p ->
               if
                 mentions p.pname && a.starter <> Some p.pname
                 && not
                      (List.exists
                         (fun s -> s.from = p.pname || s.towards = p.pname)
                         a.steps)
               then
                 suggest a.aline
                   (Printf.sprintf
                      "The goal of %s speaks of %s, who takes no part in its \
                       steps. If something reaches them, a step should say so."
                      (quoted a.aname) (quoted p.pname)))
             system.participants);
        match (a.starter, a.steps) with
        | Some w, s :: _
          when s.from <> w
               && (not (is_open_place w))
               && not (is_open_place s.from) ->
            suggest s.sline
              (Printf.sprintf
                 "%s is started by %s, and its first step is begun by %s. If \
                  that is meant, say in `about:` what makes %s begin."
                 (quoted a.aname) (quoted w) (quoted s.from) (quoted s.from))
        | _ -> ())
      system.activities;
    Ok
      {
        system;
        problems = in_order !problems;
        opens = in_order !opens;
        flags = in_order !flags;
        suggestions = in_order !suggestions;
      }

let of_sort (s : t) sort = List.filter (fun p -> p.sort = sort) s.participants

let title (s : t) =
  let n sort one many = count (List.length (of_sort s sort)) one many in
  Printf.sprintf "%s (a system): %s, %s, %s%s, %s" s.name
    (n User "user" "users")
    (n Component "component" "components")
    (n External "external system" "external systems")
    ((if of_sort s Entity = [] then "" else ", " ^ n Entity "entity" "entities")
    ^ if of_sort s Role = [] then "" else ", " ^ n Role "role" "roles")
    (count (List.length s.activities) "activity" "activities")

let report (c : checked) : string =
  let b = Buffer.create 256 in
  Printf.bprintf b "%s\n" (title c.system);
  let section heading lines =
    if lines <> [] then (
      Printf.bprintf b "\n%s (%d)\n" heading (List.length lines);
      List.iter (fun m -> Printf.bprintf b "  - %s\n" m) lines)
  in
  section "Problems" c.problems;
  section "Still open" c.opens;
  section "Goals not guaranteed" c.flags;
  section "Suggestions" c.suggestions;
  Printf.bprintf b "\n%s\n"
    (if c.problems <> [] then
       Printf.sprintf "Not sound: %s to fix."
         (count (List.length c.problems) "problem" "problems")
     else if c.opens <> [] then
       Printf.sprintf "Sound so far: %s still open."
         (count (List.length c.opens) "thing is" "things are")
     else
       "Sound, and nothing is open at this level: every participant is \
        described and takes part, and every activity has a starter, a goal and \
        steps. "
       ^
       if c.system.domain = None then
         "Not checked: whether the steps reach the goal, and anything said \
          only in words."
       else
         "Checked of each goal: that what it achieves is carried to where it \
          is held. Not checked: anything said only in words.");
  if c.flags <> [] then
    Printf.bprintf b
      "Flagged: %s said to be achieved %s not follow from the model. It is \
       valid all the same.\n"
      (count (List.length c.flags) "thing" "things")
      (if List.length c.flags = 1 then "does" else "do");
  Buffer.contents b

(** The whole system: who there is, who exchanges with whom, what happens. *)
let show (s : t) : string =
  let b = Buffer.create 512 in
  Printf.bprintf b "%s\n" (title s);
  if s.summary <> "" then Printf.bprintf b "  %s\n" s.summary;
  (match s.domain with
  | Some d ->
      Printf.bprintf b "  domain: %s%s\n" d
        (if s.own = [] then ""
         else
           Printf.sprintf ", and %s of its own: %s"
             (count (List.length s.own) "fact" "facts")
             (String.concat "; " s.own))
  | None -> ());
  (match s.data with Some d -> Printf.bprintf b "  data: %s\n" d | None -> ());
  let group sort heading =
    match of_sort s sort with
    | [] -> ()
    | ps ->
        Printf.bprintf b "\n%s\n" heading;
        List.iter
          (fun p ->
            Printf.bprintf b "  %s%s\n" p.pname
              (if p.about = "" then " (not described)" else ": " ^ p.about);
            if p.is <> [] then
              Printf.bprintf b "      is: %s\n" (String.concat ", " p.is);
            if p.sort = Role then
              Printf.bprintf b "      those that are: %s\n"
                (match
                   List.filter
                     (fun q ->
                       List.exists (fun r -> lower r = lower p.pname) q.is)
                     s.participants
                 with
                | [] -> "none yet"
                | l -> String.concat ", " (List.map (fun q -> q.pname) l));
            Option.iter (Printf.bprintf b "      data: %s\n") p.model;
            if p.implements <> [] then
              Printf.bprintf b "      implements: %s\n"
                (String.concat ", " p.implements);
            if p.keeps <> [] then
              Printf.bprintf b "      keeps: %s\n"
                (String.concat ", " (kept_words s p));
            if p.can <> [] then
              Printf.bprintf b "      can: %s\n"
                (String.concat "; " (List.map (fun o -> o.oname) p.can)))
          ps
  in
  group User "Users";
  group Component "Components";
  group External "External systems";
  group Entity "Entities";
  group Role "Roles";
  let steps = List.concat_map (fun a -> a.steps) s.activities in
  if steps <> [] then (
    Printf.bprintf b "\nWho exchanges with whom\n";
    List.iter
      (fun p ->
        let towards verb =
          List.fold_left
            (fun acc st ->
              if
                st.from = p.pname && st.verb = verb
                && not (List.mem st.towards acc)
              then acc @ [ st.towards ]
              else acc)
            [] steps
        in
        let part verb =
          match towards verb with
          | [] -> []
          | l -> [ verb_word verb ^ " " ^ String.concat ", " l ]
        in
        match List.concat_map (fun (v, _, _, _) -> part v) verbs with
        | [] ->
            if List.exists (fun st -> st.towards = p.pname) steps then
              Printf.bprintf b "  %s begins no step\n" p.pname
        | l -> Printf.bprintf b "  %s %s\n" p.pname (String.concat "; " l))
      s.participants;
    let undecided =
      List.length (List.filter (fun st -> is_open_place st.from) steps)
    in
    if undecided > 0 then
      Printf.bprintf b "  someone not yet decided begins %s\n"
        (count undecided "step" "steps"));
  if s.activities <> [] then (
    Printf.bprintf b "\nActivities\n";
    List.iter
      (fun a ->
        Printf.bprintf b "  %s: %s, %s\n" a.aname
          (match a.starter with
          | Some w -> "started by " ^ w
          | None -> "starter not said")
          (count (List.length a.steps) "step" "steps");
        if a.goal <> "" then Printf.bprintf b "      goal: %s\n" a.goal)
      s.activities);
  Buffer.contents b

(** One participant, or one activity, by name. *)
let show_one (s : t) name : (string, string) result =
  let b = Buffer.create 512 in
  let name = String.trim name in
  let name =
    if
      starts "the " name
      && not (List.exists (fun p -> lower p.pname = lower name) s.participants)
    then after "the " name
    else name
  in
  let same a = lower a = lower name in
  match
    ( List.find_opt (fun p -> same p.pname) s.participants,
      List.find_opt (fun a -> same a.aname) s.activities )
  with
  | Some p, _ ->
      Printf.bprintf b "%s (%s %s of %s)%s\n" p.pname
        (if p.sort = External || p.sort = Entity then "an" else "a")
        (sort_word p.sort) s.name
        (if p.about = "" then ", not described" else ": " ^ p.about);
      let numbered =
        List.concat_map
          (fun a -> List.mapi (fun i st -> (a, i + 1, st)) a.steps)
          s.activities
      in
      let section heading pick other =
        match List.filter (fun (_, _, st) -> pick st) numbered with
        | [] -> ()
        | lines ->
            Printf.bprintf b "\n%s\n" heading;
            List.iter
              (fun (a, i, st) ->
                Printf.bprintf b "  - %s: %s  [%s, step %d]\n" (other st)
                  (if st.content = "" then "(not said)" else st.content)
                  a.aname i)
              lines
      in
      let started =
        List.filter (fun a -> a.starter = Some p.pname) s.activities
      in
      if p.keeps <> [] then (
        Printf.bprintf b "\nKeeps\n";
        List.iter (fun r -> Printf.bprintf b "  - %s\n" r) (kept_words s p));
      (* A field that points to a record this one does not store: there it
         is known by what identifies it, and nothing keeps the two in step
         (D67). *)
      (let article k =
         (if k <> "" && String.contains "aeiou" (Char.lowercase_ascii k.[0])
          then "an "
          else "a ")
         ^ k
       in
       let outward =
         List.concat_map
           (fun r ->
             List.filter_map
               (fun (f, target) ->
                 if List.mem target p.keeps then None
                 else
                   let keepers =
                     List.filter
                       (fun q -> List.mem target q.keeps)
                       s.participants
                   in
                   Some
                     (Printf.sprintf "%s of %s: %s, %s" f (article r)
                        (article target)
                        (match keepers with
                        | [] -> "which no component stores yet"
                        | qs ->
                            "stored by "
                            ^ String.concat " and "
                                (List.map (fun q -> quoted q.pname) qs))))
               (Option.value (List.assoc_opt r s.pointers) ~default:[]))
           p.keeps
       in
       if outward <> [] then (
         Printf.bprintf b
           "\n\
            Points to records it does not store (known here by what identifies \
            them; nothing guarantees there is one)\n";
         List.iter (fun l -> Printf.bprintf b "  - %s\n" l) outward));
      if p.can <> [] then (
        Printf.bprintf b "\nCan\n";
        List.iter
          (fun o ->
            let used =
              List.filter
                (fun (_, _, st) -> st.towards = p.pname && st.op = Some o.oname)
                numbered
            in
            Printf.bprintf b "  - %s%s\n" o.oname
              (if o.oabout = "" then "" else ": " ^ o.oabout);
            if o.gives <> "" then Printf.bprintf b "      gives: %s\n" o.gives;
            if o.oends <> [] then
              Printf.bprintf b "      ends: %s\n" (String.concat ", " o.oends);
            if o.makes <> [] then
              Printf.bprintf b "      makes true: %s\n"
                (String.concat ", " (List.map snd o.makes));
            List.iter
              (fun v ->
                match
                  List.filter_map
                    (fun (w, r) -> if w = v then Some r else None)
                    o.effects
                with
                | [] -> ()
                | rs ->
                    Printf.bprintf b "      %s: %s\n" v (String.concat ", " rs))
              [ "adds"; "changes"; "removes"; "reads" ];
            Printf.bprintf b "      used: %s\n"
              (match used with
              | [] -> "in no step yet"
              | l ->
                  String.concat "; "
                    (List.map
                       (fun (a, i, st) ->
                         Printf.sprintf "by %s in %s, step %d" st.from a.aname i)
                       l)))
          p.can);
      if p.holds <> [] then (
        Printf.bprintf b "\nHolds\n";
        List.iter (fun (f : fact) -> Printf.bprintf b "  - %s\n" f.said) p.holds);
      if started <> [] then (
        Printf.bprintf b "\nStarts\n";
        List.iter
          (fun a ->
            Printf.bprintf b "  - %s%s\n" a.aname
              (if a.goal = "" then "" else ", wanting: " ^ a.goal))
          started);
      List.iter
        (fun (v, _, heading, _) ->
          section heading
            (fun st -> st.towards = p.pname && st.verb = v)
            (fun st -> "by " ^ st.from))
        verbs;
      List.iter
        (fun (v, _, _, heading) ->
          section heading
            (fun st -> st.from = p.pname && st.verb = v)
            (fun st -> st.towards))
        verbs;
      (if
         started = []
         && not
              (List.exists
                 (fun (_, _, st) -> st.from = p.pname || st.towards = p.pname)
                 numbered)
       then Printf.bprintf b "\nTakes part in no activity yet.\n"
       else
         let none pick =
           not (List.exists (fun (_, _, st) -> pick st) numbered)
         in
         let absent =
           List.filter_map
             (fun (missing, words) -> if missing then Some words else None)
             [
               ( none (fun st -> st.towards = p.pname),
                 "no step is addressed to it" );
               (none (fun st -> st.from = p.pname), "it begins no step");
             ]
         in
         if absent <> [] then
           Printf.bprintf b "\nIn this model %s.\n"
             (String.concat ", and " absent));
      Ok (Buffer.contents b)
  | None, Some a ->
      Printf.bprintf b "%s (an activity of %s)\n" a.aname s.name;
      if a.note <> "" then Printf.bprintf b "  %s\n" a.note;
      Printf.bprintf b "  started by: %s\n"
        (Option.value a.starter ~default:"(not said)");
      Printf.bprintf b "  goal: %s\n"
        (if a.goal = "" then "(not said)" else a.goal);
      let line label = function
        | [] -> ()
        | l -> Printf.bprintf b "  %s: %s\n" label (String.concat ", " l)
      in
      line "concerns"
        (List.map
           (fun (x : Domain.thing) ->
             (match List.assoc_opt x.name a.bound with
               | Some _ when lower ("the " ^ x.kind) <> lower x.name ->
                   Printf.sprintf "%s (a %s)" x.name x.kind
               | Some _ | None -> x.name)
             ^
             match List.assoc_opt (lower x.name) a.held with
             | Some (_ :: _ as who) ->
                 Printf.sprintf " (with %s)" (String.concat " and " who)
             | _ -> "")
           a.concerns);
      line "needs"
        (List.map (fun (f : fact) -> f.said) a.needs
        @ List.map snd a.needs_plain);
      line "achieves"
        (List.map (fun (f : fact) -> f.said) a.achieves
        @ List.map snd a.achieves_plain);
      if a.steps <> [] then Printf.bprintf b "\nSteps, in order\n";
      let i = ref 0 in
      let finishes = ref [] in
      let finish pad always where (w : branch) =
        match w.finish with
        | Stops ->
            finishes := !finishes @ [ "stopped " ^ where ];
            Printf.bprintf b "%sstops\n" pad
        | Goes_to name ->
            finishes :=
              !finishes @ [ Printf.sprintf "in %s, %s" (quoted name) where ];
            Printf.bprintf b "%sgoes to: %s\n" pad name
        | Continues -> if always then Printf.bprintf b "%scontinues\n" pad
        | Unsaid -> Printf.bprintf b "%s(stops or continues: not said)\n" pad
      in
      let rec print pad items =
        List.iter
          (function
            | Step st ->
                incr i;
                let n = !i in
                Printf.bprintf b "%s%d. %s %s %s%s\n" pad n
                  (Option.value st.from_as ~default:st.from)
                  (verb_word st.verb)
                  (Option.value st.towards_as ~default:st.towards)
                  (if st.content = "" then " (what is not said)"
                   else if st.op <> None && st.formal then
                     ": " ^ st.content ^ "  [operation, fact]"
                   else if st.op <> None then
                     ": " ^ st.content ^ "  [operation]"
                   else if st.formal then ": " ^ st.content ^ "  [fact]"
                   else ": " ^ st.content);
                let pad = pad ^ "   " in
                (* Facts the step's own words already said are not repeated. *)
                let more =
                  if st.formal then
                    List.filter
                      (fun (f : fact) ->
                        not
                          (List.mem (lower f.said)
                             (List.map
                                (fun t -> lower (String.trim t))
                                (String.split_on_char ',' st.content))))
                      st.carries
                  else st.carries
                in
                if more <> [] then
                  Printf.bprintf b "%scarries: %s\n" pad
                    (String.concat ", "
                       (List.map (fun (f : fact) -> f.said) more));
                (match st.given with
                | Some g -> Printf.bprintf b "%sgives: %s\n" pad g
                | None -> ());
                if st.ends <> [] then
                  Printf.bprintf b "%sends: %s\n" pad
                    (String.concat ", " st.ends);
                List.iter
                  (fun w ->
                    Printf.bprintf b "%swhen %s:\n" pad w.bname;
                    print (pad ^ "  ") w.body;
                    finish (pad ^ "  ") true
                      (Printf.sprintf "when step %d ends %s" n (quoted w.bname))
                      w)
                  st.whens
            | Choice (_, by, ways) ->
                Printf.bprintf b "%s%s chooses one of:\n" pad by;
                List.iter
                  (fun w ->
                    Printf.bprintf b "%s  %s:\n" pad w.bname;
                    print (pad ^ "    ") w.body;
                    finish (pad ^ "    ") false
                      (Printf.sprintf "when %s chooses %s" by (quoted w.bname))
                      w)
                  ways
            | Repeat (_, by, until, body) ->
                Printf.bprintf b "%srepeated until %s, as %s decides:\n" pad
                  until by;
                print (pad ^ "  ") body
            | Any_order (_, body) ->
                Printf.bprintf b "%sin any order, or together:\n" pad;
                print (pad ^ "  ") body
            | Does (_, used) ->
                Printf.bprintf b
                  "%sdoes: %s (the whole of that activity, then on from here)\n"
                  pad used)
          items
      in
      print "  " a.body;
      if !finishes <> [] then (
        Printf.bprintf b "\nWhere it can finish\n  - at its last step\n";
        List.iter (fun f -> Printf.bprintf b "  - %s\n" f) !finishes);
      Ok (Buffer.contents b)
  | None, None ->
      let all =
        List.map (fun p -> p.pname) s.participants
        @ List.map (fun a -> a.aname) s.activities
      in
      Error
        (Printf.sprintf
           "%s has no participant or activity named %s.%s It has: %s." s.name
           (quoted name) (closest name all) (String.concat ", " all))
