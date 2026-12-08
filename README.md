[日本語](README-ja.md) | English

# ScoreToPosteffect

A Minecraft Java Edition library that exposes scoreboard values to post-effect shaders.

## Setup

1. In Minecraft Java Edition `26.4-rc-1`, put `ScoreToPosteffectDP` in the world's `datapacks` folder.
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

## Read values in a shader

Declare `InSampler` if needed, then include the library.

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

Inside `main()`, call `stp_init();` once. If `ScoreValid` is true, read `Score`, `ScoreRGBA`, or `Time` (game seconds since the last `stp:update`).

Keep pixels `(0, 0)` through `(19, 0)` intact and preserve `minecraft:end_of_frame`.
