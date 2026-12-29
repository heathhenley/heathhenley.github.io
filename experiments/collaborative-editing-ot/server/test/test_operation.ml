open Server
open Operation

let pp_error fmt = function
  | Out_of_bounds i -> Format.fprintf fmt "Out_of_bounds %d" i
  | Invalid_char c -> Format.fprintf fmt "Invalid_char %C" c

let error = Alcotest.testable pp_error ( = )
let apply_result = Alcotest.(result string error)

let test_delete_first () =
  Alcotest.check apply_result "Delete first character" (Ok "BC")
    (apply "ABC" (Delete { index = 0 }))

let test_delete_middle () =
  Alcotest.check apply_result "Delete middle character" (Ok "ABDE")
    (apply "ABCDE" (Delete { index = 2 }))

let test_delete_last () =
  Alcotest.check apply_result "Delete last character" (Ok "AB")
    (apply "ABC" (Delete { index = 2 }))

let test_insert_first () =
  Alcotest.check apply_result "Insert first character" (Ok "XABC")
    (apply "ABC" (Insert { index = 0; client_id = "test"; char = 'X' }))

let test_insert_middle () =
  Alcotest.check apply_result "Insert middle character" (Ok "ABXCD")
    (apply "ABCD" (Insert { index = 2; client_id = "test"; char = 'X' }))

let test_insert_last () =
  Alcotest.check apply_result "Insert last character" (Ok "ABCX")
    (apply "ABC" (Insert { index = 3; client_id = "test"; char = 'X' }))

let () =
  Alcotest.run "Operations"
    [
      ( "delete",
        [
          Alcotest.test_case "first" `Quick test_delete_first;
          Alcotest.test_case "middle" `Quick test_delete_middle;
          Alcotest.test_case "last" `Quick test_delete_last;
        ] );
      ( "insert",
        [
          Alcotest.test_case "first" `Quick test_insert_first;
          Alcotest.test_case "middle" `Quick test_insert_middle;
          Alcotest.test_case "last" `Quick test_insert_last;
        ] );
    ]
