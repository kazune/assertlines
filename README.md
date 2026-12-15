# assertlines

`assertlines` は標準入力の行数を指定した閾値と比較します。

```sh
assertlines OP N
assertlines --help
assertlines --version
```

`OP` には `eq`、`ne`、`lt`、`le`、`gt`、`ge` のいずれかを指定します。
`N` は非負の十進整数です。
閾値や入力の行数が非常に大きい場合、行数判定の結果は使用する `awk` の数値表現と比較規則に依存します。

引数が `--help` または `--version` のいずれか 1 個だけの場合、使用法またはバージョンを標準出力に表示し、標準入力を読まずに終了コード `0` を返します。

標準入力は、パイプやファイルなどから行のストリームとして読み取ります。
ディレクトリを標準入力に渡した場合など、入力を読み取れないときの診断と終了コードは、使用する `awk` の実装に依存します。

## 使用例

`eq 2` は、入力がちょうど 2 行なら、その 2 行を出力して終了コード `0` を返します。

```console
$ printf '%s\n' apple banana | assertlines eq 2
apple
banana
$ echo "$?"
0
```

`le 2` は、3 行目を読み込むと、その行を出力せずに終了コード `1` を返します。

```console
$ printf '%s\n' apple banana cherry | assertlines le 2
apple
banana
$ echo "$?"
1
```
