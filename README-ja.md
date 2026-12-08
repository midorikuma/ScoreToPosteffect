日本語 | [English](README.md)

# ScoreToPosteffect

ScoreToPosteffect は、スコアボードの値をポストエフェクトシェーダーに渡す Minecraft Java Edition 向けライブラリです。

## 準備

1. Minecraft Java Edition で、`ScoreToPosteffectDP` をワールドの `datapacks` フォルダに入れます。
2. `ScoreToPosteffectRP` をクライアントの `resourcepacks` フォルダに入れ、有効にします。ゲーム内で値を表示する場合は `ScoreDisplayRP` も追加して有効にします。
3. ワールドで `/reload` を実行します。

## 値を送る

プレイヤーとして次のコマンドを実行します。

```mcfunction
/scoreboard players set @s stp.s 12345
/function stp:update
```

色も送る場合は、`stp:update` の前に `stp.r`、`stp.g`、`stp.b`、`stp.a` をそれぞれ 0〜255 に設定します。更新は 2 tick 以上の間隔を空けてください。

- `/function stp:refresh` は、経過時間の起点を維持したまま最後に送った値を再送します。
- `/function stp:stop` は、シェーダーが保持している値を消去します。

## ゲーム内で値を表示する

`ScoreDisplayRP` を有効にした状態で、プレイヤーとして `/posteffect add @s stp:score` を実行します。表示を消すには `/posteffect remove @s stp:score` を実行します。

## 追加のポストエフェクトで値を受け取る

読み取りパスの入力ターゲットを `minecraft:main`、`sampler_name` を `In` にします。シェーダーでサンプラーを宣言してからライブラリを読み込みます。

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

`main()` で変数を読む前に `stp_init();` を一度呼び出します。自分のリソースパックを `ScoreToPosteffectRP` と一緒に有効にし、プレイヤーとして `/posteffect add @s <namespace>:<effect>` でエフェクトを追加し、`/function stp:update` で値を送ります。

| 変数 | 内容 |
| --- | --- |
| `Score` | `stp.s` から送ったスコア（`int`）。 |
| `Time` | 最後の `stp:update` からのゲーム内経過秒数（`float`、1,200 秒で折り返し）。 |
| `ScoreRGBA` | `stp.r`、`stp.g`、`stp.b`、`stp.a` から送った色（`ivec4`、各成分は 0〜255）。各成分は `ScoreR`、`ScoreG`、`ScoreB`、`ScoreA` で読めます。 |
| `ScoreValid` | 有効な値を受け取れているか（`bool`）。真のときに受信した値を使えます。 |

`minecraft:main` に描き戻すときは中間ターゲットを使います。`(0, 0)` から `(19, 0)` までのピクセルを保持し、`minecraft:end_of_frame` を維持してください。パスのつなぎ方は [ScoreDisplayRP のエフェクト定義](ScoreDisplayRP/assets/stp/post_effect/score.json) を参照できます。
