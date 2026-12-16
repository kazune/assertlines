# assertlines

`assertlines` compares the number of lines on standard input with a given threshold.

It requires a POSIX-compatible shell at `/bin/sh` and `awk` on your `PATH`.
Comparison diagnostics use `/dev/stderr`.

```sh
assertlines (-f | -k) OP N
assertlines --help
assertlines --version
```

`OP` must be one of `eq`, `ne`, `lt`, `le`, `gt`, or `ge`.
`N` is a non-negative decimal integer.
For very large thresholds or line counts, the result depends on the numeric representation and comparison rules of the `awk` implementation.

With `-f`, `eq` and `le` stop when the count exceeds the threshold, and `lt` stops when the count reaches the threshold.
The line that determines failure is omitted from standard output.
With `-f lt 0`, the comparison fails before reading standard input.
In all other cases, `-f` reads to the end of input before reporting the result.
With `-k`, the command reads to the end of input and outputs every line in order, even if the comparison fails.

When invoked with exactly one argument, `--help` or `--version` prints the usage or version, respectively, to standard output without reading standard input.

Standard input can be a pipe, a file, or another readable stream of lines.
Empty input has zero lines, and a terminating newline does not create an extra line.
If the input ends without a newline, whether the final unterminated record is counted depends on the `awk` implementation.
Every record written to standard output ends with a newline.

## Exit status

- `0` if the comparison succeeds or if `--help` or `--version` is requested.
- `1` if the comparison fails, with a human-readable diagnostic on standard error.
- `2` for invalid arguments, with usage printed to standard error.

The wording and format of the comparison diagnostic may change, so scripts should use the exit status.
If standard input cannot be read, as when a directory is passed as input, the diagnostic and exit status depend on the `awk` implementation.

## Examples

With exactly two input lines, `-k eq 2` prints both lines and exits with status `0`.

```console
$ printf '%s\n' apple banana | assertlines -k eq 2
apple
banana
$ echo "$?"
0
```

`-f le 2` prints the first two lines and exits with status `1` as soon as it reads a third line.

```console
$ printf '%s\n' apple banana cherry | assertlines -f le 2
apple
banana
assertlines: expected le 2, read 3 lines
$ echo "$?"
1
```

## Testing

Run `make test` with Bats 1.5.0 or later and GNU Coreutils' `timeout` available on your `PATH`.
The infinite-stream test uses `timeout` to fail if `assertlines` keeps reading instead of exiting.
Run `make check` to also check shell syntax, lint, and formatting with ShellCheck and shfmt installed.
