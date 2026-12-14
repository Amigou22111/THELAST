# THELAST — Prototype 1

An original first-person survival-horror prototype built with **Godot 4** for Android and desktop testing.

## Prototype scope
- Procedurally assembled first-person mansion test map.
- One enemy prototype: **THE HOST**.
- Collectible keys and utility items.
- Basic escape objective: collect the key and reach the front exit.
- Developer admin panel: item ESP, enemy ESP, noclip, fly, invulnerability, teleport to exit, restart.
- Keyboard/mouse controls and touch controls.

## Controls
### Desktop
- WASD: move
- Mouse: look
- E: interact / collect
- F: flashlight
- F1: developer panel
- Esc: release mouse

### Touch
- On-screen movement buttons
- Drag the right side of the screen to look
- Interact and flashlight buttons

## Run
Open this folder in **Godot 4.3 or newer**, then run `scenes/main.tscn`.

## Android export
Install Godot export templates and configure an Android SDK/JDK in Godot Editor:
1. Project → Export → Add Android preset.
2. Set package name to `com.swift.thelast`.
3. Configure Android SDK and signing settings.
4. Export APK.

This is an early playable foundation, not a finished game. Art, sound, pathfinding, save data, and final mobile UI are planned for later prototypes.

## Developer panel
The debug panel is intended for local development/testing. It is not a player-facing cheat menu for a multiplayer game.
