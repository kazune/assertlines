# assertlines

`assertlines` は標準入力の行数を指定した閾値と比較します。

```sh
assertlines {eq|ne|lt|le|gt|ge} N
```

`N` は非負の十進整数です。
閾値や入力の行数が非常に大きい場合、行数判定の結果は使用する `awk` の数値表現と比較規則に依存します。
