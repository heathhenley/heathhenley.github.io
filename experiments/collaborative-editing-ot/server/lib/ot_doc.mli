type t

type error =
  | Invalid_rev of int
  | Invalid_op of Operation.error

val string_of_error : error -> string

val doc_of_str : string -> t

val str_of_doc : t  -> string

val rev : t -> int

val accept : t -> base_rev:int -> Operation.t -> ( t * Operation.t, error) result
