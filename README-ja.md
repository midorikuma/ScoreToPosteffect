日本語 | [English](README.md)

# ScoreToPosteffect

Minecraft Java Edition 26.4 で、スコアボードの値を Shadertoy 形式のポストエフェクトに渡すライブラリです。

## 導入

1. `ScoreToPosteffectDP` をワールドの `datapacks` に、`ScoreToPosteffectRP` をクライアントの `resourcepacks` に入れて有効にします。
2. プレイヤーとして次のコマンドを実行し、まずはスコアを設定します。

```mcfunction
/reload
/scoreboard players set @s stp.score 12345
```

3. 最後にポストエフェクトの表示を更新することで、スコアが送信されていることを確認します。

```mcfunction
/posteffect add @s custom:showscore
/function stp:update
```

`custom:showscore` はスコアを確認するためのサンプルなので普段は非表示で構いません。

```mcfunction
/posteffect remove @s custom:showscore
```

## 既存のポストエフェクトで値を読む

ポストエフェクト JSON の読み取りパスで、`minecraft:main` を `"sampler_name": "In"` として入力させた後、`.fsh` の先頭に次を宣言します。

```glsl
#version 330
#include <zstp:score.glsl>
```

スコアから参照して使える変数は以下の通りです。

| 変数 | 内容 |
| --- | --- |
| `stp.score` | `stp.score` の値（`int`） |
| `stp.rgba` | `stp.r`〜`stp.a` の値（`ivec4`、0〜255。個別は `stp.r`〜`.a`） |
| `stp.time` | `/function stp:update` 後の経過秒数（`float`） |
| `stp.valid` | 有効な値を受信しているか（`bool`） |

## Shadertoy エフェクトを追加する

Shadertoy のコードをそのまま `assets/<namespace>/shaders/post/<name>.fsh` で保存し、先頭に次の5行を付けます。

```glsl
#version 330 // #
#ifndef GL_ES
#define SHADERTOY
# include <zstp:score.glsl>
#endif
```

[`test.json`](ScoreToPosteffectRP/assets/custom/post_effect/test.json) を `assets/<namespace>/post_effect/<name>.json` にコピーし、1つ目のパスの `fragment_shader` にある `"custom:post/test"` を追加した `.fsh`（`"<namespace>:post/<name>"`）に変更します。

**F3+T** で再読み込み後、以下のコマンドを実行します。

```mcfunction
/posteffect add @s <namespace>:<name>
/function stp:update
```

スコア由来の値は、Shadertoy で使われる次の変数から参照できます（実装例: [`test.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/test.fsh)）。

| 変数 | 内容 |
| --- | --- |
| `iSampleRate` | `stp.score` の値（`float`） |
| `iMouse` | `stp.rgba`（`stp.r`〜`stp.a` の値、`vec4`） |
| `iTime` | `stp.time`（`/function stp:update` 後の経過秒数、`float`） |
| `iResolution` | 描画サイズ（`vec3`） |

## 実装例

実装例は [`custom`](ScoreToPosteffectRP/assets/custom)（[`showscore.json`](ScoreToPosteffectRP/assets/custom/post_effect/showscore.json) / [`showscore.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/showscore.fsh)、[`test.json`](ScoreToPosteffectRP/assets/custom/post_effect/test.json) / [`test.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/test.fsh)）にあります。

```mcfunction
/posteffect add @s custom:test
/function stp:update
```
