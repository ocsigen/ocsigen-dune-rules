Arguments passed to PPXes are handled specifically.

  $ ocsigen-dune-rules gen-application --preprocess ocsigen-i18n,--,--default-module,I18n my_app > dune

  $ grep -A 9 '[(]preprocess' dune
   (preprocess
    (pps
     eliom.ppx.server
     ocsigen-ppx-rpc
     js_of_ocaml-ppx_deriving_json
     --rpc-raw
     ocsigen-i18n
     --
     --default-module
     I18n))

  $ grep -A 10 Ppxlib.Driver.standalone dune
    (write-file main.ml "let () = Ppxlib.Driver.standalone ()"))
   (executable
    (name main)
    (libraries
     ppxlib
     eliom.ppx.client
     ocsigen-ppx-rpc
     js_of_ocaml-ppx
     js_of_ocaml-ppx_deriving_json
     ocsigen-i18n)))
  

  $ grep -A 5 gen-client-modules dune
      gen-client-modules
      .
      --
      --rpc-raw
      --default-module
      I18n))))

  $ ocsigen-dune-rules gen-library --wrapped false --client-preprocess ocsigen-i18n,--,--default-module,I18n my_lib | grep -A 5 gen-client-modules
      gen-client-modules
      .
      --
      --rpc-raw
      --default-module
      I18n))))

  $ ocsigen-dune-rules gen-library --wrapped false --server-preprocess ocsigen-i18n,--,--default-module,I18n my_lib | grep gen-client-modules
     (run ocsigen-dune-rules gen-client-modules . -- --rpc-raw))))

Arguments given to one side come after the PPXs of both sides.

  $ ocsigen-dune-rules gen-library --wrapped false --server-preprocess foo,--,--bar --preprocess lwt_ppx my_lib | grep -A 10 '[(]preprocess'
   (preprocess
    (pps
     eliom.ppx.server
     ocsigen-ppx-rpc
     js_of_ocaml-ppx_deriving_json
     --rpc-raw
     foo
     lwt_ppx
     --
     --bar))
   (libraries eliom.server))

  $ ocsigen-dune-rules gen-library --wrapped false --client-preprocess foo,--,--bar --preprocess lwt_ppx my_lib | grep -A 10 Ppxlib.Driver.standalone
    (write-file main.ml "let () = Ppxlib.Driver.standalone ()"))
   (executable
    (name main)
    (libraries
     ppxlib
     eliom.ppx.client
     ocsigen-ppx-rpc
     js_of_ocaml-ppx
     js_of_ocaml-ppx_deriving_json
     foo
     lwt_ppx)))

  $ ocsigen-dune-rules gen-library --wrapped false --client-preprocess foo,--,--bar --preprocess lwt_ppx my_lib | grep gen-client-modules
     (run ocsigen-dune-rules gen-client-modules . -- --rpc-raw --bar))))
