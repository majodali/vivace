let version () = Alcotest.(check string) "version" "0.0.0" Vivace.version

let () =
  Alcotest.run "vivace"
    [ ("set-up", [ Alcotest.test_case "version" `Quick version ]) ]
