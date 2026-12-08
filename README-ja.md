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

## 独自のポストエフェクトで値を読む

次の2ファイルを自分のリソースパックに追加し、`ScoreToPosteffectRP` と一緒に有効にします。新しくパックを作る場合は、[ScoreDisplayRP の pack.mcmeta](ScoreDisplayRP/pack.mcmeta) をひな形にできます。

**`assets/example/post_effect/score_time.json`**

最初のパスは `minecraft:main` を `InSampler` に割り当て、結果を `swap` に描画します。次のパスで `swap` を画面に戻します。

```json
{
  "targets": { "swap": {} },
  "passes": [
    {
      "vertex_shader": "minecraft:core/screentriangle",
      "fragment_shader": "example:post/score_time",
      "inputs": [{ "sampler_name": "In", "target": "minecraft:main" }],
      "output": "swap"
    },
    {
      "vertex_shader": "minecraft:core/screentriangle",
      "fragment_shader": "minecraft:post/blit",
      "inputs": [{ "sampler_name": "In", "target": "swap" }],
      "uniforms": {
        "BlitConfig": [
          { "name": "ColorModulate", "type": "vec4", "value": [1.0, 1.0, 1.0, 1.0] }
        ]
      },
      "output": "minecraft:main"
    }
  ]
}
```

**`assets/example/shaders/post/score_time.fsh`**

値を読むスコープ内で `stp_init();` を一度呼び出します。`ScoreValid` が真なら、`Score` は送信したスコア、`ScoreRGBA` は送信した色、`Time` は `stp:update` からのゲーム内経過秒数です。`Time` は1,200秒ごとに折り返します。

```glsl
#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
layout(location = 0) out vec4 fragColor;

void main() {
    ivec2 pixel = ivec2(gl_FragCoord.xy);
    fragColor = texelFetch(InSampler, pixel, 0);
    if (ScoreReserved(pixel) || pixel.x >= 48 || pixel.y >= 48) return;

    stp_init();
    if (!ScoreValid) return;

    float strength = clamp(float(Score) / 100.0, 0.0, 1.0);
    float fade = clamp(Time, 0.0, 1.0);
    fragColor.rgb = mix(fragColor.rgb, vec3(0.2, 0.6, 1.0), strength * fade);
}
```

プレイヤーとして次のコマンドを実行すると、小さな青い四角がゲーム内の1秒で徐々に現れます。青色の強さはスコアで変わります。エフェクトを外すには `/posteffect remove @s example:score_time` を実行します。

```mcfunction
/posteffect add @s example:score_time
/scoreboard players set @s stp.s 100
/function stp:update
```

例を変更する場合は、`(0, 0)` から `(19, 0)` までのピクセルを保持し、`minecraft:end_of_frame` を維持してください。[ScoreDisplayRP のエフェクト定義](ScoreDisplayRP/assets/stp/post_effect/score.json)と[取り込み用シェーダー](ScoreDisplayRP/assets/stp_display/shaders/post/capture.vsh)は、読み取った値を 4×1 の中間ターゲットで次のパスに渡す実例です。
