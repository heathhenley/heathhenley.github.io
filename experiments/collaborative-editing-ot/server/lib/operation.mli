type t =
  | Insert of { index : int; char : char; client_id : string }
  | Delete of { index : int }
  | Noop
  [@@deriving yojson]

type error = Out_of_bounds of int | Invalid_char of char
  [@@deriving yojson]

val string_of_error : error -> string
val apply : string -> t -> (string, error) result
val transform : t -> t -> t
