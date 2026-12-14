(** Reading a text as an outline: each line with the lines indented beneath it.
    Blank lines and comments (from [#]) are dropped. *)

type node = { line : int; text : string; children : node list }

exception Error of int * string

let strip_comment s =
  let n = String.length s in
  let rec find i =
    if i >= n then s
    else if s.[i] = '#' && (i = 0 || s.[i - 1] = ' ') then String.sub s 0 i
    else find (i + 1)
  in
  find 0

let indent_of line_no s =
  let n = String.length s in
  let rec go i =
    if i >= n then i
    else
      match s.[i] with
      | ' ' -> go (i + 1)
      | '\t' -> raise (Error (line_no, "Indent with spaces, not tabs."))
      | _ -> i
  in
  go 0

let parse text : node list =
  let lines =
    String.split_on_char '\n' text
    |> List.mapi (fun i raw ->
        let raw =
          if raw <> "" && raw.[String.length raw - 1] = '\r' then
            String.sub raw 0 (String.length raw - 1)
          else raw
        in
        let s = strip_comment raw in
        if String.trim s = "" then None
        else Some (i + 1, indent_of (i + 1) s, String.trim s))
    |> List.filter_map Fun.id
  in
  (* [block indent lines] reads the nodes at exactly [indent]. *)
  let rec block indent lines =
    match lines with
    | (n, i, text) :: rest when i = indent ->
        let children, rest =
          match rest with
          | (_, j, _) :: _ when j > indent -> block j rest
          | _ -> ([], rest)
        in
        let siblings, rest = block indent rest in
        ({ line = n; text; children } :: siblings, rest)
    | (n, i, _) :: _ when i > indent ->
        raise
          (Error
             ( n,
               "This line is indented differently from the lines it sits with."
             ))
    | _ -> ([], lines)
  in
  match lines with
  | [] -> []
  | (_, i, _) :: _ -> (
      match block i lines with
      | nodes, [] -> nodes
      | _, (n, _, _) :: _ ->
          raise
            (Error
               (n, "This line is indented less than the first line of the file."))
      )
