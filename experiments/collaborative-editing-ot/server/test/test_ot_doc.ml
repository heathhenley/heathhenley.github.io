open Server
open Operation
open Ot_doc

let accept_exn doc ~base_rev op =
  match accept doc ~base_rev op with
  | Ok (doc, transformed) -> (doc, transformed)
  | Error _ -> Alcotest.fail "Unexpected error accepting operation"

let test_transform_order () =
  let doc = doc_of_str "ABC" in

  let op1 = Insert { index = 0; char = 'x'; client_id = "a" } in
  let op2 = Insert { index = 2; char = 'y'; client_id = "a" } in

  let incoming = Delete { index = 1 } in

  let doc, _ = accept_exn doc ~base_rev:0 op1 in
  let doc, _ = accept_exn doc ~base_rev:1 op2 in
  let doc, transformed = accept_exn doc ~base_rev:0 incoming in

  let expected_content = "xAyC" in
  let expected_op = Delete { index = 3 } in

  Alcotest.(check string) "Document content" expected_content (str_of_doc doc);

  Alcotest.(check int) "Revision advanced" 3 (rev doc);

  Alcotest.(check bool)
    "Correctly transformed operation" true
    (transformed = expected_op)

let () =
  Alcotest.run "OT Document"
    [
      ( "accept",
        [
          Alcotest.test_case "Transformation order" `Quick test_transform_order;
        ] );
    ]
