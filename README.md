[日本語](README-ja.md) | English

# ScoreToPosteffect

A library for Minecraft Java Edition 26.4 that passes scoreboard values to Shadertoy-style post-effect shaders.

## Set up

1. Put `ScoreToPosteffectDP` in the world's `datapacks` folder and enable `ScoreToPosteffectRP` in the client's `resourcepacks` folder.
2. Run the following commands as a player to send a score and show the built-in display.

```mcfunction
/reload
/scoreboard players set @s stp.score 12345
/function stp:update
/posteffect add @s scoretoposteffect:score
```

## Read values in an existing post effect

After binding `minecraft:main` as `"sampler_name": "In"` in the reading pass of your post-effect JSON, add the following to your `.fsh`:

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

In `.fsh`, call `stp_init();` once before reading values in `main()`.

```glsl
void main() {
	stp_init();
	// Read stp.score, stp.rgba, and stp.time when stp.valid is true.
}
```

The variables available from scoreboard values are as follows:

| Variable | Description |
| --- | --- |
| `stp.score` | Value from `stp.score` (`int`) |
| `stp.rgba` | Values from `stp.r`–`stp.a` (`ivec4`, 0–255; individually `stp.r`–`.a`) |
| `stp.time` | Elapsed seconds since `/function stp:update` (`float`) |
| `stp.valid` | Whether a valid value is available (`bool`) |

See [`custom`](ScoreToPosteffectRP/assets/custom) ([`custom.json`](ScoreToPosteffectRP/assets/custom/post_effect/custom.json) / [`custom.fsh`](ScoreToPosteffectRP/assets/custom/shaders/post/custom.fsh)) for a minimal example.

## Add a Shadertoy effect

Place your Shadertoy Image code in a `.fsh` file and prepend these four lines:

```glsl
#version 330 // #
#ifndef GL_ES
# include <scoretoposteffect:shadertoy/fragment.glsl>
#endif
```

Copy [`custom.json`](ScoreToPosteffectRP/assets/custom/post_effect/custom.json) to `assets/<namespace>/post_effect/<name>.json` and set `fragment_shader` in the second pass to your `.fsh` (for example, `"example:post/wave"`). Reload with **F3+T** and run `/posteffect add @s <namespace>:<name>`. [`custom`](ScoreToPosteffectRP/assets/custom) is also an example of this format.

| Variable | Description |
| --- | --- |
| `iSampleRate` | Value from `stp.score` (`float`) |
| `iMouse` | `stp.rgba` (values from `stp.r`–`stp.a`, `vec4`) |
| `iTime` | `stp.time` (elapsed seconds since `/function stp:update`, `float`) |
| `iResolution` | Render target size (`vec3`) |
