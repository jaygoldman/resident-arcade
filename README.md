# resident-arcade

A single-file arcade "cabinet" for the [Resident](https://resident.inanimate.tech) Lua app framework, built for the M5StickC / M5StickS3.

Six classic games behind one menu shell:

**PONG · SNAKE · FLAPPY · INVADERS · ASTEROIDS · TETRIS**

## Controls

| Context | Button / Input | Action |
|---------|----------------|--------|
| Menu | B0 | Next game |
| Menu | B1 | Play selected |
| In-game | B1 | Back to menu (universal) |
| In-game | B0 | Action / fire / rotate |
| In-game | Tilt | Move |

## Structure

`arcade.lua` is self-contained. Each game is a `G.<NAME>` table exposing
`reset` / `tick` / `event`, sharing a common shell and helper globals. It uses
the Resident device surface (`screen.text`, `buzzer.beep`, tilt).

## Pushing to a device

Via the Resident Claude Code plugin:

```
/resident:push-app arcade.lua
```

Originally built 2026-07-07 and pushed to an M5StickS3.
