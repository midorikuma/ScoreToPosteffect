[日本語](README-ja.md) | English

# ScoreToPosteffect

A library for Minecraft Java Edition 26.4 that passes scoreboard values to Shadertoy-style post-effect shaders.

## Set up

1. Put `ScoreToPosteffectDP` in the world's `datapacks` folder and enable `ScoreToPosteffectRP` in the client's `resourcepacks` folder.
2. Run the following commands as a player to set a score first.

```mcfunction
/reload
/scoreboard players set @s stp.score 12345
```

3. Finally, update the post-effect display to verify that the score is being sent.

```mcfunction
/posteffect add @s custom:showscore
/function stp:update
```

`custom:showscore` is a sample display for verifying scores and can be removed during normal use.

```mcfunction
/posteffect remove @s custom:showscore
```

## Read values in an existing post effect

After binding `minecraft:main` as `"sampler_name": "In"` in the reading pass of your post-effect JSON, declare the following at the top of your `.fsh`:

```glsl
#version 330
#include <zstp:score.glsl>
```

The variables available from scoreboard values are as follows:

| Variable | Description |
| --- | --- |
| `stp.score` | Value from `stp.score` (`int`) |
| `stp.rgba` | Values from `stp.r`–`stp.a` (`ivec4`, 0–255; individually `stp.r`–`.a`) |
| `stp.time` | Elapsed seconds since `/function stp:update` (`float`) |
| `stp.valid` | Whether a valid value is available (`bool`) |

## Add a Shadertoy effect

Save your Shadertoy code as `assets/<namespace>/shaders/post/<name>.fsh` and prepend these five lines:

```glsl
#version 330 // #
#ifndef GL_ES
#define SHADERTOY
# include <zstp:score.glsl>
#endif
```

Copy [`test.json`](ScoreToPosteffectRP/assets/custom/post_effect/test.json) to `assets/<namespace>/post_effect/<name>.json` and replace `"custom:post/test"` in `fragment_shader` of the first pass with your `.fsh` (`"<namespace>:post/<name>"`).

Reload with **F3+T**, then run the following commands:

```mcfunction
/posteffect add @s <namespace>:<name>
/function stp:update
```

Scoreboard values are mapped to the following Shadertoy variables (example: [`test.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/test.fsh)):

| Variable | Description |
| --- | --- |
| `iSampleRate` | Value from `stp.score` (`float`) |
| `iMouse` | `stp.rgba` (values from `stp.r`–`stp.a`, `vec4`) |
| `iTime` | `stp.time` (elapsed seconds since `/function stp:update`, `float`) |
| `iResolution` | Render target size (`vec3`) |

## Examples

Examples are in [`custom`](ScoreToPosteffectRP/assets/custom) ([`showscore.json`](ScoreToPosteffectRP/assets/custom/post_effect/showscore.json) / [`showscore.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/showscore.fsh), [`test.json`](ScoreToPosteffectRP/assets/custom/post_effect/test.json) / [`test.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/test.fsh)).

```mcfunction
/posteffect add @s custom:test
/function stp:update
```
