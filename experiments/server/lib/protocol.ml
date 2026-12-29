type client_op =
  | Insert of { index : int; char : char }
  | Delete of { index : int }
[@@deriving yojson]

type client_msg = Edit of { rev: int; op: client_op }
[@@deriving yojson]

type server_msg =
  | Welcome of { client_id : string; rev : int; content : string }
  | Accepted of { client_id : string; rev : int; op : Operation.t }
  | Error_message of string
[@@deriving yojson]

let encode_server_msg msg = msg |> server_msg_to_yojson |> Yojson.Safe.to_string

let decode_server_msg str =
  try str |> Yojson.Safe.from_string |> server_msg_of_yojson
  with Yojson.Json_error msg -> Error msg

let to_operation ~client_id = function
  | Insert { index; char } -> Operation.Insert { index; char; client_id }
  | Delete { index } -> Operation.Delete { index }

let encode_client_msg msg = msg |> client_msg_to_yojson |> Yojson.Safe.to_string

let decode_client_msg str =
  try
    str
    |> Yojson.Safe.from_string
    |> client_msg_of_yojson
  with Yojson.Json_error msg -> Error msg

let of_operation = function
  | Operation.Insert { index; char; _ } -> Some (Insert { index; char })
  | Operation.Delete { index } -> Some (Delete { index })
  | Operation.Noop -> None