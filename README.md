# ocsigen-dune-rules

[![OCaml-CI Build Status](https://img.shields.io/endpoint?url=https://ocaml.ci.dev/badge/ocsigen/ocsigen-dune-rules/main&logo=ocaml)](https://ocaml.ci.dev/github/ocsigen/ocsigen-dune-rules)

Generate Dune rules for building a client/server application or library.

The easiest way to start is to create a project with Eliom's
distillery, whose `app` template uses ocsigen-dune-rules:

```sh
eliom-distillery -name myapp -template app
```

See the [Eliom manual](https://ocsigen.org/eliom/latest/workflow/distillery.html)
for how to build and run it, and
[eliom_template](https://github.com/ocsigen/eliom_template), the source
of this template, for an example of an application and a library.
[Ocsigen Toolkit](https://github.com/ocsigen/ocsigen-toolkit) is a real
world example of a library.

## Usage

Use this command to generate the dune rules for an Ocsigen application:

```sh
ocsigen-dune-rules gen-application my_app \
  --libraries lwt,logs \
  --server-libraries ocsipersist-sqlite \
  --eliom-libraries ocsigen-toolkit > app/dune
```

See [`test/app.t`](https://github.com/ocsigen/ocsigen-dune-rules/tree/main/test/app.t)
for a full example of a library and an application. To run it from a
clone of this repository:

```sh
opam install . --deps-only --with-test
cp -r test/app.t test_app && rm test_app/run.t
dune build --no-buffer @run_app
```

Then open <http://localhost:8080/>. `app/main/` is the executable that
links the server library with Ocsigen Server.

To update the generated rules later, modify the `ocsigen-dune-rules`
command at the top of the generated `dune` file and run
`dune runtest --auto-promote`. What is written above the line
`; [ocsigen-dune-rules] Do not remove this line.` is kept.

You must also tell Dune that `*.eliom` files contain source code by
adding this to your `dune-project` file, which must use
`(lang dune 3.14)` or later (`3.17` with `--wasm`):

`dune-project`:
```dune
(dialect
 (name "eliom-server")
 (implementation
  (extension "eliom"))
 (interface
  (extension "eliomi")))
```

Run `ocsigen-dune-rules gen-application --help` or
`ocsigen-dune-rules gen-library --help` for the full list of options.

### Applications

`ocsigen-dune-rules gen-application NAME` generates the rules for the
`.eliom` files of the directory. The main module `MODULE.eliom` must
exist, where `MODULE` is the value of `--name` (`NAME` by default). The
rules build:

- a library with public name `NAME` for the server side, built with
  `-linkall`;
- a JavaScript program `client/MODULE.bc.js` for the client side;
- a test, run by `dune runtest`, which checks that the client and the
  server contain the same modules.

With `--wasm`, the client side is also compiled to WebAssembly
(`client/MODULE.bc.wasm.js`).

The server side needs an Ocsipersist backend among the server
libraries, for example `--server-libraries ocsipersist-sqlite`.
Otherwise `dune build` fails with `No implementation found for virtual
library "ocsipersist"`.

The server library is not a program: link it into your own executable,
which runs Ocsigen Server as a library, or load it with the
`ocsigenserver` command and a configuration file. Copy the client
program to the directory of static files served by Ocsigen Server, as
`APP.js`, where `APP` is the `application_name` given to
`Eliom.Registration.App`. The Eliom distillery template does all this;
see also the
[Eliom manual](https://ocsigen.org/eliom/latest/clientserver/applications.html).

### Libraries

`ocsigen-dune-rules gen-library NAME` generates the rules for an Eliom
library: two libraries with public names `NAME.server` and
`NAME.client` (`--public-name` changes them).

### Dependencies and PPXs

Both commands take comma-separated lists of libraries (`--libraries`,
`--server-libraries`, `--client-libraries`, and `--eliom-libraries` for
libraries generated with `gen-library`) and of PPXs (`--preprocess`,
`--server-preprocess`, `--client-preprocess`).

Some libraries and PPXs are always included, and listing them again is
an error:

- server libraries: `eliom.server`;
- client libraries: `eliom.client`, `js_of_ocaml`, `js_of_ocaml-lwt`;
- server PPXs: `eliom.ppx.server`, `ocsigen-ppx-rpc`,
  `js_of_ocaml-ppx_deriving_json`;
- client PPXs: `eliom.ppx.client`, `ocsigen-ppx-rpc`,
  `js_of_ocaml-ppx`, `js_of_ocaml-ppx_deriving_json`.

To pass arguments to a PPX, put them after a `--` in the list. For
example, to use [ocsigen-i18n](https://github.com/ocsigen/ocsigen-i18n):

```sh
ocsigen-dune-rules gen-application my_app \
  --preprocess ocsigen-i18n,--,--default-module,I18n
```

`ocsigen-ppx-rpc` gets the `--rpc-raw` argument by default, for Eliom
applications without Ocsigen Start. Pass `--no-rpc-raw` for an Ocsigen
Start application.
