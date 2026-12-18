include Data_model

(** How `today`, written bare as the value of a comparison, is kept in a
    condition in words: the day the example set says it is. In quotes it is the
    text. *)
let today_mark = "\001today"

let value v =
  if unquote v = v && lower (String.trim v) = "today" then today_mark
  else unquote v

let rec uses_today = function
  | And (a, b) | Or (a, b) -> uses_today a || uses_today b
  | Not a -> uses_today a
  | Atom (_, _, v, _) -> v = today_mark

let rec parse_cond s : (cond, string) result =
  let s = String.trim s in
  let join mk parts =
    List.fold_left
      (fun acc p ->
        match (acc, parse_cond p) with
        | Error m, _ | _, Error m -> Error m
        | Ok None, Ok c -> Ok (Some c)
        | Ok (Some a), Ok c -> Ok (Some (mk a c)))
      (Ok None) parts
    |> Result.map Option.get
  in
  match split_top " or " s with
  | _ :: _ :: _ as parts -> join (fun a b -> Or (a, b)) parts
  | _ -> (
      match split_top " and " s with
      | _ :: _ :: _ as parts -> join (fun a b -> And (a, b)) parts
      | _ -> (
          let n = String.length s in
          if s = "" then Error "A condition is missing."
          else if starts "not " s then
            Result.map (fun c -> Not c) (parse_cond (after "not" s))
          else if s.[0] = '(' && s.[n - 1] = ')' then
            parse_cond (String.sub s 1 (n - 2))
          else
            let left, cmp_rest =
              match split_top " is " s with
              | l :: (_ :: _ as r) -> (l, Some (`Is, String.concat " is " r))
              | _ -> (
                  match split_top " includes " s with
                  | l :: (_ :: _ as r) ->
                      (l, Some (`Has, String.concat " includes " r))
                  | _ -> (s, None))
            in
            let path =
              let rec cut x =
                match String.index_opt x '\'' with
                | Some i
                  when i + 2 < String.length x
                       && x.[i + 1] = 's'
                       && x.[i + 2] = ' ' ->
                    String.trim (String.sub x 0 i)
                    :: cut (String.sub x (i + 3) (String.length x - i - 3))
                | _ -> [ String.trim x ]
              in
              cut left
            in
            match cmp_rest with
            | None ->
                Error
                  (Printf.sprintf
                     "I can't read %s as a condition. Write `FIELD is VALUE`, \
                      `FIELD is before DATE`, `FIELD is more than NUMBER`, \
                      `FIELD is missing`, `FIELD includes VALUE`; join with \
                      `and`, `or`, `not`, and brackets."
                     (quoted s))
            | Some (`Has, v) when unquote v = v && String.contains v ',' ->
                Error
                  (Printf.sprintf
                     "%s has a comma in it. A value with a comma is written in \
                      quotes (`includes \"a, b\"`); to ask for two values, ask \
                      twice (`X includes a and X includes b`)."
                     (quoted v))
            | Some (`Has, v) -> Ok (Atom (path, Includes, value v, None))
            | Some (`Is, r) -> (
                let pre =
                  [
                    ("not missing", Given);
                    ("missing", Missing);
                    ("given", Given);
                    ("empty", Empty);
                  ]
                in
                match List.assoc_opt (lower r) pre with
                | Some c -> Ok (Atom (path, c, "", None))
                | None -> (
                    if lower r = "not empty" then
                      Ok (Not (Atom (path, Empty, "", None)))
                    else if starts "one of " r || starts "not one of " r then
                      let no = starts "not " r in
                      let words =
                        commas (after (if no then "not one of" else "one of") r)
                      in
                      match
                        List.map (fun w -> Atom (path, Eq, value w, None)) words
                      with
                      | [] -> Error "`is one of` needs its values, with commas."
                      | a :: rest ->
                          let any =
                            List.fold_left (fun x y -> Or (x, y)) a rest
                          in
                          Ok (if no then Not any else any)
                    else
                      let forms =
                        [
                          ("not ", Ne);
                          ("on or before ", On_before);
                          ("on or after ", On_after);
                          ("before ", Before);
                          ("after ", After);
                          ("more than ", More);
                          ("less than ", Less);
                          ("at least ", At_least);
                          ("at most ", At_most);
                        ]
                      in
                      match List.find_opt (fun (w, _) -> starts w r) forms with
                      | Some (w, c) ->
                          let v = after (String.trim w) r in
                          Ok
                            (Atom
                               ( path,
                                 c,
                                 value v,
                                 if unquote v = v then Some r else None ))
                      | None when unquote r = r && String.contains r ',' ->
                          Error
                            (Printf.sprintf
                               "%s has a comma in it. A value with a comma is \
                                written in quotes; for any of several values \
                                write `is one of A, B`."
                               (quoted r))
                      | None -> Ok (Atom (path, Eq, value r, None))))))

let rec cond_faults records (r : record) = function
  | And (a, b) | Or (a, b) -> cond_faults records r a @ cond_faults records r b
  | Not a -> cond_faults records r a
  | Atom (path, cmp, v, bare) -> (
      match resolve records r path with
      | Error m -> [ m ]
      | Ok g
        when match (bare, Data_model.bare g.ty) with
             | Some whole, Simple (One_of ws) ->
                 List.mem (lower whole) (List.map lower ws)
             | _ -> false ->
          (* Both a word of the language and a value of this field (D49). *)
          let whole = Option.get bare in
          let word =
            String.trim
              (String.sub whole 0 (String.length whole - String.length v))
          in
          [
            Printf.sprintf
              "`is %s` can be read two ways: %s is one of the values of %s, \
               and `%s` is also a word of the language. Nothing is chosen \
               between them. For the value write `is \"%s\"`; for the other \
               write `is %s \"%s\"`."
              whole (quoted whole)
              (quoted (String.concat "\'s " path))
              word whole word v;
          ]
      | Ok g when v = today_mark -> (
          (* `today`, bare: the day, and so asked of a date only (D49). *)
          let what = quoted (String.concat "\'s " path) in
          match (Data_model.bare g.ty, cmp) with
          | Simple Date, (Eq | Ne | Before | After | On_before | On_after) -> []
          | Simple (One_of ws), _ when List.mem "today" (List.map lower ws) ->
              [
                Printf.sprintf
                  "`today` can be read two ways here: it is the day, a word of \
                   the language, and one of the values of %s. Nothing is \
                   chosen between them. For the value write \"today\"."
                  what;
              ]
          | t, _ ->
              [
                Printf.sprintf
                  "`today` is the day it is, a date, and %s is %s. For the \
                   text, write \"today\"."
                  what (held records t);
              ])
      | Ok g -> (
          let what = quoted (String.concat "\'s " path) in
          let t = Data_model.bare g.ty in
          let wrong need =
            let h = held records t in
            [
              Printf.sprintf "%s %s; %s." what
                (if starts "points " h then h else "is " ^ h)
                need;
            ]
          in
          match cmp with
          | Missing | Given ->
              if g.optional then []
              else
                [
                  Printf.sprintf
                    "%s is never missing: its type does not say `if any`." what;
                ]
          | Empty -> (
              match t with
              | List _ | Set _ | Map _ | Back _ -> []
              | _ -> wrong "`is empty` is asked of a list, a set or a map")
          | Includes -> (
              match t with
              | Back _ -> []
              | List e | Set e ->
                  Option.to_list (literal_fault ("Each of " ^ what) e v)
              | _ -> wrong "`includes` is asked of a list or a set")
          | Before | After | On_before | On_after -> (
              match t with
              | Simple Date -> Option.to_list (literal_fault what t v)
              | _ -> wrong "`before` and `after` are asked of a date")
          | More | Less | At_least | At_most -> (
              match t with
              | Simple Number -> Option.to_list (literal_fault what t v)
              | _ -> wrong "`more than` and `less than` are asked of a number")
          | Eq | Ne -> (
              match t with
              | Simple _ ->
                  List.map
                    (fun m ->
                      match t with
                      | Simple Number ->
                          m
                          ^ " A number is compared with `is more than`, `is \
                             less than`, `is at least`, `is at most`."
                      | Simple Date ->
                          m
                          ^ " A date is compared with `is before`, `is after`, \
                             `is on or before`, `is on or after`."
                      | _ -> m)
                    (Option.to_list (literal_fault what t v))
              | Record n when keyed records n -> []
              | _ ->
                  wrong
                    "`is` compares a simple value or a record that is pointed \
                     to; ask about one of its fields (`FIELD\'s FIELD`)")))

(** A question: `loans`, `loans where CONDITION`, `how many loans ...`. *)
let words_query records text : (query, string) result =
  let s = String.trim text in
  let counting = starts "how many " s in
  let s = if counting then after "how many" s else s in
  let what, cond =
    match split_top " where " s with
    | w :: (_ :: _ as c) -> (w, Some (String.concat " where " c))
    | _ -> (s, None)
  in
  match find_record records (strip_article what) with
  | None ->
      Error
        (Printf.sprintf
           "A question asks for records of one type: `%s`, `%s where \
            CONDITION`, `how many %s`. %s is not a record of this model.%s Its \
            records: %s."
           (match records with r :: _ -> r.plural | [] -> "loans")
           (match records with r :: _ -> r.plural | [] -> "loans")
           (match records with r :: _ -> r.plural | [] -> "loans")
           (quoted what)
           (closest what (List.map (fun r -> r.plural) records))
           (String.concat ", " (List.map (fun r -> r.plural) records)))
  | Some r -> (
      match cond with
      | None -> Ok { counting; of_type = r.rname; cond = None; plain = None }
      | Some c -> (
          match parse_cond c with
          | Error m -> Error m
          | Ok c -> (
              match cond_faults records r c with
              | m :: _ -> Error m
              | [] ->
                  Ok
                    { counting; of_type = r.rname; cond = Some c; plain = None }
              )))

(** A question, in either written form (D51, 4): in words, or in the plain form
    (`loans where returned on = missing`, `count(loans where ...)`). Words are
    tried first; a text both forms read (`loans`, `... is missing`) means the
    same in each. *)
let rec parse_query ?(meanings = []) records text : (query, string) result =
  (* A fact by its words in it: the question is of the plain form. *)
  let with_facts =
    if meanings = [] then None
    else
      let d : t =
        {
          name = "";
          domain = None;
          summary = "";
          records;
          questions = [];
          meanings;
          operations = [];
          repos = [];
          examples = [];
        }
      in
      match Expr.expand d text with
      | Ok t when t <> text -> Some (Ok t)
      | Ok _ -> None
      | Error m -> Some (Error m)
  in
  match with_facts with
  | Some (Error m) -> Error m
  | Some (Ok t) -> (
      match parse_query records t with
      | Ok q -> Ok q
      | Error m ->
          Error
            (Printf.sprintf
               "%s With each fact given its meaning, this reads: %s" m t))
  | None -> parse_plainly records text

and parse_plainly records text : (query, string) result =
  let meanings = [] in
  match words_query records text with
  | Ok q -> Ok q
  | Error in_words
    when not
           (List.exists (String.contains text) [ '='; '<'; '>'; '('; '.'; '!' ])
    ->
      (* Nothing of the plain form in it: it is in words, and wrong there. *)
      let t = " " ^ lower text ^ " " in
      let has w =
        let k = String.length w in
        let rec go i =
          i + k <= String.length t && (String.sub t i k = w || go (i + 1))
        in
        go 0
      in
      Error
        (if has " this " || has " that is " || has " that are " then
           in_words
           ^ " A fact about the record at hand (`this is ...`) stands in the \
              plain form: `RECORDS where this ...`, `count(RECORDS where this \
              ...)`."
         else in_words)
  | Error in_words -> (
      let d =
        {
          name = "";
          domain = None;
          summary = "";
          records;
          questions = [];
          meanings;
          operations = [];
          repos = [];
          examples = [];
        }
      in
      (* A fact of the domain by its words, about the record at hand
         (`repair jobs where this is finished`), stands for its meaning. *)
      let text, fact_fault =
        match Expr.expand d text with
        | Ok t -> (t, None)
        | Error m -> (text, Some m)
      in
      let looks_plain =
        List.exists (String.contains text) [ '='; '<'; '>'; '('; '.'; '!' ]
      in
      let rows counting = function
        | Expr.Rows (p, c) -> (
            match Expr.plural_record d p with
            | None -> Error (Expr.no_records d p)
            | Some r -> (
                match snd (Expr.check d [] None (Expr.Rows (p, c))) with
                | m :: _ -> Error m
                | [] ->
                    Ok
                      {
                        counting;
                        of_type = r.rname;
                        cond = None;
                        plain = Option.map Expr.written c;
                      }))
        | _ ->
            Error
              "A question in the plain form asks for records: `RECORDS where \
               CONDITION`, or `count(RECORDS where CONDITION)`."
      in
      let wordy =
        let t = " " ^ String.lowercase_ascii text ^ " " in
        List.exists
          (fun w ->
            let k = String.length w in
            let rec go i =
              i + k <= String.length t && (String.sub t i k = w || go (i + 1))
            in
            go 0)
          [
            " is before ";
            " is after ";
            " is on or ";
            " is more than ";
            " is less than ";
            " is at least ";
            " is at most ";
            " is given ";
            " how many ";
          ]
      in
      let fail m =
        Error
          (if not looks_plain then in_words
           else if wordy then
             Printf.sprintf
               "%s is partly in words (as `is before`, `is more than`, `how \
                many`) and partly in the plain form (as `=`, `<`, `.`, \
                `count(...)`). A question is in one or the other. Read as the \
                plain form: %s"
               (quoted text) m
           else m)
      in
      match (fact_fault, Expr.parse (String.trim text)) with
      | Some m, _ -> Error m
      | None, Ok (Expr.Count x) -> (
          match rows true x with Ok q -> Ok q | Error m -> fail m)
      | None, Ok e -> (
          match rows false e with Ok q -> Ok q | Error m -> fail m)
      | None, Error m -> fail m)

(** Whether a question speaks of `today`. *)
let asks_today (q : query) =
  Option.fold ~none:false ~some:uses_today q.cond
  ||
  match Option.map Expr.parse q.plain with
  | Some (Ok e) -> Expr.mentions_today e
  | _ -> false

(** A condition in words, as the tree every written form of a condition is read
    to (D47, D48). The left of a comparison is a field of the record, by the way
    to it; the right is a value written out, never a field. *)
let rec to_expr : cond -> Expr.t = function
  | And (a, b) -> Expr.And (to_expr a, to_expr b)
  | Or (a, b) -> Expr.Or (to_expr a, to_expr b)
  | Not a -> Expr.Not (to_expr a)
  | Atom (path, cmp, lit, _) -> (
      let l =
        match path with
        | [] -> Expr.Missing
        | f :: rest ->
            List.fold_left (fun e g -> Expr.Dot (e, g)) (Expr.Word f) rest
      in
      let v = if lit = today_mark then Expr.Today else Expr.Text lit in
      match cmp with
      | Eq -> Expr.Cmp ("=", l, v)
      | Ne -> Expr.Cmp ("!=", l, v)
      | Before | Less -> Expr.Cmp ("<", l, v)
      | After | More -> Expr.Cmp (">", l, v)
      | On_before | At_most -> Expr.Cmp ("<=", l, v)
      | On_after | At_least -> Expr.Cmp (">=", l, v)
      | Missing -> Expr.Is_missing l
      | Given -> Expr.Not (Expr.Is_missing l)
      | Empty -> Expr.Is_empty l
      | Includes -> Expr.Includes (l, v))

(** A question by its name inside another, in the plain form (D52, 4): where
    records are asked for, at the start or straight after `count(` or `exists(`,
    and followed by the end, `)` or `where`. The name stands for the records it
    finds. *)
let with_questions records (questions : (string * string * query) list) text :
    (string, string) result =
  let n = String.length text in
  let low = lower text in
  let at i w =
    i + String.length w <= n && String.sub low i (String.length w) = w
  in
  let names =
    List.sort
      (fun (a, _, _) (b, _, _) -> compare (String.length b) (String.length a))
      questions
  in
  (* Where the brackets opened before [i] close, or the end. *)
  let close_from i =
    let rec go j depth =
      if j >= n then n
      else
        match text.[j] with
        | '(' -> go (j + 1) (depth + 1)
        | ')' -> if depth = 0 then j else go (j + 1) (depth - 1)
        | _ -> go (j + 1) depth
    in
    go i 0
  in
  let rec from i acc =
    if i >= n then Ok (String.concat "" (List.rev acc))
    else
      let starts_here =
        i = 0
        || List.exists
             (fun w ->
               let k = String.length w in
               i >= k && String.sub low (i - k) k = w)
             [ "count("; "exists(" ]
      in
      let found =
        if not starts_here then None
        else
          List.find_opt
            (fun (name, _, _) ->
              let k = String.length name in
              at i (lower name)
              && (i + k = n || text.[i + k] = ')' || at (i + k) " where "))
            names
      in
      match found with
      | None -> from (i + 1) (String.make 1 text.[i] :: acc)
      | Some (name, _, q) -> (
          let k = String.length name in
          match find_record records q.of_type with
          | None -> from (i + 1) (String.make 1 text.[i] :: acc)
          | Some r ->
              if q.counting then
                Error
                  (Printf.sprintf
                     "The question %s is a number (`how many`), not records, \
                      so nothing can be asked of it."
                     (quoted name))
              else if
                List.exists
                  (fun (x : record) ->
                    List.exists
                      (fun (f : field) -> lower f.fname = lower name)
                      x.fields)
                  records
              then
                Error
                  (Printf.sprintf
                     "%s can be read two ways here: as the question of that \
                      name, and as a field. Nothing is chosen between them."
                     (quoted name))
              else
                let own =
                  match (q.cond, q.plain) with
                  | Some c, _ -> Some (Expr.written (to_expr c))
                  | None, p -> p
                in
                if at (i + k) " where " then
                  let j = close_from (i + k + 7) in
                  let more = String.sub text (i + k + 7) (j - i - k - 7) in
                  let cond =
                    match own with
                    | Some c -> "(" ^ c ^ ") and (" ^ more ^ ")"
                    | None -> more
                  in
                  from j ((r.plural ^ " where " ^ cond) :: acc)
                else
                  from (i + k)
                    ((match own with
                     | Some c -> r.plural ^ " where " ^ c
                     | None -> r.plural)
                    :: acc))
  in
  if questions = [] then Ok text else from 0 []

(** The records a question finds: worked out on the one tree. *)
let run ?today records (rows : (string * row list) list) (q : query) : row list
    =
  let r = Option.get (find_record records q.of_type) in
  let d =
    {
      name = "";
      domain = None;
      summary = "";
      records;
      questions = [];
      meanings = [];
      operations = [];
      repos = [];
      examples = [];
    }
  in
  let all = Option.value ~default:[] (List.assoc_opt q.of_type rows) in
  match
    match (q.cond, q.plain) with
    | Some c, _ -> Some (to_expr c)
    | None, Some t -> Result.to_option (Expr.parse t)
    | None, None -> None
  with
  | None -> all
  | Some e ->
      List.filter
        (fun (row : row) ->
          match
            Expr.eval_truth
              {
                d;
                st = rows;
                slots =
                  [
                    ( Expr.this_slot r.rname,
                      (Record r.rname, Some (One (key_text r row.values))) );
                  ];
                today;
                row = Some (r, row.values);
              }
              e
          with
          | Ok b -> b
          | Error _ -> false)
        all

(** The answer on one line: a count, or what identifies each record found. *)
let answer ?today records rows (q : query) =
  let found = run ?today records rows q in
  let r = Option.get (find_record records q.of_type) in
  if q.counting then string_of_int (List.length found)
  else if found = [] then "none"
  else
    String.concat ", "
      (List.map (fun (row : row) -> key_text r row.values) found)

let read ?kinds ?fact text : (checked, (int * string) list) result =
  let errors = ref [] in
  let err line m = errors := (line, m) :: !errors in
  let problems = ref [] and opens = ref [] and suggestions = ref [] in
  let at line m = Printf.sprintf "%s [line %d]" m line in
  let problem line m = problems := (line, at line m) :: !problems in
  (* A line that may stand once is a problem when it stands twice: the last
     is not taken over the first. *)
  let once (nodes : Source.node list) keys =
    List.iter
      (fun key ->
        match
          List.filter
            (fun (n : Source.node) ->
              let t = String.lowercase_ascii (String.trim n.text) in
              let k = String.length key in
              String.length t >= k && String.sub t 0 k = key)
            nodes
        with
        | first :: second :: _ ->
            problem second.line
              (Printf.sprintf
                 "`%s` is written twice here (also on line %d). It is said \
                  once: neither line is taken over the other."
                 key first.line)
        | _ -> ())
      keys
  in
  let still line m = opens := (line, at line m) :: !opens in
  let suggest line m = suggestions := (line, at line m) :: !suggestions in
  let nodes =
    try Source.parse text
    with Source.Error (line, m) ->
      err line m;
      []
  in
  let name = ref None and summary = ref "" and domain = ref None in
  (* The record types are named first: a field may be of a type written
     further down. *)
  let heading (n : Source.node) =
    let t = n.text in
    if ends_with " has:" t && (starts "a " t || starts "an " t) then
      let body =
        strip_article (String.trim (String.sub t 0 (String.length t - 5)))
      in
      match String.index_opt body '(' with
      | Some i when body.[String.length body - 1] = ')' ->
          Some
            ( String.trim (String.sub body 0 i),
              String.trim (String.sub body (i + 1) (String.length body - i - 2))
            )
      | _ -> Some (body, body ^ "s")
    else None
  in
  let named =
    List.filter_map
      (fun (n : Source.node) ->
        Option.map
          (fun (s, p) ->
            {
              rname = s;
              plural = p;
              rline = n.line;
              about = "";
              record_of = None;
              fields = [];
              key = [];
              also = [];
            })
          (heading n))
      nodes
  in
  let rec ty line s : ty =
    let s = strip_article (String.trim s) in
    match undecided s with
    | Some note -> Open note
    | None -> (
        let l = lower s in
        let simple =
          match l with
          | "text" | "texts" -> Some Text
          | "number" | "numbers" -> Some Number
          | "date" | "dates" -> Some Date
          | "yes or no" -> Some Yes_no
          | _ ->
              if starts "one of " s || l = "one of" then
                Some (One_of (commas (after "one of" s)))
              else None
        in
        match simple with
        | Some (One_of []) ->
            problem line "`one of` needs its words: `one of good, worn`.";
            Bad
        | Some t -> Simple t
        | None -> (
            if starts "every " s && System.places "whose" (lower s) <> [] then (
              (* `every bicycle whose owner is this customer` *)
              let i = List.hd (System.places "whose" (lower s)) in
              let n = String.trim (String.sub s 6 (i - 6)) in
              let rest = String.sub s (i + 7) (String.length s - i - 7) in
              match
                (find_record named n, System.places "is this" (" " ^ lower rest))
              with
              | Some r, j :: _ ->
                  Back
                    ( r.rname,
                      String.trim (String.sub rest 0 j),
                      String.trim
                        (String.sub rest (j + 8) (String.length rest - j - 8))
                    )
              | None, _ ->
                  problem line
                    (Printf.sprintf "There is no record %s here.%s" (quoted n)
                       (closest n (List.map (fun r -> r.rname) named)));
                  Bad
              | _ ->
                  problem line
                    "The other way along a pointer is written `every RECORD \
                     whose FIELD is this RECORD`, as `every bicycle whose \
                     owner is this customer`.";
                  Bad)
            else if starts "immutable " s then
              Frozen (ty line (after "immutable" s))
            else if starts "private copy of " s || starts "private copies of " s
            then (
              let n =
                strip_article
                  (after
                     (if starts "private copy of " s then "private copy of"
                      else "private copies of")
                     s)
              in
              match find_record named n with
              | Some r -> Private r.rname
              | None ->
                  problem line
                    (Printf.sprintf
                       "A private copy is of a record, and there is no record \
                        %s here.%s"
                       (quoted n)
                       (closest n (List.map (fun r -> r.rname) named)));
                  Bad)
            else if starts "list of " s then List (ty line (after "list of" s))
            else if starts "set of " s then Set (ty line (after "set of" s))
            else if starts "map from " s then (
              match System.places "to" (lower s) with
              | i :: _ ->
                  let k = String.sub s 9 (i - 9) in
                  let v = String.sub s (i + 4) (String.length s - i - 4) in
                  Map (ty line k, ty line v)
              | [] ->
                  problem line "A map is written `a map from KEY to VALUE`.";
                  Bad)
            else
              match find_record named s with
              | Some r -> Record r.rname
              | None ->
                  problem line
                    (Printf.sprintf
                       "%s is not a type. A type is text, number, date, yes or \
                        no, one of WORDS, a record written in this document \
                        (%s), a private copy of one of those records, or a \
                        list of, a set of or a map from any of these. After a \
                        type may stand `, if any`, `, unique` and `, \
                        immutable`.%s"
                       (quoted s)
                       (match named with
                       | [] -> "there are none yet"
                       | _ ->
                           String.concat ", "
                             (List.map (fun r -> r.rname) named))
                       (closest s (List.map (fun r -> r.rname) named)));
                  Bad))
  in
  let field (c : Source.node) : field option =
    match colon c.text with
    | f, None ->
        err c.line
          (Printf.sprintf
             "A field is written `NAME: TYPE`, and %s has no colon." (quoted f));
        None
    | "", _ ->
        err c.line "A name is missing before the colon.";
        None
    | f, Some rest ->
        (match c.children with
        | g :: _ -> err g.line "Nothing belongs under a field."
        | [] -> ());
        let cut w rest =
          if ends_with w rest then
            ( true,
              String.trim
                (String.sub rest 0 (String.length rest - String.length w)) )
          else (false, rest)
        in
        let rest =
          let l = lower rest in
          let find w =
            let n = String.length w in
            let rec go i =
              if i + n > String.length l then None
              else if String.sub l i n = w then Some i
              else go (i + 1)
            in
            go 0
          in
          match (find ", removed with ", find ", cleared when ") with
          | None, None -> rest
          | Some i, _ | None, Some i ->
              problem c.line
                "What happens to other records when one is removed is no \
                 longer said on a field. A record that exists only while \
                 another does `belongs to` it (`owner: belongs to a customer`) \
                 and is removed with it; anything else is a rule of the \
                 business, and an example states the removals one after \
                 another.";
              String.sub rest 0 i
        in
        let numbered, rest =
          let l = lower rest and w = ", numbered from " in
          let n = String.length w in
          let rec go i =
            if i + n > String.length l then None
            else if String.sub l i n = w then Some i
            else go (i + 1)
          in
          match go 0 with
          | None -> (None, rest)
          | Some i ->
              let stop =
                match String.index_from_opt rest (i + n) ',' with
                | Some j -> j
                | None -> String.length rest
              in
              let first =
                String.trim (String.sub rest (i + n) (stop - i - n))
              in
              let k = String.length first in
              if k = 0 || not (first.[k - 1] >= '0' && first.[k - 1] <= '9')
              then
                problem c.line
                  (Printf.sprintf
                     "`numbered from` gives the first value, which ends in a \
                      number, as `numbered from J-1`; %s does not."
                     (quoted first));
              ( Some first,
                String.sub rest 0 i
                ^ String.sub rest stop (String.length rest - stop) )
        in
        let rec tails (o, u, i) rest =
          let o', rest = cut ", if any" rest in
          let u', rest = cut ", unique" rest in
          let i', rest = cut ", immutable" rest in
          if o' || u' || i' then tails (o || o', u || u', i || i') rest
          else ((o, u, i), rest)
        in
        let (optional, unique, immutable), rest =
          tails (false, false, false) rest
        in
        let belongs, rest =
          if starts "belongs to " rest then (true, after "belongs to" rest)
          else (false, rest)
        in
        let rest = strip_article rest in
        let immutable, rest =
          if starts "immutable " rest then (
            problem c.line
              (Printf.sprintf
                 "`immutable` is written after the type: `%s: %s, immutable`." f
                 (article (after "immutable" rest)));
            (true, after "immutable" rest))
          else (immutable, rest)
        in
        if rest = "" then (
          still c.line
            (Printf.sprintf "The field %s has no type yet." (quoted f));
          Some
            {
              fname = f;
              fline = c.line;
              ty = Open "";
              optional;
              immutable;
              unique;
              belongs;
              numbered;
            })
        else
          Some
            {
              fname = f;
              fline = c.line;
              ty =
                (let t = ty c.line rest in
                 (match (numbered, bare t) with
                 | Some _, Simple (Text | Number) | None, _ -> ()
                 | Some _, _ ->
                     problem c.line
                       (Printf.sprintf
                          "`numbered from` is said of a text or a number, and \
                           %s is neither."
                          (quoted f)));
                 t);
              optional;
              immutable;
              unique;
              belongs;
              numbered;
            }
  in
  let records = ref [] in
  let record (n : Source.node) (base : record) =
    let about = ref "" and of_kind = ref None and key = ref [] in
    let fields = ref [] and also = ref [] in
    once n.children [ "about:"; "record of:" ];
    List.iter
      (fun (c : Source.node) ->
        if starts "about:" c.text then about := after "about:" c.text
        else if starts "record of:" c.text then
          of_kind := Some (c.line, strip_article (after "record of:" c.text))
        else if starts "told apart by:" c.text then
          err c.line "`told apart by:` is now written `identified by:`."
        else if starts "identified by:" c.text then
          let ks =
            List.map
              (fun k -> (c.line, k))
              (commas (after "identified by:" c.text))
          in
          if !key = [] then key := ks else also := !also @ [ ks ]
        else
          match field c with
          | None -> ()
          | Some f ->
              if List.exists (fun g -> lower g.fname = lower f.fname) !fields
              then
                problem c.line
                  (Printf.sprintf "%s has two fields named %s."
                     (article base.rname) (quoted f.fname))
              else fields := !fields @ [ f ])
      n.children;
    List.iter
      (fun (line, k) ->
        match List.find_opt (fun f -> lower f.fname = lower k) !fields with
        | None ->
            problem line
              (Printf.sprintf
                 "%s is identified by %s, which is not one of its fields.%s"
                 (String.capitalize_ascii (article base.rname))
                 (quoted k)
                 (closest k (List.map (fun f -> f.fname) !fields)))
        | Some f when f.optional ->
            problem line
              (Printf.sprintf
                 "%s is identified by %s, which may be missing (`if any`). \
                  What identifies a record must always be there."
                 (String.capitalize_ascii (article base.rname))
                 (quoted k))
        | Some _ -> ())
      !key;
    (match (!of_kind, kinds) with
    | None, _ -> ()
    | Some (line, _), None ->
        problem line
          "`record of:` names a kind of the domain, and this document names no \
           domain. Add `domain: NAME` near the top."
    | Some (line, k), Some (Ok ks) ->
        if
          not
            (List.exists
               (fun (d : Domain.kind) ->
                 lower d.singular = lower k || lower d.plural = lower k)
               ks)
        then
          problem line
            (Printf.sprintf "The domain has no kind %s. Its kinds: %s.%s"
               (quoted k)
               (String.concat ", "
                  (List.map (fun (d : Domain.kind) -> d.singular) ks))
               (closest k (List.map (fun (d : Domain.kind) -> d.singular) ks)))
    | Some _, Some (Error _) -> ());
    List.iter
      (fun (line, k) ->
        if not (List.exists (fun f -> lower f.fname = lower k) !fields) then
          problem line
            (Printf.sprintf
               "%s is identified by %s, which is not one of its fields.%s"
               (String.capitalize_ascii (article base.rname))
               (quoted k)
               (closest k (List.map (fun f -> f.fname) !fields))))
      (List.concat !also);
    let named_fields ks =
      List.filter_map
        (fun (_, k) ->
          Option.map
            (fun f -> f.fname)
            (List.find_opt (fun f -> lower f.fname = lower k) !fields))
        ks
    in
    if !fields = [] then
      still n.line
        (Printf.sprintf "%s has no fields yet."
           (String.capitalize_ascii (article base.rname)));
    if List.exists (fun r -> lower r.rname = lower base.rname) !records then
      problem n.line
        (Printf.sprintf "The record %s is written twice." (quoted base.rname))
    else if
      List.exists
        (fun r ->
          List.exists
            (fun a -> List.mem a [ lower r.rname; lower r.plural ])
            [ lower base.rname; lower base.plural ])
        !records
    then
      problem n.line
        (let r =
           List.find
             (fun r ->
               List.exists
                 (fun a -> List.mem a [ lower r.rname; lower r.plural ])
                 [ lower base.rname; lower base.plural ])
             !records
         in
         Printf.sprintf
           "%s (%s) and %s (%s) share a name, so a text that says it could \
            mean either. Give one another plural in brackets: `a NAME (PLURAL) \
            has:`."
           (String.capitalize_ascii (article base.rname))
           base.plural (article r.rname) r.plural)
    else
      records :=
        !records
        @ [
            {
              base with
              about = !about;
              record_of = Option.map snd !of_kind;
              fields = !fields;
              key = named_fields !key;
              also =
                List.map named_fields !also
                @ List.filter_map
                    (fun f -> if f.unique then Some [ f.fname ] else None)
                    !fields;
            };
          ]
  in
  let example_nodes = ref [] in
  let repo_nodes = ref [] and question_nodes = ref [] in
  let meaning_nodes = ref [] in
  let operation_nodes = ref [] in
  once nodes [ "domain:"; "about:" ];
  List.iter
    (fun (n : Source.node) ->
      let t = n.text in
      match heading n with
      | Some (s, _) ->
          record n (List.find (fun r -> r.rname = s && r.rline = n.line) named)
      | None ->
          if starts "data " t then
            if !name <> None then err n.line "A file holds one data model."
            else name := Some (after "data " t)
          else if starts "domain:" t then domain := Some (after "domain:" t)
          else if starts "about:" t then summary := after "about:" t
          else if starts "examples:" t then
            example_nodes := !example_nodes @ [ n ]
          else if lower t = "repositories:" then
            repo_nodes := !repo_nodes @ n.children
          else if lower t = "questions:" then
            question_nodes := !question_nodes @ n.children
          else if lower t = "facts:" then
            meaning_nodes := !meaning_nodes @ n.children
          else if lower t = "operations:" then
            operation_nodes := !operation_nodes @ n.children
          else
            err n.line
              (Printf.sprintf
                 "I can't read %s here. At the top of a data model stand `data \
                  NAME`, `about:`, `domain:`, a record (`a loan has:`), \
                  `questions:`, `facts:`, `operations:` and `examples: NAME`."
                 (quoted t)))
    nodes;
  (match (kinds, !domain) with Some (Error m), Some _ -> err 1 m | _ -> ());
  if !name = None && !errors = [] then
    err 1 "A data model begins with its name: `data NAME`.";
  let records = !records in
  let key_of r = keyed records r in
  (* What is said of the types that cannot be so. *)
  List.iter
    (fun r ->
      List.iter
        (fun f ->
          (if f.belongs then
             match f.ty with
             | Record n when key_of n -> ()
             | _ ->
                 problem f.fline
                   (Printf.sprintf
                      "%s cannot belong to that: a record belongs to one \
                       record that is identified, as `owner: belongs to a \
                       customer`."
                      (quoted f.fname)));
          (match bare f.ty with
          | Back (n, bf, this) -> (
              let o = Option.get (find_record records n) in
              if lower this <> lower r.rname then
                problem f.fline
                  (Printf.sprintf
                     "%s is a field of %s, so it ends `is this %s`, not `this \
                      %s`."
                     (quoted f.fname) (article r.rname) r.rname this)
              else if r.key = [] then
                problem f.fline
                  (Printf.sprintf
                     "%s is not identified by anything, so nothing can point \
                      to it and there is no other way to follow."
                     (String.capitalize_ascii (article r.rname)))
              else
                match
                  List.find_opt (fun g -> lower g.fname = lower bf) o.fields
                with
                | None ->
                    problem f.fline
                      (Printf.sprintf "%s has no field %s.%s"
                         (String.capitalize_ascii (article o.rname))
                         (quoted bf)
                         (closest bf (List.map (fun g -> g.fname) o.fields)))
                | Some g -> (
                    match bare g.ty with
                    | Record m when m = r.rname -> ()
                    | (List (Record m) | Set (Record m)) when m = r.rname -> ()
                    | t ->
                        problem f.fline
                          (Printf.sprintf
                             "%s of %s is %s; it does not point to %s, so \
                              there is nothing to follow back."
                             (quoted g.fname) (article o.rname) (held records t)
                             (article r.rname))))
          | Private n when not (key_of n) ->
              suggest f.fline
                (Printf.sprintf
                   "%s is not identified by anything, so it is held inside \
                    already; `private copy of` adds nothing here."
                   (String.capitalize_ascii (article n)))
          | Map (k, _) -> (
              match k with
              | Simple _ | Bad | Open _ -> ()
              | Record n when key_of n -> ()
              | _ ->
                  problem f.fline
                    (Printf.sprintf
                       "The key of the map %s must be a simple value or a \
                        record that is identified."
                       (quoted f.fname)))
          | _ -> ());
          if List.mem f.fname r.key then
            match bare f.ty with
            | Simple _ | Bad | Open _ -> ()
            | Record n when key_of n -> ()
            | _ ->
                problem f.fline
                  (Printf.sprintf
                     "%s is identified by %s, which is %s. What identifies a \
                      record must be a simple value or point to another \
                      record."
                     (String.capitalize_ascii (article r.rname))
                     (quoted f.fname) (held records f.ty)))
        r.fields)
    records;
  (* A record that must hold itself inside could never be written out. *)
  let rec inside seen n =
    if List.mem n seen then true
    else
      match find_record records n with
      | None -> false
      | Some r ->
          List.exists
            (fun f ->
              (not f.optional)
              &&
              match bare f.ty with
              | Record m when not (key_of m) -> inside (n :: seen) m
              | Private m -> inside (n :: seen) m
              | _ -> false)
            r.fields
  in
  List.iter
    (fun r ->
      if inside [] r.rname then
        problem r.rline
          (Printf.sprintf
             "%s always holds %s inside itself, directly or through its \
              fields, so none could be written out. Make a field `if any`, or \
              say what the inner record is identified by, so that it is \
              pointed to."
             (String.capitalize_ascii (article r.rname))
             (article r.rname)))
    records;
  List.iter
    (fun r ->
      let used =
        List.exists
          (fun o ->
            List.exists (fun f -> List.mem r.rname (names f.ty)) o.fields)
          records
      in
      if r.key = [] && (not used) && r.fields <> [] then
        suggest r.rline
          (Printf.sprintf
             "Nothing tells one %s from another and no record holds one. Say \
              what it is identified by (`identified by: FIELD`), or use it as \
              a field of another record."
             r.rname))
    records;
  (* A repository as the data model defines one (D65): the records it
     stores and the operations that belong to it. A component of a system
     implements it, with its own records. *)
  let repos = ref [] and repo_operations = ref [] in
  List.iter
    (fun (c : Source.node) ->
      match colon c.text with
      | pname, Some rest when starts "keeps " rest ->
          problem c.line
            (Printf.sprintf
               "A repository is written with what it stores and its operations \
                beneath its name:\n\
               \      %s:\n\
               \        stores: %s\n\
               \        operations:\n\
               \          SENTENCE\n\
               \    It holds no records: a component of a system implements it \
                (`implements: %s`)."
               pname (after "keeps" rest) pname)
      | pname, (None | Some "") when pname <> "" ->
          if List.exists (fun (p : repo) -> lower p.pname = lower pname) !repos
          then
            problem c.line
              (Printf.sprintf "There are two repositories named %s."
                 (quoted pname));
          let stores = ref [] and offers = ref [] in
          List.iter
            (fun (g : Source.node) ->
              let t = String.trim g.text in
              if starts "stores:" t then
                List.iter
                  (fun w ->
                    match find_record records (strip_article w) with
                    | None ->
                        problem g.line
                          (Printf.sprintf
                             "The repository %s stores %s, which is not a \
                              record of this model.%s"
                             (quoted pname) (quoted w)
                             (closest w (List.map (fun r -> r.plural) records)))
                    | Some r when r.key = [] ->
                        problem g.line
                          (Printf.sprintf
                             "The repository %s cannot store %s on their own: \
                              %s is not identified by anything, so it lives \
                              inside the record that holds it and is stored \
                              with that."
                             (quoted pname) r.plural (article r.rname))
                    | Some r -> stores := !stores @ [ r.rname ])
                  (commas (after "stores:" t))
              else if lower t = "operations:" then (
                repo_operations := !repo_operations @ g.children;
                offers :=
                  !offers
                  @ List.map
                      (fun (o : Source.node) ->
                        let s = String.trim o.text in
                        let k = String.length s in
                        if k > 0 && s.[k - 1] = ':' then
                          String.trim (String.sub s 0 (k - 1))
                        else s)
                      g.children)
              else
                err g.line
                  "Beneath a repository belong `stores: RECORDS` and \
                   `operations:` with its operations under it.")
            c.children;
          if !stores = [] then
            problem c.line
              (Printf.sprintf
                 "The repository %s does not say what it stores (`stores: \
                  RECORDS` beneath it)."
                 (quoted pname));
          repos :=
            !repos
            @ [ { pname; pline = c.line; stores = !stores; offers = !offers } ]
      | _ ->
          err c.line
            "A repository is a name and a colon, with `stores:` and \
             `operations:` beneath it.")
    !repo_nodes;
  (* A record named as another and a word more, both identified: `the note
     line 3` could be the note "line 3" or the note line "3" (D49). *)
  List.iter
    (fun (a : record) ->
      List.iter
        (fun (b : record) ->
          if
            a.key <> [] && b.key <> []
            && List.exists
                 (fun x ->
                   List.exists
                     (fun y -> starts (lower x ^ " ") (lower y))
                     [ b.rname; b.plural ])
                 [ a.rname; a.plural ]
          then
            problem b.rline
              (Printf.sprintf
                 "%s and %s are both identified, and the name of one begins \
                  with the name of the other: `the %s ...` could name either. \
                  Rename one."
                 (String.capitalize_ascii (article a.rname))
                 (article b.rname) b.rname))
        records)
    records;
  (* What a fact of the domain means in these records: a condition, in the
     plain form, with a slot for each kind the fact speaks of. *)
  let meant = ref [] in
  let meanings =
    List.filter_map
      (fun (c : Source.node) ->
        let fact_text = String.trim c.text in
        let denial = ref "" in
        let slots =
          match System.template fact_text with
          | Ok (_, sl) -> sl
          | Error _ -> []
        in
        let means =
          List.filter_map
            (fun (g : Source.node) ->
              if starts "means:" g.text then Some (g.line, after "means:" g.text)
              else (
                err g.line
                  "Beneath a fact stands what it means in the records: `means: \
                   CONDITION`.";
                None))
            c.children
        in
        once c.children [ "means:" ];
        let record_for k =
          List.find_opt
            (fun r ->
              match r.record_of with
              | Some x -> lower x = lower k
              | None -> false)
            records
        in
        let bound =
          List.filter_map
            (fun k ->
              match record_for k with
              | Some r -> Some (lower k, Record r.rname)
              | None ->
                  problem c.line
                    (Printf.sprintf
                       "The slot {%s} of this fact is a kind of the domain, \
                        and no record here is a record of it (`record of: %s` \
                        beneath a record)."
                       k k);
                  None)
            slots
        in
        if !domain = None then
          problem c.line
            "`facts:` says what facts of a domain mean in these records, and \
             the data model names no domain. Add `domain: NAME` near the top.";
        (match fact with
        | Some form when slots <> [] -> (
            match form fact_text with
            | Error m -> problem c.line m
            | Ok (key, no) ->
                denial := no;
                (match List.assoc_opt key !meant with
                | Some line ->
                    problem c.line
                      (Printf.sprintf
                         "%s is given a meaning twice (also on line %d). It is \
                          said once: neither is taken over the other."
                         (quoted fact_text) line)
                | None -> ());
                meant := (key, c.line) :: !meant)
        | _ -> ());
        if slots = [] then
          problem c.line
            (Printf.sprintf
               "%s has no slot. A fact is written as the domain writes it, \
                with its kinds in braces: `{copy} is on loan`."
               (quoted fact_text));
        if
          List.length (List.sort_uniq compare (List.map lower slots))
          <> List.length slots
        then
          problem c.line
            "A fact with two slots of one kind cannot be given a meaning yet.";
        match means with
        | [] ->
            problem c.line
              (Printf.sprintf
                 "%s is not said to mean anything. Beneath it write `means: \
                  CONDITION`."
                 (quoted fact_text));
            None
        | (line, cond) :: _ -> (
            match Expr.parse cond with
            | Error m ->
                problem line m;
                None
            | Ok e ->
                let d =
                  {
                    name = "";
                    domain = None;
                    summary = "";
                    records;
                    questions = [];
                    meanings = [];
                    operations = [];
                    repos = [];
                    examples = [];
                  }
                in
                let sort, faults = Expr.check d bound None e in
                List.iter (problem line) faults;
                (* A meaning that never looks at a thing the fact speaks of
                   says nothing about it (D52, 7). *)
                List.iter
                  (fun k ->
                    let w = "{" ^ lower k ^ "}" in
                    let t = lower cond in
                    let n = String.length w in
                    let rec has i =
                      i + n <= String.length t
                      && (String.sub t i n = w || has (i + 1))
                    in
                    if not (has 0) then
                      problem line
                        (Printf.sprintf
                           "The meaning of %s does not speak of {%s}: it would \
                            be so, or not so, of every %s alike. Say it with \
                            {%s} in it."
                           (quoted fact_text) k k k))
                  slots;
                (match sort with
                | Expr.Truth | Expr.Unknown -> ()
                | _ ->
                    problem line
                      (Printf.sprintf
                         "%s is not a condition, and a fact is so or not so."
                         (quoted cond)));
                Some
                  {
                    mfact = fact_text;
                    mcond = cond;
                    mdenial = !denial;
                    mline = c.line;
                  }))
      !meaning_nodes
  in
  let seen_questions = ref [] in
  let known_questions = ref [] in
  let questions =
    List.filter_map
      (fun (c : Source.node) ->
        match colon c.text with
        | qname, Some text when text <> "" -> (
            if List.mem (lower qname) !seen_questions then
              problem c.line
                (Printf.sprintf "The question %s is named twice." (quoted qname));
            seen_questions := lower qname :: !seen_questions;
            (match parse_query records qname with
            | Ok _ ->
                problem c.line
                  (Printf.sprintf
                     "The name %s is itself a question (records, `RECORDS \
                      where ...`, `how many RECORDS`), so where it is asked it \
                      could mean either. Give it another name."
                     (quoted qname))
            | Error _ -> ());
            match
              Result.bind
                (with_questions records !known_questions text)
                (parse_query ~meanings records)
            with
            | Ok q ->
                known_questions := !known_questions @ [ (qname, text, q) ];
                Some (qname, text, q)
            | Error m ->
                (* A question used above where it is written. *)
                let later =
                  List.find_map
                    (fun (g : Source.node) ->
                      match colon g.text with
                      | other, Some _
                        when g.line > c.line
                             && lower other <> lower qname
                             &&
                             let t = lower text and w = lower other in
                             let k = String.length w in
                             let rec go i =
                               i + k <= String.length t
                               && (String.sub t i k = w || go (i + 1))
                             in
                             k > 0 && go 0 ->
                          Some other
                      | _ -> None)
                    !question_nodes
                in
                problem c.line
                  (Printf.sprintf "In the question %s: %s%s" (quoted qname) m
                     (match later with
                     | Some other ->
                         Printf.sprintf
                           " If %s is meant as the question of that name, that \
                            question is written below this one: a question is \
                            used by name only beneath where it is written."
                           (quoted other)
                     | None -> ""));
                None)
        | _ ->
            err c.line
              "A question is written `NAME: RECORDS where CONDITION`, as \
               `still out: loans where returned on is missing`.";
            None)
      !question_nodes
  in
  let the_query text =
    match
      List.find_opt
        (fun (n, _, _) -> lower n = lower (String.trim text))
        questions
    with
    | Some (_, _, q) -> Ok q
    | None ->
        Result.bind
          (with_questions records questions text)
          (parse_query ~meanings records)
  in
  (* Example sets. *)
  let cells line s =
    let s = String.trim s in
    let n = String.length s in
    if n < 2 || s.[0] <> '|' || s.[n - 1] <> '|' then (
      err line "A row of a table begins and ends with `|`.";
      [])
    else
      List.map String.trim (String.split_on_char '|' (String.sub s 1 (n - 2)))
  in
  let refs = ref [] in
  let rec value ~in_cell line (f : string) t (s : string)
      (children : Source.node list) : value option =
    let t = bare t in
    let simple_or_ref t s =
      match t with
      | Simple Text -> Some (One s)
      | Simple Number ->
          if float_of_string_opt s = None then (
            problem line
              (Printf.sprintf "%s is a number, and %s is not one." (quoted f)
                 (quoted s));
            None)
          else Some (One s)
      | Simple Date ->
          if not (is_date s) then (
            problem line
              (Printf.sprintf
                 "%s is a date, written YYYY-MM-DD, and %s is not one."
                 (quoted f) (quoted s));
            None)
          else Some (One s)
      | Simple Yes_no ->
          if lower s <> "yes" && lower s <> "no" then (
            problem line
              (Printf.sprintf "%s is yes or no, not %s." (quoted f) (quoted s));
            None)
          else Some (One (lower s))
      | Simple (One_of ws) ->
          if not (List.mem (lower s) (List.map lower ws)) then (
            problem line
              (Printf.sprintf "%s is one of %s, not %s.%s" (quoted f)
                 (String.concat ", " ws) (quoted s) (closest s ws));
            None)
          else Some (One s)
      | Record n when key_of n ->
          let k =
            String.concat " / "
              (List.map String.trim (String.split_on_char '/' s))
          in
          refs := (line, f, n, k) :: !refs;
          Some (One k)
      | _ -> None
    in
    let flat = function
      | Simple _ -> true
      | Record n -> key_of n
      | _ -> false
    in
    let fields_of n =
      match find_record records n with Some r -> r | None -> assert false
    in
    match t with
    | Bad | Open _ -> Some (One s)
    | _ when flat t ->
        if children <> [] then (
          problem line
            (match t with
            | Record n ->
                let r = Option.get (find_record records n) in
                Printf.sprintf
                  "%s points to %s kept elsewhere, since %s is identified by \
                   %s. Write only that on the line (`%s: VALUE`), and the %s \
                   itself under `%s:`. To keep its values here, make the field \
                   `a private copy of %s`."
                  (quoted f) (article n) (article n) (and_list r.key) f n
                  r.plural (article n)
            | _ ->
                Printf.sprintf
                  "%s is %s, written on its line; nothing goes beneath it."
                  (quoted f) (held records t));
          None)
        else simple_or_ref t s
    | Record n | Private n ->
        if in_cell || s <> "" then (
          problem line
            (Printf.sprintf
               "%s is %s, which does not fit on one line. Write the record as \
                a block, with the fields of the %s indented beneath `%s:`."
               (quoted f) (held records t) n f);
          None)
        else Some (Inside (n, block line (fields_of n) children))
    | List e | Set e ->
        let items =
          if s <> "" then
            if flat e then
              List.filter_map (fun x -> simple_or_ref e x) (commas s)
            else (
              problem line
                (Printf.sprintf
                   "Each of %s is %s, which does not fit on one line. Write \
                    each beneath `%s:`."
                   (quoted f) (held records e) f);
              [])
          else if
            (match e with Record _ | Private _ -> not (flat e) | _ -> false)
            && List.exists
                 (fun (c : Source.node) -> c.text <> "" && c.text.[0] = '|')
                 children
          then
            let n = match e with Record n | Private n -> n | _ -> "" in
            List.map
              (fun row -> Inside (n, row.values))
              (table (fields_of n) children)
          else
            List.filter_map
              (fun (c : Source.node) ->
                match e with
                | (Record n | Private n) when not (flat e) ->
                    let head, rest = colon c.text in
                    if rest <> Some "" || lower (strip_article head) <> lower n
                    then (
                      problem c.line
                        (Printf.sprintf
                           "Each of %s begins `%s:`, with its fields beneath."
                           (quoted f) (article n));
                      None)
                    else
                      Some (Inside (n, block c.line (fields_of n) c.children))
                | _ -> value ~in_cell:false c.line f e c.text c.children)
              children
        in
        (match t with
        | Set _ -> (
            let rec dup = function
              | a :: rest -> if List.mem a rest then Some a else dup rest
              | [] -> None
            in
            match dup items with
            | Some (One a) ->
                problem line
                  (Printf.sprintf "%s is a set, and %s is in it twice."
                     (quoted f) (quoted a))
            | _ -> ())
        | _ -> ());
        Some (Many items)
    | Map (k, v) ->
        let pair line a b kids =
          match
            (value ~in_cell:true line f k a [], value ~in_cell line f v b kids)
          with
          | Some (One a), Some b -> Some (a, b)
          | _ -> None
        in
        let items =
          if s <> "" then
            List.filter_map
              (fun x ->
                match String.index_opt x '=' with
                | Some i ->
                    pair line
                      (String.trim (String.sub x 0 i))
                      (String.trim
                         (String.sub x (i + 1) (String.length x - i - 1)))
                      []
                | None ->
                    problem line
                      (Printf.sprintf
                         "%s is a map; on one line write `KEY = VALUE, KEY = \
                          VALUE`."
                         (quoted f));
                    None)
              (commas s)
          else
            List.filter_map
              (fun (c : Source.node) ->
                match colon c.text with
                | a, Some b -> pair c.line a b c.children
                | _, None ->
                    problem c.line
                      (Printf.sprintf
                         "Beneath the map %s each line is `KEY: VALUE`."
                         (quoted f));
                    None)
              children
        in
        Some (Pairs items)
    | Back (n, bf, _) ->
        problem line
          (Printf.sprintf
             "%s is not written: it follows from %s of the %s. Write the \
              pointer there."
             (quoted f) (quoted bf)
             (match find_record records n with Some r -> r.plural | None -> n));
        None
    | Simple _ | Frozen _ -> None
  and block line (r : record) (children : Source.node list) =
    let got =
      List.filter_map
        (fun (c : Source.node) ->
          match colon c.text with
          | _, None ->
              problem c.line
                (Printf.sprintf
                   "In a record written as a block each line is `FIELD: \
                    VALUE`; %s has no colon."
                   (quoted c.text));
              None
          | f, Some s -> (
              match
                List.find_opt (fun g -> lower g.fname = lower f) r.fields
              with
              | None ->
                  problem c.line
                    (Printf.sprintf "%s has no field %s.%s Its fields: %s."
                       (String.capitalize_ascii (article r.rname))
                       (quoted f)
                       (closest f (List.map (fun g -> g.fname) r.fields))
                       (String.concat ", "
                          (List.map (fun g -> g.fname) r.fields)));
                  None
              | Some g ->
                  Option.map
                    (fun v -> (g.fname, v))
                    (value ~in_cell:false c.line g.fname g.ty s c.children)))
        children
    in
    missing line r got
      (List.filter_map
         (fun (c : Source.node) ->
           match colon c.text with f, Some _ -> Some (lower f) | _ -> None)
         children);
    got
  and missing line (r : record) got tried =
    (* A value that was written and refused has been reported already. *)
    let lack =
      List.filter
        (fun g ->
          (not g.optional) && g.numbered = None
          && (match g.ty with Back _ | Bad | Open _ -> false | _ -> true)
          && (not (List.mem_assoc g.fname got))
          && not (List.mem (lower g.fname) tried))
        r.fields
    in
    if lack <> [] then
      problem line
        (Printf.sprintf
           "This %s has no %s. A field that may be missing is written `TYPE, \
            if any`."
           r.rname
           (and_list (List.map (fun g -> g.fname) lack)))
  and table (r : record) (nodes : Source.node list) : row list =
    match nodes with
    | [] -> []
    | top :: body ->
        let heads = cells top.line top.text in
        let cols =
          List.map
            (fun hname ->
              match
                List.find_opt (fun g -> lower g.fname = lower hname) r.fields
              with
              | Some g -> Some g
              | None ->
                  problem top.line
                    (Printf.sprintf "%s has no field %s.%s Its fields: %s."
                       (String.capitalize_ascii (article r.rname))
                       (quoted hname)
                       (closest hname (List.map (fun g -> g.fname) r.fields))
                       (String.concat ", "
                          (List.map (fun g -> g.fname) r.fields)));
                  None)
            heads
        in
        List.map
          (fun (c : Source.node) ->
            let cs = cells c.line c.text in
            if List.length cs <> List.length cols then (
              problem c.line
                (Printf.sprintf "This row has %s and the heading has %d."
                   (count (List.length cs) "cell" "cells")
                   (List.length cols));
              { vline = c.line; values = [] })
            else
              let values =
                List.concat
                  (List.map2
                     (fun col cell ->
                       match col with
                       | Some (g : field) when cell <> "" -> (
                           match
                             value ~in_cell:true c.line g.fname g.ty cell []
                           with
                           | Some v -> [ (g.fname, v) ]
                           | None -> [])
                       | _ -> [])
                     cols cs)
              in
              if not (List.mem None cols) then
                missing c.line r values
                  (List.concat
                     (List.map2
                        (fun col cell ->
                          match col with
                          | Some (g : field) when cell <> "" ->
                              [ lower g.fname ]
                          | _ -> [])
                        cols cs));
              { vline = c.line; values })
          body
  in
  let built = ref [] in
  List.iter
    (fun (n : Source.node) ->
      let ename = after "examples:" n.text in
      if ename = "" then
        err n.line "An example set has a name: `examples: a quiet week`.";
      refs := [];
      let is_op (c : Source.node) =
        List.exists
          (fun w -> starts w c.text)
          [
            "from:";
            "today:";
            "add ";
            "change ";
            "remove ";
            "expect:";
            "refused:";
          ]
      in
      let ops, headings = List.partition is_op n.children in
      let rows =
        List.filter_map
          (fun (h : Source.node) ->
            let head, rest = colon h.text in
            match (find_record records head, rest) with
            | Some r, Some "" ->
                let trows, blocks =
                  List.partition
                    (fun (c : Source.node) -> c.text <> "" && c.text.[0] = '|')
                    h.children
                in
                let from_table = table r trows in
                let from_blocks =
                  List.filter_map
                    (fun (c : Source.node) ->
                      let bh, brest = colon c.text in
                      if
                        brest = Some ""
                        && lower (strip_article bh) = lower r.rname
                      then
                        Some
                          { vline = c.line; values = block c.line r c.children }
                      else (
                        problem c.line
                          (Printf.sprintf
                             "Beneath `%s:` write a table (rows between `|`), \
                              or each record as a block beginning `%s:`."
                             head (article r.rname));
                        None))
                    blocks
                in
                Some (r.rname, from_table @ from_blocks)
            | _ ->
                problem h.line
                  (Printf.sprintf
                     "An example set lists records under the name of their \
                      type, as `%s:`. %s is not one.%s"
                     (match records with r :: _ -> r.plural | [] -> "loans")
                     (quoted head)
                     (closest head (List.map (fun r -> r.plural) records)));
                None)
          headings
      in
      (* It may begin as another example set, and be changed from there. *)
      let from = ref None and changes = ref [] in
      let today = ref None and own_day = ref false in
      once n.children [ "from:"; "today:" ];
      let inherited = ref [] in
      let state = ref [] in
      let rows_of rn = Option.value ~default:[] (List.assoc_opt rn !state) in
      let set rn rs = state := (rn, rs) :: List.remove_assoc rn !state in
      List.iter
        (fun (c : Source.node) ->
          if starts "today:" c.text then (
            let day = after "today:" c.text in
            own_day := true;
            match literal_fault "`today:`" (Simple Date) day with
            | Some m -> problem c.line m
            | None -> today := Some day)
          else if starts "from:" c.text then
            let name = after "from:" c.text in
            match
              List.find_opt (fun e -> lower e.ename = lower name) !built
            with
            | Some e ->
                from := Some e.ename;
                if not !own_day then today := e.today;
                inherited :=
                  List.concat_map
                    (fun (_, rs) -> List.map (fun (r : row) -> r.vline) rs)
                    e.rows;
                state := e.rows
            | None ->
                problem c.line
                  (Printf.sprintf
                     "`from:` names an example set written above this one, and \
                      %s is not one.%s"
                     (quoted name)
                     (closest name (List.map (fun e -> e.ename) !built))))
        ops;
      List.iter
        (fun (rn, rs) ->
          match find_record records rn with
          | Some r ->
              List.iter
                (fun (row : row) ->
                  set rn
                    (rows_of rn
                    @ [ { row with values = numbered !state r row.values } ]))
                rs
          | None -> set rn (rows_of rn @ rs))
        rows;
      (* [the loan B-104 / 2026-12-01] names one record of the state. *)
      let named line what =
        let what = strip_article what in
        match
          List.find_opt
            (fun r -> starts (lower r.rname ^ " ") what)
            (List.sort
               (fun a b ->
                 compare (String.length b.rname) (String.length a.rname))
               records)
        with
        | None ->
            problem line
              (Printf.sprintf
                 "%s does not name a record: write its type and what \
                  identifies it, as `the %s`."
                 (quoted what)
                 (match List.find_opt (fun r -> r.key <> []) records with
                 | Some r ->
                     r.rname ^ " " ^ String.uppercase_ascii (and_list r.key)
                 | None -> "loan KEY"));
            None
        | Some r when r.key = [] ->
            problem line
              (Printf.sprintf
                 "%s is not identified by anything, so one cannot be named; \
                  change the record that holds it."
                 (String.capitalize_ascii (article r.rname)));
            None
        | Some r -> (
            let k = norm_key (after r.rname what) in
            match
              List.find_opt
                (fun (row : row) -> key_text r row.values = k)
                (rows_of r.rname)
            with
            | Some row -> Some (r, k, row)
            | None ->
                let have =
                  List.map
                    (fun (row : row) -> key_text r row.values)
                    (rows_of r.rname)
                in
                problem line
                  (Printf.sprintf "There is no %s %s here.%s" r.rname (quoted k)
                     (if have = [] then
                        Printf.sprintf " There are no %s at all." r.plural
                      else
                        Printf.sprintf " There are: %s.%s"
                          (String.concat ", " have) (closest k have)));
                None)
      in
      let apply (c : Source.node) =
        let head, rest = colon c.text in
        if starts "add " head then
          match
            (find_record records (strip_article (after "add" head)), rest)
          with
          | Some r, Some "" ->
              let values = numbered !state r (block c.line r c.children) in
              set r.rname (rows_of r.rname @ [ { vline = c.line; values } ]);
              changes :=
                !changes
                @ [
                    Printf.sprintf "added %s%s" (article r.rname)
                      (if r.key = [] then "" else " " ^ key_text r values);
                  ]
          | _ ->
              problem c.line
                "To add a record write `add a RECORD:` with its fields \
                 beneath, as `add a loan:`."
        else if starts "change " head then (
          match (named c.line (after "change" head), rest) with
          | None, _ -> ()
          | Some _, (None | Some _) when c.children = [] ->
              problem c.line
                "To change a record write `change the RECORD KEY:` with the \
                 fields that change beneath, as `FIELD: VALUE`."
          | Some (r, k, row), _ ->
              let values = ref row.values in
              List.iter
                (fun (g : Source.node) ->
                  match colon g.text with
                  | f, Some v -> (
                      match
                        List.find_opt
                          (fun x -> lower x.fname = lower f)
                          r.fields
                      with
                      | None ->
                          problem g.line
                            (Printf.sprintf "%s has no field %s.%s"
                               (String.capitalize_ascii (article r.rname))
                               (quoted f)
                               (closest f
                                  (List.map (fun x -> x.fname) r.fields)))
                      | Some x
                        when x.immutable
                             || match x.ty with Frozen _ -> true | _ -> false ->
                          problem g.line
                            (Printf.sprintf
                               "%s of %s is immutable: it is never changed \
                                once written."
                               (quoted x.fname) (article r.rname))
                      | Some x when List.mem x.fname r.key ->
                          problem g.line
                            (Printf.sprintf
                               "%s is what identifies %s, and other records \
                                may point to it by that. Remove the %s and add \
                                it again under its new %s."
                               (quoted x.fname) (article r.rname) r.rname
                               x.fname)
                      | Some x when lower v = "missing" && g.children = [] ->
                          if x.optional then
                            values := List.remove_assoc x.fname !values
                          else
                            problem g.line
                              (Printf.sprintf
                                 "%s is never missing: its type does not say \
                                  `if any`."
                                 (quoted x.fname))
                      | Some x -> (
                          match
                            value ~in_cell:false g.line x.fname x.ty v
                              g.children
                          with
                          | Some nv ->
                              values :=
                                List.remove_assoc x.fname !values
                                @ [ (x.fname, nv) ]
                          | None -> ()))
                  | _, None ->
                      problem g.line
                        "Beneath `change` each line is `FIELD: VALUE`.")
                c.children;
              (* Keep the fields in the order the record declares. *)
              let ordered =
                List.filter_map
                  (fun x ->
                    Option.map
                      (fun v -> (x.fname, v))
                      (List.assoc_opt x.fname !values))
                  r.fields
              in
              set r.rname
                (List.map
                   (fun (o : row) ->
                     if o == row then { row with values = ordered } else o)
                   (rows_of r.rname));
              changes :=
                !changes @ [ Printf.sprintf "changed the %s %s" r.rname k ])
        else if starts "remove " head then
          match named c.line (after "remove" c.text) with
          | None -> ()
          | Some (r, k, row) ->
              let also =
                match remove records !state r row with
                | Ok (st, also) ->
                    state := st;
                    also
                | Error m ->
                    problem c.line m;
                    []
              in
              changes :=
                !changes
                @ [
                    Printf.sprintf "removed the %s %s%s" r.rname k
                      (if also = [] then ""
                       else " (and so " ^ and_list also ^ ")");
                  ]
      in
      (* A change is made whole or not at all; one that must be refused is
         tried and undone. *)
      let refusals = ref [] in
      let whole (c : Source.node) =
        let p0 = !problems and s0 = !state and r0 = !refs and c0 = !changes in
        apply c;
        if List.length !problems > List.length p0 then (
          state := s0;
          refs := r0;
          changes := c0;
          false)
        else true
      in
      List.iter
        (fun (c : Source.node) ->
          if starts "refused:" c.text then
            List.iter
              (fun (g : Source.node) ->
                let p0 = !problems and s0 = !state in
                let r0 = !refs and c0 = !changes in
                let done_ = whole g in
                let why =
                  match !problems with
                  | (_, m) :: _ when not done_ -> (
                      match String.rindex_opt m '[' with
                      | Some i -> String.trim (String.sub m 0 i)
                      | None -> m)
                  | _ -> ""
                in
                problems := p0;
                state := s0;
                refs := r0;
                changes := c0;
                let said = fst (colon g.text) in
                if done_ then
                  problem g.line
                    (Printf.sprintf
                       "In %s, `%s` was expected to be refused, and nothing \
                        refuses it."
                       (quoted ename) said)
                else refusals := !refusals @ [ (said, why) ])
              c.children
          else if not (starts "from:" c.text || starts "expect:" c.text) then
            ignore (whole c))
        ops;
      let rows =
        List.filter_map
          (fun r ->
            match rows_of r.rname with [] -> None | rs -> Some (r.rname, rs))
          records
      in
      (* Two records identified the same way; a pointer to nothing. *)
      let keys =
        List.map
          (fun (rn, rs) ->
            let r = Option.get (find_record records rn) in
            ( rn,
              if r.key = [] then []
              else List.map (fun row -> (row.vline, key_text r row.values)) rs
            ))
          rows
      in
      List.iter
        (fun (rn, rs) ->
          let r = Option.get (find_record records rn) in
          List.iter
            (fun key ->
              if key <> [] then
                let ks =
                  List.filter_map
                    (fun row ->
                      if List.for_all (fun k -> List.mem_assoc k row.values) key
                      then Some (row.vline, key_text { r with key } row.values)
                      else None)
                    rs
                in
                let rec dup = function
                  | (l0, k) :: rest when List.exists (fun (_, x) -> x = k) rest
                    ->
                      let l, _ = List.find (fun (_, x) -> x = k) rest in
                      (* A fault of the set this one begins as is said there. *)
                      if not (List.mem l0 !inherited && List.mem l !inherited)
                      then
                        problem l
                          (Printf.sprintf
                             "Two %s in %s have the same %s: %s. What a record \
                              is identified by must differ."
                             r.plural (quoted ename) (and_list key) (quoted k));
                      dup (List.filter (fun (_, x) -> x <> k) rest)
                  | _ :: rest -> dup rest
                  | [] -> ()
                in
                dup ks)
            (r.key :: r.also))
        rows;
      List.iter
        (fun (line, f, rn, k) ->
          let have =
            List.concat_map
              (fun (n, ks) -> if n = rn then List.map snd ks else [])
              keys
            |> List.sort_uniq compare
          in
          if not (List.mem k have) then
            problem line
              (Printf.sprintf "%s points to the %s %s, and %s has no such %s.%s"
                 (quoted f) rn (quoted k) (quoted ename) rn
                 (if have = [] then
                    Printf.sprintf " It has no %s at all."
                      (Option.get (find_record records rn)).plural
                  else
                    Printf.sprintf " It has: %s.%s" (String.concat ", " have)
                      (closest k have))))
        (List.rev !refs);
      (* What the questions are expected to answer here. *)
      let expects =
        List.concat_map
          (fun (c : Source.node) ->
            if not (starts "expect:" c.text) then []
            else
              List.filter_map
                (fun (g : Source.node) ->
                  match colon g.text with
                  | qtext, Some want when want <> "" -> (
                      match the_query qtext with
                      | Error m ->
                          problem g.line m;
                          None
                      | Ok q ->
                          let r = Option.get (find_record records q.of_type) in
                          if (not q.counting) && r.key = [] then (
                            problem g.line
                              (Printf.sprintf
                                 "%s are not identified by anything, so an \
                                  answer cannot name them. Expect `how many \
                                  ...` instead."
                                 (String.capitalize_ascii r.plural));
                            None)
                          else if !today = None && asks_today q then (
                            problem g.line
                              (Printf.sprintf
                                 "%s speaks of `today`, and this example set \
                                  does not say what day it is. Add `today: \
                                  YYYY-MM-DD` beneath `examples: %s`."
                                 (quoted qtext) ename);
                            None)
                          else
                            let got = answer ?today:!today records rows q in
                            let norm x =
                              List.sort compare
                                (List.map norm_key (commas (lower x)))
                            in
                            let ok = norm got = norm want in
                            if not ok then
                              problem g.line
                                (Printf.sprintf
                                   "In %s, %s was expected to be %s, and it \
                                    is: %s."
                                   (quoted ename) (quoted qtext) want got);
                            Some (qtext, got, ok))
                  | _ ->
                      problem g.line
                        "Beneath `expect:` each line is `QUESTION: ANSWER`. \
                         The answer is a number for `how many`, or what \
                         identifies each record found, or `none`.";
                      None)
                c.children)
          ops
      in
      built :=
        !built
        @ [
            {
              ename;
              eline = n.line;
              rows;
              from = !from;
              today = !today;
              changes = !changes;
              expects;
              refusals = !refusals;
            };
          ])
    !example_nodes;
  let examples = !built in
  if !errors <> [] then Error (List.sort_uniq compare !errors)
  else
    let data =
      {
        name = Option.get !name;
        domain = !domain;
        summary = !summary;
        records;
        questions;
        meanings;
        operations = !operation_nodes @ !repo_operations;
        repos = !repos;
        examples;
      }
    in
    if records = [] then
      still 1
        "No record is written yet (`a loan has:`, with its fields beneath).";
    List.iter
      (fun r ->
        List.iter
          (fun f ->
            match f.ty with
            | Open note when note <> "" || true ->
                if not (List.exists (fun (l, _) -> l = f.fline) !opens) then
                  still f.fline
                    (Printf.sprintf "To be decided: the type of %s in %s%s"
                       (quoted f.fname) (article r.rname) (System.noted note))
            | _ -> ())
          r.fields)
      records;
    let sorted l =
      List.map snd (List.sort compare (List.sort_uniq compare l))
    in
    Ok
      {
        data;
        problems = sorted !problems;
        opens = sorted !opens;
        suggestions = sorted !suggestions;
      }

let title (d : t) =
  Printf.sprintf "%s (a data model): %s, %s" d.name
    (count (List.length d.records) "record type" "record types")
    (count (List.length d.examples) "example set" "example sets")

let report (c : checked) : string =
  let b = Buffer.create 256 in
  Printf.bprintf b "%s\n" (title c.data);
  let section heading lines =
    if lines <> [] then (
      Printf.bprintf b "\n%s (%d)\n" heading (List.length lines);
      List.iter (fun l -> Printf.bprintf b "  - %s\n" l) lines)
  in
  section "Problems" c.problems;
  section "Still open" c.opens;
  section "Suggestions" c.suggestions;
  Buffer.add_char b '\n';
  (if c.problems <> [] then
     Printf.bprintf b "Not sound: %s to fix.\n"
       (count (List.length c.problems) "problem" "problems")
   else if c.opens <> [] then
     Printf.bprintf b "Sound so far: %s still open.\n"
       (count (List.length c.opens) "thing is" "things are")
   else
     let n =
       List.fold_left
         (fun n e -> n + List.length e.expects + List.length e.refusals)
         0 c.data.examples
     in
     Printf.bprintf b
       "Sound: every type can be read, and every example fits its type.%s Not \
        checked: whether the examples are true to the world.\n"
       (if n = 0 then ""
        else
          Printf.sprintf " %s."
            (count n "thing expected of the examples holds"
               "things expected of the examples hold")));
  Buffer.contents b

let field_line records (f : field) =
  let how = held records f.ty in
  let how =
    if f.belongs && String.length how > 10 && String.sub how 0 10 = "points to "
    then "belongs to " ^ String.sub how 10 (String.length how - 10)
    else how
  in
  Printf.sprintf "%s: %s%s%s%s" f.fname how
    ((if f.unique then ", unique" else "")
    ^ (if f.optional then ", if any" else "")
    ^
    match f.numbered with
    | Some first ->
        Printf.sprintf
          "; numbered from %s: given when a record is added without it" first
    | None -> "")
    (if f.belongs then "; removed when that record is" else "")
    (if not f.immutable then ""
     else
       match bare f.ty with
       | List _ | Set _ | Map _ ->
           "; the whole is never changed once written: nothing added, removed \
            or altered"
       | _ when f.belongs -> "; never transferred to another"
       | _ -> "; never changed once written")

let show_record (d : t) b (r : record) =
  Printf.bprintf b "%s (%s)%s\n"
    (String.capitalize_ascii (article r.rname))
    r.plural
    (if r.key = [] then
       ", not identified: it lives inside the record that holds it"
     else
       ", identified by " ^ and_list r.key
       ^ String.concat "" (List.map (fun k -> "; also by " ^ and_list k) r.also));
  if r.about <> "" then Printf.bprintf b "  %s\n" r.about;
  (match r.record_of with
  | Some k -> Printf.bprintf b "  a record of the domain's kind: %s\n" k
  | None -> ());
  List.iter
    (fun f -> Printf.bprintf b "  %s\n" (field_line d.records f))
    r.fields

let rec show_value pad b name v =
  match v with
  | One s -> Printf.bprintf b "%s%s: %s\n" pad name s
  | Many vs when List.for_all (function One _ -> true | _ -> false) vs ->
      Printf.bprintf b "%s%s: %s\n" pad name
        (String.concat ", " (List.map (function One s -> s | _ -> "") vs))
  | Many vs ->
      Printf.bprintf b "%s%s:\n" pad name;
      List.iter
        (fun v ->
          show_value (pad ^ "  ") b
            (match v with Inside (n, _) -> article n | _ -> "-")
            v)
        vs
  | Inside (_, fs) ->
      Printf.bprintf b "%s%s:\n" pad name;
      List.iter (fun (n, v) -> show_value (pad ^ "  ") b n v) fs
  | Pairs ps ->
      Printf.bprintf b "%s%s:\n" pad name;
      List.iter (fun (n, v) -> show_value (pad ^ "  ") b n v) ps

let show_rows (d : t) b pad rn (rows : row list) =
  let r = Option.get (find_record d.records rn) in
  let flat =
    List.for_all
      (fun row ->
        List.for_all
          (fun (_, v) ->
            match v with
            | One _ -> true
            | Many vs -> List.for_all (function One _ -> true | _ -> false) vs
            | _ -> false)
          row.values)
      rows
  in
  Printf.bprintf b "%s%s (%d)\n" pad r.plural (List.length rows);
  if flat && rows <> [] then (
    let cols =
      List.filter
        (fun f ->
          List.exists (fun row -> List.mem_assoc f.fname row.values) rows)
        r.fields
    in
    let cell row (f : field) =
      match List.assoc_opt f.fname row.values with
      | Some (One s) -> s
      | Some (Many vs) ->
          String.concat ", " (List.map (function One s -> s | _ -> "") vs)
      | _ -> ""
    in
    let width (f : field) =
      List.fold_left
        (fun w row -> max w (String.length (cell row f)))
        (String.length f.fname) rows
    in
    let line get =
      Printf.bprintf b "%s  | %s |\n" pad
        (String.concat " | "
           (List.map
              (fun f ->
                let s = get f in
                s ^ String.make (width f - String.length s) ' ')
              cols))
    in
    line (fun f -> f.fname);
    List.iter (fun row -> line (cell row)) rows)
  else
    List.iter
      (fun row ->
        Printf.bprintf b "%s  %s:\n" pad (article r.rname);
        List.iter (fun (n, v) -> show_value (pad ^ "    ") b n v) row.values)
      rows

let show (d : t) : string =
  let b = Buffer.create 512 in
  Printf.bprintf b "%s\n" (title d);
  if d.summary <> "" then Printf.bprintf b "  %s\n" d.summary;
  (match d.domain with
  | Some n -> Printf.bprintf b "  domain: %s\n" n
  | None -> ());
  List.iter
    (fun r ->
      Buffer.add_char b '\n';
      show_record d b r)
    d.records;

  if d.questions <> [] then (
    Buffer.add_string b "\nQuestions\n";
    List.iter
      (fun (n, text, (q : query)) ->
        Printf.bprintf b "  %s: %s%s\n" n text
          (match (q.cond, q.plain) with
          | Some _, _ -> "  (read in words)"
          | None, Some _ -> "  (read in the plain form)"
          | None, None -> ""))
      d.questions);
  if d.meanings <> [] then (
    Buffer.add_string b "\nWhat facts of the domain mean in these records\n";
    List.iter
      (fun m -> Printf.bprintf b "  %s\n      means: %s\n" m.mfact m.mcond)
      d.meanings);
  if d.repos <> [] then (
    Buffer.add_string b "\nRepositories\n";
    List.iter
      (fun (p : repo) ->
        Printf.bprintf b "  %s: stores %s\n" p.pname
          (and_list
             (List.map
                (fun n -> (Option.get (find_record d.records n)).plural)
                p.stores));
        List.iter (fun o -> Printf.bprintf b "      %s\n" o) p.offers)
      d.repos;
    Buffer.add_string b
      "  A repository holds no records: a component of a system implements it, \
       with its own.\n");
  if d.operations <> [] then (
    Buffer.add_string b "\nOperations\n";
    List.iter
      (fun (n : Source.node) ->
        Printf.bprintf b "  %s\n" (String.trim n.text);
        let rec lines depth (c : Source.node) =
          Printf.bprintf b "%s%s\n" (String.make depth ' ') (String.trim c.text);
          List.iter (lines (depth + 2)) c.children
        in
        List.iter (lines 4) n.children)
      d.operations);
  if d.examples <> [] then (
    Buffer.add_string b "\nExample sets\n";
    List.iter
      (fun e ->
        Printf.bprintf b "  %s: %s\n" e.ename
          (String.concat ", "
             (List.map
                (fun (rn, rows) ->
                  let r = Option.get (find_record d.records rn) in
                  count (List.length rows) r.rname r.plural)
                e.rows)))
      d.examples);
  Buffer.contents b

let show_one (d : t) name : (string, string) result =
  let b = Buffer.create 512 in
  let name = String.trim name in
  match
    ( find_record d.records (strip_article name),
      List.find_opt (fun e -> lower e.ename = lower name) d.examples )
  with
  | Some r, _ ->
      show_record d b r;
      let users =
        List.concat_map
          (fun o ->
            List.filter_map
              (fun f ->
                if List.mem r.rname (names f.ty) then
                  Some
                    (Printf.sprintf "%s of %s: %s" (quoted f.fname)
                       (article o.rname) (held d.records f.ty))
                else None)
              o.fields)
          d.records
      in
      Buffer.add_string b
        (if users = [] then "\nNo other record points to it or holds it.\n"
         else "\nWhere it is used\n");
      List.iter (fun u -> Printf.bprintf b "  - %s\n" u) users;
      List.iter
        (fun e ->
          match List.assoc_opt r.rname e.rows with
          | Some rows when rows <> [] ->
              Printf.bprintf b "\nIn the examples %s\n" (quoted e.ename);
              show_rows d b "  " r.rname rows
          | _ -> ())
        d.examples;
      Ok (Buffer.contents b)
  | None, Some e ->
      Printf.bprintf b "%s (an example set of %s)\n" e.ename d.name;
      (match e.from with
      | Some f -> Printf.bprintf b "  begins as %s\n" (quoted f)
      | None -> ());
      (match e.today with
      | Some t -> Printf.bprintf b "  today is %s\n" t
      | None -> ());
      if e.changes <> [] then
        Printf.bprintf b "  then: %s\n" (String.concat "; " e.changes);
      List.iter
        (fun (rn, rows) ->
          Buffer.add_char b '\n';
          show_rows d b "" rn rows)
        e.rows;
      if e.refusals <> [] then (
        Buffer.add_string b "\nRefused, as expected\n";
        List.iter
          (fun (what, why) -> Printf.bprintf b "  %s\n    %s\n" what why)
          e.refusals);
      if e.expects <> [] then (
        Buffer.add_string b "\nExpected\n";
        List.iter
          (fun (q, got, ok) ->
            Printf.bprintf b "  %s: %s%s\n" q got
              (if ok then "" else "  (not what was expected)"))
          e.expects);
      Ok (Buffer.contents b)
  | None, None ->
      let all =
        List.map (fun r -> r.rname) d.records
        @ List.map (fun e -> e.ename) d.examples
      in
      Error
        (Printf.sprintf
           "%s has no record or example set named %s.%s It has: %s." d.name
           (quoted name) (closest name all) (String.concat ", " all))

(** A question asked of one example set. *)
let ask (d : t) set text : (string, string) result =
  match
    List.find_opt (fun e -> lower e.ename = lower (String.trim set)) d.examples
  with
  | None ->
      Error
        (Printf.sprintf "%s has no example set named %s.%s It has: %s." d.name
           (quoted set)
           (closest set (List.map (fun e -> e.ename) d.examples))
           (match d.examples with
           | [] -> "none"
           | es -> String.concat ", " (List.map (fun e -> e.ename) es)))
  | Some e -> (
      let q =
        match
          List.find_opt
            (fun (n, _, _) -> lower n = lower (String.trim text))
            d.questions
        with
        | Some (_, written, q) -> Ok (q, Printf.sprintf "%s (%s)" text written)
        | None ->
            Result.map
              (fun q -> (q, text))
              (Result.bind
                 (with_questions d.records d.questions text)
                 (parse_query ~meanings:d.meanings d.records))
      in
      match q with
      | Error m -> Error m
      | Ok (q, _) when e.today = None && asks_today q ->
          Error
            (Printf.sprintf
               "This speaks of `today`, and the example set %s does not say \
                what day it is. Add `today: YYYY-MM-DD` beneath it."
               (quoted e.ename))
      | Ok (q, said) ->
          let b = Buffer.create 256 in
          let r = Option.get (find_record d.records q.of_type) in
          let all =
            Option.value ~default:[] (List.assoc_opt q.of_type e.rows)
          in
          let found = run ?today:e.today d.records e.rows q in
          Printf.bprintf b "%s, in %s\n\n" said (quoted e.ename);
          if q.counting then
            Printf.bprintf b "%d, of %s\n" (List.length found)
              (count (List.length all) r.rname r.plural)
          else if found = [] then
            Printf.bprintf b "None, of %s.\n"
              (count (List.length all) r.rname r.plural)
          else (
            if r.key <> [] then
              Printf.bprintf b "%s\n\n"
                (String.concat ", "
                   (List.map (fun (row : row) -> key_text r row.values) found));
            show_rows d b "" q.of_type found;
            Printf.bprintf b "\n%d of %s\n" (List.length found)
              (count (List.length all) r.rname r.plural));
          Ok (Buffer.contents b))
