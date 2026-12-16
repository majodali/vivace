(** A domain: the kinds of thing a plan can be about, and the facts that can
    hold of them. A domain is written as a document (see [Model]); this is what
    a plan sees of it. *)

type kind = { singular : string; plural : string }

type 'f form = {
  yes : string;
  no : string;
  about : string;
      (** what the fact means, for someone choosing between facts *)
  make : string list -> 'f;
  args : 'f -> string list option;
  shown : bool;  (** listed when the domain is described *)
}
(** One form of fact, with the phrase that states it and the phrase that denies
    it. [make] and [args] convert between the fact and the names that fill the
    phrase's slots. *)

module type S = sig
  val name : string
  val summary : string
  val kinds : kind list

  type fact

  val forms : fact form list

  val words : string -> string list option
  (** The words of a kind of value that is one of a list. *)

  val scan : string -> (string -> int -> int option) option
  (** How a kind of value is read where it stands in a text: the position after
      it. [None] for a kind that is not a value read this way. *)

  val written : string -> string option
  (** How a kind of value is written, for a message. *)

  val rivals : fact -> fact -> bool
  (** Two facts of which at most one can be true. *)

  val derived : fact -> bool
  (** A fact whose truth follows from other facts where those are known. *)

  val derive : fact list -> fact -> bool option
  (** The truth of a derived fact, given the facts that are true. *)

  val grounds : fact list -> fact -> fact list
  (** The true facts a derived fact was worked out from. *)

  val missing : fact list -> fact -> string list
  (** What is not known, that a derived fact needs in order to be settled. *)

  val states : fact -> fact option
  (** Where a derived fact says outright what a value is, the fact that states
      it: "the departure is 2027-04-03" says "the trip leaves on 2027-04-03". *)

  val value : fact list -> fact -> string option
  (** For a fact that says a named value is known: the value. *)

  val value_kind : fact -> string option
  (** For a fact that says a named value is known: the kind of value. *)

  val settled_by : fact -> fact list
  (** The facts that, once true, settle a derived fact one way or the other:
      that each value it reads is known. *)

  val extra : unit -> string
  (** What to add when the domain is described. *)
end

type thing = { kind : string; name : string }
(** A thing declared by a plan: its kind (singular) and its name. *)

let quoted s = "\"" ^ s ^ "\""

module Tools (D : S) = struct
  type literal = D.fact Condition.literal

  let compiled =
    List.map
      (fun f -> (f, Phrase.of_string f.yes, Phrase.of_string f.no))
      D.forms

  let kind_of_plural p =
    List.find_opt
      (fun k -> String.lowercase_ascii k.plural = String.lowercase_ascii p)
      D.kinds

  let plural k =
    match List.find_opt (fun x -> x.singular = k) D.kinds with
    | Some x -> x.plural
    | None -> k ^ "s"

  let show ((f, positive) : literal) =
    let rec find = function
      | [] -> "(a fact the domain cannot state)"
      | (form, yes, no) :: rest -> (
          match form.args f with
          | Some args -> Phrase.render (if positive then yes else no) args
          | None -> find rest)
    in
    find compiled

  (** The names of the things a literal is about. *)
  let mentions ((f, _) : literal) =
    List.find_map (fun (form, _, _) -> form.args f) compiled
    |> Option.value ~default:[]

  let names things k =
    match D.words k with
    | Some ws -> ws
    | None ->
        List.filter_map
          (fun t -> if t.kind = k then Some t.name else None)
          things

  let parse ?undeclared (things : thing list) text : (literal, string) result =
    let strict =
      List.find_map
        (fun (form, yes, no) ->
          match
            Phrase.match_strict ~scan:D.scan yes ~names:(names things) text
          with
          | Some args -> Some (form.make args, true)
          | None -> (
              match
                Phrase.match_strict ~scan:D.scan no ~names:(names things) text
              with
              | Some args -> Some (form.make args, false)
              | None -> None))
        compiled
    in
    match strict with
    | Some (f, true) when D.states f <> None ->
        Ok (Option.get (D.states f), true)
    | Some l -> Ok l
    | None -> (
        let loose =
          List.find_map
            (fun (_, yes, no) ->
              match Phrase.match_loose yes text with
              | Some r -> Some r
              | None -> Phrase.match_loose no text)
            compiled
        in
        match loose with
        | Some slots ->
            let fits (k, written) =
              match D.scan k with
              | Some scanner -> scanner written 0 = Some (String.length written)
              | None ->
                  List.exists
                    (fun n ->
                      String.lowercase_ascii n = String.lowercase_ascii written)
                    (names things k)
            in
            let bad = List.find (fun s -> not (fits s)) slots in
            let k, written = bad in
            let declared = names things k in
            Error
              (if D.written k = None && undeclared <> None then
                 (Option.get undeclared) written k declared
               else if D.written k <> None then
                 Printf.sprintf "%s is not a %s. %s" (quoted written) k
                   (Option.get (D.written k))
               else if declared = [] then
                 Printf.sprintf
                   "%s is used as a %s, but this plan declares no %s. Add a \
                    line such as `%s: %s` near the top of the plan."
                   (quoted written) k (plural k) (plural k) written
               else
                 Printf.sprintf
                   "%s is not one of this plan's %s (%s). Correct the name, or \
                    add it to the `%s:` line near the top of the plan."
                   (quoted written) (plural k)
                   (String.concat ", " declared)
                   (plural k))
        | None ->
            let dull =
              [
                "is";
                "are";
                "a";
                "an";
                "the";
                "has";
                "have";
                "not";
                "no";
                "for";
                "in";
                "of";
                "to";
              ]
            in
            let said =
              List.filter
                (fun w -> not (List.mem w dull))
                (Phrase.words (Phrase.of_string text))
            in
            let score t =
              List.length
                (List.filter (fun w -> List.mem w said) (Phrase.words t))
            in
            let ranked =
              List.concat_map
                (fun ((form : D.fact form), yes, no) ->
                  if form.shown then [ yes; no ] else [])
                compiled
              |> List.map (fun t -> (score t, Phrase.to_string t))
              |> List.filter (fun (s, _) -> s > 0)
              |> List.stable_sort (fun (a, _) (b, _) -> compare b a)
            in
            let top = List.filteri (fun i _ -> i < 3) ranked |> List.map snd in
            Error
              (Printf.sprintf "The %s domain has no fact like %s.%s" D.name
                 (quoted (Phrase.normalise text))
                 (if top = [] then ""
                  else " Closest: " ^ String.concat "; " top ^ ".")
              ^ Printf.sprintf
                  " Run `vivace domain %s` to see every fact it has." D.name))

  (** Words that are not a fact, yet one word away from one: the form they are
      close to. The names of things are set aside before the words are compared.
  *)
  let near (things : thing list) text : string option =
    let ws = Phrase.words (Phrase.of_string text) in
    let names =
      List.map (fun t -> Phrase.words (Phrase.of_string t.name)) things
      |> List.filter (fun n -> n <> [])
      |> List.sort (fun a b -> compare (List.length b) (List.length a))
    in
    let rec starts n l =
      match (n, l) with
      | [], rest -> Some rest
      | x :: n, y :: l when x = y -> starts n l
      | _ -> None
    in
    let rec strip l =
      match l with
      | [] -> []
      | w :: rest -> (
          match List.find_map (fun n -> starts n l) names with
          | Some rest -> strip rest
          | None -> w :: strip rest)
    in
    let skeleton = Array.of_list (strip ws) in
    let lev a b =
      let n = Array.length a and m = Array.length b in
      let d = Array.make_matrix (n + 1) (m + 1) 0 in
      for i = 0 to n do
        d.(i).(0) <- i
      done;
      for j = 0 to m do
        d.(0).(j) <- j
      done;
      for i = 1 to n do
        for j = 1 to m do
          d.(i).(j) <-
            min
              (min (d.(i - 1).(j) + 1) (d.(i).(j - 1) + 1))
              (d.(i - 1).(j - 1) + if a.(i - 1) = b.(j - 1) then 0 else 1)
        done
      done;
      d.(n).(m)
    in
    let distance (b : string array) = lev skeleton b in
    let letters ws =
      let t = String.concat " " (Array.to_list ws) in
      Array.init (String.length t) (String.get t)
    in
    let begins (b : string array) =
      (* The whole of a fact's words, and then more. *)
      let m = Array.length b in
      Array.length skeleton > m && Array.sub skeleton 0 m = b
    in
    List.concat_map
      (fun ((form : D.fact form), yes, no) ->
        if form.shown then [ yes; no ] else [])
      compiled
    |> List.filter_map (fun t ->
        let fixed = Array.of_list (Phrase.words t) in
        if Array.length fixed < 2 || Array.length skeleton < 2 then None
        else if begins fixed then Some (1, 0, t)
        else
          let k = distance fixed in
          if k <= 1 then Some (k, lev (letters skeleton) (letters fixed), t)
          else None)
    |> List.sort compare
    |> function
    | (_, _, t) :: _ -> Some (Phrase.to_string t)
    | [] -> None

  let describe () =
    let b = Buffer.create 256 in
    Printf.bprintf b
      "%s: %s\n\nKinds of thing (declare them as `%s: Name, Name`)\n" D.name
      D.summary
      (match D.kinds with k :: _ -> k.plural | [] -> "things");
    List.iter
      (fun k -> Printf.bprintf b "  %s (plural: %s)\n" k.singular k.plural)
      D.kinds;
    Printf.bprintf b "\nFacts, and how each is denied\n";
    List.iter
      (fun ((form : D.fact form), yes, no) ->
        if form.shown then (
          Printf.bprintf b "  %s\n" (Phrase.to_string yes);
          if form.about <> "" then Printf.bprintf b "      %s\n" form.about;
          Printf.bprintf b "      not so: %s\n" (Phrase.to_string no)))
      compiled;
    Buffer.add_string b (D.extra ());
    Buffer.contents b
end
