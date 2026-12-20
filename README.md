# Nova-Visuals
Check README.md for features
# NovaVisualsUI (v4.1 — Assensia Edition)

A modular client-side visuals, HUD, and world effects UI script for Roblox.

- **Creator:** dzv1ce
- **Roblox:** hjqtn
- **Version:** v4.1

## Features

- **Visuals & Camera**
  - Custom FOV and camera-matrix stretch resolution (default sample: `0.67`).
  - Galaxy skybox (`AssensiaSky`), soft atmospheric fog (`Atmosphere` + `Fog`), fullbright, time lock, neon bloom, and color grading.
- **Realistic Rain**
  - 3D rain streaks, particle emitters, wind sway, mist haze, and ground ripple splashes.
- **Modular HUD**
  - Draggable widgets: Watermark, ArrayList, Keystrokes (`WASD` + `Space`), Speedometer, Radar Minimap, and Target HUD.
  - Adjustable scale, glass transparency, position reset, and menu-hide option.
- **Outlines & ESP**
  - `Highlight` outlines for players and NPCs/models with theme, rainbow, health, or custom palettes, pulse glow, and depth mode (`AlwaysOnTop` / `Occluded`).
  - 3D billboard ESP tags with optional distance and health bars.
- **Extras**
  - 3D neon floor star, jump shockwave circles, dual-trail orbit balls, halo ring, character trail, and ambient camera bokeh particles.
- **FPS Boost**
  - Toggle shadows, textures/decals, `SmoothPlastic` materials, and map post-FX, with a quick low-end preset and full world restore.
- **UI & Localization**
  - Built-in `EN`, `DE`, and `RU` interface languages, live module search, presets (`Assensia Night`, `Showcase`, `Legit`, `Potato FPS`), resizable window, and clean unload/restore (`_G.NovaVisualsUnload`).

## Usage

1. Copy `NovaVisualsUI.lua` into your executor or load it via a `Raw` link:

```lua
loadstring(game:HttpGet("[https://raw.githubusercontent.com/](https://raw.githubusercontent.com/)<username>/<repo>/main/NovaVisualsUI.lua"))()
