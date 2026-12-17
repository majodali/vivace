(** A data model as a document: the kinds of thing there are and the forms of
    fact that can be stated about them. Read, checked, and turned into the
    domain a plan is about. See docs/domains/data.md. *)

type form = {
  fline : int;
  yes : string;
  no : string;  (** empty when the document gives no denial *)
  about : string;
  one : string list;  (** the slots of which at most one filling is true *)
  called : string option;  (** the name of its one value *)
}

type t = {
  name : string;
  summary : string;
  kinds : Domain.kind list;
  values : (string * string list) list;
      (** kinds of value that are one of a list of words *)
  forms : form list;
}

let built_in = [ "date"; "number"; "text" ]
let is_value (m : t) k = List.mem k built_in || List.mem_assoc k m.values
let denial f = if f.no = "" then "it is not so that " ^ f.yes else f.no

type checked = { model : t; problems : string list; suggestions : string list }

let quoted = Domain.quoted

(** Words that begin a line at the top of a plan, so that no kind may take them
    as its plural. *)
let taken = [ "domain"; "known"; "rules"; "kinds"; "facts"; "about"; "values" ]

(** Words a line of a plan may begin with and be read by: no plural of a kind
    begins with one. *)
let begins_a_line =
  [ "goal"; "plan"; "outcome"; "must"; "should"; "by"; "history" ]

let key text =
  match String.index_opt text ':' with
  | None -> None
  | Some i ->
      Some
        ( String.lowercase_ascii (String.trim (String.sub text 0 i)),
          String.trim (String.sub text (i + 1) (String.length text - i - 1)) )

let commas s =
  String.split_on_char ',' s |> List.map String.trim
  |> List.filter (fun x -> x <> "")

(** Whether every [{] closes and nothing nests. *)
let braces_ok s =
  let ok = ref true and inside = ref false and filled = ref false in
  String.iter
    (fun c ->
      match c with
      | '{' ->
          if !inside then ok := false;
          inside := true;
          filled := false
      | '}' ->
          if (not !inside) || not !filled then ok := false;
          inside := false
      | ' ' -> ()
      | _ -> if !inside then filled := true)
    s;
  !ok && not !inside

(** A phrase with its slots as kinds and its words in lower case: two phrases
    with the same shape cannot be told apart. *)
let shape s =
  Phrase.of_string s
  |> List.map (function
    | Phrase.Text t -> String.lowercase_ascii t
    | Phrase.Slot k -> "{" ^ String.lowercase_ascii k ^ "}")
  |> String.concat ""

type comparison = { words : string; holds : int -> bool }
(** A comparison as written, and whether it holds given how the left side
    compares with the right. *)

let equal = { words = "is"; holds = (fun c -> c = 0) }

let comparisons kind =
  match kind with
  | "date" ->
      [
        { words = "is on or before"; holds = (fun c -> c <= 0) };
        { words = "is on or after"; holds = (fun c -> c >= 0) };
        { words = "is before"; holds = (fun c -> c < 0) };
        { words = "is after"; holds = (fun c -> c > 0) };
        equal;
      ]
  | "number" ->
      [
        { words = "is less than"; holds = (fun c -> c < 0) };
        { words = "is more than"; holds = (fun c -> c > 0) };
        { words = "is at most"; holds = (fun c -> c <= 0) };
        { words = "is at least"; holds = (fun c -> c >= 0) };
        equal;
      ]
  | _ -> [ equal ]

let read text : (checked, (int * string) list) result =
  let errors = ref [] in
  let err line m = errors := (line, m) :: !errors in
  let problems = ref [] and suggestions = ref [] in
  let problem line m =
    problems := (line, Printf.sprintf "%s [line %d]" m line) :: !problems
  in
  let nodes =
    try Source.parse text
    with Source.Error (line, m) ->
      err line m;
      []
  in
  let name = ref None and summary = ref "" in
  let kinds = ref [] and forms = ref [] and values = ref [] in
  let top_said = ref [] in
  let kind line s =
    let singular, plural =
      match String.index_opt s '(' with
      | Some i when s.[String.length s - 1] = ')' ->
          ( String.trim (String.sub s 0 i),
            String.trim (String.sub s (i + 1) (String.length s - i - 2)) )
      | _ -> (s, s ^ "s")
    in
    (* Brackets hold the plural and nothing else: one pair, at the end. *)
    let brackets =
      List.length (String.split_on_char '(' s)
      + List.length (String.split_on_char ')' s)
      - 2
    in
    let lone_bracket =
      String.contains singular ')'
      || String.contains singular '('
      || String.contains plural '(' || String.contains plural ')'
      || (brackets <> 0 && brackets <> 2)
    in
    let low = String.lowercase_ascii in
    if singular = "" || plural = "" || lone_bracket then
      err line
        (Printf.sprintf
           "I can't read %s as a kind. Write its name, and its plural in \
            brackets if it is not the name with an s: `person (people)`."
           (quoted s))
    else (
      if
        List.exists
          (fun (k : Domain.kind) ->
            low k.singular = low singular
            || low k.plural = low plural
            || low k.singular = low plural
            || low k.plural = low singular)
          !kinds
      then
        problem line
          (Printf.sprintf
             "The kind %s, or its plural %s, is given twice. Each kind needs \
              its own two words."
             (quoted singular) (quoted plural))
      else kinds := !kinds @ [ Domain.{ singular; plural } ];
      if List.mem (low singular) built_in || List.mem (low plural) built_in then
        problem line
          (Printf.sprintf
             "%s is a kind of value already (date, number and text), so a kind \
              of thing cannot have the name. Rename the kind."
             (quoted
                (if List.mem (low singular) built_in then singular else plural)));
      let first =
        match String.split_on_char ' ' (low plural) with
        | w :: _ -> w
        | [] -> ""
      in
      if List.mem first begins_a_line && not (List.mem (low plural) taken) then
        problem line
          (Printf.sprintf
             "A plan lists its things under the plural of their kind, and a \
              line of a plan that begins %s is read as something else. Give \
              the kind %s another plural."
             (quoted first) (quoted singular));
      if List.mem (String.lowercase_ascii plural) taken then
        problem line
          (Printf.sprintf
             "A plan lists its things under the plural of their kind, and %s \
              already begins another line of a plan. Give the kind %s another \
              plural."
             (quoted (plural ^ ":"))
             (quoted singular)))
  in
  let form (n : Source.node) =
    let about = ref "" and no = ref None in
    let one = ref [] and called = ref None in
    let said = ref [] in
    let limit = "at most one " in
    let starts p s =
      String.length s >= String.length p
      && String.lowercase_ascii (String.sub s 0 (String.length p)) = p
    in
    List.iter
      (fun (c : Source.node) ->
        (if c.children <> [] then
           let (g : Source.node) = List.hd c.children in
           err g.line "Nothing belongs under this line.");
        (match key c.text with
        | Some ((("about" | "not so" | "called") as k), _) ->
            if List.mem k !said then
              problem c.line
                (Printf.sprintf
                   "`%s:` is said twice under %s. It is said once: neither is \
                    taken over the other."
                   k (quoted n.text));
            said := k :: !said
        | _ -> ());
        match key c.text with
        | Some ("about", v) -> about := v
        | Some ("not so", v) -> no := Some (c.line, v)
        | Some ("called", v) when v <> "" -> called := Some v
        | _ when starts limit c.text -> (
            let n = String.length limit in
            match
              Phrase.of_string (String.sub c.text n (String.length c.text - n))
            with
            | [ Phrase.Slot k ] -> one := !one @ [ k ]
            | _ | (exception Not_found) ->
                err c.line
                  (Printf.sprintf
                     "I can't read %s. Name one slot of the fact: `at most one \
                      {date}`."
                     (quoted c.text)))
        | _ ->
            err c.line
              (Printf.sprintf
                 "I don't understand %s under a fact. A fact can have `about: \
                  what it means`, `not so: the sentence that denies it`, `at \
                  most one {SLOT}` and `called: a name for its value`. A new \
                  fact starts at the same indent as the fact above."
                 (quoted c.text)))
      n.children;
    let well line s =
      braces_ok s
      ||
      (err line
         (Printf.sprintf
            "The braces in %s do not pair up. A slot is a kind in braces: \
             `{traveller} has a valid passport`."
            (quoted s));
       false)
    in
    let no_ok, no =
      match !no with None -> (true, "") | Some (line, no) -> (well line no, no)
    in
    let called_ok =
      match !called with None -> true | Some c -> well n.line c
    in
    if well n.line n.text && no_ok && called_ok then
      forms :=
        !forms
        @ [
            {
              fline = n.line;
              yes = n.text;
              no;
              about = !about;
              one = !one;
              called = !called;
            };
          ]
  in
  List.iter
    (fun (n : Source.node) ->
      (match key n.text with
      | Some ((("domain" | "about") as k), _) ->
          if List.mem k !top_said then
            problem n.line
              (Printf.sprintf
                 "`%s:` stands twice at the top of the domain. It is said \
                  once: neither is taken over the other."
                 k);
          top_said := k :: !top_said
      | _ -> ());
      match key n.text with
      | Some ("domain", v) when v <> "" -> name := Some v
      | Some ("about", v) -> summary := v
      | Some ("kinds", v) ->
          List.iter (kind n.line) (commas v);
          List.iter
            (fun (c : Source.node) -> List.iter (kind c.line) (commas c.text))
            n.children
      | Some ("values", "") ->
          List.iter
            (fun (c : Source.node) ->
              match key c.text with
              | Some (k, ws) when k <> "" && commas ws <> [] ->
                  if List.mem k built_in then
                    err c.line
                      (Printf.sprintf
                         "%s is a kind of value already: date, number and text \
                          need no line."
                         (quoted k))
                  else if List.mem_assoc k !values then
                    problem c.line
                      (Printf.sprintf
                         "The kind of value %s is given twice. Its words are \
                          listed once."
                         (quoted k))
                  else
                    let ws = commas ws in
                    let low = String.lowercase_ascii in
                    List.iter
                      (fun w ->
                        (* `not small` beside `small`: the denial, or a value? *)
                        let n = String.length w in
                        if
                          n > 4
                          && low (String.sub w 0 4) = "not "
                          && List.exists
                               (fun x -> low x = low (String.sub w 4 (n - 4)))
                               ws
                        then
                          problem c.line
                            (Printf.sprintf
                               "%s has the words %s and %s, so a sentence with \
                                %s could be the one value or the denial of the \
                                other. Give the first another word."
                               (quoted k) (quoted w)
                               (quoted (String.sub w 4 (n - 4)))
                               (quoted w));
                        if
                          List.length (List.filter (fun x -> low x = low w) ws)
                          > 1
                        then
                          problem c.line
                            (Printf.sprintf "%s has the word %s twice."
                               (quoted k) (quoted w)))
                      (List.sort_uniq compare ws);
                    values := !values @ [ (k, ws) ]
              | _ ->
                  err c.line
                    (Printf.sprintf
                       "I can't read %s as a kind of value. Write its name and \
                        the words it can be: `class: economy, business`."
                       (quoted c.text)))
            n.children
      | Some ("facts", "") -> List.iter form n.children
      | Some ("facts", _) ->
          err n.line "Each fact goes on its own line, indented under `facts:`."
      | _ ->
          err n.line
            (Printf.sprintf
               "I don't understand %s at the top of a domain. The top can \
                hold: `domain: NAME`, `about:`, `kinds:`, `values:`, `facts:`."
               (quoted n.text)))
    nodes;
  if !name = None && !errors = [] then
    err 1 "A domain starts with its name: `domain: NAME`.";
  let kinds = !kinds and forms = !forms and values = !values in
  let valued k = List.mem k built_in || List.mem_assoc k values in
  let known k =
    valued k || List.exists (fun (x : Domain.kind) -> x.singular = k) kinds
  in
  List.iter
    (fun (k, _) ->
      if List.exists (fun (x : Domain.kind) -> x.singular = k) kinds then
        problem 1
          (Printf.sprintf
             "%s is both a kind of thing and a kind of value. Rename one."
             (quoted k)))
    values;
  let seen = Hashtbl.create 16 in
  let filled = Hashtbl.create 64 in
  List.iter
    (fun f ->
      let check line s =
        let p = Phrase.of_string s in
        List.iter
          (fun k ->
            if not (known k) then
              problem line
                (Printf.sprintf
                   "%s has a slot for %s, which is not a kind of this domain \
                    (%s) nor a kind of value (%s). Correct it, or add the kind \
                    to `kinds:`."
                   (quoted s) (quoted k)
                   (if kinds = [] then "it has none"
                    else
                      String.concat ", "
                        (List.map (fun (k : Domain.kind) -> k.singular) kinds))
                   (String.concat ", " (built_in @ List.map fst values))))
          (List.sort_uniq compare (Phrase.slots p));
        let rec touching = function
          | Phrase.Slot _ :: Phrase.Slot _ :: _ -> true
          | _ :: rest -> touching rest
          | [] -> false
        in
        if touching p then
          problem line
            (Printf.sprintf
               "%s has two slots with no word between them, so where one name \
                ends and the next begins cannot be told. Put a word between \
                them."
               (quoted s));
        if String.lowercase_ascii (Phrase.normalise s) = "nothing" then
          problem line
            "\"nothing\" cannot be a fact: under `needs:` it says that a way \
             needs nothing. Give the fact other words.";
        (match Hashtbl.find_opt seen (shape s) with
        | Some other ->
            problem line
              (Printf.sprintf
                 "%s reads the same as the sentence on line %d, so a plan \
                  could not say which is meant. Reword one of them."
                 (quoted s) other)
        | None -> ());
        Hashtbl.replace seen (shape s) line;
        (* With one of its words in a slot for a value, a sentence may read
           as another: each such reading is kept, and a meeting is said. *)
        let rec fill = function
          | [] -> [ ("", []) ]
          | Phrase.Text t :: rest ->
              List.map
                (fun (x, ws) -> (String.lowercase_ascii t ^ x, ws))
                (fill rest)
          | Phrase.Slot k :: rest ->
              let tails = fill rest in
              let k' = String.lowercase_ascii k in
              List.map (fun (x, ws) -> ("{" ^ k' ^ "}" ^ x, ws)) tails
              @ List.concat_map
                  (fun w ->
                    List.map
                      (fun (x, ws) ->
                        (String.lowercase_ascii w ^ x, (k, w) :: ws))
                      tails)
                  (Option.value (List.assoc_opt k values) ~default:[])
        in
        List.iter
          (fun (v, ws) ->
            (match Hashtbl.find_opt filled v with
            | Some (other, s', ws') when s' <> s && (ws <> [] || ws' <> []) ->
                let k, w = List.hd (ws @ ws') in
                problem line
                  (Printf.sprintf
                     "With %s for {%s}, %s and %s (line %d) read the same, so \
                      a plan could not say which is meant. Reword one, or give \
                      the value another word."
                     (quoted w) k (quoted s) (quoted s') other)
            | _ -> ());
            if not (Hashtbl.mem filled v) then
              Hashtbl.replace filled v (line, s, ws))
          (fill p)
      in
      check f.fline f.yes;
      if f.no <> "" then check f.fline f.no;
      let slots = Phrase.slots (Phrase.of_string f.yes) in
      let times k = List.length (List.filter (( = ) k) slots) in
      List.iter
        (fun k ->
          if times k <> 1 then
            problem f.fline
              (Printf.sprintf
                 "`at most one {%s}` under %s must name a slot that the fact \
                  has once; it has it %s."
                 k (quoted f.yes)
                 (if times k = 0 then "not at all" else "more than once")))
        f.one;
      let limited = List.filter (fun k -> valued k && times k = 1) f.one in
      if f.no = "" && limited = [] then
        problem f.fline
          (Printf.sprintf
             "%s can be stated but not denied. Add under it `not so:` with the \
              sentence that says it is false; a plan needs it to record that \
              the fact was found not to hold. (A fact with `at most one` of a \
              value needs none: another value denies it.)"
             (quoted f.yes));
      (match f.called with
      | None -> ()
      | Some c -> (
          match limited with
          | [ v ] ->
              if
                Phrase.slots (Phrase.of_string c)
                <> List.filter (( <> ) v) slots
              then
                problem f.fline
                  (Printf.sprintf
                     "The name %s must have the slots of %s other than {%s}, \
                      in the same order, so that it names one value."
                     (quoted c) (quoted f.yes) v);
              check f.fline (c ^ " is known");
              (* The sentences a named value brings: none may read as one
                 the domain writes itself. *)
              List.iter
                (fun (cmp : comparison) ->
                  check f.fline (Printf.sprintf "%s %s {%s}" c cmp.words v))
                (comparisons v)
          | _ ->
              problem f.fline
                (Printf.sprintf
                   "%s is given a name for its value, and a name needs exactly \
                    one value to stand for. Add `at most one {SLOT}` for the \
                    value's slot."
                   (quoted f.yes))));
      if
        f.no <> ""
        && Phrase.slots (Phrase.of_string f.yes)
           <> Phrase.slots (Phrase.of_string f.no)
      then
        problem f.fline
          (Printf.sprintf
             "%s and its denial %s do not have the same slots in the same \
              order, so the denial would not be about the same things."
             (quoted f.yes) (quoted f.no));
      if f.about = "" then
        suggestions :=
          Printf.sprintf
            "%s has no `about:`. A line on what it means helps whoever chooses \
             between facts. [line %d]"
            (quoted f.yes) f.fline
          :: !suggestions)
    forms;
  if forms = [] && !errors = [] && !problems = [] then
    problems := [ (0, "The domain has no facts, so a plan could say nothing.") ];
  match List.rev !errors with
  | [] ->
      Ok
        {
          model =
            {
              name = Option.value !name ~default:"";
              summary = !summary;
              kinds;
              values;
              forms;
            };
          problems =
            List.stable_sort
              (fun (a, _) (b, _) -> compare a b)
              (List.rev !problems)
            |> List.map snd;
          suggestions = List.rev !suggestions;
        }
  | errors -> Error (List.sort compare errors)

(** {1 Values} *)

let digit c = c >= '0' && c <= '9'

let scan_date s at =
  let ok i = at + i < String.length s && digit s.[at + i] in
  let dash i = at + i < String.length s && s.[at + i] = '-' in
  if
    ok 0 && ok 1 && ok 2 && ok 3 && dash 4 && ok 5 && ok 6 && dash 7 && ok 8
    && ok 9
    && not (ok 10)
  then
    (* A day that exists. *)
    let num i = int_of_string (String.sub s (at + i) 2) in
    let year = int_of_string (String.sub s at 4) and month = num 5 in
    let leap = (year mod 4 = 0 && year mod 100 <> 0) || year mod 400 = 0 in
    let days =
      match month with
      | 2 -> if leap then 29 else 28
      | 4 | 6 | 9 | 11 -> 30
      | _ -> 31
    in
    if month >= 1 && month <= 12 && num 8 >= 1 && num 8 <= days then
      Some (at + 10)
    else None
  else None

let scan_number s at =
  let n = String.length s in
  let rec digits i = if i < n && digit s.[i] then digits (i + 1) else i in
  let start = if at < n && s.[at] = '-' then at + 1 else at in
  let whole = digits start in
  if whole = start then None
  else if whole + 1 < n && s.[whole] = '.' && digit s.[whole + 1] then
    Some (digits (whole + 1))
  else Some whole

(** Whole days, in figures: no sign and no fraction. *)
let scan_days s at =
  let n = String.length s in
  let rec digits i = if i < n && digit s.[i] then digits (i + 1) else i in
  let stop = digits at in
  if stop = at || (stop < n && (s.[stop] = '.' || s.[stop] = ',')) then None
  else Some stop

(** A number is its value: `1`, `1.0` and `01` are one number, written `1`. *)
let canon_number w =
  match float_of_string_opt w with
  | None -> w
  | Some f ->
      if Float.is_integer f && Float.abs f < 1e15 then Printf.sprintf "%.0f" f
      else
        let t = Printf.sprintf "%.12g" f in
        t

let scan_text s at =
  let n = String.length s in
  if at < n && s.[at] = '"' then
    match String.index_from_opt s (at + 1) '"' with
    | Some j -> Some (j + 1)
    | None -> None
  else None

let order kind a b =
  match kind with
  | "number" -> compare (float_of_string a) (float_of_string b)
  | "text" -> compare a b
  | _ -> compare (String.lowercase_ascii a) (String.lowercase_ascii b)

type named = {
  base : int;  (** the fact form whose one value it names *)
  pos : int;  (** the slot of that value *)
  vkind : string;
  phrase : string;
  keys : int;  (** how many other slots *)
}

type role =
  | Stated
  | Is_known of named
  | Against_value of named * comparison * int
      (** the days' sign: before, none, after *)
  | Against_named of named * comparison * int * named

let rec take n = function
  | x :: rest when n > 0 -> x :: take (n - 1) rest
  | _ -> []

let rec drop n = function _ :: rest when n > 0 -> drop (n - 1) rest | l -> l
let without i l = List.filteri (fun j _ -> j <> i) l

(** The domain a plan is about, from a model. A fact is a form with what fills
    its slots. Beside the forms the document gives, each named value brings
    forms of its own: that it is known, and how it compares. *)
let domain (m : t) : (module Domain.S) =
  let index x l =
    let rec go i = function
      | [] -> 0
      | y :: rest -> if x = y then i else go (i + 1) rest
    in
    go 0 l
  in
  let names =
    List.concat
      (List.mapi
         (fun i (f : form) ->
           let slots = Phrase.slots (Phrase.of_string f.yes) in
           match (f.called, List.filter (is_value m) f.one) with
           | Some phrase, [ v ] ->
               [
                 {
                   base = i;
                   pos = index v slots;
                   vkind = v;
                   phrase;
                   keys = List.length slots - 1;
                 };
               ]
           | _ -> [])
         m.forms)
  in
  let negated c = "is not" ^ String.sub c.words 2 (String.length c.words - 2) in
  (* A date may be compared with a day some days before or after another. *)
  let shifts n = if n.vkind = "date" then [ 0; -1; 1 ] else [ 0 ] in
  let offset = function
    | 0 -> ""
    | s ->
        Printf.sprintf "{days} days %s " (if s < 0 then "before" else "after")
  in
  let made =
    List.concat_map
      (fun n ->
        ( Printf.sprintf "%s is known" n.phrase,
          Printf.sprintf "%s is not known" n.phrase,
          Is_known n )
        :: List.concat_map
             (fun c ->
               List.concat_map
                 (fun s ->
                   ( Printf.sprintf "%s %s %s{%s}" n.phrase c.words (offset s)
                       n.vkind,
                     Printf.sprintf "%s %s %s{%s}" n.phrase (negated c)
                       (offset s) n.vkind,
                     Against_value (n, c, s) )
                   :: List.filter_map
                        (fun o ->
                          if
                            o.vkind <> n.vkind || (o == n && n.keys = 0 && s = 0)
                          then None
                          else
                            Some
                              ( Printf.sprintf "%s %s %s%s" n.phrase c.words
                                  (offset s) o.phrase,
                                Printf.sprintf "%s %s %s%s" n.phrase (negated c)
                                  (offset s) o.phrase,
                                Against_named (n, c, s, o) ))
                        names)
                 (shifts n))
             (comparisons n.vkind))
      names
  in
  let stated = List.length m.forms in
  let roles = Array.of_list (List.map (fun (_, _, r) -> r) made) in
  let role i = if i < stated then Stated else roles.(i - stated) in
  (* The value a name stands for, with the fact that gives it. *)
  let value truths n keys =
    List.find_map
      (fun (i, args) ->
        if i = n.base && without n.pos args = keys then
          Some (List.nth args n.pos, (i, args))
        else None)
      truths
  in
  (* The right side of a comparison, moved by the days its sentence says. *)
  let moved s rest value =
    if s = 0 then (rest, value)
    else
      let days = int_of_float (float_of_string (List.hd rest)) in
      (List.tl rest, Option.map (fun v -> Day.shift v (s * days)) value)
  in
  let sides truths (i, args) =
    match role i with
    | Stated -> None
    | Is_known n -> Some (n, args, value truths n args, None)
    | Against_value (n, c, s) ->
        let keys = take n.keys args and rest = drop n.keys args in
        let v =
          if s = 0 then List.hd rest
          else
            Day.shift (List.nth rest 1)
              (s * int_of_float (float_of_string (List.hd rest)))
        in
        Some (n, keys, value truths n keys, Some (c, Some (v, None), None))
    | Against_named (n, c, s, o) ->
        let keys = take n.keys args and rest = drop n.keys args in
        let others = if s = 0 then rest else List.tl rest in
        let found = value truths o others in
        let _, shifted = moved s rest (Option.map fst found) in
        Some
          ( n,
            keys,
            value truths n keys,
            Some
              ( c,
                (match (shifted, found) with
                | Some v, Some (_, g) -> Some (v, Some g)
                | _ -> None),
                Some (o, others) ) )
  in
  let say n keys = Phrase.render (Phrase.of_string n.phrase) keys in
  (module struct
    let name = m.name
    let summary = m.summary
    let kinds = m.kinds

    type fact = int * string list

    let forms : fact Domain.form list =
      List.mapi
        (fun i (yes, no, about, shown) ->
          Domain.
            {
              yes;
              no;
              about;
              shown;
              make =
                (fun args ->
                  ( i,
                    List.map2
                      (fun k a -> if k = "number" then canon_number a else a)
                      (let ks = Phrase.slots (Phrase.of_string yes) in
                       if List.length ks = List.length args then ks
                       else List.map (fun _ -> "") args)
                      args ));
              args = (fun (j, args) -> if i = j then Some args else None);
            })
        (List.map (fun (f : form) -> (f.yes, denial f, f.about, true)) m.forms
        @ List.map (fun (yes, no, _) -> (yes, no, "", false)) made)

    let words k = List.assoc_opt k m.values

    let scan = function
      | "date" -> Some scan_date
      | "number" -> Some scan_number
      | "text" -> Some scan_text
      | "days" -> Some scan_days
      | _ -> None

    let written k =
      match k with
      | "date" -> Some "A date is a day that exists, written as 2027-04-03."
      | "number" -> Some "A number is written in figures: 95 or 9.5."
      | "text" -> Some "A text is written in quotes."
      | "days" ->
          Some
            "A number of days is whole and written in figures: `3 days \
             before`. For the other direction say `after`."
      | _ ->
          Option.map
            (fun ws ->
              Printf.sprintf "It is one of: %s." (String.concat ", " ws))
            (words k)

    let rivals (i, a) (j, b) =
      i = j && i < stated && a <> b
      &&
      let f = List.nth m.forms i in
      let slots = Phrase.slots (Phrase.of_string f.yes) in
      List.exists
        (fun k ->
          let p = index k slots in
          without p a = without p b)
        f.one

    let derived (i, _) = i >= stated

    let derive truths f =
      match sides truths f with
      | None | Some (_, _, None, _) -> None
      | Some (_, _, Some _, None) -> Some true
      | Some (_, _, Some _, Some (_, None, _)) -> None
      | Some (n, _, Some (v, _), Some (c, Some (w, _), _)) ->
          Some (c.holds (order n.vkind v w))

    let grounds truths f =
      match sides truths f with
      | Some (_, _, Some (_, g), rest) ->
          g
          ::
          (match rest with
          | Some (_, Some (_, Some h), _) -> [ h ]
          | _ -> [])
      | _ -> []

    let states (i, args) =
      match role i with
      | Against_value (n, c, 0) when c == equal ->
          let keys = take n.keys args and v = List.nth args n.keys in
          Some (n.base, take n.pos keys @ [ v ] @ drop n.pos keys)
      | _ -> None

    let value truths (i, args) =
      match role i with
      | Is_known n -> Option.map fst (value truths n args)
      | _ -> None

    let value_kind (i, _) =
      match role i with Is_known n -> Some n.vkind | _ -> None

    let settled_by (i, args) =
      let known n keys =
        let rec find j =
          if j >= Array.length roles then []
          else
            match roles.(j) with
            | Is_known x when x == n -> [ (stated + j, keys) ]
            | _ -> find (j + 1)
        in
        find 0
      in
      match role i with
      | Stated | Is_known _ -> []
      | Against_value (n, _, _) -> known n (take n.keys args)
      | Against_named (n, _, s, o) ->
          known n (take n.keys args)
          @ known o (drop (n.keys + if s = 0 then 0 else 1) args)

    let missing truths f =
      match sides truths f with
      | None -> []
      | Some (n, keys, left, rest) -> (
          (if left = None then [ say n keys ] else [])
          @
          match rest with
          | Some (_, None, Some (o, others)) -> [ say o others ]
          | _ -> [])

    let extra () =
      let b = Buffer.create 256 in
      if m.values <> [] || List.exists (fun (f : form) -> f.one <> []) m.forms
      then (
        Printf.bprintf b
          "\n\
           Kinds of value\n\
          \  date (2027-04-03), number (95 or 9.5), text (in quotes)\n";
        List.iter
          (fun (k, ws) ->
            Printf.bprintf b "  %s: %s\n" k (String.concat ", " ws))
          m.values;
        Printf.bprintf b "\nAt most one at a time\n";
        List.iter
          (fun (f : form) ->
            List.iter
              (fun k -> Printf.bprintf b "  %s: at most one {%s}\n" f.yes k)
              f.one)
          m.forms);
      if names <> [] then (
        Printf.bprintf b
          "\n\
           Values with a name (say `NAME is known`, or compare NAME with a \
           value or another name)\n";
        List.iter
          (fun n ->
            Printf.bprintf b
              "  %s\n      a %s, from: %s\n      compare with: %s\n" n.phrase
              n.vkind (List.nth m.forms n.base).yes
              (String.concat ", "
                 (List.concat_map
                    (fun c ->
                      if c == equal then [ "is"; "is not" ] else [ c.words ])
                    (comparisons n.vkind))))
          names);
      Buffer.contents b
  end)

let count n one many = Printf.sprintf "%d %s" n (if n = 1 then one else many)

(** The report of `vivace check` on a domain. *)
let report (c : checked) : string =
  let b = Buffer.create 256 in
  Printf.bprintf b "%s (a domain): %s, %s\n" c.model.name
    (count (List.length c.model.kinds) "kind of thing" "kinds of thing")
    (count (List.length c.model.forms) "fact" "facts");
  let section heading lines =
    if lines <> [] then (
      Printf.bprintf b "\n%s (%d)\n" heading (List.length lines);
      List.iter (fun m -> Printf.bprintf b "  - %s\n" m) lines)
  in
  section "Problems" c.problems;
  section "Suggestions" c.suggestions;
  Printf.bprintf b "\n%s\n"
    (if c.problems = [] then
       "Sound: every fact can be stated and denied, and no two read alike."
     else
       Printf.sprintf "Not sound: %s to fix."
         (count (List.length c.problems) "problem" "problems"));
  Buffer.contents b
