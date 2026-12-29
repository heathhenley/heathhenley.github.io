type client_op =
  | Insert of { index : int; char : char }
  | Delete of { index : int }
[@@deriving yojson]

type client_msg=
  | Edit of {
      base_revision : int;
      operation : client_op;
    }
[@@deriving yojson]

type server_msg =
  | Welcome of {
    client_id: string;
    rev: int;
    content: string;
}
| Accepted of {
  client_id: string;
  rev: int;
  op: Operation.t;
}
| Error_message of string
[@@deriving yojson]



val encode_client_msg : client_msg -> string

val decode_server_msg : string -> (server_msg, string) result
val encode_server_msg : server_msg -> string
