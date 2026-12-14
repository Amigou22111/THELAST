# Bug review — Prototype 1

## Fixed in this pass
1. Item raycasts used the wrong collision mask. The interaction ray now queries layer 2, matching collectible areas.
2. Collectible hitboxes were too low for a horizontal first-person camera ray. Their interaction volume now reaches camera height.
3. Enemy target assignment used a metadata key instead of its script property. It now assigns the target property directly through Object.set().
4. Script-specific properties were accessed through base Node types. Calls now use dynamic Object.get/set/call where needed.
5. The exit was placed against a continuous wall. The south wall now has a door opening and the exit trigger overlaps the opening.
6. Enemy pursuit was blocked by internal test partitions. The first map is now an open blockout until navigation/pathfinding is implemented.
7. Noclip now disables and restores the player's collision shape.
8. The admin panel now has a mobile DEV toggle, scrollable content, and working callbacks.
9. Added mobile vertical movement controls for fly/noclip and clamped noisemaker lure positions to the house bounds.
10. Item ESP uses a dedicated group; enemy and item labels render through walls.
11. The defensive item is a noisemaker distraction; the prototype avoids combat mechanics.
12. Added key-only ESP separately from all-item ESP, plus test-item spawning, enemy freeze, and speed presets.
13. Added a project icon and Godot cache/build ignore rules.

## Still needs runtime/device verification
- Re-run the latest scripts through the GitHub Actions workflow. The currently visible successful run belongs to the initial workflow commit, before the latest gameplay fixes.
- Test touch layout and multi-touch on a physical Android device.
- Test Android export after configuring SDK/JDK and export templates.
- Replace primitive blockout geometry with final models, animations, sound, and proper enemy pathfinding.
- Add additional escape routes, save/load, pause/settings, and a title screen in later builds.

## Current revision validation
The branch exists to run the automated Godot import and headless scene check against the latest gameplay and admin-panel changes.

Latest CI pass requested after adding touch UP/DOWN controls and bounding the distraction target.
