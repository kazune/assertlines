# Changelog

## 0.3.0 - 2026-12-16

### Changed

- Require either `-f` to stop as soon as failure is determined or `-k` to read and output every line before reporting the comparison result.
- Make `-f lt 0` report failure without reading input.

### Migration

- Replace `assertlines OP N` with `assertlines -f OP N` for early termination.
- Use `assertlines -k OP N` if the downstream command needs every input line even when the comparison fails.

## 0.2.1 - 2026-12-15

### Fixed

- Fixed a timeout in the infinite-stream test when using `mawk` by feeding input continuously.

## 0.2.0 - 2026-12-15

### Added

- Added a standard error diagnostic showing the expected condition and the number of lines read when a comparison fails.

## 0.1.1 - 2026-12-15

### Added

- Added the MIT license.
- Added a regression test for early exit on an infinite stream.

### Documented

- Documented the command's exit statuses in the README.
- Documented how trailing newlines affect input line counts and output.
- Documented the dependencies for running tests and checks.
- Documented the runtime dependencies.

## 0.1.0 - 2026-12-15

### Added

- Added `assertlines` to compare the number of lines on standard input with a threshold using `eq`, `ne`, `lt`, `le`, `gt`, or `ge`.
- Added standalone `--help` and `--version` options.
- Added Bats tests and a `make check` target for shell syntax, ShellCheck, formatting, and tests.
- Added GitHub Actions CI to run `make check` on `ubuntu-latest`.
- Added an English README with examples of successful and unsuccessful comparisons.

### Changed

- Changed the usage text to use `OP` for the comparison operator and list the supported operators separately.

### Documented

- Documented that comparisons involving very large thresholds or line counts depend on the `awk` implementation.
- Documented that diagnostics and exit status for unreadable standard input depend on the `awk` implementation.
