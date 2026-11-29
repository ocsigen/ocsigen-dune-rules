# Changelog

## Unreleased

- Fix the server PPX arguments given after `--`: the PPXs given with
  `--preprocess` were passed to the driver as arguments when
  `--server-preprocess` had arguments. A PPX argument named like a default
  PPX is no longer reported as a duplicate.

## 1.0.0 (2026-11-03)

Initial release.
