# THELAST — Prototype 1

An original first-person survival-horror prototype made with **Godot 4.4.1**, targeting Android and desktop testing.

## Current prototype
- Small first-person mansion blockout with a clear front-door exit.
- One enemy prototype: **THE HOST**, with patrol, pursuit, and sound investigation.
- Collectible front-door key, flashlight, and noisemaker.
- Main objective: find the key and escape through the front door.
- Noisemaker distracts the enemy temporarily; it is a non-combat escape tool.
- Local developer panel: ESP for all items or keys only, enemy ESP, noclip, fly, god mode, enemy freeze, speed presets, test-item spawning, teleport, restart.
- Keyboard/mouse and on-screen touch controls.

## Controls
### Desktop
- WASD: move
- Shift: sprint
- Mouse: look
- E: interact / collect
- F: flashlight (after collecting it)
- Q: use noisemaker (after collecting it)
- F1: open/close developer panel
- Esc: release mouse

### Touch
- On-screen movement pad
- Drag the right side of the screen to look
- USE, LIGHT, and DISTRACT buttons
- UP/DOWN controls activate when FLY MODE or NOCLIP is enabled

## Run locally
1. Install Godot 4.4.1 or newer.
2. Open this repository folder in Godot.
3. Run the project (main scene: `scenes/main.tscn`).

## Android export
An Android APK has **not** been built or verified yet. To export locally:
1. Install Godot export templates.
2. Configure Android SDK, JDK, and the Android export preset in Godot.
3. Export a debug APK for package `com.swift.thelast`.

## Validation
GitHub Actions runs a headless project import and scene startup check on pushes and pull requests. A green workflow means the project passed those automated checks; it does not replace testing on a physical Android device.

## Known prototype limitations
- The house and enemy are temporary blockout geometry, not final art.
- Enemy navigation is intentionally simple; the current map is kept open to avoid pathfinding dead ends.
- Only the front-door escape route is implemented.
- Basic procedural animations are implemented for the player camera, enemy movement, collectibles, and the escape door.
- Still missing: title/menu flow, final sound design, expanded mansion art, robust enemy pathfinding, save system, and Android export/device validation.
- Android touch layout and performance still need real-device testing.

## Developer panel
The debug panel is for local single-player development and testing only. It is not a multiplayer feature.
