[日本語](README-ja.md) | English

# ScoreToPosteffect

A Minecraft Java Edition library that exposes scoreboard values to post-effect shaders.

## Setup

1. In Minecraft Java Edition , put `ScoreToPosteffectDP` in the world's `datapacks` folder.
2. Put `ScoreToPosteffectRP` in the client's `resourcepacks` folder and enable it. To use the in-game display, add and enable `ScoreDisplayRP` as well.
3. Run `/reload` in the world.

## Send values

Run these commands as a player.

```mcfunction
/scoreboard players set @s stp.s 12345
/function stp:update
```

To send a color, also set `stp.r`, `stp.g`, `stp.b`, and `stp.a` to values from 0 to 255 before running `stp:update`. Wait at least 2 ticks between updates.

- `/function stp:refresh` resends the last values without resetting the timer.
- `/function stp:stop` clears the values held by the shader.

## Display values in game

With `ScoreDisplayRP` enabled, run `/posteffect add @s stp:score` as a player. Run `/posteffect remove @s stp:score` to hide the display.

## Read values in a custom post effect

Add these two files to your resource pack and enable it alongside `ScoreToPosteffectRP`. For a new pack, start with the [pack metadata from ScoreDisplayRP](ScoreDisplayRP/pack.mcmeta).

**`assets/example/post_effect/score_time.json`**

The first pass binds `minecraft:main` to `InSampler` and writes to `swap`. The second pass copies `swap` back to the screen.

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

Call `stp_init();` once in the scope that reads the values. When `ScoreValid` is true, `Score` is the sent score, `ScoreRGBA` is the sent color, and `Time` is the elapsed game time in seconds since `stp:update` (wraps every 1,200 seconds).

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

Run these commands as a player. A small blue patch fades in over one game second, with its final intensity controlled by the score. To remove the effect, run `/posteffect remove @s example:score_time`.

```mcfunction
/posteffect add @s example:score_time
/scoreboard players set @s stp.s 100
/function stp:update
```

When modifying the example, keep pixels `(0, 0)` through `(19, 0)` intact and preserve `minecraft:end_of_frame`. [ScoreDisplayRP's effect definition](ScoreDisplayRP/assets/stp/post_effect/score.json) and [capture shader](ScoreDisplayRP/assets/stp_display/shaders/post/capture.vsh) show how to pass the decoded values to a later pass via a 4×1 target.
