open Vivace

let tri =
  Alcotest.testable
    (Fmt.of_to_string (function
      | Tri.True -> "true"
      | False -> "false"
      | Unknown -> "unknown"))
    ( = )

let logic () =
  let lookup = function
    | "a", true -> Tri.True
    | "a", false -> Tri.False
    | _ -> Tri.Unknown
  in
  let lit f = Condition.Lit (f, true) in
  Alcotest.check tri "all with an unknown" Tri.Unknown
    (Condition.eval lookup (All [ lit "a"; lit "b" ]));
  Alcotest.check tri "any with a true" Tri.True
    (Condition.eval lookup (Any [ lit "a"; lit "b" ]));
  Alcotest.check tri "denied" Tri.False
    (Condition.eval lookup (Lit ("a", false)));
  Alcotest.(check (list (pair string bool)))
    "what blocks"
    [ ("b", true) ]
    (Condition.blocking lookup (All [ lit "a"; lit "b" ]))

let phrases () =
  let t = Phrase.of_string "{traveller} has a visa for {place}" in
  let names = function
    | "traveller" -> [ "Ana"; "Ana Maria" ]
    | "place" -> [ "Tokyo" ]
    | _ -> []
  in
  Alcotest.(check (option (list string)))
    "longest name wins, case ignored"
    (Some [ "Ana Maria"; "Tokyo" ])
    (Phrase.match_strict t ~names "ana maria  has a visa for tokyo");
  Alcotest.(check (option (list string)))
    "no match" None
    (Phrase.match_strict t ~names "Ana has a visa");
  Alcotest.(check string)
    "render" "Ben has a visa for Oslo"
    (Phrase.render t [ "Ben"; "Oslo" ])

(** Every form of every domain reads back what it writes. *)
let round_trip (module D : Domain.S) () =
  let module T = Domain.Tools (D) in
  let things =
    List.map
      (fun (k : Domain.kind) ->
        Domain.{ kind = k.singular; name = "Some " ^ k.singular })
      D.kinds
  in
  let plain phrase =
    List.for_all
      (fun k -> List.exists (fun (x : Domain.kind) -> x.singular = k) D.kinds)
      (Phrase.slots (Phrase.of_string phrase))
  in
  List.iter
    (fun (form : D.fact Domain.form) ->
      if form.shown && plain form.yes then
        List.iter
          (fun phrase ->
            let slots = Phrase.slots (Phrase.of_string phrase) in
            let text =
              Phrase.render (Phrase.of_string phrase)
                (List.map (fun k -> "Some " ^ k) slots)
            in
            match T.parse things text with
            | Ok l -> Alcotest.(check string) phrase text (T.show l)
            | Error m -> Alcotest.fail m)
          [ form.yes; form.no ])
    D.forms

(* The plain form read, written and read again is the same tree (F59):
   every tree of a few shapes, three deep. *)
let plain_round_trip () =
  let open Expr in
  let atoms =
    [
      Cmp ("=", Word "status", Word "done");
      Cmp ("<", Dot (Word "bicycle", "price"), Word "10");
      Is_missing (Word "finished");
      Cmp
        ( ">",
          Count (Rows ("loans", Some (Cmp ("=", Word "copy", Slot "copy")))),
          Word "0" );
      Exists (Rows ("holds", None));
    ]
  in
  let rec grow n =
    if n = 0 then atoms
    else
      let below = grow (n - 1) in
      let pairs f =
        List.concat_map (fun a -> List.map (fun b -> f a b) atoms) below
        @ List.concat_map (fun a -> List.map (fun b -> f a b) below) atoms
      in
      atoms
      @ pairs (fun a b -> And (a, b))
      @ pairs (fun a b -> Or (a, b))
      @ List.map (fun a -> Not a) below
      @ List.map (fun a -> Exists (Rows ("loans", Some a))) below
  in
  let trees = List.sort_uniq compare (grow 2) in
  List.iter
    (fun t ->
      let text = written t in
      match parse text with
      | Ok t' when t' = t -> ()
      | Ok t' -> Alcotest.failf "%s was read back as %s" text (written t')
      | Error m -> Alcotest.failf "%s could not be read back: %s" text m)
    trees

let shipped name : (module Domain.S) =
  match Model.read (List.assoc name Shipped.all) with
  | Ok { model; problems = []; _ } -> Model.domain model
  | _ -> failwith ("the shipped domain " ^ name ^ " is not sound")

let () =
  Alcotest.run "vivace"
    [
      ("logic", [ Alcotest.test_case "three values" `Quick logic ]);
      ("phrases", [ Alcotest.test_case "matching" `Quick phrases ]);
      ( "plain form",
        [ Alcotest.test_case "reads what it writes" `Quick plain_round_trip ] );
      ( "domains",
        [
          Alcotest.test_case "trip reads what it writes" `Quick
            (round_trip (shipped "trip"));
          Alcotest.test_case "website reads what it writes" `Quick
            (round_trip (shipped "website"));
        ] );
    ]
