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

## Read values in an additional post effect

Set the input target of your reading pass to `minecraft:main` and `sampler_name` to `In`. Declare the sampler before including the library.

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

Call `stp_init();` once in `main()` before reading the variables. Enable your resource pack alongside `ScoreToPosteffectRP`, run `/posteffect add @s <namespace>:<effect>` as a player, then send values with `/function stp:update`.

| Variable | Meaning |
| --- | --- |
| `Score` | The score sent from `stp.s` (`int`). |
| `Time` | Game seconds since the last `stp:update` (`float`, wraps at 1,200 seconds). |
| `ScoreRGBA` | RGBA from `stp.r`, `stp.g`, `stp.b`, and `stp.a` (`ivec4`, 0–255 per channel). Read individual channels with `ScoreR`, `ScoreG`, `ScoreB`, and `ScoreA`. |
| `ScoreValid` | Whether received values are valid (`bool`). Check this before using them. |

When drawing back to `minecraft:main`, use an intermediate target. Keep pixels `(0, 0)` through `(19, 0)` intact and preserve `minecraft:end_of_frame`. See [the ScoreDisplayRP effect definition](ScoreDisplayRP/assets/stp/post_effect/score.json) for how the passes are connected.
