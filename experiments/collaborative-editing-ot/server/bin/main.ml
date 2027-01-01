open Server

type client = { client_id : int; ws : Dream.websocket; send : string -> unit }

(* todo
- mutable state all together
- what need(s) mutex? (i think nothing yet with one
  thread even with async - check)
*)
let doc = ref (Ot_doc.doc_of_str "Hello world!")
let next_id = ref 0
let clients : client list ref = ref []

let add ws =
  (* Dream drops a pending message if another send starts on the same socket,
     so each client has a queue that send_loop drains one message at a time. *)
  let outgoing, push = Lwt_stream.create () in
  let send msg = push (Some msg) in
  let client = { ws; client_id = !next_id; send } in
  clients := client :: !clients;
  incr next_id;
  (client, outgoing)

let remove ws = clients := List.filter (fun x -> x.ws != ws) !clients

let send_welcome client =
  let welcome =
    Protocol.Welcome
      {
        client_id = string_of_int client.client_id;
        content = Ot_doc.str_of_doc !doc;
        rev = Ot_doc.rev !doc;
      }
  in
  client.send (Protocol.encode_server_msg welcome)

let broadcast msg = List.iter (fun client -> client.send msg) !clients

let send_error client msg =
  let error = Protocol.Error_message msg in
  client.send (Protocol.encode_server_msg error)

let handle_msg client msg =
  match Protocol.decode_client_msg msg with
  | Error e -> send_error client e
  | Ok (Protocol.Edit { rev; op }) -> (
      let client_id = string_of_int client.client_id in
      let op = Protocol.to_operation ~client_id op in
      match Ot_doc.accept !doc ~base_rev:rev op with
      | Error e -> send_error client (Ot_doc.string_of_error e)
      | Ok (updated, transformed_op) ->
          doc := updated;
          let resp =
            Protocol.Accepted
              { client_id; op = transformed_op; rev = Ot_doc.rev !doc }
          in
          broadcast (Protocol.encode_server_msg resp))

(* Each connection may send [burst] messages at once, then [rate] a second.
   Extra messages wait their turn instead of being dropped, so no edit is lost. *)
let rate = 50.
let burst = 500.

(* [paid_until] moves 1/rate ahead per message, and may lead by burst/rate. *)
let rec recv_loop ?(paid_until = 0.) client =
  Lwt.bind (Dream.receive client.ws) (function
    | None -> Lwt.return_unit
    | Some msg ->
        let now = Unix.gettimeofday () in
        let paid_until = Float.max now paid_until +. (1. /. rate) in
        let delay = Float.max 0. (paid_until -. now -. (burst /. rate)) in
        Lwt.bind (Lwt_unix.sleep delay) (fun () ->
            handle_msg client msg;
            recv_loop ~paid_until client))

let send_loop client outgoing =
  Lwt_stream.iter_s (Dream.send client.ws) outgoing

let handle_ws ws =
  Lwt.finalize
    (fun () ->
      let client, outgoing = add ws in
      (* no Lwt bind since add, so the snapshot precedes any later broadcast *)
      send_welcome client;
      Lwt.pick [ recv_loop client; send_loop client outgoing ])
    (fun () ->
      remove ws;
      Lwt.return_unit)

let () =
  Dream.run ~port:8080 ~interface:"0.0.0.0"
  @@ Dream.logger
  @@ Dream.router
       [
         Dream.get "/" (Dream.from_filesystem "public" "index.html");
         Dream.get "/collab.js"
           (Dream.from_filesystem "_build/default/browser" "bindings.bc.js");
         (* close false is a workaround for (i think) Dream #467
            https://github.com/camlworks/dream/issues/467 *)
         Dream.get "/ws" (fun _ -> Dream.websocket ~close:false handle_ws);
       ]
