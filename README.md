# assertlines

`assertlines` compares the number of lines on standard input with a given threshold.

```sh
assertlines OP N
assertlines --help
assertlines --version
```

`OP` must be one of `eq`, `ne`, `lt`, `le`, `gt`, or `ge`.
`N` is a non-negative decimal integer.
For very large thresholds or line counts, the result depends on the numeric representation and comparison rules of the `awk` implementation.

When invoked with exactly one argument, `--help` or `--version` prints the usage or version, respectively, to standard output and exits with status `0` without reading standard input.

Standard input can be a pipe, a file, or another readable stream of lines.
If standard input cannot be read, as when a directory is passed as input, the diagnostic and exit status depend on the `awk` implementation.

## Examples

With exactly two input lines, `eq 2` prints both lines and exits with status `0`.

```console
$ printf '%s\n' apple banana | assertlines eq 2
apple
banana
$ echo "$?"
0
```

`le 2` prints the first two lines and exits with status `1` as soon as it reads a third line.

```console
$ printf '%s\n' apple banana cherry | assertlines le 2
apple
banana
$ echo "$?"
1
```
