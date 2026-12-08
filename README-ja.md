日本語 | [English](README.md)

# ScoreToPosteffect

ScoreToPosteffect は、スコアボードの値をポストエフェクトシェーダーに渡す Minecraft Java Edition 向けライブラリです。

## 準備

1. Minecraft Java Edition `26.4-rc-1` で、`ScoreToPosteffectDP` をワールドの `datapacks` フォルダに入れます。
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

## シェーダーで値を読む

`InSampler` を必要に応じて宣言し、ライブラリを読み込みます。

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

`main()` 内で `stp_init();` を一度呼び出します。`ScoreValid` が真なら、`Score`、`ScoreRGBA`、`Time`（最後の `stp:update` からのゲーム内経過秒数）を読み取れます。

`(0, 0)` から `(19, 0)` までのピクセルを保持し、`minecraft:end_of_frame` を維持してください。
