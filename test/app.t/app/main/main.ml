(* Links the server library [my_app] with Ocsigen Server. *)

let () =
  Ocsipersist_settings.set_db_file "dist/var/data/my_app/ocsidb";
  Ocsigen.Server.start
    ~ports:[ (`All, 8080) ]
    ~logdir:"dist/var/log/my_app" ~command_pipe:"dist/var/run/my_app-cmd"
    ~default_charset:(Some "utf-8")
    [
      Ocsigen.Server.host ~regexp:".*"
        [ Staticmod.run ~dir:"dist/var/www/my_app" (); Eliom.App.run () ];
    ]
