(** The software system model, top level: who and what takes part in a system,
    and the activities between them. Read, checked, and shown one participant at
    a time. See docs/domains/system.md. *)

type sort = User | Component | External
type participant = { pname : string; sort : sort; about : string; pline : int }
type verb = Asks | Tells | Calls | Gets | Sets | Updates

type step = {
  sline : int;
  from : string;
  verb : verb;
  towards : string;
  content : string;  (** empty while it is not said *)
}

type activity = {
  aname : string;
  aline : int;
  note : string;
  starter : string option;
  goal : string;  (** in words; empty while it is not said *)
  steps : step list;
}

type t = {
  name : string;
  summary : string;
  participants : participant list;
  activities : activity list;
}

type checked = {
  system : t;
  problems : string list;
  opens : string list;
  suggestions : string list;
}

let quoted s = "\"" ^ s ^ "\""
let lower = String.lowercase_ascii
let count n one many = Printf.sprintf "%d %s" n (if n = 1 then one else many)

let sort_word = function
  | User -> "user"
  | Component -> "component"
  | External -> "external system"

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

(** How a participant not yet decided is shown. *)
let open_place note =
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

let read text : (checked, (int * string) list) result =
  let errors = ref [] in
  let err line m = errors := (line, m) :: !errors in
  let problems = ref [] and opens = ref [] and suggestions = ref [] in
  let at line m = Printf.sprintf "%s [line %d]" m line in
  let problem line m = problems := (line, at line m) :: !problems in
  let still line m = opens := (line, at line m) :: !opens in
  let suggest line m = suggestions := (line, at line m) :: !suggestions in
  let nodes =
    try Source.parse text
    with Source.Error (line, m) ->
      err line m;
      []
  in
  let name = ref None and summary = ref "" in
  let participants = ref [] in
  let pending = ref [] in
  let find n =
    let pick n =
      List.find_opt (fun p -> lower p.pname = lower n) !participants
    in
    match pick n with
    | Some p -> Some p
    | None -> if starts "the " n then pick (after "the " n) else None
  in
  let declare sort line s =
    let n, about = colon s in
    let about = Option.value about ~default:"" in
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
            !participants @ [ { pname = n; sort; about; pline = line } ]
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
        (match c.children with
        | g :: _ -> err g.line "Nothing belongs under a participant yet."
        | [] -> ());
        declare sort c.line c.text)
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
  let step (c : Source.node) : step option =
    (match c.children with
    | g :: _ ->
        err g.line
          "Nothing belongs under a step yet: how it ends and what is inside it \
           come later."
    | [] -> ());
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
    let known (a, _, b) =
      (find a <> None || undecided a <> None)
      && (find b <> None || undecided b <> None)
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
                "I can't read %s as a step. A step is %s; the other lines of \
                 an activity are `started by:`, `goal:` and `about:`."
                (quoted c.text) step_forms);
        None
    | all ->
        let a, verb, b =
          match List.filter known all with x :: _ -> x | [] -> List.hd all
        in
        let from = who c.line "who begins the step" a in
        let towards = who c.line "whom the step addresses" b in
        (match (from, towards) with
        | Some f, Some t when f = t && not (is_open_place f) ->
            problem c.line
              (Printf.sprintf
                 "%s %s itself. A step is between two participants; what one \
                  does alone is not a step."
                 (quoted f) (verb_word verb))
        | _ -> ());
        Some
          {
            sline = c.line;
            from = Option.value from ~default:a;
            verb;
            towards = Option.value towards ~default:b;
            content;
          }
  in
  let activities = ref [] in
  let activity (n : Source.node) aname =
    if List.exists (fun (_, a, _, _, _, _) -> lower a = lower aname) !pending
    then
      problem n.line
        (Printf.sprintf "There are two activities named %s." (quoted aname));
    let note = ref "" and starter = ref None and goal = ref "" in
    let steps = ref [] in
    List.iter
      (fun (c : Source.node) ->
        if starts "started by:" c.text then
          starter := Some (c.line, after "started by:" c.text)
        else if starts "goal:" c.text then
          if !goal <> "" then
            err c.line
              "An activity has one goal for now. Put both in one sentence, or \
               make two activities."
          else goal := after "goal:" c.text
        else if starts "about:" c.text then note := after "about:" c.text
        else match step c with Some s -> steps := !steps @ [ s ] | None -> ())
      n.children;
    pending := !pending @ [ (n, aname, !note, !starter, !goal, !steps) ]
  in
  (* Participants may be named after the activities that use them, so the
     activities are read once every top line has been seen. *)
  let later = ref [] in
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
      else if starts "about:" t then (
        childless ();
        summary := after "about:" t)
      else if starts "users:" t then listed User n (after "users:" t)
      else if starts "components:" t then
        listed Component n (after "components:" t)
      else if starts "external systems:" t then
        listed External n (after "external systems:" t)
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
              NAME`, `about:`, `users:`, `components:`, `external systems:` \
              and `activity NAME`."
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
      activities :=
        !activities @ [ { aname; aline = n.line; note; starter; goal; steps } ])
    !pending;
  if !name = None && !errors = [] then
    err 1 "A system begins with its name: `system NAME`.";
  if !errors <> [] then Error (List.sort compare !errors)
  else
    let system =
      {
        name = Option.get !name;
        summary = !summary;
        participants = !participants;
        activities = !activities;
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
    none Component "components:";
    if system.activities = [] then
      still 1 "No activity is described yet (`activity NAME`).";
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
        if
          system.activities <> []
          && not
               (List.exists
                  (fun a ->
                    a.starter = Some p.pname
                    || List.exists
                         (fun s -> s.from = p.pname || s.towards = p.pname)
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
        if a.steps = [] then open_ "has no steps yet.";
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
        suggestions = in_order !suggestions;
      }

let of_sort (s : t) sort = List.filter (fun p -> p.sort = sort) s.participants

let title (s : t) =
  let n sort one many = count (List.length (of_sort s sort)) one many in
  Printf.sprintf "%s (a system): %s, %s, %s, %s" s.name (n User "user" "users")
    (n Component "component" "components")
    (n External "external system" "external systems")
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
        steps. Not checked: whether the steps reach the goal, and anything \
        said only in words.");
  Buffer.contents b

(** The whole system: who there is, who exchanges with whom, what happens. *)
let show (s : t) : string =
  let b = Buffer.create 512 in
  Printf.bprintf b "%s\n" (title s);
  if s.summary <> "" then Printf.bprintf b "  %s\n" s.summary;
  let group sort heading =
    match of_sort s sort with
    | [] -> ()
    | ps ->
        Printf.bprintf b "\n%s\n" heading;
        List.iter
          (fun p ->
            Printf.bprintf b "  %s%s\n" p.pname
              (if p.about = "" then " (not described)" else ": " ^ p.about))
          ps
  in
  group User "Users";
  group Component "Components";
  group External "External systems";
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
      s.participants);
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
        (if p.sort = External then "an" else "a")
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
      if a.steps <> [] then Printf.bprintf b "\nSteps, in order\n";
      List.iteri
        (fun i st ->
          Printf.bprintf b "  %d. %s %s %s%s\n" (i + 1) st.from
            (verb_word st.verb) st.towards
            (if st.content = "" then " (what is not said)"
             else ": " ^ st.content))
        a.steps;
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
