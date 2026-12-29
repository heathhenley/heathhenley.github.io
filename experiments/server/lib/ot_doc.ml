type t = { content : string; rev : int; hist : Operation.t list }
type error = Invalid_rev of int | Invalid_op of Operation.error

let string_of_error = function
  | Invalid_rev rev ->
      Printf.sprintf "Invalid revision: %d" rev
  | Invalid_op err ->
      Operation.string_of_error err

let doc_of_str s = { content = s; rev = 0; hist = [] }
let str_of_doc doc = doc.content
let rev doc = doc.rev

let accept doc ~base_rev incoming =
  if base_rev < 0 || base_rev > doc.rev then Error (Invalid_rev base_rev)
  else
    let count = doc.rev - base_rev in
    let ops_since = List.take count doc.hist |> List.rev in
    let transformed = List.fold_left Operation.transform incoming ops_since in
    match Operation.apply doc.content transformed with
    | Error e -> Error (Invalid_op e)
    | Ok content ->
        let updated_doc =
          { content; rev = doc.rev + 1; hist = transformed :: doc.hist }
        in
        Ok (updated_doc, transformed)
