[日本語](README-ja.md) | English

# ScoreToPosteffect

A Minecraft Java Edition library that exposes scoreboard values to post-effect shaders without mods, NBT operations, dynamic macros, or a continuously running tick function.

## Packs

| Pack | Purpose |
| --- | --- |
| ScoreToPosteffectDP | Required data pack: encode and transmit scoreboard data. |
| ScoreToPosteffectRP | Required resource pack: capture, preserve and decode data for GLSL. |
| ScoreDisplayRP | Optional resource pack: display Score, RGBA, elapsed Time and validity for testing. |

## Repository structure

```text
ScoreToPosteffect/
├── ScoreToPosteffectDP/
├── ScoreToPosteffectRP/
├── ScoreDisplayRP/
└── README.md
```

Each pack directory contains its own `pack.mcmeta` at its root. To create a distributable ZIP, archive the contents of each pack directory separately, so that `pack.mcmeta` is at the ZIP root. The repository archive itself is not an installable Minecraft pack.

## Installation

Place `ScoreToPosteffectDP` in the world's `datapacks` directory. Place `ScoreToPosteffectRP` and, optionally, `ScoreDisplayRP` in the client's `resourcepacks` directory and enable them. You can use the folders from this repository directly, or use the corresponding ZIP files from GitHub Releases when available. Run `/reload`. Online players are initialized after 10 ticks; when no player is present, up to four additional attempts are scheduled at 20-tick intervals. Players joining later can use `stp:update`. Use matching packs together.

Target: Minecraft Java Edition 26.4-rc-1 (data pack format 129.0, resource pack format 104.0). Compatibility with other versions is not guaranteed.

## Commands

Run functions as a player. Example:

```mcfunction
/scoreboard players set @s stp.s 12345
/function stp:update
```

| Function | Purpose |
| --- | --- |
| `stp:update` | Send current Score and RGBA, reset the Time origin, initialize missing inputs. |
| `stp:refresh` | Resend the cached values without resetting the Time origin; does nothing if no cache exists. |
| `stp:stop` | Stop transmission and clear retained data without changing public input scores. |

| Objective | Meaning | Default |
| --- | --- | --- |
| `stp.s` | Signed 32-bit score | 0 |
| `stp.r` | Red | 0 |
| `stp.g` | Green | 0 |
| `stp.b` | Blue | 0 |
| `stp.a` | Alpha | 255 |

RGBA components are interpreted modulo 256; original input scores are not overwritten. Missing inputs are initialized without changing existing values. `zstp` is reserved for internal use. Vanilla command suggestions may still list internal IDs with an empty input.

## Optional display

With ScoreDisplayRP enabled, run:

```mcfunction
/posteffect add @s stp:score
```

Remove the display using `/posteffect remove @s stp:score`. The display pack is not required by the library and can be replaced with your own compatible post-effect resource pack.

## GLSL integration

Declare the input sampler before importing the library. In a shader using the default sampler:

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

Call `stp_init();` once in the scope that reads the data (for the default, local-read mode). The public macros are:

- `Score`: signed integer.
- `ScoreRGBA`: `ivec4`, channels in 0–255.
- `ScoreR`, `ScoreG`, `ScoreB`, `ScoreA`: individual integer channels.
- `ScoreValid`: boolean validity flag.
- `Time`: elapsed game time in seconds, modulo 1200 seconds.
- `ScoreReserved(p)`: whether an integer pixel coordinate lies in the reserved region.

For a different sampler, define `STP_SAMPLER` before importing. `STP_VERTEX` and `STP_FRAGMENT` support passing data via a flat varying; `STP_LOCATION` selects its location (default 7). Direct reads (`stp_read(t)`, `stp_valid(t)`, `stp_bits(t)`) each decode a packet, so prefer a single `stp_init()` when reading multiple fields.

## Limitations

- Preserve the reserved pixels at x=0..19, y=0 and do not override `minecraft:end_of_frame`.
- Allow at least 2 ticks between ordinary updates. Transmission lasts 2 ticks; there is no client rendering acknowledgement. Low FPS or paused rendering can miss a transmission.
- After resource reload (F3+T) or reconnect, use `stp:refresh` or `stp:update` if data is missing.
- Time wraps every 24,000 ticks; a server time rollover near 2^31-1 cumulative ticks can introduce a time-origin offset.
- The protocol uses 20 raw pixels and 4 retained RGB pixels with CRC16. Do not modify internal objectives or effects.

## Migrating from development builds

Do not mix old and new packs. Back up the world first. If the old public namespace was `scoretoposteffect`, run `/execute as @a run function scoretoposteffect:stop` while that build is active, wait at least 2 ticks, and remove the old display with `/posteffect remove @a stp_display:score` if used. Replace all packs, then run `/reload`. Change integrations to `stp:update`, `stp:refresh`, and `stp:stop`. If a player retains old effect IDs after reconnect, run `/function zstp:resync` as that player to clear known old and new transport effects and resend current input (resetting Time). Re-add the display if needed.
