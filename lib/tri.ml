(** Three-valued truth: a condition holds, fails, or is not yet known. *)

type t = True | False | Unknown

let not_ = function True -> False | False -> True | Unknown -> Unknown

let all ts =
  if List.mem False ts then False
  else if List.mem Unknown ts then Unknown
  else True

let any ts =
  if List.mem True ts then True
  else if List.mem Unknown ts then Unknown
  else False
