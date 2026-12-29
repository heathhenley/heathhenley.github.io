type t =
  | Insert of { index : int; char : char; client_id : string }
  | Delete of { index : int }
  | Noop
[@@deriving yojson]

type error = Out_of_bounds of int | Invalid_char of char [@@deriving yojson]

let string_of_error = function
  | Out_of_bounds index ->
      Printf.sprintf "Index %d out of bounds" index
  | Invalid_char c ->
      Printf.sprintf "Invalid character: %C" c

let valid_char c =
  let code = Char.code c in
  (code >= 32 && code <= 126) || c = '\n' || c = '\t'

let apply text op =
  let n = String.length text in
  match op with
  | Noop -> Ok text
  | Delete { index } ->
      if index < 0 || index >= n then Error (Out_of_bounds index)
      else
        let left = String.sub text 0 index in
        let right = String.sub text (index + 1) (n - index - 1) in
        Ok (left ^ right)
  | Insert { index; char; _ } ->
      if not (valid_char char) then Error (Invalid_char char)
      else if index < 0 || index > n then Error (Out_of_bounds index)
      else
        let left = String.sub text 0 index in
        let right = String.sub text index (n - index) in
        Ok (left ^ String.make 1 char ^ right)

let transform incoming applied =
  match (incoming, applied) with
  | Noop, _ | _, Noop -> incoming
  | Delete { index = i }, Delete { index = j } ->
      if i = j then Noop
      else if j < i then Delete { index = i - 1 }
      else incoming
  | Delete { index = i }, Insert { index = j; _ } ->
      if j <= i then
        (* we inserted a char at j before or at where we wnat to delete*)
        Delete { index = i + 1 }
      else incoming
  | Insert ({ index = i; _ } as ins), Delete { index = j } ->
      if j < i then Insert { ins with index = i - 1 } else incoming
  | Insert ({ index = i; _ } as ins), Insert { index = j; client_id; _ } ->
      if j < i then Insert { ins with index = i + 1 }
      else if j = i && client_id < ins.client_id then
        Insert { ins with index = i + 1 }
      else incoming
