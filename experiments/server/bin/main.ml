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

let remove ws = clients := List.filter (fun x -> x.ws != ws) !clients

let broadcast msg =
  Lwt_list.iter_p (fun client -> Dream.send client.ws msg) !clients

let rec recv_loop ws =
  Lwt.bind (Dream.receive ws) (fun msg ->
      match msg with
      | None -> Lwt.return_unit
      | Some msg -> Lwt.bind (broadcast msg) (fun () -> recv_loop ws))

let handle_ws ws =
  Lwt.finalize
    (fun () ->
      let client = add ws in
      Lwt.bind (send_welcome client) (fun () -> recv_loop ws))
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
