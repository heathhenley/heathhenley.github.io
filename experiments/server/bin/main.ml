open Server

type client = { client_id : int; ws : Dream.websocket }

let doc = ref (Ot_doc.doc_of_str "Hello world!")
let next_id = ref 0
let clients : client list ref = ref []

let add ws =
  let client = { ws; client_id = !next_id } in
  clients := client :: !clients;
  incr next_id;
  client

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
  Dream.send client.ws (Protocol.encode_server_msg welcome)

let broadcast msg =
  Lwt_list.iter_p (fun client -> Dream.send client.ws msg) !clients

let send_error client msg =
  let error = Protocol.Error_message msg in
  Dream.send client.ws (Protocol.encode_server_msg error)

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

let rec recv_loop client =
  Lwt.bind (Dream.receive client.ws) (function
    | None -> Lwt.return_unit
    | Some msg -> Lwt.bind (handle_msg client msg) (fun () -> recv_loop client))

let handle_ws ws =
  Lwt.finalize
    (fun () ->
      let client = add ws in
      Lwt.bind (send_welcome client) (fun () -> recv_loop client))
    (fun () ->
      remove ws;
      Lwt.return_unit)

let () =
  Dream.run ~port:8080 ~interface:"0.0.0.0"
  @@ Dream.logger
  @@ Dream.router
       [
         Dream.get "/" (fun _ -> Dream.html "OT server is running");
         (* close false is a workaround for (i think) Dream #467
            https://github.com/camlworks/dream/issues/467 *)
         Dream.get "/ws" (fun _ -> Dream.websocket ~close:false handle_ws);
       ]
