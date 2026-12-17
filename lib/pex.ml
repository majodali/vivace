(** The Planning/Execution model, over a domain: a plan that can be read,
    checked and asked questions, and a history of events from which the state is
    worked out. See docs/domains/pex.md. *)

let quoted = Domain.quoted

(** Free words written whole in double quotes are the words inside. *)
let unquote s =
  let n = String.length s in
  if n >= 2 && s.[0] = '"' && s.[n - 1] = '"' then
    let inner = String.sub s 1 (n - 2) in
    if String.contains inner '"' then s else inner
  else s

let lower = String.lowercase_ascii

type severity =
  | Problem
  | Happened  (** something past that broke a rule: kept, and not to be fixed *)
  | Open
  | Alternative
  | Suggestion

type report = {
  title : string;
  counts : int * int * int;  (** goals, outcomes, ways *)
  items : (severity * string) list;
}

module Make (D : Domain.S) = struct
  module T = Domain.Tools (D)

  type literal = T.literal

  type outcome = {
    name : string;
    line : int;
    note : string option;
    done_when : literal list option;
    restates : bool;  (** [done when:] only repeats what the name says *)
    check : string option;  (** how someone is to check that it is done *)
    strict : bool option;
        (** what needs its facts waits for its check; unsaid, as its parent *)
    independent : bool option;
        (** whoever finished its way may not check it; unsaid, as its parent *)
    must : literal list;  (** limits that hold whichever way is taken *)
    should : literal list;  (** limits that are wanted and block nothing *)
    due : due option;
    wanted_by : due option;  (** a deadline that is wanted, and no problem *)
    how : how;
  }

  and due = {
    dline : int;
    base : [ `Date of string | `Value of D.fact ];
        (** a date, or the fact that a named date is known *)
    days : int;  (** days after the base; before, when negative *)
    written : string;
  }

  and how =
    | Unplanned
    | Parts of outcome list
    | Ways of way list * bool
        (** the expected way first; whether others exist *)

  and way = {
    wname : string;
    wline : int;
    wnote : string option;
    tries : int option;  (** how many failed attempts the plan allows *)
    detail : detail;
  }

  and detail =
    | Outline
    | Detailed of {
        needs : literal list;
        gives : literal list;
        steps : outcome list;
      }

  type plan = {
    title : string;
    things : Domain.thing list;
    known : literal list;
    strict_plan : bool;  (** the plan's own [rules:] *)
    independent_plan : bool;
    goals : outcome list;  (** what the plan exists for *)
    support : outcome list;  (** top-level outcomes that serve the goals *)
  }

  (** The limits that bind an outcome, of those said on it and above it. A limit
      does not bind the work that settles it: the outcome that makes it true, or
      that finds out a value it reads. *)
  let bind_limits (limits : literal list) (o : outcome) : literal list =
    let made = List.map fst (Option.value o.done_when ~default:[]) in
    List.filter
      (fun (f, _) ->
        not (List.exists (fun g -> g = f || List.mem g (D.settled_by f)) made))
      limits

  (* ---- Reading ---------------------------------------------------- *)

  let strip_colon s =
    let s = String.trim s in
    let n = String.length s in
    if n > 0 && s.[n - 1] = ':' then String.trim (String.sub s 0 (n - 1)) else s

  (** [header "goal" "goal Pack bags:"] is [Some "Pack bags"]. *)
  let header kw text =
    let k = String.length kw in
    if String.length text > k && lower (String.sub text 0 (k + 1)) = kw ^ " "
    then Some (strip_colon (String.sub text k (String.length text - k)))
    else None

  (** [key "needs: a, b"] is [Some ("needs", "a, b")]. *)
  let key text =
    match String.index_opt text ':' with
    | None -> None
    | Some i ->
        Some
          ( lower (String.trim (String.sub text 0 i)),
            String.trim (String.sub text (i + 1) (String.length text - i - 1))
          )

  (* Cut at commas, but not inside quotes: nothing inside quotes is read. *)
  let commas s =
    let out = ref [] and from = ref 0 and q = ref false in
    String.iteri
      (fun i c ->
        if c = '"' then q := not !q
        else if c = ',' && not !q then (
          out := String.sub s !from (i - !from) :: !out;
          from := i + 1))
      s;
    List.rev (String.sub s !from (String.length s - !from) :: !out)
    |> List.map String.trim
    |> List.filter (fun x -> x <> "")

  (** Figures only: a count is written `3`, not `+3`, `0x3` or `1_000`. *)
  let figures s = s <> "" && String.for_all (fun c -> c >= '0' && c <= '9') s

  (** A name without regard to capitals or spacing. *)
  let same_name a b = lower (Phrase.normalise a) = lower (Phrase.normalise b)

  let read text : (plan, (int * string) list) result =
    let errors = ref [] in
    let err line msg = errors := (line, msg) :: !errors in
    (* [rules: strict, not independent] *)
    let rules line rest strict independent =
      if commas rest = [] then err line "No rule is listed here.";
      (* A rule is said once: with its opposite, or twice, neither is taken. *)
      let set word cell v =
        match !cell with
        | Some _ ->
            err line
              (Printf.sprintf
                 "`%s` and `not %s` are both said here, or one is said twice. \
                  The rule is said once."
                 word word)
        | None -> cell := Some v
      in
      let strict' = ref None and independent' = ref None in
      List.iter
        (fun r ->
          match lower r with
          | "strict" -> set "strict" strict' true
          | "not strict" -> set "strict" strict' false
          | "independent" -> set "independent" independent' true
          | "not independent" -> set "independent" independent' false
          | _ ->
              err line
                (Printf.sprintf
                   "%s is not a rule. The rules are: `strict` (what needs a \
                    checked outcome waits for its check), `independent` \
                    (whoever finished the work may not check it), and `not \
                    strict`, `not independent` to lift one."
                   (quoted r)))
        (commas rest);
      if !strict' <> None then strict := !strict';
      if !independent' <> None then independent := !independent'
    in
    (* A line that may stand once in its place. *)
    let once (ns : Source.node list) keys =
      List.iter
        (fun k ->
          match
            List.filter
              (fun (c : Source.node) ->
                match key c.text with Some (k', _) -> k' = k | None -> false)
              ns
          with
          | _ :: (second : Source.node) :: _ ->
              err second.line
                (Printf.sprintf
                   "`%s:` stands twice here. It is said once: neither is taken \
                    over the other."
                   k)
          | _ -> ())
        keys
    in
    let nodes =
      try Source.parse text
      with Source.Error (line, msg) ->
        err line msg;
        List.iter (fun (l, m) -> err l m) (Source.comment_problems text);
        []
    in
    (* Things first, so that facts anywhere can name them. *)
    let things_at =
      List.concat_map
        (fun (n : Source.node) ->
          match key n.text with
          | Some (k, rest) -> (
              match T.kind_of_plural k with
              | Some kind ->
                  let names =
                    commas rest
                    @ List.concat_map
                        (fun (c : Source.node) -> commas c.text)
                        n.children
                  in
                  if names = [] then
                    err n.line
                      (Printf.sprintf "No %s are listed here." kind.plural);
                  List.map
                    (fun name ->
                      (Domain.{ kind = kind.singular; name }, n.line))
                    names
              | None -> [])
          | None -> [])
        nodes
    in
    (* A thing is declared once (D49): twice in one kind, or under two
       kinds whose sentences would then read alike, is refused here. *)
    (let rec pairs = function
       | [] -> ()
       | ((a : Domain.thing), _) :: rest ->
           List.iter
             (fun ((b : Domain.thing), line) ->
               if same_name a.name b.name then
                 if a.kind = b.kind then
                   err line
                     (Printf.sprintf
                        "The %s %s is declared twice%s. Declare it once." a.kind
                        (quoted a.name)
                        (if a.name = b.name then ""
                         else " (also as " ^ quoted b.name ^ ")"))
                 else
                   let swap k = if k = b.kind then a.kind else k in
                   let shape t =
                     List.map
                       (function
                         | Phrase.Text x -> lower x
                         | Phrase.Slot k -> "{" ^ swap k ^ "}")
                       t
                   in
                   let all =
                     List.concat_map (fun (_, y, n) -> [ y; n ]) T.compiled
                   in
                   let uses k t = List.mem k (Phrase.slots t) in
                   match
                     List.find_map
                       (fun t ->
                         if not (uses a.kind t) then None
                         else
                           List.find_opt
                             (fun u -> uses b.kind u && shape u = shape t)
                             all
                           |> Option.map (fun u -> (t, u)))
                       all
                   with
                   | Some (t, u) ->
                       err line
                         (Printf.sprintf
                            "%s is declared as a %s and as a %s, and the \
                             domain has `%s` and `%s`: a sentence about %s \
                             could mean either. Give the two different names."
                            (quoted a.name) a.kind b.kind (Phrase.to_string t)
                            (Phrase.to_string u) (quoted a.name))
                   | None ->
                       err line
                         (Printf.sprintf
                            "%s is declared as a %s and as a %s. One name \
                             stands for one thing: give the two different \
                             names."
                            (quoted a.name) a.kind b.kind))
             rest;
           pairs rest
     in
     pairs things_at);
    (* Of a thing declared twice in one kind, one is kept, so that the one
       mistake is reported once. *)
    let things =
      List.fold_left
        (fun kept ((t : Domain.thing), _) ->
          if
            List.exists
              (fun (k : Domain.thing) ->
                k.kind = t.kind && same_name k.name t.name)
              kept
          then kept
          else kept @ [ t ])
        [] things_at
    in
    let facts (n : Source.node) rest =
      let items =
        List.map (fun s -> (n.line, s)) (commas rest)
        @ List.concat_map
            (fun (c : Source.node) ->
              if c.children <> [] then
                err c.line
                  "A fact stands on one line; nothing can be indented under it.";
              List.map (fun s -> (c.line, s)) (commas c.text))
            n.children
      in
      if items = [] then err n.line "Nothing is listed here.";
      let read =
        List.filter_map
          (fun (line, s) ->
            if figures s then (
              err line
                (Printf.sprintf
                   "%s stands alone between commas. A number is written \
                    without a comma in it: 1000, not 1,000."
                   (quoted s));
              None)
            else
              match T.parse things s with
              | Ok l -> Some (line, l)
              | Error m ->
                  err line m;
                  None)
          items
      in
      (* A fact beside its denial, or said twice, in one list. *)
      List.iteri
        (fun i (line, (f, pos)) ->
          List.iteri
            (fun j (_, (g, pos')) ->
              if j < i && f = g then
                err line
                  (if pos <> pos' then
                     Printf.sprintf
                       "%s and %s are both listed here. Both cannot hold: \
                        neither is taken over the other."
                       (quoted (T.show (g, pos')))
                       (quoted (T.show (f, pos)))
                   else
                     Printf.sprintf "%s is listed twice here."
                       (quoted (T.show (f, pos)))))
            read)
        read;
      List.map snd read
    in
    let no_children (n : Source.node) =
      if n.children <> [] then
        err n.line "Nothing can be indented under this line."
    in
    let read_due line text : due option =
      let text = String.trim text in
      let days, rest =
        match String.split_on_char ' ' text with
        | n :: ("days" | "day") :: (("before" | "after") as dir) :: rest
          when figures n ->
            let n = int_of_string n in
            ((if dir = "before" then -n else n), String.concat " " rest)
        | _ -> (0, text)
      in
      let whole_date =
        match D.scan "date" with
        | Some scan -> scan rest 0 = Some (String.length rest)
        | None -> false
      in
      if whole_date then
        Some { dline = line; base = `Date rest; days; written = text }
      else
        match T.parse things (rest ^ " is known") with
        | Ok (f, true) when D.value_kind f = Some "date" ->
            Some { dline = line; base = `Value f; days; written = text }
        | Ok (f, true) when D.value_kind f <> None ->
            err line
              (Printf.sprintf "%s is a %s, and `due:` takes a date."
                 (quoted rest)
                 (Option.get (D.value_kind f)));
            None
        | _ ->
            err line
              (Printf.sprintf
                 "I can't read %s as when this is due. After `due:` comes a \
                  date (2027-05-01), a date the domain names (run `vivace \
                  domain %s`), or `N days before` or `N days after` either, \
                  with N a whole number of days written in figures."
                 (quoted text) D.name);
            None
    in
    let rec outcome (n : Source.node) name : outcome =
      if name = "" then err n.line "This outcome has no name.";
      once n.children
        [ "done when"; "check"; "note"; "rules"; "due"; "should be done by" ];
      (* A name in quotes is only a name: nothing in it is read. *)
      let name, in_quotes =
        let k = String.length name in
        if k > 2 && name.[0] = '"' && name.[k - 1] = '"' then
          (String.sub name 1 (k - 2), true)
        else (name, false)
      in
      if String.contains name '"' then
        err n.line
          (Printf.sprintf
             "The name %s has a quote mark inside it, so a history could not \
              name it. Take the mark out."
             name);
      let note = ref None and done_when = ref None and check = ref None in
      let strict = ref None and independent = ref None in
      let must = ref [] and should = ref [] and due = ref None in
      let wanted_by = ref None in
      let parts = ref [] and ways = ref [] and others = ref false in
      List.iter
        (fun (c : Source.node) ->
          match
            (header "outcome" c.text, header "or by" c.text, header "by" c.text)
          with
          | Some nm, _, _ -> parts := outcome c nm :: !parts
          | _, Some nm, _ ->
              if !ways = [] then
                err c.line
                  "Write the expected way first, with `by`; `or by` adds an \
                   alternative to it.";
              ways := way c nm :: !ways
          | _, _, Some nm ->
              if !ways <> [] then
                err c.line
                  "An outcome has one expected way, written `by`. Write \
                   further ways as `or by`.";
              ways := way c nm :: !ways
          | None, None, None -> (
              if lower (strip_colon c.text) = "or others" then (
                no_children c;
                if !ways = [] then
                  err c.line
                    "`or others` follows at least one way written with `by`.";
                others := true)
              else
                match key c.text with
                | Some ("done when", rest) -> done_when := Some (facts c rest)
                | Some ("note", rest) ->
                    no_children c;
                    note := Some (unquote rest)
                | Some ("check", rest) ->
                    no_children c;
                    if rest = "" then
                      err c.line
                        "Say after `check:` what someone should look at to \
                         know the outcome is really done."
                    else check := Some (unquote rest)
                | Some ("rules", rest) ->
                    no_children c;
                    rules c.line rest strict independent
                | Some ("must", rest) -> must := !must @ facts c rest
                | Some ("should", rest) -> should := !should @ facts c rest
                | Some ("due", rest) ->
                    no_children c;
                    due := read_due c.line rest
                | Some ("should be done by", rest) ->
                    no_children c;
                    wanted_by := read_due c.line rest
                | _ ->
                    err c.line
                      (Printf.sprintf
                         "I don't understand %s inside an outcome. An outcome \
                          can hold: `done when:`, `check:`, `must:`, \
                          `should:`, `due:`, `should be done by:`, `rules:`, \
                          `note:`, `outcome NAME`, `by NAME`, `or by NAME`, \
                          `or others`."
                         (quoted c.text))))
        n.children;
      let parts = List.rev !parts and ways = List.rev !ways in
      (* A name that is itself a fact says when the outcome is done. *)
      let named =
        if in_quotes then None
        else
          match T.parse things name with
          | Ok l -> Some l
          | Error m ->
              (* Not a fact, yet read as two, or one word from one: said, not
                 taken for a free name (D49). *)
              let two =
                let w = "can be read" in
                let k = String.length w in
                let rec has i =
                  i + k <= String.length m
                  && (String.sub m i k = w || has (i + 1))
                in
                has 0
              in
              if two then err n.line m
              else if
                List.length (commas name) > 1
                && List.exists
                     (fun part ->
                       Result.is_ok (T.parse things part)
                       || T.misnamed part <> None)
                     (commas name)
              then
                err n.line
                  (Printf.sprintf
                     "The name %s has a comma, and part of it reads as a fact: \
                      it could be a list of facts, or only a name. For an \
                      outcome that is done when several facts hold, give it a \
                      name and list them under `done when:`; if it is a name, \
                      put it in quotes."
                     (quoted name))
              else
                Option.iter
                  (fun form ->
                    err n.line
                      (Printf.sprintf
                         "The name %s has the words of the fact `%s`, with \
                          something the plan does not declare where a thing \
                          stands. So it could be that fact, or only a name. If \
                          it is the fact, declare the thing; if it is a name, \
                          put it in quotes."
                         (quoted name) form))
                  (T.misnamed name);
              None
      in
      let done_when, restates =
        match (!done_when, named) with
        | None, Some l -> (Some [ l ], false)
        | Some [ l' ], Some l when l' = l -> (Some [ l ], true)
        (* The name's fact with more beside it: said once, and more said. *)
        | (Some ls as d), Some l when List.mem l ls -> (d, false)
        | (Some _ as d), Some l ->
            err n.line
              (Printf.sprintf
                 "The name %s is itself a fact, which says when the outcome is \
                  done, and `done when:` says something else. Say it once: \
                  drop `done when:`, add the name's fact to it, or put the \
                  name in quotes."
                 (quoted (T.show l)));
            (d, false)
        | d, _ -> (d, false)
      in
      if parts <> [] && ways <> [] then
        err n.line
          (Printf.sprintf
             "%s has both parts and ways. Put the outcomes that belong to one \
              way under that way, or remove the ways."
             (quoted name));
      {
        name;
        line = n.line;
        note = !note;
        done_when;
        restates;
        check = !check;
        strict = !strict;
        independent = !independent;
        must = !must;
        should = !should;
        due = !due;
        wanted_by = !wanted_by;
        how =
          (if ways <> [] then Ways (ways, !others)
           else if parts <> [] then Parts parts
           else Unplanned);
      }
    and way (n : Source.node) wname : way =
      (* A name in quotes is only a name. *)
      let wname = unquote wname in
      if wname = "" then err n.line "This way has no name.";
      once n.children [ "needs"; "also gives"; "tries"; "note" ];
      if String.contains wname '"' then
        err n.line
          (Printf.sprintf
             "The name of the way %s has a quote mark in it, so a history \
              could not name it. Take the mark out."
             (quoted wname));
      let note = ref None
      and needs = ref None
      and gives = ref None
      and tries = ref None
      and steps = ref [] in
      List.iter
        (fun (c : Source.node) ->
          match header "outcome" c.text with
          | Some nm -> steps := outcome c nm :: !steps
          | None -> (
              match key c.text with
              | Some ("needs", rest) ->
                  if lower rest = "nothing" && c.children = [] then
                    needs := Some []
                  else needs := Some (facts c rest)
              | Some ("also gives", rest) -> gives := Some (facts c rest)
              | Some ("tries", rest) -> (
                  no_children c;
                  match
                    if figures rest then int_of_string_opt rest else None
                  with
                  | Some k when k >= 1 -> tries := Some k
                  | _ ->
                      err c.line
                        "`tries:` takes a whole number, 1 or more, as in \
                         `tries: 2`: how many times the way may fail before it \
                         is ruled out.")
              | Some ("note", rest) ->
                  no_children c;
                  note := Some (unquote rest)
              | _ ->
                  err c.line
                    (Printf.sprintf
                       "I don't understand %s inside a way. A way can hold: \
                        `needs:`, `also gives:`, `tries:`, `note:`, `outcome \
                        NAME`."
                       (quoted c.text))))
        n.children;
      let steps = List.rev !steps in
      {
        wname;
        wline = n.line;
        wnote = !note;
        tries = !tries;
        detail =
          (if !needs = None && !gives = None && steps = [] then Outline
           else
             Detailed
               {
                 needs = Option.value !needs ~default:[];
                 gives = Option.value !gives ~default:[];
                 steps;
               });
      }
    in
    once nodes [ "domain"; "rules" ];
    let title = ref None and known = ref [] and goals = ref [] in
    let must_plan = ref [] and should_plan = ref [] in
    let strict = ref None and independent = ref None in
    let support = ref [] in
    List.iter
      (fun (n : Source.node) ->
        match
          (header "plan" n.text, header "goal" n.text, header "outcome" n.text)
        with
        | Some t, _, _ ->
            no_children n;
            if !title <> None then
              err n.line
                "A plan has one name: `plan NAME` stands twice. Neither is \
                 taken over the other.";
            title := Some t
        | _, Some nm, _ -> goals := outcome n nm :: !goals
        | _, _, Some nm -> support := outcome n nm :: !support
        | None, None, None -> (
            match key n.text with
            | Some ("domain", _) -> no_children n
            | Some ("known", rest) -> known := !known @ facts n rest
            | Some ("rules", rest) ->
                no_children n;
                rules n.line rest strict independent
            | Some ("must", rest) -> must_plan := !must_plan @ facts n rest
            | Some ("should", rest) ->
                should_plan := !should_plan @ facts n rest
            | Some (k, _) when T.kind_of_plural k <> None -> ()
            | _ ->
                err n.line
                  (Printf.sprintf
                     "I don't understand %s at the top of a plan. The top can \
                      hold: `plan NAME`, `domain: %s`, %s, `known:`, `rules:`, \
                      `must:`, `should:`, `goal NAME`, `outcome NAME`."
                     (quoted n.text) D.name
                     (String.concat ", "
                        (List.map
                           (fun (k : Domain.kind) -> "`" ^ k.plural ^ ":`")
                           D.kinds)))))
      nodes;
    let goals = List.rev !goals and support = List.rev !support in
    (let rec pairs = function
       | [] -> ()
       | (f, pos) :: rest ->
           if List.exists (fun (g, pos') -> g = f && pos' <> pos) rest then
             if
               not
                 (List.exists
                    (fun (_, m) ->
                      let w = "are both listed here" in
                      let k = String.length w in
                      let rec has i =
                        i + k <= String.length m
                        && (String.sub m i k = w || has (i + 1))
                      in
                      has 0)
                    !errors)
             then
               err 1
                 (Printf.sprintf
                    "`known:` says both %s and %s. Both cannot hold: neither \
                     is taken over the other."
                    (quoted (T.show (f, pos)))
                    (quoted (T.show (f, not pos))));
           pairs rest
     in
     pairs !known);
    (* A limit said at the top holds for every goal. *)
    let goals =
      List.map
        (fun (g : outcome) ->
          {
            g with
            must = !must_plan @ g.must;
            should = !should_plan @ g.should;
          })
        goals
    in
    (* A `must:` gates every way beneath it: each way needs it. *)
    let rec gate above (o : outcome) : outcome =
      let above = bind_limits (above @ o.must) o in
      let add needs =
        needs @ List.filter (fun l -> not (List.mem l needs)) above
      in
      match o.how with
      | Unplanned -> o
      | Parts ps -> { o with how = Parts (List.map (gate above) ps) }
      | Ways (ws, more) ->
          {
            o with
            how =
              Ways
                ( List.map
                    (fun w ->
                      match w.detail with
                      | Outline -> w
                      | Detailed d ->
                          {
                            w with
                            detail =
                              Detailed
                                {
                                  d with
                                  needs = add d.needs;
                                  steps = List.map (gate above) d.steps;
                                };
                          })
                    ws,
                  more );
          }
    in
    let goals = List.map (gate []) goals
    and support = List.map (gate []) support in
    if !title = None && nodes <> [] then
      err 1 "The plan has no name. Start with a line `plan NAME`.";
    if goals = [] && !errors = [] then
      err 1
        "The plan has no goal. Write what the plan exists for as `goal NAME`; \
         `outcome NAME` at the top is for what serves the goals.";
    (* Names of outcomes are unique across the plan. *)
    let seen = Hashtbl.create 16 in
    let rec names (o : outcome) =
      (match Hashtbl.find_opt seen (lower o.name) with
      | Some first ->
          err o.line
            (Printf.sprintf
               "Two outcomes are named %s (lines %d and %d). Give each its own \
                name."
               (quoted o.name) first o.line)
      | None -> Hashtbl.add seen (lower o.name) o.line);
      (match T.parse things o.name with
      | Ok l when not (Hashtbl.mem seen (lower (T.show l))) ->
          Hashtbl.add seen (lower (T.show l)) o.line
      | Ok l when Hashtbl.find seen (lower (T.show l)) <> o.line ->
          err o.line
            (Printf.sprintf
               "Two outcomes are named by one fact, %s, in two spellings \
                (lines %d and %d). An outcome is declared once."
               (quoted (T.show l))
               (Hashtbl.find seen (lower (T.show l)))
               o.line)
      | _ -> ());
      match o.how with
      | Unplanned -> ()
      | Parts ps -> List.iter names ps
      | Ways (ws, _) ->
          List.iter
            (fun w ->
              match w.detail with
              | Outline -> ()
              | Detailed d -> List.iter names d.steps)
            ws
    in
    List.iter names (goals @ support);
    if !errors <> [] then Error (List.sort_uniq compare !errors)
    else
      Ok
        {
          title = Option.get !title;
          things;
          known = !known;
          strict_plan = !strict = Some true;
          independent_plan = !independent = Some true;
          goals;
          support;
        }

  (* ---- Checking --------------------------------------------------- *)

  type chain = (string * string) list
  (** A backup way an outcome sits under: (outcome, way). What is produced under
      a backup way exists only for what is under it too. *)

  type source = { by : string; chain : chain; planned : bool }

  let rec is_prefix a b =
    match (a, b) with
    | [], _ -> true
    | x :: a, y :: b -> x = y && is_prefix a b
    | _ :: _, [] -> false

  let steps_of w = match w.detail with Outline -> [] | Detailed d -> d.steps

  let rec subtree (o : outcome) : string list =
    o.name
    ::
    (match o.how with
    | Unplanned -> []
    | Parts ps -> List.concat_map subtree ps
    | Ways (ws, _) ->
        List.concat_map (fun w -> List.concat_map subtree (steps_of w)) ws)

  (** What an outcome leaves true by its expected route. *)
  let rec effects (o : outcome) : literal list =
    Option.value o.done_when ~default:[]
    @
    match o.how with
    | Unplanned -> []
    | Parts ps -> List.concat_map effects ps
    | Ways (w :: _, _) -> way_effects w
    | Ways ([], _) -> []

  and way_effects w =
    match w.detail with
    | Outline -> []
    | Detailed d -> d.gives @ List.concat_map effects d.steps

  type analysis = {
    report : report;
    outcomes : outcome list;  (** every outcome, in the plan's order *)
    reserve : string list;  (** outcomes that sit under a way held in reserve *)
    edges : (string, string * string) Hashtbl.t;
        (** what waits on what, and why *)
  }

  let analyse ?known ?(undecided = []) (p : plan) : analysis =
    let items = ref [] in
    let add sev msg = items := (sev, msg) :: !items in
    let show l = quoted (T.show l) in
    (* Whether a fact can be relied on. A plan alone says so under `known:`;
       with a history, the state says so, and it is asked (see [reading]). *)
    let known =
      match known with
      | Some k -> k
      | None -> (
          fun (f, pos) ->
            let truths =
              List.filter_map (fun (g, v) -> if v then Some g else None) p.known
            in
            let found =
              if D.derived f then D.derive truths f
              else if List.exists (fun (g, v) -> v && D.rivals g f) p.known then
                Some false
              else Option.map snd (List.find_opt (fun (g, _) -> g = f) p.known)
            in
            match found with
            | Some v -> if v = pos then Tri.True else Tri.False
            | None -> Tri.Unknown)
    in
    (* Two things said to be known, of which at most one can be true. *)
    let rec clash = function
      | [] -> ()
      | (f, true) :: rest ->
          List.iter
            (fun (g, v) ->
              if v && D.rivals f g then
                add Problem
                  (Printf.sprintf
                     "`known:` says both %s and %s, and the domain allows at \
                      most one of them. Keep the one that is true."
                     (show (f, true))
                     (show (g, true))))
            rest;
          clash rest
      | _ :: rest -> clash rest
    in
    clash p.known;
    (* Every outcome with the backup ways it sits under. *)
    let entries = ref [] in
    let rec visit chain (o : outcome) =
      entries := (o, chain) :: !entries;
      match o.how with
      | Unplanned -> ()
      | Parts ps -> List.iter (visit chain) ps
      | Ways (ws, _) ->
          List.iteri
            (fun i w ->
              let chain =
                if i = 0 then chain else chain @ [ (o.name, w.wname) ]
              in
              List.iter (visit chain) (steps_of w))
            ws
    in
    List.iter (visit []) (p.goals @ p.support);
    let entries = List.rev !entries in
    let way_chain (o : outcome) chain i w =
      if i = 0 then chain else chain @ [ (o.name, w.wname) ]
    in
    (* Who makes each literal true. *)
    let producers : (literal * source) list =
      List.concat_map
        (fun ((o : outcome), chain) ->
          let planned = o.how <> Unplanned in
          (* A whole that restates what its pieces make true is not a
             second producer of it. *)
          let inner =
            match o.how with
            | Parts ps -> List.concat_map effects ps
            | Ways (w :: _, _) -> way_effects w
            | _ -> []
          in
          List.filter_map
            (fun l ->
              if List.mem l inner then None
              else Some (l, { by = o.name; chain; planned }))
            (Option.value o.done_when ~default:[])
          @
          match o.how with
          | Ways (ws, _) ->
              List.concat
                (List.mapi
                   (fun i w ->
                     match w.detail with
                     | Outline -> []
                     | Detailed d ->
                         List.map
                           (fun l ->
                             ( l,
                               {
                                 by = o.name;
                                 chain = way_chain o chain i w;
                                 planned = true;
                               } ))
                           d.gives)
                   ws)
          | _ -> [])
        entries
    in
    let sources l ~chain ~inside =
      List.filter_map
        (fun (l', s) ->
          if
            (l' = l || (snd l' && List.mem (fst l') (D.settled_by (fst l))))
            && is_prefix s.chain chain
          then Some s
          else None)
        producers
      |> List.partition (fun s -> not (List.mem s.by inside))
    in
    let makes l t =
      if lower (T.show l) = lower t then "which is an outcome of the plan"
      else if
        List.exists (fun (l', (s : source)) -> l' = l && s.by = t) producers
      then Printf.sprintf "which %s makes true" (quoted t)
      else Printf.sprintf "which is settled once %s is done" (quoted t)
    in
    let ways_n = ref 0 in
    (* Graph of what waits on what, for the cycle check. Each edge says
       why the first waits on the second. *)
    let edges : (string, string * string) Hashtbl.t = Hashtbl.create 32 in
    let edge a b why =
      if not (List.exists (fun (b', _) -> b' = b) (Hashtbl.find_all edges a))
      then Hashtbl.add edges a (b, why)
    in
    let rec inherit_edges l targets (o : outcome) =
      List.iter
        (fun t ->
          edge o.name t
            (Printf.sprintf "%s is a step of a way that needs %s, %s"
               (quoted o.name) (show l) (makes l t)))
        targets;
      match o.how with
      | Unplanned -> ()
      | Parts ps -> List.iter (inherit_edges l targets) ps
      | Ways (ws, _) ->
          List.iter
            (fun w -> List.iter (inherit_edges l targets) (steps_of w))
            ws
    in
    let includes (o : outcome) (c : outcome) =
      edge o.name c.name
        (Printf.sprintf "%s includes %s" (quoted o.name) (quoted c.name))
    in
    (* Faults of the same need are reported once, naming every way that
       has the need. *)
    let unmet : ([ `False | `Unknown ] * literal * string) list ref = ref [] in
    let waits : (string * string * literal) list ref = ref [] in
    let unplanned = ref [] in
    List.iter
      (fun ((o : outcome), chain) ->
        let label = quoted o.name in
        let at n = Printf.sprintf " [line %d]" n in
        (match (o.done_when, o.how) with
        | None, (Unplanned | Ways _) ->
            add Open
              (Printf.sprintf
                 "%s does not say when it is done. Add `done when:`.%s" label
                 (at o.line))
        | _ -> ());
        match o.how with
        | Unplanned -> unplanned := o :: !unplanned
        | Parts ps -> (
            List.iter (includes o) ps;
            match o.done_when with
            | None -> ()
            | Some lits ->
                let made = List.concat_map effects ps in
                let lookup l = if List.mem l made then Tri.True else known l in
                List.iter
                  (fun l ->
                    add Problem
                      (Printf.sprintf
                         "%s is done when %s, but none of its parts makes that \
                          true. Add a part that does, or drop it from `done \
                          when:`.%s"
                         label (show l) (at o.line)))
                  (Condition.blocking lookup
                     (Condition.All (List.map (fun l -> Condition.Lit l) lits)))
            )
        | Ways (ws, others) ->
            if others then
              add Alternative
                (Printf.sprintf
                   "%s: other ways are said to exist and are not described."
                   label);
            List.iteri
              (fun i w ->
                incr ways_n;
                let wlabel =
                  Printf.sprintf "%s (%s way to %s)" (quoted w.wname)
                    (if i = 0 then "the" else "another")
                    label
                in
                match w.detail with
                | Outline ->
                    if i = 0 then
                      add Open
                        (Printf.sprintf
                           "%s is only outlined. Say what it needs (`needs: \
                            nothing` if nothing).%s"
                           wlabel (at w.wline))
                    else
                      add Alternative
                        (Printf.sprintf "%s is only outlined." wlabel)
                | Detailed d -> (
                    let chain = way_chain o chain i w in
                    let inside = subtree o in
                    List.iter (includes o) d.steps;
                    List.iter
                      (fun l ->
                        if known l <> Tri.True then (
                          let outside, within = sources l ~chain ~inside in
                          let targets = List.map (fun s -> s.by) outside in
                          List.iter
                            (fun t ->
                              edge o.name t
                                (Printf.sprintf "%s needs %s, %s"
                                   (quoted w.wname) (show l) (makes l t)))
                            targets;
                          List.iter (inherit_edges l targets) d.steps;
                          match
                            ( List.find_opt (fun s -> s.planned) outside,
                              outside,
                              within,
                              known l )
                          with
                          | Some _, _, _, _ -> ()
                          | None, s :: _, _, _ ->
                              waits := (s.by, wlabel, l) :: !waits
                          | None, [], s :: _, _ ->
                              add Problem
                                (Printf.sprintf
                                   "%s needs %s before it starts, but that is \
                                    only made true by %s, which is part of it. \
                                    Move the need to the step that has it, or \
                                    make it true elsewhere.%s"
                                   wlabel (show l) (quoted s.by) (at w.wline))
                          | None, [], [], Tri.False ->
                              unmet := (`False, l, wlabel) :: !unmet
                          | None, [], [], _ ->
                              unmet := (`Unknown, l, wlabel) :: !unmet))
                      d.needs;
                    if d.steps <> [] then
                      match o.done_when with
                      | None -> ()
                      | Some lits ->
                          let made = way_effects w in
                          List.iter
                            (fun l ->
                              if (not (List.mem l made)) && known l <> Tri.True
                              then
                                add Problem
                                  (Printf.sprintf
                                     "%s is done when %s, but the steps of %s \
                                      do not make that true. Add a step that \
                                      is done when it holds, widen the `done \
                                      when:` of a step that nearly does, or \
                                      state it under `also gives:`.%s"
                                     label (show l) (quoted w.wname) (at o.line)))
                            lits))
              ws)
      entries;
    let unmet = List.rev !unmet in
    let rec each_need seen = function
      | [] -> ()
      | (kind, l, _) :: rest ->
          (if not (List.mem (kind, l) seen) then
             let who =
               List.filter_map
                 (fun (k, l', w) -> if k = kind && l' = l then Some w else None)
                 unmet
             in
             let subject =
               match who with
               | [ w ] -> w ^ " needs"
               | ws -> String.concat " and " ws ^ " each need"
             in
             add Problem
               (match kind with
               | `False ->
                   Printf.sprintf
                     "%s %s, but that is known to be false and nothing in the \
                      plan changes it. Add an outcome, with a way, that is \
                      done when it holds."
                     subject (show l)
               | `Unknown when D.derived (fst l) ->
                   Printf.sprintf
                     "%s %s, and that cannot be told yet: nothing in the plan \
                      finds out the value, and `known:` does not give it. Add \
                      an outcome that is done when it is known (%s), or give \
                      the value under `known:`."
                     subject (show l)
                     (match D.settled_by (fst l) with
                     | [] -> "a fact that gives the value"
                     | ks ->
                         String.concat ", "
                           (List.map (fun k -> "`" ^ T.show (k, true) ^ "`") ks))
               | `Unknown ->
                   Printf.sprintf
                     "%s %s, but nothing in the plan makes that true and it is \
                      not listed under `known:`. Add an outcome, with a way, \
                      that is done when it holds; or, if it is already true, \
                      list it under `known:`."
                     subject (show l)));
          each_need ((kind, l) :: seen) rest
    in
    each_need [] unmet;
    List.iter
      (fun (o : outcome) ->
        let waiting =
          List.rev !waits
          |> List.filter_map (fun (by, w, l) ->
              if by = o.name then
                Some (Printf.sprintf "%s, which needs %s" w (show l))
              else None)
        in
        let waiting =
          if waiting = [] then ""
          else " Waiting on it: " ^ String.concat "; " waiting ^ "."
        in
        add Open
          (match List.assoc_opt o.name undecided with
          | Some why ->
              Printf.sprintf "%s needs a decision. %s%s [line %d]"
                (quoted o.name) why waiting o.line
          | None ->
              Printf.sprintf
                "%s has no way to achieve it yet. Add `by NAME` under it.%s \
                 [line %d]"
                (quoted o.name) waiting o.line))
      (List.rev !unplanned);
    (* A cycle of waiting. *)
    let state = Hashtbl.create 32 in
    let found = ref None in
    let rec dfs path n =
      if !found = None then
        match Hashtbl.find_opt state n with
        | Some `Done -> ()
        | Some `Active ->
            let rec cut = function
              | [] -> []
              | x :: rest -> if x = n then [ x ] else x :: cut rest
            in
            found := Some (List.rev (n :: cut path))
        | None ->
            Hashtbl.replace state n `Active;
            List.iter
              (fun (m, _) -> dfs (n :: path) m)
              (List.rev (Hashtbl.find_all edges n));
            Hashtbl.replace state n `Done
    in
    List.iter (fun ((o : outcome), _) -> dfs [] o.name) entries;
    (match !found with
    | Some cycle ->
        let rec reasons = function
          | a :: (b :: _ as rest) ->
              List.assoc b (Hashtbl.find_all edges a) :: reasons rest
          | _ -> []
        in
        add Problem
          (Printf.sprintf
             "These outcomes wait on each other, so none of them can start: \
              %s. The reasons: %s. One of these needs has to go, or be met \
              some other way."
             (String.concat " waits on " (List.map quoted cycle))
             (String.concat "; " (reasons cycle)))
    | None -> ());
    (* Advice: nothing here makes the plan wrong. *)
    let all_needs =
      List.concat_map
        (fun ((o : outcome), _) ->
          match o.how with
          | Ways (ws, _) ->
              List.concat_map
                (fun w ->
                  match w.detail with
                  | Detailed d -> List.map (fun l -> (o, l)) d.needs
                  | Outline -> [])
                ws
          | _ -> [])
        entries
    in
    List.iter
      (fun (o : outcome) ->
        if o.check = None then
          add Suggestion
            (Printf.sprintf
               "The goal %s does not say how anyone will check that it is \
                reached. Add `check:` with what to look at. [line %d]"
               (quoted o.name) o.line))
      p.goals;
    List.iter
      (fun ((o : outcome), _) ->
        if
          o.strict = Some true && o.check = None && o.how <> Unplanned
          && match o.how with Parts _ -> false | _ -> true
        then
          add Problem
            (Printf.sprintf
               "%s is `strict`, so what needs it waits for its check, but it \
                does not say how it is checked. Add `check:`. [line %d]"
               (quoted o.name) o.line))
      entries;
    List.iter
      (fun ((o : outcome), _) ->
        if o.restates then
          add Suggestion
            (Printf.sprintf
               "%s is named after the fact that makes it done, so its `done \
                when:` line says nothing more and can go. [line %d]"
               (quoted o.name) o.line))
      entries;
    List.iter
      (fun (o : outcome) ->
        let made = effects o and inside = subtree o in
        if
          not
            (List.exists
               (fun ((user : outcome), l) ->
                 (List.mem l made
                 || List.exists
                      (fun k -> List.mem (k, true) made)
                      (D.settled_by (fst l)))
                 && not (List.mem user.name inside))
               all_needs)
        then
          add Suggestion
            (Printf.sprintf
               "Nothing in the plan needs what %s makes true. If the plan \
                exists for it, write it as a `goal`; if not, it may not belong \
                here. [line %d]"
               (quoted o.name) o.line))
      p.support;
    let mentioned =
      List.concat_map T.mentions
        (p.known
        @ List.concat_map
            (fun ((o : outcome), _) ->
              Option.value o.done_when ~default:[]
              @
              match o.how with
              | Ways (ws, _) ->
                  List.concat_map
                    (fun w ->
                      match w.detail with
                      | Detailed d -> d.needs @ d.gives
                      | Outline -> [])
                    ws
              | _ -> [])
            entries)
    in
    List.iter
      (fun (t : Domain.thing) ->
        if not (List.mem t.name mentioned) then
          add Suggestion
            (Printf.sprintf
               "%s is declared as a %s, and no fact in the plan mentions it."
               (quoted t.name) t.kind))
      p.things;
    {
      report =
        {
          title = Printf.sprintf "%s (%s)" p.title D.name;
          counts = (List.length p.goals, List.length entries, !ways_n);
          items = List.rev !items;
        };
      outcomes = List.map fst entries;
      reserve =
        List.filter_map
          (fun ((o : outcome), chain) ->
            if chain = [] then None else Some o.name)
          entries;
      edges;
    }

  let check ?known ?undecided p = (analyse ?known ?undecided p).report

  (* ---- Questions about a plan ------------------------------------- *)

  let rec find_outcome name (os : outcome list) : outcome option =
    List.find_map
      (fun (o : outcome) ->
        if lower o.name = lower name then Some o
        else
          match o.how with
          | Unplanned -> None
          | Parts ps -> find_outcome name ps
          | Ways (ws, _) ->
              List.find_map (fun w -> find_outcome name (steps_of w)) ws)
      os

  let all_names a = List.map (fun (o : outcome) -> o.name) a.outcomes

  let no_outcome a name =
    Error
      (Printf.sprintf "The plan has no outcome named %s. Its outcomes are: %s."
         (quoted name)
         (String.concat ", " (List.map quoted (all_names a))))

  (** Everything reached from [start] by [next], nearest first. *)
  let reach next start =
    let seen = ref [ start ] and out = ref [] in
    let rec go frontier =
      let found =
        List.concat_map next frontier
        |> List.filter (fun n ->
            if List.mem n !seen then false
            else (
              seen := n :: !seen;
              true))
      in
      if found <> [] then (
        out := !out @ found;
        go found)
    in
    go [ start ];
    !out

  let direct a name = List.rev (Hashtbl.find_all a.edges name)

  let reverse a name =
    List.concat_map
      (fun n ->
        List.filter_map
          (fun (m, why) -> if m = name then Some (n, why) else None)
          (direct a n))
      (all_names a)

  let relation ~heading ~none ~further edges_of ?known ?(undecided = [])
      (p : plan) name =
    let a = analyse ?known ~undecided p in
    match find_outcome name (p.goals @ p.support) with
    | None -> no_outcome a name
    | Some o ->
        let b = Buffer.create 256 in
        let first = edges_of a o.name in
        (match List.assoc_opt o.name undecided with
        | Some why ->
            Printf.bprintf b "%s needs a decision. %s\n\n" (quoted o.name) why
        | None -> ());
        if first = [] then Printf.bprintf b "%s %s.\n" (quoted o.name) none
        else (
          Printf.bprintf b "%s %s\n" (quoted o.name) heading;
          List.iter
            (fun (n, why) -> Printf.bprintf b "  - %s: %s\n" (quoted n) why)
            first;
          let rest =
            reach (fun n -> List.map fst (edges_of a n)) o.name
            |> List.filter (fun n -> not (List.mem_assoc n first))
          in
          if rest <> [] then
            Printf.bprintf b "\n%s\n  %s\n" further
              (String.concat ", " (List.map quoted rest)));
        Ok (Buffer.contents b)

  let waits =
    relation ~heading:"waits on" ~none:"waits on nothing"
      ~further:"And, through those, on" direct

  let holds =
    relation ~heading:"holds up" ~none:"holds nothing up"
      ~further:"And, through those" reverse

  (** A piece of work that someone does: an outcome with no outcomes inside its
      expected way. *)
  let is_leaf (o : outcome) =
    match o.how with
    | Unplanned -> true
    | Parts _ -> false
    | Ways (w :: _, _) -> steps_of w = []
    | Ways ([], _) -> true

  let work_name ?(undecided = []) (o : outcome) =
    match o.how with
    | Ways (w :: _, _) ->
        Printf.sprintf "%s, for %s" (quoted w.wname) (quoted o.name)
    | _ ->
        Printf.sprintf "%s (%s)" (quoted o.name)
          (if List.mem_assoc o.name undecided then "needs a decision"
           else "no way yet")

  (** The work in stages: everything in a stage can go on at once, after the
      stages before it. *)
  let order ?known ?(finished = []) ?(undecided = []) (p : plan) : string =
    let a = analyse ?known ~undecided p in
    let b = Buffer.create 256 in
    let placed = Hashtbl.create 32 in
    let expected =
      List.filter
        (fun (o : outcome) -> not (List.mem o.name a.reserve))
        a.outcomes
    in
    let free (o : outcome) =
      List.for_all
        (fun (m, _) -> Hashtbl.mem placed m || List.mem m a.reserve)
        (direct a o.name)
    in
    let place (o : outcome) = Hashtbl.replace placed o.name () in
    (* The wholes that the work placed so far completes. *)
    let rec completed remaining =
      let now, later =
        List.partition (fun o -> (not (is_leaf o)) && free o) remaining
      in
      if now = [] then ([], remaining)
      else (
        List.iter place now;
        let more, later = completed later in
        (now @ more, later))
    in
    let completes wholes =
      if wholes <> [] then
        Printf.bprintf b "  which completes: %s\n"
          (String.concat ", "
             (List.map (fun (o : outcome) -> quoted o.name) wholes))
    in
    let rec stages n remaining =
      if remaining <> [] then
        let now, later =
          List.partition (fun o -> is_leaf o && free o) remaining
        in
        if now = [] then
          Printf.bprintf b
            "\n\
             These wait on each other and cannot be ordered: %s. Run `vivace \
             check` for the reasons.\n"
            (String.concat ", "
               (List.map (fun (o : outcome) -> quoted o.name) later))
        else (
          Printf.bprintf b "\nStage %d\n" n;
          List.iter
            (fun o ->
              place o;
              Printf.bprintf b "  - %s\n" (work_name ~undecided o))
            now;
          let wholes, later = completed later in
          completes wholes;
          stages (n + 1) later)
    in
    let expected =
      List.filter
        (fun (o : outcome) ->
          if List.mem o.name finished then (
            place o;
            false)
          else not (List.mem o.name a.reserve))
        expected
    in
    Printf.bprintf b
      "%s: the order the plan allows. Work in one stage can go on at the same \
       time.\n"
      p.title;
    if finished <> [] then
      Printf.bprintf b "\nAlready done: %s\n"
        (String.concat ", " (List.map quoted finished));
    stages 1 expected;
    if a.reserve <> [] then
      Printf.bprintf b
        "\nNot placed, because they belong to ways held in reserve: %s\n"
        (String.concat ", " (List.map quoted a.reserve));
    Buffer.contents b

  (* ---- The history ------------------------------------------------ *)

  type wayref = { way : string; of_outcome : string option }

  type action =
    | Started of wayref
    | Finished of wayref
    | Failed of wayref
    | Cancelled of wayref
    | Ruled_out of wayref
    | Changed_plan of string  (** to a version, named as its source names it *)
    | Confirmed of string  (** an outcome, checked and found done *)
    | Rejected of string  (** an outcome, checked and found not done *)
    | Observed of literal list
    | Chose of wayref

  type event = {
    eline : int;
    date : string;
    who : string;
    action : action;
    enote : string option;
  }

  type history = { of_plan : string; plan_file : string; events : event list }

  let is_date s =
    String.length s = 10
    && s.[4] = '-'
    && s.[7] = '-'
    && (let digits = ref true in
        String.iteri
          (fun i c ->
            if i <> 4 && i <> 7 && not (c >= '0' && c <= '9') then
              digits := false)
          s;
        !digits)
    &&
    let m = int_of_string (String.sub s 5 2)
    and d = int_of_string (String.sub s 8 2)
    and y = int_of_string (String.sub s 0 4) in
    let leap = (y mod 4 = 0 && y mod 100 <> 0) || y mod 400 = 0 in
    let days =
      match m with
      | 2 -> if leap then 29 else 28
      | 4 | 6 | 9 | 11 -> 30
      | _ -> 31
    in
    m >= 1 && m <= 12 && d >= 1 && d <= days

  (** [quoted_name {|"A" for "B"|}] is [Some ("A", {| for "B"|})]. *)
  let quoted_name s =
    let s = String.trim s in
    if String.length s < 2 || s.[0] <> '"' then None
    else
      match String.index_from_opt s 1 '"' with
      | None -> None
      | Some j ->
          Some
            ( String.sub s 1 (j - 1),
              String.sub s (j + 1) (String.length s - j - 1) )

  let event_forms =
    "`started \"WAY\"`, `finished \"WAY\"`, `failed \"WAY\"`, `cancelled \
     \"WAY\"`, `ruled out \"WAY\"`, `observed: FACT, FACT`, `chose \"WAY\" for \
     \"OUTCOME\"`, `confirmed \"OUTCOME\"`, `rejected \"OUTCOME\"`, `changed \
     the plan to FILE`"

  let read_history things text : (history, (int * string) list) result =
    let errors = ref [] in
    let err line msg = errors := (line, msg) :: !errors in
    let nodes =
      try Source.parse text
      with Source.Error (line, msg) ->
        err line msg;
        List.iter (fun (l, m) -> err l m) (Source.comment_problems text);
        []
    in
    let unread = !errors <> [] in
    let title = ref None and plan_file = ref None and events = ref [] in
    let wayref line rest =
      match quoted_name rest with
      | None ->
          err line
            "Name the way in double quotes, as it is named in the plan: \
             `started \"Pay by card\"`.";
          None
      | Some (way, rest) -> (
          let rest = String.trim rest in
          if rest = "" then Some { way; of_outcome = None }
          else
            match header "for" rest with
            | Some o -> (
                match quoted_name o with
                | Some (o, "") -> Some { way; of_outcome = Some o }
                | _ ->
                    err line
                      "After `for`, name the outcome in double quotes and \
                       nothing more.";
                    None)
            | None ->
                err line
                  (Printf.sprintf
                     "I don't understand %s after the way's name. Only `for \
                      \"OUTCOME\"` can follow it."
                     (quoted rest));
                None)
    in
    List.iter
      (fun (n : Source.node) ->
        match (header "history of" n.text, key n.text) with
        | Some t, _ ->
            if !title <> None then
              err n.line
                "`history of` stands twice here. It is said once: neither is \
                 taken over the other.";
            title := Some t
        | None, Some ("plan", f) ->
            if !plan_file <> None then
              err n.line
                "`plan:` stands twice here. A history is of one plan: neither \
                 line is taken over the other.";
            plan_file := Some f
        | None, _ -> (
            let date, rest =
              match String.index_opt n.text ' ' with
              | Some i ->
                  ( String.sub n.text 0 i,
                    String.sub n.text i (String.length n.text - i) )
              | None -> (n.text, "")
            in
            if not (is_date date) then
              err n.line
                (Printf.sprintf
                   "An event starts with the date it happened, as YYYY-MM-DD, \
                    a day that exists; %s is not one. An event reads \
                    `2027-01-04 Ana: started \"Ask her manager\"`."
                   (quoted date))
            else
              match String.index_opt rest ':' with
              | None ->
                  err n.line
                    "After the date, say who and then what, with a colon \
                     between: `2027-01-04 Ana: started \"Ask her manager\"`."
              | Some i -> (
                  let who = String.trim (String.sub rest 0 i) in
                  let what =
                    String.trim
                      (String.sub rest (i + 1) (String.length rest - i - 1))
                  in
                  if who = "" then err n.line "Say who, before the colon.";
                  let note = ref None in
                  List.iter
                    (fun (c : Source.node) ->
                      match key c.text with
                      | Some ("note", r) -> note := Some (unquote r)
                      | _ ->
                          err c.line
                            "Only `note: ...` can be indented under an event.")
                    n.children;
                  let verb, obj =
                    match String.index_opt what ' ' with
                    | Some i ->
                        ( lower (String.sub what 0 i),
                          String.sub what i (String.length what - i) )
                    | None -> (lower what, "")
                  in
                  let push action =
                    events :=
                      { eline = n.line; date; who; action; enote = !note }
                      :: !events
                  in
                  let of_way make =
                    Option.iter (fun w -> push (make w)) (wayref n.line obj)
                  in
                  match verb with
                  | "started" -> of_way (fun w -> Started w)
                  | "finished" -> of_way (fun w -> Finished w)
                  | "failed" -> of_way (fun w -> Failed w)
                  | "cancelled" | "canceled" -> of_way (fun w -> Cancelled w)
                  | "ruled" when header "out" (String.trim obj) <> None ->
                      let rest = String.trim obj in
                      Option.iter
                        (fun w -> push (Ruled_out w))
                        (wayref n.line
                           (String.sub rest 3 (String.length rest - 3)))
                  | "confirmed" | "rejected" -> (
                      match quoted_name obj with
                      | Some (name, rest) when String.trim rest = "" ->
                          push
                            (if verb = "confirmed" then Confirmed name
                             else Rejected name)
                      | _ ->
                          err n.line
                            (Printf.sprintf
                               "Name the outcome in double quotes and nothing \
                                more: `%s \"OUTCOME\"`. A reason goes in a \
                                `note:` beneath."
                               verb))
                  | "changed" -> (
                      match header "the plan to" (String.trim obj) with
                      | Some file when file <> "" ->
                          push
                            (Changed_plan
                               (match quoted_name file with
                               | Some (f, "") -> f
                               | _ -> file))
                      | _ ->
                          err n.line
                            "A change to the plan names its new version: \
                             `changed the plan to FILE`.")
                  | "chose" -> (
                      match wayref n.line obj with
                      | Some { of_outcome = None; _ } ->
                          err n.line
                            "Say which outcome the way is chosen for: `chose \
                             \"WAY\" for \"OUTCOME\"`."
                      | Some w -> push (Chose w)
                      | None -> ())
                  | "observed:" | "observed" ->
                      let written =
                        commas
                          (let o = String.trim obj in
                           if o <> "" && o.[0] = ':' then
                             String.sub o 1 (String.length o - 1)
                           else o)
                      in
                      let facts =
                        List.filter_map
                          (fun s ->
                            match T.parse things s with
                            | _ when figures s ->
                                err n.line
                                  (Printf.sprintf
                                     "%s stands alone between commas. A number \
                                      is written without a comma in it: 1000, \
                                      not 1,000."
                                     (quoted s));
                                None
                            | Ok l -> Some l
                            | Error m ->
                                err n.line m;
                                None)
                          written
                      in
                      if written = [] then
                        err n.line
                          "Nothing is observed here. Write `observed: FACT, \
                           FACT`."
                      else if facts <> [] then push (Observed facts)
                  | _ ->
                      err n.line
                        (Printf.sprintf
                           "I don't understand %s as an event. An event is one \
                            of: %s."
                           (quoted what) event_forms))))
      nodes;
    if !title = None && not unread then
      err 1
        "The history does not say whose it is. Start with `history of NAME`.";
    if !plan_file = None && not unread then
      err 1 "The history does not name its plan. Add a line `plan: FILE`.";
    if !errors <> [] then Error (List.sort_uniq compare !errors)
    else
      Ok
        {
          of_plan = Option.get !title;
          plan_file = Option.get !plan_file;
          events = List.rev !events;
        }

  (* ---- The state, worked out from the plan and the history -------- *)

  type provenance =
    | Known
    | Seen of string * string  (** who, when *)
    | Claimed of string * string * string  (** who, when, by finishing what *)
    | Checked of string * string * string  (** who, when, confirming what *)
    | Refuted of string * string * string  (** who, when, rejecting what *)

  type ending = Fin | Fail | Cancel

  type attempt = {
    began : string;
    starter : string;
    ended : (ending * string * string option) option;
        (** how, when, and the remark made *)
  }

  type state = {
    plan : plan;  (** the plan in force, after the choices made *)
    facts : (D.fact * (bool * provenance)) list;
    attempts : ((string * string) * attempt list) list;
        (** by (outcome, way); the latest attempt first *)
    log : event list;  (** the events taken in, the latest first *)
    relied : (D.fact * (literal list * string * string)) list;
        (** what the work that made a fact rested on: its needs, the way, when
        *)
    ruled : ((string * string) * (string * string * string option)) list;
        (** ways ruled out: by whom, when, and the remark made *)
    broken : string list;  (** events that broke the plan's rules *)
    remarks : string list;  (** events worth a second look; nothing broken *)
    changes : (string * string * string * string option * string list) list;
        (** changes to the plan: when, who, the version, the remark made, and
            what differs; the latest first *)
    as_of : string option;  (** the date of the last event taken in *)
    asked : string option;  (** the date the state was asked for, if any *)
    left_out : int;  (** events later than the date asked for *)
    choices : (string * string) list;
        (** each outcome and the way chosen for it, latest first *)
  }

  let initial (p : plan) : state =
    {
      plan = p;
      facts = List.map (fun (f, v) -> (f, (v, Known))) p.known;
      attempts = [];
      log = [];
      relied = [];
      ruled = [];
      broken = [];
      remarks = [];
      changes = [];
      as_of = None;
      asked = None;
      left_out = 0;
      choices = [];
    }

  (** Every fact a plan speaks of. *)
  let spoken (p : plan) : D.fact list =
    let rec go (o : outcome) =
      Option.value o.done_when ~default:[]
      @ o.must @ o.should
      @
      match o.how with
      | Unplanned -> []
      | Parts ps -> List.concat_map go ps
      | Ways (ws, _) ->
          List.concat_map
            (fun w ->
              match w.detail with
              | Outline -> []
              | Detailed d -> d.needs @ d.gives @ List.concat_map go d.steps)
            ws
    in
    List.map fst (List.concat_map go (p.goals @ p.support))

  let truths st =
    List.filter_map
      (fun (f, (v, _)) -> if v && not (D.derived f) then Some f else None)
      st.facts

  (** Bring the facts to rest after a change. Where at most one of two facts can
      be true, the later one stands and the earlier stops holding. A fact that
      follows from others takes the truth they give it. *)
  let settle (st : state) : state =
    let learned = function
      | Known -> None
      | Seen (_, on)
      | Claimed (_, on, _)
      | Checked (_, on, _)
      | Refuted (_, on, _) ->
          Some on
    in
    let rec rivals seen = function
      | [] -> List.rev seen
      | ((f, (true, how)) as x) :: rest ->
          let seen =
            List.map
              (fun ((g, (v, _)) as y) ->
                if v && D.rivals g f then (g, (false, how)) else y)
              seen
          in
          rivals (x :: seen) rest
      | x :: rest -> rivals (x :: seen) rest
    in
    let facts = rivals [] st.facts in
    let st = { st with facts } in
    let known = truths st in
    let derived =
      List.sort_uniq compare
        (List.filter D.derived (spoken st.plan @ List.map fst facts))
    in
    let facts =
      List.fold_left
        (fun facts f ->
          match (D.derive known f, List.assoc_opt f facts) with
          | Some v, Some (w, _) when v = w -> facts
          | Some v, _ ->
              (* It follows from what was last learned among its grounds. *)
              let how =
                List.fold_left
                  (fun best g ->
                    match List.assoc_opt g facts with
                    | Some (_, how) when learned how >= learned best -> how
                    | _ -> best)
                  Known (D.grounds known f)
              in
              List.remove_assoc f facts @ [ (f, (v, how)) ]
          | None, _ -> facts)
        facts derived
    in
    { st with facts }

  let initial p = settle (initial p)

  let holds_in st (f, pos) =
    match List.assoc_opt f st.facts with
    | Some (v, _) -> v = pos
    | None -> false

  let source = function
    | Known -> "known from the plan"
    | Seen (who, on) -> Printf.sprintf "observed by %s, %s" who on
    | Claimed (who, on, way) ->
        Printf.sprintf "claimed: %s finished %s, %s" who (quoted way) on
    | Checked (who, on, o) ->
        Printf.sprintf "checked: %s confirmed %s, %s" who (quoted o) on
    | Refuted (who, on, o) ->
        Printf.sprintf "checked: %s rejected %s, %s" who (quoted o) on

  (** When a fact was last established, if an event did it. *)
  let dated = function
    | Known -> None
    | Seen (_, on) | Claimed (_, on, _) | Checked (_, on, _) | Refuted (_, on, _)
      ->
        Some on

  (** Why a fact that holds is in doubt, if it is: the work that made it rested
      on something that has since stopped holding, directly or through other
      work, and nobody has looked at it again since. The date the ground was
      lost, and the chain of reasons. *)
  let doubt st f : (string * string list) option =
    let rec go seen f =
      if List.mem f seen then None
      else
        match List.assoc_opt f st.relied with
        | None -> None
        | Some (needs, way, _) -> (
            let found =
              List.find_map
                (fun ((g, pos) as l) ->
                  match List.assoc_opt g st.facts with
                  | Some (v, how) when v <> pos ->
                      Some
                        ( Option.value (dated how) ~default:"",
                          [
                            Printf.sprintf "%s rested on %s, and now %s (%s)"
                              (quoted way)
                              (quoted (T.show l))
                              (quoted
                                 (* Where another value has taken its place,
                                    say that one. *)
                                 (match
                                    List.find_opt
                                      (fun (r, (rv, _)) -> rv && D.rivals r g)
                                      st.facts
                                  with
                                 | Some (r, _) when not v -> T.show (r, true)
                                 | _ -> T.show (g, v)))
                              (source how);
                          ] )
                  | _ ->
                      Option.map
                        (fun (on, why) ->
                          ( on,
                            Printf.sprintf "%s rested on %s" (quoted way)
                              (quoted (T.show l))
                            :: why ))
                        (go (f :: seen) g))
                needs
            in
            match (found, List.assoc_opt f st.facts) with
            | Some (lost, _), Some (_, (Seen (_, on) | Checked (_, on, _)))
              when on >= lost ->
                (* Someone has looked since. *)
                None
            | found, _ -> found)
    in
    go [] f

  let in_doubt st f = doubt st f <> None

  type force = {
    waits_for_check : bool;  (** `strict` *)
    checked_by_another : bool;  (** `independent` *)
    musts : literal list;
  }
  (** What is in force for an outcome: the limits and rules said on it and on
      everything it sits inside. A rule is a limit the model defines; a `must:`
      is one the plan's author writes. Both are scoped here, in one place
      (finding F15). *)

  let in_force (p : plan) : (outcome * force) list =
    let rec go above (o : outcome) =
      let here =
        {
          waits_for_check = Option.value o.strict ~default:above.waits_for_check;
          checked_by_another =
            Option.value o.independent ~default:above.checked_by_another;
          musts = bind_limits (above.musts @ o.must) o;
        }
      in
      (o, here)
      ::
      (match o.how with
      | Unplanned -> []
      | Parts ps -> List.concat_map (go here) ps
      | Ways (ws, _) ->
          List.concat_map
            (fun w ->
              List.concat_map (go here)
                (match w.detail with Outline -> [] | Detailed d -> d.steps))
            ws)
    in
    List.concat_map
      (go
         {
           waits_for_check = p.strict_plan;
           checked_by_another = p.independent_plan;
           musts = [];
         })
      (p.goals @ p.support)

  let rules_in_force (p : plan) : (outcome * bool * bool) list =
    List.map
      (fun (o, f) -> (o, f.waits_for_check, f.checked_by_another))
      (in_force p)

  (** Each outcome with the `must:` limits in force for it. *)
  let gates (p : plan) : (string * literal list) list =
    List.map (fun ((o : outcome), f) -> (o.name, f.musts)) (in_force p)

  let makes (o : outcome) f =
    List.exists (fun (g, _) -> g = f) (Option.value o.done_when ~default:[])

  (** Limits that keep their own outcome from starting (the ninth trial):
      nothing under an outcome starts until each `must:` on it holds, so a limit
      over a value that only work under that outcome finds out, or that nothing
      in the plan finds out, stops it for good. *)
  let limits_that_wait (p : plan) : string list =
    let truths =
      List.filter_map (fun (g, v) -> if v then Some g else None) p.known
    in
    let told f =
      if D.derived f then D.derive truths f <> None
      else List.exists (fun (g, _) -> g = f || D.rivals g f) p.known
    in
    let all = List.map fst (in_force p) in
    let rec under (o : outcome) : outcome list =
      o
      ::
      (match o.how with
      | Unplanned -> []
      | Parts ps -> List.concat_map under ps
      | Ways (ws, _) ->
          List.concat_map
            (fun w ->
              match w.detail with
              | Outline -> []
              | Detailed d -> List.concat_map under d.steps)
            ws)
    in
    let gives (o : outcome) f =
      match o.how with
      | Ways (ws, _) ->
          List.exists
            (fun w ->
              match w.detail with
              | Detailed d -> List.exists (fun (g, _) -> g = f) d.gives
              | Outline -> false)
            ws
      | _ -> false
    in
    List.concat_map
      (fun (o : outcome) ->
        let mine = under o in
        List.filter_map
          (fun ((f, _) as l) ->
            if told f then None
            else
              let wanted =
                List.filter
                  (fun k -> not (told k))
                  (if D.derived f then D.settled_by f else [ f ])
              in
              (* An outcome that is done when the value is known is not bound
                 by the limit ([bind_limits]), so it can find the value out
                 wherever it stands. A way that only gives it is bound. *)
              let finders k =
                List.filter (fun (x : outcome) -> makes x k) all
              in
              let makers k =
                List.filter (fun (x : outcome) -> makes x k || gives x k) all
              in
              let inside k =
                finders k = []
                && makers k <> []
                && List.for_all
                     (fun (m : outcome) ->
                       List.exists (fun (x : outcome) -> x.name = m.name) mine)
                     (makers k)
              in
              match List.filter inside wanted with
              | [] -> (
                  match List.filter (fun k -> makers k = []) wanted with
                  | [] -> None
                  | k :: _ ->
                      Some
                        (Printf.sprintf
                           "Nothing under %s can start until it has %s, as its \
                            `must:` says, and nothing in the plan finds out \
                            whether %s. Add an outcome, not under this one, \
                            that is done when it is known; or put the limit in \
                            the `done when:` of the outcome it is about. [line \
                            %d]"
                           (quoted o.name)
                           (quoted (T.show l))
                           (quoted (T.show (k, true)))
                           o.line))
              | k :: _ ->
                  Some
                    (Printf.sprintf
                       "Nothing under %s can start until it has %s, as its \
                        `must:` says, and %s is found out only by work under \
                        it (%s): it would wait on itself. Put the limit in the \
                        `done when:` of the outcome it is about, or have the \
                        value found out by an outcome that is not under this \
                        one. [line %d]"
                       (quoted o.name)
                       (quoted (T.show l))
                       (quoted (T.show (k, true)))
                       (String.concat ", "
                          (List.map
                             (fun (m : outcome) -> quoted m.name)
                             (makers k)))
                       o.line))
          o.must)
      all

  (** A fact that is only claimed, made by a strict outcome that has a check:
      what needs it waits for the verdict. *)
  let awaits_check st f =
    (match List.assoc_opt f st.facts with
      | Some (_, Claimed _) -> true
      | _ -> false)
    && List.exists
         (fun ((o : outcome), strict, _) ->
           strict && o.check <> None && makes o f)
         (rules_in_force st.plan)

  (** A fact in doubt, made by a strict outcome: what needs it waits until
      someone has looked at it again. *)
  let awaits_review st f =
    in_doubt st f
    && List.exists
         (fun ((o : outcome), strict, _) -> strict && makes o f)
         (rules_in_force st.plan)

  (** Whether a fact can be relied on by what needs it. Under strict rules a
      fact waiting for its check, or in doubt, is neither true nor false. Every
      view asks this one question: the standing of an outcome, and the analysis
      of what waits on what. *)
  let relied_plainly st (f, pos) : Tri.t =
    match List.assoc_opt f st.facts with
    | None ->
        (* Another value stands where at most one can. *)
        if List.exists (fun (g, (v, _)) -> v && D.rivals g f) st.facts then
          if pos then Tri.False else Tri.True
        else Tri.Unknown
    | Some _ when awaits_check st f || awaits_review st f -> Tri.Unknown
    | Some (v, _) -> if v = pos then Tri.True else Tri.False

  (** As above, and: what an outcome made true cannot be relied on while a limit
      on that outcome is broken. *)
  let relied_on st ((f, _) as l) : Tri.t =
    let under_broken_limit =
      List.exists
        (fun ((o : outcome), _, _) ->
          makes o f
          && List.exists
               (fun m -> relied_plainly st m = Tri.False)
               (Option.value
                  (List.assoc_opt o.name (gates st.plan))
                  ~default:[]))
        (rules_in_force st.plan)
    in
    match relied_plainly st l with
    | Tri.True when under_broken_limit -> Tri.Unknown
    | t -> t

  (** Whether a need is met. *)
  let met st l = relied_on st l = Tri.True

  let need st ((f, _) as l) =
    quoted (T.show l)
    ^
    if not (holds_in st l) then
      match D.missing (truths st) f with
      | [] -> ""
      | ms -> Printf.sprintf " (not known: %s)" (String.concat ", " ms)
    else if relied_plainly st l = Tri.True && relied_on st l <> Tri.True then
      " (made by work whose limit is now broken)"
    else if awaits_check st f then
      " (claimed, and strict: it waits for its check)"
    else if awaits_review st f then
      " (in doubt, and strict: it waits to be looked at again)"
    else ""

  (** Whether [who] finished the work behind a claimed fact that an independent
      outcome makes. *)
  let own_work st who f =
    (match List.assoc_opt f st.facts with
      | Some (_, Claimed (by, _, _)) -> same_name by who
      | _ -> false)
    && List.exists
         (fun ((o : outcome), _, independent) -> independent && makes o f)
         (rules_in_force st.plan)

  let claimed_by st who f =
    match List.assoc_opt f st.facts with
    | Some (_, Claimed (by, _, _)) -> same_name by who
    | _ -> false

  let attempts_of st key =
    Option.value (List.assoc_opt key st.attempts) ~default:[]

  let failures st key =
    List.length
      (List.filter
         (fun a -> match a.ended with Some (Fail, _, _) -> true | _ -> false)
         (attempts_of st key))

  let times n =
    if n = 1 then "once"
    else if n = 2 then "twice"
    else Printf.sprintf "%d times" n

  (** Why a way can no longer be used, if it cannot. *)
  let closed st (o : outcome) (w : way) : string option =
    let key = (o.name, w.wname) in
    match List.assoc_opt key st.ruled with
    | Some (who, on, note) ->
        Some
          (Printf.sprintf "%s was ruled out on %s by %s%s" (quoted w.wname) on
             who
             (match note with Some n -> ": " ^ n | None -> ""))
    | None -> (
        match w.tries with
        | Some n when failures st key >= n ->
            Some
              (Printf.sprintf "%s has failed %s, which is all the plan allows"
                 (quoted w.wname) (times n))
        | _ -> None)

  (** Every way in the plan: its outcome, itself, and the needs of the ways it
      sits inside. *)
  let ways_of (p : plan) : (outcome * way * literal list) list =
    let rec go outer (o : outcome) =
      match o.how with
      | Unplanned -> []
      | Parts ps -> List.concat_map (go outer) ps
      | Ways (ws, _) ->
          List.concat_map
            (fun w ->
              (o, w, outer)
              ::
              (match w.detail with
              | Outline -> []
              | Detailed d -> List.concat_map (go (outer @ d.needs)) d.steps))
            ws
    in
    List.concat_map (go []) (p.goals @ p.support)

  let needs_of w = match w.detail with Outline -> [] | Detailed d -> d.needs

  let rec promote oname wname (o : outcome) : outcome =
    let inside = List.map (promote oname wname) in
    match o.how with
    | Unplanned -> o
    | Parts ps -> { o with how = Parts (inside ps) }
    | Ways (ws, others) ->
        let ws =
          List.map
            (fun w ->
              match w.detail with
              | Outline -> w
              | Detailed d ->
                  { w with detail = Detailed { d with steps = inside d.steps } })
            ws
        in
        let ws =
          if o.name = oname then
            let chosen, rest = List.partition (fun w -> w.wname = wname) ws in
            chosen @ rest
          else ws
        in
        { o with how = Ways (ws, others) }

  let rec every (o : outcome) : outcome list =
    o
    ::
    (match o.how with
    | Unplanned -> []
    | Parts ps -> List.concat_map every ps
    | Ways (ws, _) ->
        List.concat_map (fun w -> List.concat_map every (steps_of w)) ws)

  (** What differs between two versions of a plan, in the plan's words. *)
  let differences (a : plan) (b : plan) : string list =
    let out = ref [] in
    let say fmt = Printf.ksprintf (fun m -> out := m :: !out) fmt in
    let facts ls =
      if ls = [] then "nothing"
      else String.concat ", " (List.map (fun l -> quoted (T.show l)) ls)
    in
    let same x y = List.sort compare x = List.sort compare y in
    List.iter
      (fun (t : Domain.thing) ->
        if not (List.mem t a.things) then
          say "added the %s %s" t.kind (quoted t.name))
      b.things;
    List.iter
      (fun (t : Domain.thing) ->
        if not (List.mem t b.things) then
          say "removed the %s %s" t.kind (quoted t.name))
      a.things;
    let rule name x y =
      if x <> y then
        say "the plan is %s %s" (if y then "now" else "no longer") name
    in
    rule "strict" a.strict_plan b.strict_plan;
    rule "independent" a.independent_plan b.independent_plan;
    let all p = List.concat_map every (p.goals @ p.support) in
    let olds = all a and news = all b in
    let find os name =
      List.find_opt (fun (o : outcome) -> lower o.name = lower name) os
    in
    List.iter
      (fun (n : outcome) ->
        match find olds n.name with
        | None -> say "added the outcome %s" (quoted n.name)
        | Some o -> (
            let label = quoted n.name in
            let dw (x : outcome) = Option.value x.done_when ~default:[] in
            if not (same (dw o) (dw n)) then
              say "%s is now done when %s (was: %s)" label
                (facts (dw n))
                (facts (dw o));
            (match (o.check, n.check) with
            | x, y when x = y -> ()
            | _, Some c -> say "%s is now checked by: %s" label c
            | _, None -> say "%s no longer says how it is checked" label);
            if o.strict <> n.strict || o.independent <> n.independent then
              say "the rules of %s changed" label;
            let ways (x : outcome) =
              match x.how with Ways (ws, _) -> ws | _ -> []
            in
            let ow = ways o and nw = ways n in
            let named ws name =
              List.find_opt (fun w -> lower w.wname = lower name) ws
            in
            List.iter
              (fun w ->
                match named ow w.wname with
                | None -> say "added the way %s to %s" (quoted w.wname) label
                | Some v ->
                    let wl = quoted w.wname in
                    let needs w = needs_of w
                    and gives w =
                      match w.detail with
                      | Detailed d -> d.gives
                      | Outline -> []
                    in
                    if not (same (needs v) (needs w)) then
                      say "%s now needs %s (was: %s)" wl
                        (facts (needs w))
                        (facts (needs v));
                    if not (same (gives v) (gives w)) then
                      say "%s now also gives %s (was: %s)" wl
                        (facts (gives w))
                        (facts (gives v));
                    (match (v.detail, w.detail) with
                    | Outline, Detailed _ ->
                        say "%s is no longer only outlined" wl
                    | Detailed _, Outline -> say "%s is now only outlined" wl
                    | _ -> ());
                    if v.tries <> w.tries then
                      say "%s may now fail %s" wl
                        (match w.tries with
                        | Some k -> times k
                        | None -> "any number of times"))
              nw;
            List.iter
              (fun w ->
                if named nw w.wname = None then
                  say "removed the way %s from %s" (quoted w.wname) label)
              ow;
            match (ow, nw) with
            | v :: _, w :: _
              when lower v.wname <> lower w.wname && named ow w.wname <> None ->
                say "%s is now the expected way to %s (was: %s)"
                  (quoted w.wname) label (quoted v.wname)
            | _ -> ()))
      news;
    List.iter
      (fun (o : outcome) ->
        if find news o.name = None then
          say "removed the outcome %s" (quoted o.name))
      olds;
    List.rev !out

  (** Put a new version of the plan in force. What is true stays true; what the
      new version says is known is added. *)
  let change st ~on ~who ~version ~note (b : plan) : state =
    let fresh = List.filter (fun l -> not (List.mem l st.plan.known)) b.known in
    (* A choice is state: it holds under the new version, where the way is
       still there. *)
    let b =
      List.fold_left
        (fun (b : plan) (o, w) ->
          let move = List.map (promote o w) in
          { b with goals = move b.goals; support = move b.support })
        b (List.rev st.choices)
    in
    {
      st with
      plan = b;
      facts =
        List.fold_left
          (fun facts (f, v) -> List.remove_assoc f facts @ [ (f, (v, Known)) ])
          st.facts fresh;
      changes = (on, who, version, note, differences st.plan b) :: st.changes;
    }
    |> settle

  (** Work under way on a way the plan in force no longer has. *)
  let stranded st : ((string * string) * attempt) list =
    let planned = ways_of st.plan in
    List.filter_map
      (fun (((on, wn) as key), attempts) ->
        match attempts with
        | ({ ended = None; _ } as a) :: _
          when not
                 (List.exists
                    (fun ((o : outcome), w, _) -> o.name = on && w.wname = wn)
                    planned) ->
            Some (key, a)
        | _ -> None)
      st.attempts

  let stranded_notes st =
    List.map
      (fun ((on, wn), a) ->
        Printf.sprintf
          "%s is under way (started %s by %s) for %s, and the plan no longer \
           has that way. Record it as `cancelled`, or restore the way."
          (quoted wn) a.began a.starter (quoted on))
      (stranded st)

  let replay ?as_of
      ?(version = fun _ -> Error "no other version can be read here") (p : plan)
      (h : history) : (state, (int * string) list) result =
    let errors = ref [] in
    let err line msg = errors := (line, msg) :: !errors in
    let resolve st line (r : wayref) =
      let named =
        List.filter
          (fun ((o : outcome), w, _) ->
            lower w.wname = lower r.way
            &&
            match r.of_outcome with
            | Some n -> lower n = lower o.name
            | None -> true)
          (ways_of st.plan)
      in
      match named with
      | [ x ] -> Some x
      | [] ->
          err line
            (match r.of_outcome with
            | Some n
              when find_outcome n (st.plan.goals @ st.plan.support) = None ->
                Printf.sprintf "The plan has no outcome named %s." (quoted n)
            | Some n ->
                Printf.sprintf "%s is not a way to %s in the plan."
                  (quoted r.way) (quoted n)
            | None ->
                Printf.sprintf
                  "The plan has no way named %s. An event names a way (what \
                   follows `by`), not an outcome."
                  (quoted r.way));
          None
      | several ->
          err line
            (Printf.sprintf "More than one way is named %s. Say which: %s."
               (quoted r.way)
               (String.concat " or "
                  (List.map
                     (fun ((o : outcome), _, _) ->
                       Printf.sprintf "`%s for %s`" (quoted r.way)
                         (quoted o.name))
                     several)));
          None
    in
    let step st (e : event) =
      (match st.as_of with
      | Some d when e.date < d ->
          err e.eline
            (Printf.sprintf
               "This event is dated %s, before the event above it (%s). Events \
                are written in the order they happened."
               e.date d)
      | _ -> ());
      let st = { st with as_of = Some e.date; log = e :: st.log } in
      let set key list st =
        { st with attempts = (key, list) :: List.remove_assoc key st.attempts }
      in
      let ending_planned verb how r =
        match resolve st e.eline r with
        | None -> st
        | Some ((o : outcome), w, outer) -> (
            let key = (o.name, w.wname) in
            match attempts_of st key with
            | ({ ended = None; _ } as a) :: rest ->
                let st =
                  set key
                    ({ a with ended = Some (how, e.date, e.enote) } :: rest)
                    st
                in
                if how <> Fin then st
                else
                  let unfinished =
                    List.filter
                      (fun (s : outcome) ->
                        match s.done_when with
                        | Some ls -> not (List.for_all (holds_in st) ls)
                        | None -> false)
                      (steps_of w)
                  in
                  let st =
                    if unfinished = [] then st
                    else
                      {
                        st with
                        broken =
                          Printf.sprintf
                            "%s: %s finished %s while its %s not done: %s."
                            e.date e.who (quoted w.wname)
                            (match unfinished with
                            | [ _ ] -> "step was"
                            | _ -> "steps were")
                            (String.concat ", "
                               (List.map
                                  (fun (s : outcome) -> quoted s.name)
                                  unfinished))
                          :: st.broken;
                      }
                  in
                  let made =
                    Option.value o.done_when ~default:[]
                    @
                    match w.detail with
                    | Outline -> []
                    | Detailed d -> d.gives
                  in
                  (* What follows from values is worked out, never claimed:
                     finishing the work does not make a value known. *)
                  let follows, made =
                    List.partition (fun (f, _) -> D.derived f) made
                  in
                  let unsettled =
                    List.sort_uniq compare
                      (List.concat_map
                         (fun (f, _) -> D.missing (truths st) f)
                         follows)
                  in
                  let st =
                    if unsettled = [] then st
                    else
                      {
                        st with
                        remarks =
                          Printf.sprintf
                            "%s: %s finished %s, and %s not known yet, so %s \
                             is not done by that alone. Record the value with \
                             `observed:`, in the sentence the domain gives for \
                             it."
                            e.date e.who (quoted w.wname)
                            (match unsettled with
                            | [ one ] -> one ^ " is"
                            | many -> String.concat ", " many ^ " are")
                            (quoted o.name)
                          :: st.remarks;
                      }
                  in
                  let rested = outer @ needs_of w in
                  (* What rests on a value being known rests on the value as
                     it now is. What rests on a comparison rests on the
                     comparison, which is worked out again when a value
                     changes. *)
                  let rested =
                    rested
                    @ List.concat_map
                        (fun (f, _) ->
                          if D.derived f && D.settled_by f = [] then
                            List.map
                              (fun g -> (g, true))
                              (D.grounds (truths st) f)
                          else [])
                        rested
                  in
                  {
                    st with
                    facts =
                      List.fold_left
                        (fun facts (f, v) ->
                          List.remove_assoc f facts
                          @ [ (f, (v, Claimed (e.who, e.date, w.wname))) ])
                        st.facts made;
                    relied =
                      List.fold_left
                        (fun relied (f, _) ->
                          (f, (rested, w.wname, e.date))
                          :: List.remove_assoc f relied)
                        st.relied made;
                  }
            | _ ->
                err e.eline
                  (Printf.sprintf
                     "%s is not under way, so it cannot be %s. A `started` \
                      event comes first."
                     (quoted w.wname) verb);
                st)
      in
      let ending verb how (r : wayref) =
        (* Work on a way the plan no longer has can still be ended. *)
        match
          List.filter
            (fun ((on, wn), _) ->
              same_name wn r.way
              &&
              match r.of_outcome with
              | Some n -> same_name n on
              | None -> true)
            (stranded st)
        with
        | [] -> ending_planned verb how r
        | _ :: _ :: _ as several ->
            {
              st with
              broken =
                Printf.sprintf
                  "%s: more than one way named %s is under way that the plan \
                   no longer has. Say which: %s."
                  e.date (quoted r.way)
                  (String.concat " or "
                     (List.map
                        (fun ((on, _), _) ->
                          Printf.sprintf "`%s for %s`" (quoted r.way)
                            (quoted on))
                        several))
                :: st.broken;
            }
        | [ (key, a) ] ->
            let st =
              set key
                ({ a with ended = Some (how, e.date, e.enote) }
                :: List.tl (attempts_of st key))
                st
            in
            if how <> Fin then st
            else
              {
                st with
                broken =
                  Printf.sprintf
                    "%s: %s finished %s, a way the plan no longer has. Nothing \
                     is claimed by it; record what it achieved with \
                     `observed:`."
                    e.date e.who
                    (quoted (snd key))
                  :: st.broken;
              }
      in
      match e.action with
      | Changed_plan name -> (
          match version name with
          | Ok b ->
              change st ~on:e.date ~who:e.who ~version:name ~note:e.enote b
          | Error m ->
              err e.eline m;
              st)
      | Started r -> (
          match resolve st e.eline r with
          | None -> st
          | Some ((o : outcome), w, outer) -> (
              let key = (o.name, w.wname) in
              match attempts_of st key with
              | { ended = None; began; _ } :: _ ->
                  err e.eline
                    (Printf.sprintf
                       "%s is already under way (started %s). It ends with \
                        `finished`, `failed` or `cancelled` before it can \
                        start again."
                       (quoted w.wname) began);
                  st
              | earlier ->
                  let st =
                    match closed st o w with
                    | None -> st
                    | Some why ->
                        {
                          st with
                          broken =
                            Printf.sprintf "%s: %s started %s, though %s."
                              e.date e.who (quoted w.wname) why
                            :: st.broken;
                        }
                  in
                  let missing =
                    List.filter (fun l -> not (met st l)) (outer @ needs_of w)
                  in
                  let st =
                    if missing = [] then st
                    else
                      {
                        st with
                        broken =
                          Printf.sprintf
                            "%s: %s started %s before what it needs held: %s."
                            e.date e.who (quoted w.wname)
                            (String.concat ", " (List.map (need st) missing))
                          :: st.broken;
                      }
                  in
                  let beside =
                    List.filter_map
                      (fun ((on, wn), attempts) ->
                        match attempts with
                        | { ended = None; starter; began } :: _
                          when on = o.name && wn <> w.wname ->
                            Some
                              (Printf.sprintf "%s (started %s by %s)"
                                 (quoted wn) began starter)
                        | _ -> None)
                      st.attempts
                  in
                  let st =
                    if beside = [] then st
                    else
                      {
                        st with
                        remarks =
                          Printf.sprintf
                            "%s: %s started %s for %s while another way to it \
                             is under way: %s. One outcome needs one way; the \
                             other is ended with `cancelled`."
                            e.date e.who (quoted w.wname) (quoted o.name)
                            (String.concat ", " beside)
                          :: st.remarks;
                      }
                  in
                  set key
                    ({ began = e.date; starter = e.who; ended = None }
                    :: earlier)
                    st))
      | Finished r -> ending "finished" Fin r
      | Failed r -> ending "failed" Fail r
      | Cancelled r -> ending "cancelled" Cancel r
      | Ruled_out r -> (
          match resolve st e.eline r with
          | None -> st
          | Some ((o : outcome), w, _) -> (
              let key = (o.name, w.wname) in
              match (attempts_of st key, List.assoc_opt key st.ruled) with
              | { ended = None; _ } :: _, _ ->
                  err e.eline
                    (Printf.sprintf
                       "%s is under way. End it with `failed` or `cancelled` \
                        before ruling it out."
                       (quoted w.wname));
                  st
              | _, Some (_, on, _) ->
                  err e.eline
                    (Printf.sprintf "%s was already ruled out on %s."
                       (quoted w.wname) on);
                  st
              | _ ->
                  {
                    st with
                    ruled = (key, (e.who, e.date, e.enote)) :: st.ruled;
                  }))
      | (Confirmed name | Rejected name) as verdict -> (
          match find_outcome name (st.plan.goals @ st.plan.support) with
          | None ->
              err e.eline
                (Printf.sprintf
                   "The plan has no outcome named %s. `confirmed` and \
                    `rejected` name an outcome, not a way."
                   (quoted name));
              st
          | Some { done_when = None | Some []; name; _ } ->
              err e.eline
                (Printf.sprintf
                   "%s has no facts of its own (no `done when:`), so there is \
                    nothing to confirm or reject. Name one of its parts."
                   (quoted name));
              st
          | Some ({ done_when = Some ls; _ } as o) ->
              let confirming =
                match verdict with Confirmed _ -> true | _ -> false
              in
              let own =
                confirming
                && List.exists (fun (f, _) -> claimed_by st e.who f) ls
              in
              let barred =
                confirming && List.exists (fun (f, _) -> own_work st e.who f) ls
              in
              if barred then
                {
                  st with
                  broken =
                    Printf.sprintf
                      "%s: %s confirmed %s, having finished the work. The \
                       plan's rule `independent` asks for someone else, so \
                       this does not count as a check."
                      e.date e.who (quoted o.name)
                    :: st.broken;
                }
              else
                {
                  st with
                  remarks =
                    (if own then
                       Printf.sprintf
                         "%s: %s confirmed %s, having finished the work. \
                          Nothing forbids it; a check by someone else is worth \
                          more."
                         e.date e.who (quoted o.name)
                       :: st.remarks
                     else st.remarks);
                  facts =
                    List.fold_left
                      (fun facts (f, v) ->
                        List.remove_assoc f facts
                        @ [
                            (if confirming then
                               (f, (v, Checked (e.who, e.date, o.name)))
                             else (f, (not v, Refuted (e.who, e.date, o.name))));
                          ])
                      st.facts ls;
                })
      | Observed ls ->
          {
            st with
            facts =
              List.fold_left
                (fun facts (f, v) ->
                  if holds_in st (f, v) && own_work st e.who f then facts
                  else
                    List.remove_assoc f facts
                    @ [ (f, (v, Seen (e.who, e.date))) ])
                st.facts ls;
            broken =
              List.filter_map
                (fun (f, v) ->
                  if holds_in st (f, v) && own_work st e.who f then
                    Some
                      (Printf.sprintf
                         "%s: %s observed %s, having finished the work that \
                          claims it. The plan's rule `independent` asks for \
                          someone else, so it is still only claimed."
                         e.date e.who
                         (quoted (T.show (f, v))))
                  else None)
                ls
              @ st.broken;
          }
      | Chose r -> (
          match resolve st e.eline r with
          | None -> st
          | Some ((o : outcome), w, _) ->
              let move = List.map (promote o.name w.wname) in
              let st =
                match closed st o w with
                | None -> st
                | Some why ->
                    {
                      st with
                      broken =
                        Printf.sprintf "%s: %s chose %s, though %s." e.date
                          e.who (quoted w.wname) why
                        :: st.broken;
                    }
              in
              {
                st with
                choices = (o.name, w.wname) :: st.choices;
                plan =
                  {
                    st.plan with
                    goals = move st.plan.goals;
                    support = move st.plan.support;
                  };
              })
    in
    let step st e = settle (step st e) in
    let st = List.fold_left step (initial p) h.events in
    if !errors <> [] then Error (List.sort_uniq compare !errors)
    else
      match as_of with
      | None ->
          Ok
            {
              st with
              broken = List.rev st.broken;
              remarks = List.rev st.remarks;
            }
      | Some d ->
          let before, after = List.partition (fun e -> e.date <= d) h.events in
          let st = List.fold_left step (initial p) before in
          Ok
            {
              st with
              broken = List.rev st.broken;
              remarks = List.rev st.remarks;
              asked = Some d;
              left_out = List.length after;
            }

  (** The plan in force: the plan less the ways that are closed. *)
  let in_force (st : state) : plan =
    (* A way that is ruled out is no longer part of the plan. *)
    let rec live (o : outcome) : outcome =
      match o.how with
      | Unplanned -> o
      | Parts ps -> { o with how = Parts (List.map live ps) }
      | Ways (w :: _, _) when closed st o w <> None ->
          (* No way is in force until one is chosen. *)
          { o with how = Unplanned }
      | Ways (ws, more) ->
          let ws =
            List.filter (fun w -> closed st o w = None) ws
            |> List.map (fun w ->
                match w.detail with
                | Outline -> w
                | Detailed d ->
                    {
                      w with
                      detail = Detailed { d with steps = List.map live d.steps };
                    })
          in
          { o with how = (if ws = [] then Unplanned else Ways (ws, more)) }
    in
    {
      st.plan with
      known = List.map (fun (f, (v, _)) -> (f, v)) st.facts;
      goals = List.map live st.plan.goals;
      support = List.map live st.plan.support;
    }

  let only_claimed st (f, _) =
    match List.assoc_opt f st.facts with
    | Some (_, Claimed _) -> true
    | _ -> false

  type standing =
    | Done
    | To_check of string  (** its facts are claimed; how to check them *)
    | In_doubt of string  (** its facts hold; what they rested on does not *)
    | Under_way of string  (** a remark *)
    | Ready of string
    | Waiting of string
    | Stopped of string
    | No_way of string
    | Not_started

  let word = function
    | Done -> "done"
    | To_check _ -> "to check"
    | In_doubt _ -> "in doubt"
    | Under_way _ -> "under way"
    | Ready _ -> "ready"
    | Waiting _ -> "waiting"
    | Stopped _ -> "stopped"
    | No_way "" -> "no way yet"
    | No_way _ -> "no way left"
    | Not_started -> "not started"

  let remark = function
    | To_check r
    | In_doubt r
    | Under_way r
    | Ready r
    | Waiting r
    | Stopped r
    | No_way r ->
        r
    | Done | Not_started -> ""

  let rec standing st outer (o : outcome) : standing =
    let facts_hold =
      match o.done_when with
      | Some (_ :: _ as ls) -> List.for_all (holds_in st) ls
      | _ -> false
    in
    let children_standing outer cs = List.map (standing st outer) cs in
    let of_children what cs =
      if cs <> [] && List.for_all (fun s -> s = Done) cs then Done
      else if
        List.exists
          (function
            | Done | To_check _ | In_doubt _ | Under_way _ -> true | _ -> false)
          cs
      then
        Under_way
          (Printf.sprintf "%d of %d %s done"
             (List.length (List.filter (fun s -> s = Done) cs))
             (List.length cs) what)
      else Not_started
    in
    let doubts =
      List.filter_map
        (fun (f, _) -> doubt st f)
        (Option.value o.done_when ~default:[])
    in
    if facts_hold && doubts <> [] then
      In_doubt
        (Printf.sprintf
           "It was done, on ground that has since gone: %s. Look again and \
            record `confirmed` or `rejected`, or redo it.%s"
           (String.concat "; "
              (List.sort_uniq compare
                 (List.map
                    (fun (_, why) -> String.concat ", which " why)
                    doubts)))
           (match o.check with Some how -> " To check: " ^ how | None -> ""))
    else if facts_hold then
      match o.check with
      | Some how
        when List.exists (only_claimed st)
               (Option.value o.done_when ~default:[]) ->
          To_check
            (Printf.sprintf "Claimed, and not yet checked. To check: %s" how)
      | _ -> Done
    else
      match o.how with
      | Unplanned -> No_way ""
      | Ways ([], _) -> No_way ""
      | Parts ps -> (
          match
            (of_children "parts" (children_standing outer ps), o.done_when)
          with
          | Done, Some _ ->
              Under_way "its parts are done; its facts do not all hold"
          | s, _ -> s)
      | Ways (w :: reserve, more) -> (
          let live = List.filter (fun r -> closed st o r = None) reserve in
          let names =
            String.concat ", "
              (List.map
                 (fun w ->
                   match w.wnote with
                   | Some n -> Printf.sprintf "%s (%s)" (quoted w.wname) n
                   | None -> quoted w.wname)
                 live)
            ^ if more then "; the plan says other ways exist" else ""
          in
          let key = (o.name, w.wname) in
          let missing =
            List.filter (fun l -> not (met st l)) (outer @ needs_of w)
          in
          match (attempts_of st key, closed st o w) with
          | { ended = None; began; starter } :: _, _ ->
              Under_way
                (Printf.sprintf "%s, started %s by %s" (quoted w.wname) began
                   starter)
          | { ended = Some (Fin, _, _); _ } :: _, _ when o.done_when = None ->
              Done
          | _, Some why ->
              if live = [] then
                No_way
                  (Printf.sprintf "%s. %s Add a way to the plan." why
                     (if more then
                        "The plan says other ways exist and describes none."
                      else "No other way is in the plan."))
              else
                Stopped (Printf.sprintf "%s. Choose another way: %s." why names)
          | ( ({ ended = Some (((Fail | Cancel) as how), on, note); _ } :: _ as
               all),
              None ) ->
              let count =
                List.length
                  (List.filter
                     (fun a ->
                       match a.ended with
                       | Some (h, _, _) -> h = how
                       | None -> false)
                     all)
              in
              Stopped
                (Printf.sprintf "%s %s on %s%s%s. It can be started again%s%s."
                   (quoted w.wname)
                   (if how = Fail then "failed" else "was cancelled")
                   on
                   (if count > 1 then
                      Printf.sprintf " (the %s time)" (nth count)
                    else "")
                   (match note with
                   | Some n -> Printf.sprintf ": %s" n
                   | None -> "")
                   (match w.tries with
                   | Some n ->
                       Printf.sprintf " (the plan allows it to fail %s)"
                         (times n)
                   | None -> "")
                   (if live = [] then ""
                    else ", or another way chosen: " ^ names))
          | { ended = Some (Fin, on, _); _ } :: _, None
            when List.exists
                   (fun ((f, _) as l) ->
                     (not (holds_in st l)) && D.missing (truths st) f <> [])
                   (Option.value o.done_when ~default:[]) ->
              (* Finished, and a value it was to find is not recorded. *)
              let wanted =
                List.sort_uniq compare
                  (List.concat_map
                     (fun (f, _) -> D.missing (truths st) f)
                     (Option.value o.done_when ~default:[]))
              in
              Under_way
                (Printf.sprintf
                   "%s was finished on %s, and %s not recorded. Record the \
                    value with `observed:`, in the sentence the domain gives \
                    for it."
                   (quoted w.wname) on
                   (match wanted with
                   | [ one ] -> one ^ " is"
                   | many -> String.concat ", " many ^ " are"))
          | { ended = Some (Fin, on, _); _ } :: _, None when o.done_when <> None
            ->
              (* Finished, and what it made true no longer holds. *)
              let lost =
                List.filter
                  (fun l -> not (holds_in st l))
                  (Option.value o.done_when ~default:[])
                |> List.map (fun (f, pos) ->
                    match List.assoc_opt f st.facts with
                    | Some (v, how) ->
                        Printf.sprintf "%s (%s)"
                          (quoted (T.show (f, v)))
                          (source how)
                    | None ->
                        Printf.sprintf "%s is not known to hold"
                          (quoted (T.show (f, pos))))
              in
              Stopped
                (Printf.sprintf
                   "%s was finished on %s, but since then: %s. It can be \
                    started again%s."
                   (quoted w.wname) on (String.concat "; " lost)
                   (if live = [] then ""
                    else ", or another way chosen: " ^ names))
          | _ ->
              let steps = steps_of w in
              if steps <> [] then
                match
                  of_children "steps"
                    (children_standing (outer @ needs_of w) steps)
                with
                | Not_started when missing <> [] ->
                    Waiting (waiting_for st w missing)
                | Done ->
                    Under_way
                      (Printf.sprintf
                         "the steps of %s are done; it is not yet finished"
                         (quoted w.wname))
                | s -> s
              else if missing <> [] then Waiting (waiting_for st w missing)
              else
                Ready
                  (Printf.sprintf "%s can start%s" (quoted w.wname)
                     (if w.detail = Outline then
                        " (it is only outlined, so what it needs is not known)"
                      else "")))

  and waiting_for st w missing =
    Printf.sprintf "%s needs %s" (quoted w.wname)
      (String.concat ", " (List.map (need st) missing))

  and nth n =
    match n with 2 -> "second" | 3 -> "third" | n -> string_of_int n ^ "th"

  (** What a fact now is, with where that comes from. *)
  let now_says st (f, pos) =
    match List.assoc_opt f st.facts with
    | Some (v, how) ->
        Printf.sprintf "%s (%s)" (quoted (T.show (f, v))) (source how)
    | None -> (
        match List.find_opt (fun (g, (v, _)) -> v && D.rivals g f) st.facts with
        | Some (g, (_, how)) ->
            Printf.sprintf "%s (%s)" (quoted (T.show (g, true))) (source how)
        | None -> quoted (T.show (f, not pos)))

  (** Where an outcome stands, limits included: nothing starts until every
      `must:` in force holds, and nothing is done while one is broken. *)
  let standing st outer (o : outcome) : standing =
    let limits =
      Option.value (List.assoc_opt o.name (gates st.plan)) ~default:[]
    in
    let broken = List.filter (fun l -> relied_on st l = Tri.False) limits in
    match standing st outer o with
    | (Done | To_check _ | In_doubt _) when broken <> [] ->
        Stopped
          (Printf.sprintf
             "It was done, and a limit on it is now broken: it must have %s, \
              and now %s. Change what broke it, or change the plan."
             (String.concat ", " (List.map (fun l -> quoted (T.show l)) broken))
             (String.concat "; " (List.map (now_says st) broken)))
    | (Done | To_check _ | In_doubt _)
      when List.exists (fun l -> not (met st l)) limits ->
        Stopped
          (Printf.sprintf
             "The work is finished, and a limit on it cannot be told: it must \
              have %s. Find the value out and record it."
             (String.concat ", "
                (List.map (need st)
                   (List.filter (fun l -> not (met st l)) limits))))
    | Ready _ as s -> (
        match List.filter (fun l -> not (met st l)) limits with
        | [] -> s
        | unmet ->
            Waiting
              (Printf.sprintf "it must first have %s"
                 (String.concat ", " (List.map (need st) unmet))))
    | s -> s

  (** Work under way that the standing of its outcome does not show (F23, D23):
      the outcome's facts say it is done or stopped, or another way of it is the
      one reported. Standing comes from the facts; work is reported apart from
      it. *)
  let unseen_work (st : state) : string list =
    let going =
      List.filter_map
        (fun (((o : outcome), (w : way), outer) as it) ->
          match attempts_of st (o.name, w.wname) with
          | ({ ended = None; _ } as a) :: _ -> Some (it, a, standing st outer o)
          | _ -> None)
        (ways_of st.plan)
    in
    List.filter_map
      (fun (((o : outcome), (w : way), _), a, s) ->
        let others =
          List.filter
            (fun (((o' : outcome), (w' : way), _), _, _) ->
              o'.name = o.name && w'.wname <> w.wname)
            going
        in
        let started =
          Printf.sprintf "%s is under way (started %s by %s) for %s"
            (quoted w.wname) a.began a.starter (quoted o.name)
        in
        match s with
        | Under_way _ when others = [] -> None
        | Under_way _ ->
            Some
              (Printf.sprintf
                 "%s, and so %s. One outcome needs one way: end the others \
                  with `cancelled`."
                 started
                 (match others with
                 | [ ((_, (w' : way), _), _, _) ] -> "is " ^ quoted w'.wname
                 | _ ->
                     "are "
                     ^ String.concat ", "
                         (List.map
                            (fun ((_, (w' : way), _), _, _) -> quoted w'.wname)
                            others)))
        | _ ->
            Some
              (Printf.sprintf
                 "%s, which is %s. End it with `cancelled`, or with `finished` \
                  or `failed` if the work went on to its end."
                 started (word s)))
      going

  (** A text a plan asks for that differs from one recorded only in capitals:
      text is compared as written, so the two are not the same, and it is said.
  *)
  let near_texts (st : state) : string list =
    let texts s =
      match String.split_on_char '"' s with
      | [] -> []
      | parts -> List.filteri (fun i _ -> i mod 2 = 1) parts
    in
    let recorded =
      List.concat_map
        (fun (f, (v, _)) ->
          if v && not (D.derived f) then texts (T.show (f, true)) else [])
        st.facts
    in
    List.sort_uniq compare
      (List.concat_map
         (fun f ->
           if holds_in st (f, true) then []
           else
             List.filter_map
               (fun t ->
                 Option.map
                   (fun r ->
                     Printf.sprintf
                       "The plan asks for the text %s, and what is recorded is \
                        %s: they differ only in capitals. Text in quotes is \
                        compared as written."
                       (quoted t) (quoted r))
                   (List.find_opt
                      (fun r ->
                        r <> t
                        && String.lowercase_ascii r = String.lowercase_ascii t)
                      recorded))
               (texts (T.show (f, true))))
         (spoken st.plan))

  (** The outcomes that are done, by name. *)
  let finished (st : state) : string list =
    let rec go outer (o : outcome) =
      (match standing st outer o with
        | Done | To_check _ -> [ o.name ]
        | _ -> [])
      @
      match o.how with
      | Parts ps -> List.concat_map (go outer) ps
      | Ways (w :: _, _) ->
          List.concat_map (go (outer @ needs_of w)) (steps_of w)
      | _ -> []
    in
    List.concat_map (go []) (st.plan.goals @ st.plan.support)

  let as_of st =
    match (st.asked, st.as_of) with
    | Some d, _ ->
        Printf.sprintf "as of %s, the date asked for%s" d
          (if st.left_out = 0 then ""
           else
             Printf.sprintf " (%s left out)"
               (if st.left_out = 1 then "1 later event is"
                else Printf.sprintf "%d later events are" st.left_out))
    | None, Some d -> Printf.sprintf "as of %s, the date of the last event" d
    | None, None -> "before anything has happened"

  let settled = function Done | To_check _ | In_doubt _ -> true | _ -> false

  (** Every outcome on the expected route with where it stands, stopping at what
      is settled. *)
  let survey (st : state) : (outcome * standing) list =
    let rec go outer (o : outcome) =
      let s = standing st outer o in
      (o, s)
      ::
      (if settled s then []
       else
         match o.how with
         | Parts ps -> List.concat_map (go outer) ps
         | Ways (w :: _, _) ->
             List.concat_map (go (outer @ needs_of w)) (steps_of w)
         | _ -> [])
    in
    List.concat_map (go []) (st.plan.goals @ st.plan.support)

  (** Outcomes whose expected way is closed while a reserve remains: no way is
      in force for them until one is chosen. With the reason. *)
  let undecided (st : state) : (string * string) list =
    List.filter_map
      (fun ((o : outcome), s) ->
        match (s, o.how) with
        | Stopped r, Ways (w :: _, _) when closed st o w <> None ->
            Some (o.name, r)
        | _ -> None)
      (survey st)

  type reading = {
    plan_in_force : plan;
    fact : literal -> Tri.t;
    finished_work : string list;
    to_decide : (string * string) list;
  }
  (** A state as the questions about a plan read it. It is built here and
      nowhere else, so that `check`, `order`, `waits` and `holds` cannot differ
      from `status` and `next` about what is in force, what can be relied on,
      what is finished or what awaits a decision. *)

  let reading (st : state) : reading =
    {
      plan_in_force = in_force st;
      fact = relied_on st;
      finished_work = finished st;
      to_decide = undecided st;
    }

  let check_now st =
    let r = reading st in
    check ~known:r.fact ~undecided:r.to_decide r.plan_in_force

  let order_now st =
    let r = reading st in
    order ~known:r.fact ~finished:r.finished_work ~undecided:r.to_decide
      r.plan_in_force

  let waits_now st name =
    let r = reading st in
    waits ~known:r.fact ~undecided:r.to_decide r.plan_in_force name

  let holds_now st name =
    let r = reading st in
    holds ~known:r.fact ~undecided:r.to_decide r.plan_in_force name

  (* ---- Limits and due dates ---------------------------------------- *)

  (** The date a report is for: the one asked for, or the last event's. A plan
      alone has none. *)
  let today st = match st.asked with Some d -> Some d | None -> st.as_of

  (** When an outcome is due, or which value must be known before that can be
      told. *)
  let due_on st (due : due option) =
    Option.map
      (fun (d : due) ->
        let shift date = Day.shift date d.days in
        match d.base with
        | `Date date -> Ok (shift date)
        | `Value f -> (
            match D.value (truths st) f with
            | Some date -> Ok (shift date)
            | None -> Error (String.concat ", " (D.missing (truths st) f))))
      due

  type limits = {
    broken : string list;  (** a `must:` that fails *)
    late : string list;  (** due, and not done *)
    held : string list;  (** waiting on something late *)
    done_late : string list;
    wishes : string list;  (** a `should:` that does not hold *)
    coming : string list;  (** what is due, soonest first *)
  }

  let limits (st : state) : limits =
    let all = List.concat_map every (st.plan.goals @ st.plan.support) in
    let fin = finished st in
    let now = today st in
    let days n =
      let n = abs n in
      Printf.sprintf "%d %s" n (if n = 1 then "day" else "days")
    in
    (* Whether what the outcome is done by holds, limits aside. *)
    let worked (o : outcome) =
      match o.done_when with
      | Some (_ :: _ as ls) -> List.for_all (holds_in st) ls
      | _ -> false
    in
    let broken =
      List.concat_map
        (fun (o : outcome) ->
          List.filter_map
            (fun l ->
              if relied_on st l = Tri.False then
                Some
                  (Printf.sprintf
                     "%s must have %s, and now %s. Change what broke it, or \
                      change the plan. [line %d]"
                     (quoted o.name)
                     (quoted (T.show l))
                     (now_says st l) o.line)
              else if (not (met st l)) && worked o then
                Some
                  (Printf.sprintf
                     "The work for %s is finished, and it must have %s, which \
                      cannot be told. Find the value out and record it. [line \
                      %d]"
                     (quoted o.name) (need st l) o.line)
              else None)
            o.must)
        all
    in
    let wishes =
      List.concat_map
        (fun (o : outcome) ->
          List.filter_map
            (fun ((f, _) as l) ->
              match relied_on st l with
              | Tri.True -> None
              | Tri.False ->
                  Some
                    (Printf.sprintf "%s should have %s, and now %s."
                       (quoted o.name)
                       (quoted (T.show l))
                       (now_says st l))
              | Tri.Unknown ->
                  Some
                    (Printf.sprintf
                       "%s should have %s, and that is not known to be so \
                        yet%s."
                       (quoted o.name)
                       (quoted (T.show l))
                       (match D.missing (truths st) f with
                       | [] -> ""
                       | ms -> " (not known: " ^ String.concat ", " ms ^ ")")))
            o.should)
        all
    in
    let said_of (due : due option) date =
      match due with
      | Some d when d.written <> date -> Printf.sprintf "%s (%s)" date d.written
      | _ -> date
    in
    let said (o : outcome) date = said_of o.due date in
    let done_on (o : outcome) =
      List.fold_left
        (fun best (f, _) ->
          match List.assoc_opt f st.facts with
          | Some (_, how) -> max best (dated how)
          | None -> best)
        None
        (Option.value o.done_when ~default:[])
    in
    let late_ones =
      List.filter_map
        (fun (o : outcome) ->
          match (due_on st o.due, now) with
          | Some (Ok date), Some now
            when (not (List.mem o.name fin))
                 && now > date
                 && not (worked o && done_on o <= Some date) ->
              Some (o, date, Day.number now - Day.number date)
          | _ -> None)
        all
    in
    let late =
      List.map
        (fun ((o : outcome), date, n) ->
          Printf.sprintf "%s was due on %s and is not done: %s late."
            (quoted o.name) (said o date) (days n))
        late_ones
    in
    let done_late =
      List.filter_map
        (fun (o : outcome) ->
          match (due_on st o.due, done_on o) with
          | Some (Ok date), Some finished
            when List.mem o.name fin && finished > date ->
              Some
                (Printf.sprintf "%s was due on %s and was done on %s: %s late."
                   (quoted o.name) (said o date) finished
                   (days (Day.number finished - Day.number date)))
          | _ -> None)
        all
    in
    let held =
      if late_ones = [] then []
      else
        let r = reading st in
        let a = analyse ~known:r.fact ~undecided:r.to_decide r.plan_in_force in
        let rec reach seen = function
          | [] -> seen
          | n :: rest when List.mem n seen -> reach seen rest
          | n :: rest -> reach (n :: seen) (List.map fst (direct a n) @ rest)
        in
        List.filter_map
          (fun ((l : outcome), _, _) ->
            match
              List.filter
                (fun (o : outcome) ->
                  o != l
                  && (not (List.mem o.name fin))
                  && List.mem l.name (reach [] (List.map fst (direct a o.name))))
                all
            with
            | [] -> None
            | os ->
                Some
                  (Printf.sprintf "Held up by %s being late: %s."
                     (quoted l.name)
                     (String.concat ", "
                        (List.map (fun (o : outcome) -> quoted o.name) os))))
          late_ones
    in
    let coming =
      List.filter_map
        (fun (o : outcome) ->
          if List.mem o.name fin then None
          else
            match (due_on st o.due, now) with
            | Some (Ok date), Some now when now <= date ->
                Some
                  ( date,
                    Printf.sprintf "%s: %s, %s" (said o date) (quoted o.name)
                      (match Day.number date - Day.number now with
                      | 0 -> "today"
                      | n -> "in " ^ days n) )
            | Some (Ok date), None ->
                Some
                  (date, Printf.sprintf "%s: %s" (said o date) (quoted o.name))
            | Some (Error missing), _ ->
                Some
                  ( "9999",
                    Printf.sprintf
                      "%s is due %s, which cannot be told until %s is known."
                      (quoted o.name)
                      (match o.due with Some d -> d.written | None -> "")
                      missing )
            | _ -> None)
        all
      |> List.stable_sort compare |> List.map snd
    in
    (* A deadline that is wanted: said while it is ahead, and when it has
       passed with the outcome not done. Never a problem. *)
    let wanted =
      List.filter_map
        (fun (o : outcome) ->
          if List.mem o.name fin then None
          else
            match (due_on st o.wanted_by, now) with
            | Some (Ok date), Some now when now > date ->
                Some
                  (Printf.sprintf "%s should be done by %s and is not: %s past."
                     (quoted o.name) (said_of o.wanted_by date)
                     (days (Day.number now - Day.number date)))
            | _ -> None)
        all
    in
    let hoped =
      List.filter_map
        (fun (o : outcome) ->
          if List.mem o.name fin then None
          else
            match (due_on st o.wanted_by, now) with
            | Some (Ok date), Some now when now > date -> None
            | Some (Ok date), _ ->
                Some
                  (Printf.sprintf "%s: %s, wanted by then"
                     (said_of o.wanted_by date) (quoted o.name))
            | Some (Error missing), _ ->
                Some
                  (Printf.sprintf
                     "%s is wanted by %s, which cannot be told until %s is \
                      known."
                     (quoted o.name)
                     (match o.wanted_by with Some d -> d.written | None -> "")
                     missing)
            | None, _ -> None)
        all
    in
    {
      broken;
      late;
      held;
      done_late;
      wishes = wishes @ wanted;
      coming = List.sort compare (coming @ hoped);
    }

  (** Whether a limit is broken or something is late: things to act on. *)
  let limits_to_fix st =
    let l = limits st in
    l.broken @ l.late

  (** What else needs a decision, for `check`. *)
  let decisions (st : state) : string list =
    let chosen = undecided st in
    List.filter_map
      (fun ((o : outcome), s) ->
        match s with
        | Stopped r when not (List.mem_assoc o.name chosen) ->
            Some (Printf.sprintf "%s needs a decision. %s" (quoted o.name) r)
        | _ -> None)
      (survey st)

  (** What has happened for an outcome and everything inside it. *)
  let story (st : state) name : (string, string) result =
    let tops = st.plan.goals @ st.plan.support in
    match find_outcome name tops with
    | None ->
        Error
          (Printf.sprintf
             "The plan has no outcome named %s. Its outcomes are: %s."
             (quoted name)
             (String.concat ", "
                (List.map quoted (List.concat_map subtree tops))))
    | Some o ->
        let inside = subtree o in
        let ways =
          List.filter
            (fun ((o : outcome), _, _) -> List.mem o.name inside)
            (ways_of st.plan)
        in
        let facts =
          List.concat_map
            (fun n ->
              match find_outcome n tops with
              | Some o -> List.map fst (Option.value o.done_when ~default:[])
              | None -> [])
            inside
          @ List.concat_map
              (fun (_, w, _) ->
                match w.detail with
                | Detailed d -> List.map fst d.gives
                | Outline -> [])
              ways
        in
        let of_way (r : wayref) =
          List.exists
            (fun ((o : outcome), w, _) ->
              lower w.wname = lower r.way
              &&
              match r.of_outcome with
              | Some n -> lower n = lower o.name
              | None -> true)
            ways
        in
        let inside_name n = List.exists (fun i -> lower i = lower n) inside in
        let b = Buffer.create 256 in
        let lines =
          List.filter_map
            (fun (e : event) ->
              let way verb (r : wayref) =
                if of_way r then
                  Some (Printf.sprintf "%s %s" verb (quoted r.way))
                else None
              in
              let text =
                match e.action with
                | Started r -> way "started" r
                | Finished r -> way "finished" r
                | Failed r -> way "failed" r
                | Cancelled r -> way "cancelled" r
                | Ruled_out r -> way "ruled out" r
                | Chose r -> way "chose" r
                | Changed_plan v -> (
                    match
                      List.find_opt
                        (fun (on, _, v', _, _) -> on = e.date && v' = v)
                        st.changes
                    with
                    | Some (_, _, _, _, lines) -> (
                        match
                          List.filter
                            (fun l ->
                              List.exists
                                (fun n ->
                                  let q = quoted n in
                                  let ql = String.length q
                                  and ll = String.length l in
                                  let rec at i =
                                    i + ql <= ll
                                    && (String.sub l i ql = q || at (i + 1))
                                  in
                                  at 0)
                                inside)
                            lines
                        with
                        | [] -> None
                        | ls ->
                            Some
                              (Printf.sprintf "changed the plan to %s: %s" v
                                 (String.concat "; " ls)))
                    | None -> None)
                | Confirmed n when inside_name n ->
                    Some ("confirmed " ^ quoted n)
                | Rejected n when inside_name n -> Some ("rejected " ^ quoted n)
                | Confirmed _ | Rejected _ -> None
                | Observed ls -> (
                    match List.filter (fun (f, _) -> List.mem f facts) ls with
                    | [] -> None
                    | ls ->
                        Some
                          ("observed: "
                          ^ String.concat ", " (List.map T.show ls)))
              in
              Option.map
                (fun t ->
                  Printf.sprintf "  %s %s %s%s" e.date e.who t
                    (match e.enote with
                    | Some n -> Printf.sprintf "\n      %s" n
                    | None -> ""))
                text)
            (List.rev st.log)
        in
        if lines = [] then
          Printf.bprintf b "Nothing has happened yet for %s.\n" (quoted o.name)
        else (
          Printf.bprintf b "%s: what has happened\n" (quoted o.name);
          List.iter (fun l -> Printf.bprintf b "%s\n" l) lines);
        (match
           List.find_opt (fun ((x : outcome), _) -> x.name = o.name) (survey st)
         with
        | Some (_, s) ->
            Printf.bprintf b "\nNow: %s%s\n" (word s)
              (if remark s = "" then "" else ". " ^ remark s)
        | None -> ());
        Ok (Buffer.contents b)

  let status (st : state) : string =
    let b = Buffer.create 512 in
    let p = st.plan in
    Printf.bprintf b "%s (%s), %s\n" p.title D.name (as_of st);
    let rec show depth outer (o : outcome) =
      let s = standing st outer o in
      Printf.bprintf b "  %-12s%s%s\n" (word s)
        (String.make (2 * depth) ' ')
        o.name;
      let said =
        if s <> Done then remark s
        else
          (* On whose word it is done. *)
          Option.value o.done_when ~default:[]
          |> List.filter_map (fun (f, _) ->
              Option.map
                (fun (_, how) -> source how)
                (List.assoc_opt f st.facts))
          |> List.sort_uniq compare |> String.concat "; "
      in
      if said <> "" then
        Printf.bprintf b "  %-12s%s  %s\n" "" (String.make (2 * depth) ' ') said;
      (match (o.check, s) with
      | Some c, (To_check _ | Done) -> ignore c
      | Some c, _ ->
          Printf.bprintf b "  %-12s%s  check: %s\n" ""
            (String.make (2 * depth) ' ')
            c
      | None, _ -> ());
      if not (settled s) then
        match o.how with
        | Parts ps -> List.iter (show (depth + 1) outer) ps
        | Ways (w :: _, _) ->
            List.iter (show (depth + 1) (outer @ needs_of w)) (steps_of w)
        | _ -> ()
    in
    Printf.bprintf b "\nGoals\n";
    List.iter (show 0 []) p.goals;
    if p.support <> [] then (
      Printf.bprintf b "\nOutcomes\n";
      List.iter (show 0 []) p.support);
    let claimed, given =
      List.partition
        (fun (_, (_, how)) -> match how with Claimed _ -> true | _ -> false)
        (* A value that another has replaced is not listed: the one that
           stands says it. *)
        (List.filter
           (fun (f, (v, _)) ->
             v
             || not
                  (List.exists (fun (g, (w, _)) -> w && D.rivals g f) st.facts))
           st.facts)
    in
    let list heading facts =
      if facts <> [] then (
        Printf.bprintf b "\n%s\n" heading;
        List.iter
          (fun (f, (v, how)) ->
            Printf.bprintf b "  %s: %s%s\n"
              (T.show (f, v))
              (source how)
              (if in_doubt st f then "; now in doubt" else ""))
          facts)
    in
    list "Facts given, observed or checked" given;
    list "Facts claimed, and checked by nobody" claimed;
    (let l = limits st in
     let lines =
       l.broken @ l.late @ l.held @ l.done_late @ l.wishes @ l.coming
     in
     if lines <> [] then (
       Printf.bprintf b "\nLimits and due dates\n";
       let part heading ls =
         if ls <> [] then (
           Printf.bprintf b "  %s\n" heading;
           List.iter (fun m -> Printf.bprintf b "    - %s\n" m) ls)
       in
       part "Broken" l.broken;
       part "Late" (l.late @ l.held);
       part "Done late" l.done_late;
       part "Wanted" l.wishes;
       part "Due" l.coming));
    let problems = st.broken @ stranded_notes st in
    if problems <> [] then (
      Printf.bprintf b "\nProblems in what happened (%d)\n"
        (List.length problems);
      List.iter (fun m -> Printf.bprintf b "  - %s\n" m) problems);
    (let unseen = unseen_work st in
     if unseen <> [] then (
       Printf.bprintf b
         "\nWork under way that the standing does not show (%d)\n"
         (List.length unseen);
       List.iter (fun m -> Printf.bprintf b "  - %s\n" m) unseen));
    if st.changes <> [] then (
      Printf.bprintf b "\nChanges to the plan (%d)\n" (List.length st.changes);
      List.iter
        (fun (on, who, v, note, lines) ->
          Printf.bprintf b "  %s %s: to %s%s\n" on who v
            (match note with Some n -> " (" ^ n ^ ")" | None -> "");
          if lines = [] then
            Printf.bprintf b "    - nothing that matters differs\n";
          List.iter (fun l -> Printf.bprintf b "    - %s\n" l) lines)
        (List.rev st.changes));
    (let remarks = st.remarks @ near_texts st in
     if remarks <> [] then (
       Printf.bprintf b "\nRemarks (%d)\n" (List.length remarks);
       List.iter (fun m -> Printf.bprintf b "  - %s\n" m) remarks));
    Buffer.contents b

  let next (st : state) : string =
    let b = Buffer.create 256 in
    let ready = ref []
    and going = ref []
    and stopped = ref []
    and open_ = ref [] in
    let to_check = ref [] and doubtful = ref [] in
    List.iter
      (fun ((o : outcome), s) ->
        match s with
        | Ready r when is_leaf o -> ready := (o, r) :: !ready
        | Under_way r when is_leaf o -> going := (o, r) :: !going
        | Stopped r -> stopped := (o, r) :: !stopped
        | No_way r -> open_ := (o, r) :: !open_
        | To_check _ ->
            to_check := (o, Option.value o.check ~default:"") :: !to_check
        | In_doubt r -> doubtful := (o, r) :: !doubtful
        | _ -> ())
      (survey st);
    Printf.bprintf b "%s (%s), %s\n" st.plan.title D.name (as_of st);
    let section heading list line =
      if list <> [] then (
        Printf.bprintf b "\n%s\n" heading;
        List.iter
          (fun ((o : outcome), r) -> Printf.bprintf b "  - %s\n" (line o r))
          (List.rev list))
    in
    if
      !ready = []
      && (!going <> [] || !stopped <> [] || !open_ <> [] || !to_check <> []
        || !doubtful <> [])
    then Printf.bprintf b "\nCan start now\n  nothing\n";
    section "Can start now" !ready (fun o _ -> work_name o);
    section "Under way" !going (fun o r ->
        Printf.sprintf "%s, for %s" r (quoted o.name));
    (let unseen = unseen_work st in
     if unseen <> [] then (
       Printf.bprintf b "\nUnder way, where the outcome stands otherwise\n";
       List.iter (fun m -> Printf.bprintf b "  - %s\n" m) unseen));
    section "To check" !to_check (fun o r ->
        Printf.sprintf "%s: %s" (quoted o.name) r);
    section "In doubt" !doubtful (fun o r ->
        Printf.sprintf "%s: %s" (quoted o.name) r);
    section "Needs a decision" !stopped (fun o r ->
        Printf.sprintf "%s: %s" (quoted o.name) r);
    (let l = limits st in
     let part heading ls =
       if ls <> [] then (
         Printf.bprintf b "\n%s\n" heading;
         List.iter (fun m -> Printf.bprintf b "  - %s\n" m) ls)
     in
     part "Limits broken" l.broken;
     part "Late" (l.late @ l.held);
     part "Due" l.coming);
    section "Needs a way" !open_ (fun o r ->
        if r = "" then quoted o.name
        else Printf.sprintf "%s: %s" (quoted o.name) r);
    if !ready = [] && !going = [] && !stopped = [] && !open_ = [] then
      Printf.bprintf b "\n%s\n"
        (if List.for_all (fun o -> standing st [] o = Done) st.plan.goals then
           "Nothing: every goal is done."
         else
           "Nothing can start, and nothing is under way. Run `vivace status` \
            to see what each outcome waits for.");
    Buffer.contents b

  (** What a new version of the plan would change, tried on the state without
      recording anything. *)
  let propose (st : state) ~version (b : plan) : state * string =
    let on = Option.value st.as_of ~default:"" in
    let after = change st ~on ~who:"" ~version ~note:None b in
    let buf = Buffer.create 256 in
    let lines =
      match after.changes with (_, _, _, _, l) :: _ -> l | [] -> []
    in
    Printf.bprintf buf "If the plan became %s, %s\n\nWhat differs\n" version
      (as_of st);
    if lines = [] then Printf.bprintf buf "  nothing that matters\n";
    List.iter (fun l -> Printf.bprintf buf "  - %s\n" l) lines;
    let before = survey st and now = survey after in
    let moved =
      List.filter_map
        (fun ((o : outcome), s) ->
          match
            List.find_opt (fun ((x : outcome), _) -> x.name = o.name) before
          with
          | Some (_, was) when word was <> word s ->
              Some
                (Printf.sprintf "%s: %s, was %s%s" (quoted o.name) (word s)
                   (word was)
                   (if remark s = "" then "" else ". " ^ remark s))
          | _ -> None)
        now
      @ stranded_notes after
    in
    Printf.bprintf buf "\nWhat it does to the work so far\n";
    if moved = [] then Printf.bprintf buf "  nothing\n";
    List.iter (fun l -> Printf.bprintf buf "  - %s\n" l) moved;
    (after, Buffer.contents buf)
end

(* ---- Presenting ----------------------------------------------------- *)

let plural n one many = Printf.sprintf "%d %s" n (if n = 1 then one else many)

let render (r : report) : string =
  let b = Buffer.create 512 in
  let goals, outcomes, ways = r.counts in
  Printf.bprintf b "%s: %s, %s, %s\n" r.title
    (plural goals "goal" "goals")
    (plural outcomes "outcome" "outcomes")
    (plural ways "way" "ways");
  let section sev heading =
    let lines =
      List.filter_map (fun (s, m) -> if s = sev then Some m else None) r.items
    in
    if lines <> [] then (
      Printf.bprintf b "\n%s (%d)\n" heading (List.length lines);
      List.iter (fun m -> Printf.bprintf b "  - %s\n" m) lines);
    List.length lines
  in
  let problems = section Problem "Problems" in
  let _ =
    section Happened
      "Problems in what happened, kept as the record (nothing here can be \
       fixed)"
  in
  let opens = section Open "Still open" in
  let _ = section Alternative "Alternatives not detailed" in
  let _ = section Suggestion "Suggestions" in
  Printf.bprintf b "\n%s\n"
    (if problems > 0 then
       Printf.sprintf "Not sound: %s to fix."
         (plural problems "problem" "problems")
     else if opens > 0 then
       Printf.sprintf "Sound so far: %s still open."
         (plural opens "thing is" "things are")
     else "Sound and complete: every goal has a way, and every need is met.");
  Buffer.contents b

let has_problems r = List.exists (fun (s, _) -> s = Problem) r.items
