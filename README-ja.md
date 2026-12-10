日本語 | [English](README.md)

# ScoreToPosteffect

Minecraft Java Edition 26.4 で、スコアボードの値を Shadertoy 形式のポストエフェクトに渡すライブラリです。

## 導入

1. `ScoreToPosteffectDP` をワールドの `datapacks` に、`ScoreToPosteffectRP` をクライアントの `resourcepacks` に入れて有効にします。
2. プレイヤーとして次のコマンドを実行し、スコア送信と表示を確認します。

```mcfunction
/reload
/scoreboard players set @s stp.score 12345
/function stp:update
/posteffect add @s scoretoposteffect:score
```

## 既存のポストエフェクトで値を読む

ポストエフェクト JSON の読み取りパスで、`minecraft:main` を `"sampler_name": "In"` として入力させた後、`.fsh` に以下を追加します。

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

`.fsh` にて `main()` で値を読む前に `stp_init();` を1回呼びます。

```glsl
void main() {
	stp_init();
	// stp.valid が真のとき、stp.score / stp.rgba / stp.time を参照できます
}
```

スコアから参照して使える変数は以下の通りです。

| 変数 | 内容 |
| --- | --- |
| `stp.score` | `stp.score` の値（`int`） |
| `stp.rgba` | `stp.r`〜`stp.a` の値（`ivec4`、0〜255。個別は `stp.r`〜`.a`） |
| `stp.time` | `/function stp:update` 後の経過秒数（`float`） |
| `stp.valid` | 有効な値を受信しているか（`bool`） |

実装例は [`custom`](ScoreToPosteffectRP/assets/custom)（[`custom.json`](ScoreToPosteffectRP/assets/custom/post_effect/custom.json) / [`custom.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/custom.fsh)）を参照してください。

## Shadertoy エフェクトを追加する

Shadertoy の Image コードを `.fsh` にし、先頭に次の4行を付けます。

```glsl
#version 330 // #
#ifndef GL_ES
# include <scoretoposteffect:shadertoy/fragment.glsl>
#endif
```

[`custom.json`](ScoreToPosteffectRP/assets/custom/post_effect/custom.json) を `assets/<namespace>/post_effect/<name>.json` にコピーし、2つ目のパスの `fragment_shader` を追加した `.fsh`（例: `"example:post/wave"`）に変更します。**F3+T** で再読み込み後、`/posteffect add @s <namespace>:<name>` で適用します。[`custom`](ScoreToPosteffectRP/assets/custom) はこの形式の実装例でもあります。

| 変数 | 内容 |
| --- | --- |
| `iSampleRate` | `stp.score` の値（`float`） |
| `iMouse` | `stp.rgba`（`stp.r`〜`stp.a` の値、`vec4`） |
| `iTime` | `stp.time`（`/function stp:update` 後の経過秒数、`float`） |
| `iResolution` | 描画サイズ（`vec3`） |
