(** The rudimentary logic every domain has: facts, their negations, and
    combinations of them. Negation reaches only a fact. *)

type 'f literal = 'f * bool
type 'f t = Lit of 'f literal | All of 'f t list | Any of 'f t list

let rec eval (lookup : 'f literal -> Tri.t) = function
  | Lit l -> lookup l
  | All cs -> Tri.all (List.map (eval lookup) cs)
  | Any cs -> Tri.any (List.map (eval lookup) cs)

(** The literals a condition asserts when it is taken to hold. A choice between
    several asserts none of them. *)
let rec asserted = function
  | Lit l -> [ l ]
  | All cs -> List.concat_map asserted cs
  | Any _ -> []

(** The literals that keep a condition from holding. *)
let rec blocking lookup c =
  if eval lookup c = Tri.True then []
  else
    match c with
    | Lit l -> [ l ]
    | All cs | Any cs -> List.concat_map (blocking lookup) cs
