open Js_of_ocaml
open Server

let fail msg =
  Js.Js_error.(raise_ (of_error (new%js Js.error_constr (Js.string msg))))

let string_of_error = function
  | Ot_client.Invalid_op e -> Operation.string_of_error e
  | Unexpected_ack -> "Unexpected acknowledgement"
  | Unexpected_revision { expected; received } ->
      Printf.sprintf "Expected revision %d, received %d" expected received

let char_of_js s =
  let s = Js.to_string s in
  if String.length s = 1 then s.[0] else fail "Expected one ASCII character"

(* Transitions return the JSON to send, or null. Failures throw a JS Error and
   leave the client unchanged. *)
let wrap initial =
  let client = ref initial in
  let last_applied = ref Operation.Noop in
  let step = function
    | Error e -> fail (string_of_error e)
    | Ok { Ot_client.state; outgoing; applied } ->
        client := state;
        last_applied := applied;
        outgoing
        |> Option.map (fun msg -> Js.string (Protocol.encode_client_msg msg))
        |> Js.Opt.option
  in
  object%js
    method content = Js.string (Ot_client.content !client)
    method revision = Ot_client.rev !client
    method synchronized = Js.bool (Ot_client.is_synchronized !client)

    method insert index char =
      let char = char_of_js char in
      step (Ot_client.local_edit !client (Protocol.Insert { index; char }))

    method delete index =
      step (Ot_client.local_edit !client (Protocol.Delete { index }))

    method receive raw =
      match Protocol.decode_server_msg (Js.to_string raw) with
      | Ok (Accepted { client_id; rev; op }) ->
          step (Ot_client.accept !client ~client_id ~rev op)
      | Ok (Error_message msg) -> fail msg
      | Ok (Welcome _) -> fail "Unexpected welcome"
      | Error msg -> fail ("Invalid server message: " ^ msg)

    (* Where a cursor at [index] belongs after the last transition. An insert
       exactly at [index] moves it only when [push] is true. *)
    method shiftIndex index push =
      match !last_applied with
      | Operation.Insert { index = i; _ }
        when i < index || (i = index && Js.to_bool push) ->
          index + 1
      | Delete { index = i } when i < index -> index - 1
      | _ -> index
  end

let create client_id rev content =
  wrap
    (Ot_client.create ~client_id:(Js.to_string client_id) ~rev
       ~content:(Js.to_string content))

let from_welcome raw =
  match Protocol.decode_server_msg (Js.to_string raw) with
  | Ok (Welcome { client_id; rev; content }) ->
      wrap (Ot_client.create ~client_id ~rev ~content)
  | Ok (Error_message msg) -> fail msg
  | Ok (Accepted _) -> fail "Expected a welcome message"
  | Error msg -> fail ("Invalid server message: " ^ msg)

let () =
  Js.export "Collab"
    (object%js
       method create client_id rev content = create client_id rev content
       method fromWelcome raw = from_welcome raw
    end)
