type t

type error =
  | Invalid_op of Operation.error
  | Unexpected_ack
  | Unexpected_revision of { expected : int; received : int }

type transition = {
  state : t;
  outgoing : Protocol.client_msg option;
  applied : Operation.t;
}

val create :
  client_id:string ->
  rev:int ->
  content:string ->
  t

val content : t -> string

val rev : t -> int

val is_synchronized : t -> bool

val local_edit :
  t ->
  Protocol.client_op ->
  (transition, error) result

val accept :
  t ->
  client_id:string ->
  rev:int ->
  Operation.t ->
  (transition, error) result