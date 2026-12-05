# ocsigen-dune-rules

[![OCaml-CI Build Status](https://img.shields.io/endpoint?url=https://ocaml.ci.dev/badge/ocsigen/ocsigen-dune-rules/main&logo=ocaml)](https://ocaml.ci.dev/github/ocsigen/ocsigen-dune-rules)

Generate Dune rules for building a client/server application or library.

The easiest way to start is to create a project with Eliom's
distillery, whose `app` template uses ocsigen-dune-rules:

```sh
eliom-distillery -name myapp -template app
```

See the [Eliom manual](https://ocsigen.org/eliom/latest/workflow/distillery.html)
for how to build and run it, and the
[template itself](https://github.com/ocsigen/eliom/tree/13.0.0/pkg/distillery/templates/app)
for a real-world example of an application and a library (files
`app!dune` and `lib!dune`, which become `app/dune` and `lib/dune` in
the generated project). The
[Ocsigen Toolkit library](https://github.com/ocsigen/ocsigen-toolkit/blob/5.0.0/src/widgets/Ot/dune)
is another example.

## Usage

Use this command to generate the dune rules for an Ocsigen application:

```sh
ocsigen-dune-rules gen-application my_app \
  --libraries lwt,logs \
  --server-libraries ocsipersist-sqlite \
  --eliom-libraries ocsigen-toolkit > app/dune
```

The generated `dune` file starts with a rule that runs this command
again. To update the generated rules later, modify the
`ocsigen-dune-rules` command in the generated `dune` file and run
`dune runtest --auto-promote`. Rules written above the line
`; [ocsigen-dune-rules] Do not remove this line.` are kept.

You must also tell Dune that `*.eliom` files contain source code by
adding this to your `dune-project` file, which must use
`(lang dune 3.14)` or later (the rules use `dynamic_include`), or
`(lang dune 3.17)` or later with `--wasm`:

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
program to the directory of static files served by Ocsigen Server. The
`app` template does all this; see also the
[Eliom manual](https://ocsigen.org/eliom/latest/clientserver/applications.html).

### Libraries

`ocsigen-dune-rules gen-library NAME` generates the rules for an Eliom
library: two libraries with public names `NAME.server` and
`NAME.client`. Options:

- `--public-name PUBLIC_NAME`: use `PUBLIC_NAME.server` and
  `PUBLIC_NAME.client` as public names (`NAME` stays the `(name)` of
  the libraries);
- `--wrapped BOOL`: the `(wrapped)` field of the libraries (`true` by
  default).

### Libraries and PPXs

These options take comma-separated lists and are common to both
commands:

- `--libraries`: libraries used on both sides;
- `--server-libraries`, `--client-libraries`: libraries used on one
  side only;
- `--eliom-libraries`: Eliom libraries, which come as `LIB.server` and
  `LIB.client` (for example a library generated with `gen-library`);
- `--preprocess`: PPXs used on both sides;
- `--server-preprocess`, `--client-preprocess`: PPXs used on one side
  only.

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

## Tests

The [`test/app.t`](https://github.com/ocsigen/ocsigen-dune-rules/tree/main/test/app.t)
directory tests the generated rules on a small application and library.
It checks that they build, but does not run a server.
