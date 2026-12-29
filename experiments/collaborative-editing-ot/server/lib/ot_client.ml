type sync_state =
  | Synchronized
  | Awaiting_ack of { outstanding : Operation.t; buffer : Operation.t list }

type t = {
  client_id : string;
  content : string;
  rev : int;
  sync_state : sync_state;
}

type transition = {
  state : t;
  outgoing : Protocol.client_msg option;
  applied : Operation.t;
}

type error =
  | Invalid_op of Operation.error
  | Unexpected_ack
  | Unexpected_revision of { expected : int; received : int }

let create ~client_id ~rev ~content =
  { client_id; content; rev; sync_state = Synchronized }

let content client = client.content
let is_synchronized client = client.sync_state = Synchronized

let local_edit client op =
  let operation = Protocol.to_operation ~client_id:client.client_id op in
  match Operation.apply client.content operation with
  | Error e -> Error (Invalid_op e)
  | Ok content -> (
      match client.sync_state with
      | Synchronized ->
          let sync_state =
            Awaiting_ack { outstanding = operation; buffer = [] }
          in
          let updated = { client with content; sync_state } in
          Ok
            {
              state = updated;
              outgoing = Some (Protocol.Edit { rev = client.rev; op });
              applied = operation;
            }
      | Awaiting_ack { outstanding; buffer } ->
          let sync_state =
            Awaiting_ack { outstanding; buffer = buffer @ [ operation ] }
          in
          let updated = { client with content; sync_state } in
          Ok { state = updated; outgoing = None; applied = operation })

let transform_pair incoming pending =
  let incoming' = Operation.transform incoming pending in
  let pending' = Operation.transform pending incoming in
  (incoming', pending')

let transform_buffer incoming buffer =
  List.fold_left_map transform_pair incoming buffer

let rec next_pending = function
  | [] -> None
  | op :: rest -> (
      match Protocol.of_operation op with
      | None -> next_pending rest
      | Some client_op -> Some (op, client_op, rest))

let handle_ack client rev =
  match client.sync_state with
  | Synchronized -> Error Unexpected_ack
  | Awaiting_ack { buffer; _ } -> (
      match next_pending buffer with
      | None ->
          Ok
            {
              state = { client with rev; sync_state = Synchronized };
              outgoing = None;
              applied = Operation.Noop;
            }
      | Some (outstanding, op, buffer) ->
          let sync_state = Awaiting_ack { outstanding; buffer } in
          Ok
            {
              state = { client with rev; sync_state };
              outgoing = Some (Protocol.Edit { rev; op });
              applied = Operation.Noop;
            })

let accept client ~client_id ~rev op =
  if rev <> client.rev + 1 then
    Error (Unexpected_revision { expected = client.rev + 1; received = rev })
  else if client_id = client.client_id then handle_ack client rev
  else
    let incoming, sync_state =
      match client.sync_state with
      | Synchronized -> (op, Synchronized)
      | Awaiting_ack { outstanding; buffer } ->
          let incoming', outstanding' = transform_pair op outstanding in
          let incoming'', buffer' = transform_buffer incoming' buffer in
          ( incoming'',
            Awaiting_ack { outstanding = outstanding'; buffer = buffer' } )
    in
    match Operation.apply client.content incoming with
    | Error e -> Error (Invalid_op e)
    | Ok content ->
        Ok
          {
            state = { client with content; rev; sync_state };
            outgoing = None;
            applied = incoming;
          }


let rev client = client.rev