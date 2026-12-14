(** The Planning/Execution model, over a domain. Iteration 1: a plan that can be
    read and checked. See docs/domains/pex.md. *)

let quoted = Domain.quoted
let lower = String.lowercase_ascii

type severity = Problem | Open | Alternative | Suggestion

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
    how : how;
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
    goals : outcome list;  (** what the plan exists for *)
    support : outcome list;  (** top-level outcomes that serve the goals *)
  }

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

  let commas s =
    String.split_on_char ',' s |> List.map String.trim
    |> List.filter (fun x -> x <> "")

  let read text : (plan, (int * string) list) result =
    let errors = ref [] in
    let err line msg = errors := (line, msg) :: !errors in
    let nodes =
      try Source.parse text
      with Source.Error (line, msg) ->
        err line msg;
        []
    in
    (* Things first, so that facts anywhere can name them. *)
    let things =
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
                    (fun name -> Domain.{ kind = kind.singular; name })
                    names
              | None -> [])
          | None -> [])
        nodes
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
      List.filter_map
        (fun (line, s) ->
          match T.parse things s with
          | Ok l -> Some l
          | Error m ->
              err line m;
              None)
        items
    in
    let no_children (n : Source.node) =
      if n.children <> [] then
        err n.line "Nothing can be indented under this line."
    in
    let rec outcome (n : Source.node) name : outcome =
      if name = "" then err n.line "This outcome has no name.";
      let note = ref None and done_when = ref None in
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
                    note := Some rest
                | _ ->
                    err c.line
                      (Printf.sprintf
                         "I don't understand %s inside an outcome. An outcome \
                          can hold: `done when:`, `note:`, `outcome NAME`, `by \
                          NAME`, `or by NAME`, `or others`."
                         (quoted c.text))))
        n.children;
      let parts = List.rev !parts and ways = List.rev !ways in
      (* A name that is itself a fact says when the outcome is done. *)
      let named =
        match T.parse things name with Ok l -> Some l | Error _ -> None
      in
      let done_when, restates =
        match (!done_when, named) with
        | None, Some l -> (Some [ l ], false)
        | Some [ l' ], Some l when l' = l -> (Some [ l ], true)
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
        how =
          (if ways <> [] then Ways (ways, !others)
           else if parts <> [] then Parts parts
           else Unplanned);
      }
    and way (n : Source.node) wname : way =
      if wname = "" then err n.line "This way has no name.";
      let note = ref None
      and needs = ref None
      and gives = ref None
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
              | Some ("note", rest) ->
                  no_children c;
                  note := Some rest
              | _ ->
                  err c.line
                    (Printf.sprintf
                       "I don't understand %s inside a way. A way can hold: \
                        `needs:`, `also gives:`, `note:`, `outcome NAME`."
                       (quoted c.text))))
        n.children;
      let steps = List.rev !steps in
      {
        wname;
        wline = n.line;
        wnote = !note;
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
    let title = ref None and known = ref [] and goals = ref [] in
    let support = ref [] in
    List.iter
      (fun (n : Source.node) ->
        match
          (header "plan" n.text, header "goal" n.text, header "outcome" n.text)
        with
        | Some t, _, _ ->
            no_children n;
            title := Some t
        | _, Some nm, _ -> goals := outcome n nm :: !goals
        | _, _, Some nm -> support := outcome n nm :: !support
        | None, None, None -> (
            match key n.text with
            | Some ("domain", _) -> no_children n
            | Some ("known", rest) -> known := !known @ facts n rest
            | Some (k, _) when T.kind_of_plural k <> None -> ()
            | _ ->
                err n.line
                  (Printf.sprintf
                     "I don't understand %s at the top of a plan. The top can \
                      hold: `plan NAME`, `domain: %s`, %s, `known:`, `goal \
                      NAME`, `outcome NAME`."
                     (quoted n.text) D.name
                     (String.concat ", "
                        (List.map
                           (fun (k : Domain.kind) -> "`" ^ k.plural ^ ":`")
                           D.kinds)))))
      nodes;
    let goals = List.rev !goals and support = List.rev !support in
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
    if !errors <> [] then Error (List.sort compare !errors)
    else
      Ok { title = Option.get !title; things; known = !known; goals; support }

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

  let check (p : plan) : report =
    let items = ref [] in
    let add sev msg = items := (sev, msg) :: !items in
    let show l = quoted (T.show l) in
    let known (f, pos) =
      match List.find_opt (fun (g, _) -> g = f) p.known with
      | Some (_, v) -> if v = pos then Tri.True else Tri.False
      | None -> Tri.Unknown
    in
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
          if l' = l && is_prefix s.chain chain then Some s else None)
        producers
      |> List.partition (fun s -> not (List.mem s.by inside))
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
            (Printf.sprintf
               "%s is a step of a way that needs %s, which %s makes true"
               (quoted o.name) (show l) (quoted t)))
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
                                (Printf.sprintf
                                   "%s needs %s, which %s makes true"
                                   (quoted w.wname) (show l) (quoted t)))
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
        add Open
          (Printf.sprintf
             "%s has no way to achieve it yet. Add `by NAME` under it.%s [line \
              %d]"
             (quoted o.name)
             (if waiting = [] then ""
              else " Waiting on it: " ^ String.concat "; " waiting ^ ".")
             o.line))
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
                 List.mem l made && not (List.mem user.name inside))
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
      title = Printf.sprintf "%s (%s)" p.title D.name;
      counts = (List.length p.goals, List.length entries, !ways_n);
      items = List.rev !items;
    }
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
