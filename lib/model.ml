(** A data model as a document: the kinds of thing there are and the forms of
    fact that can be stated about them. Read, checked, and turned into the
    domain a plan is about. See docs/domains/data.md. *)

type form = { fline : int; yes : string; no : string; about : string }

type t = {
  name : string;
  summary : string;
  kinds : Domain.kind list;
  forms : form list;
}

type checked = { model : t; problems : string list; suggestions : string list }

let quoted = Domain.quoted

(** Words that begin a line at the top of a plan, so that no kind may take them
    as its plural. *)
let taken = [ "domain"; "known"; "rules"; "kinds"; "facts"; "about" ]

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
  let kinds = ref [] and forms = ref [] in
  let kind line s =
    let singular, plural =
      match String.index_opt s '(' with
      | Some i when s.[String.length s - 1] = ')' ->
          ( String.trim (String.sub s 0 i),
            String.trim (String.sub s (i + 1) (String.length s - i - 2)) )
      | _ -> (s, s ^ "s")
    in
    if singular = "" || plural = "" then
      err line
        (Printf.sprintf
           "I can't read %s as a kind. Write its name, and its plural in \
            brackets if it is not the name with an s: `person (people)`."
           (quoted s))
    else (
      if
        List.exists
          (fun (k : Domain.kind) ->
            k.singular = singular || k.plural = plural || k.singular = plural
            || k.plural = singular)
          !kinds
      then
        problem line
          (Printf.sprintf
             "The kind %s, or its plural %s, is given twice. Each kind needs \
              its own two words."
             (quoted singular) (quoted plural))
      else kinds := !kinds @ [ Domain.{ singular; plural } ];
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
    List.iter
      (fun (c : Source.node) ->
        (if c.children <> [] then
           let (g : Source.node) = List.hd c.children in
           err g.line "Nothing belongs under this line.");
        match key c.text with
        | Some ("about", v) -> about := v
        | Some ("not so", v) -> no := Some (c.line, v)
        | _ ->
            err c.line
              (Printf.sprintf
                 "I don't understand %s under a fact. A fact can have `about: \
                  what it means` and `not so: the sentence that denies it`. A \
                  new fact starts at the same indent as the fact above."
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
    if well n.line n.text then
      match !no with
      | None ->
          problem n.line
            (Printf.sprintf
               "%s can be stated but not denied. Add under it `not so:` with \
                the sentence that says it is false; a plan needs it to record \
                that the fact was found not to hold."
               (quoted n.text))
      | Some (line, no) ->
          if well line no then
            forms :=
              !forms @ [ { fline = n.line; yes = n.text; no; about = !about } ]
  in
  List.iter
    (fun (n : Source.node) ->
      match key n.text with
      | Some ("domain", v) when v <> "" -> name := Some v
      | Some ("about", v) -> summary := v
      | Some ("kinds", v) ->
          List.iter (kind n.line) (commas v);
          List.iter
            (fun (c : Source.node) -> List.iter (kind c.line) (commas c.text))
            n.children
      | Some ("facts", "") -> List.iter form n.children
      | Some ("facts", _) ->
          err n.line "Each fact goes on its own line, indented under `facts:`."
      | _ ->
          err n.line
            (Printf.sprintf
               "I don't understand %s at the top of a domain. The top can \
                hold: `domain: NAME`, `about:`, `kinds:`, `facts:`."
               (quoted n.text)))
    nodes;
  if !name = None && !errors = [] then
    err 1 "A domain starts with its name: `domain: NAME`.";
  let kinds = !kinds and forms = !forms in
  let known k = List.exists (fun (x : Domain.kind) -> x.singular = k) kinds in
  let seen = Hashtbl.create 16 in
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
                    (%s). Correct it, or add the kind to `kinds:`."
                   (quoted s) (quoted k)
                   (if kinds = [] then "it has none"
                    else
                      String.concat ", "
                        (List.map (fun (k : Domain.kind) -> k.singular) kinds))))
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
        (match Hashtbl.find_opt seen (shape s) with
        | Some other ->
            problem line
              (Printf.sprintf
                 "%s reads the same as the sentence on line %d, so a plan \
                  could not say which is meant. Reword one of them."
                 (quoted s) other)
        | None -> ());
        Hashtbl.replace seen (shape s) line
      in
      check f.fline f.yes;
      check f.fline f.no;
      if
        Phrase.slots (Phrase.of_string f.yes)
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

(** The domain a plan is about, from a model. A fact is a form with the names
    that fill its slots. *)
let domain (m : t) : (module Domain.S) =
  (module struct
    let name = m.name
    let summary = m.summary
    let kinds = m.kinds

    type fact = int * string list

    let forms : fact Domain.form list =
      List.mapi
        (fun i (f : form) ->
          Domain.
            {
              yes = f.yes;
              no = f.no;
              about = f.about;
              make = (fun args -> (i, args));
              args = (fun (j, args) -> if i = j then Some args else None);
            })
        m.forms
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
