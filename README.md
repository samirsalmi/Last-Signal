# Last Signal

A 2D side-scrolling run-and-gun for phones, made with **Godot 4.8** (Mobile renderer).

The first milestone is small: Rafi "Wrench", the junkyard mechanic, walks left and right on flat ground. Rafi is a cutout rig: separate body-part images on a Skeleton2D, animated with an AnimationPlayer.

## Running it

1. Open the folder in Godot 4.8 (Project Manager > Import > pick `project.godot`).
2. Press **F5**. The test level opens with Rafi standing on the ground.

Controls:

- **Desktop:** A/D or the left/right arrow keys.
- **Phone:** put your left thumb anywhere on the left half of the screen and slide it left or right. On desktop, clicking and dragging on the left half does the same, because mouse clicks are treated as touches.

The right half of the screen is left free for the planned aim-and-shoot thumb.

## Screen setup

- Base resolution 640x360, landscape. The window opens at 1280x720 on desktop.
- Stretch mode `canvas_items` with aspect `expand`, so wider phones show a bit more of the level instead of black bars.
- Orientation is sensor landscape (either way up).

## Project layout

```
assets/characters/rafi/parts/   Rafi's 15 body-part images used by the rig
assets/characters/rafi/source/  The original parts sheets (ignored by Godot)
scenes/characters/rafi.tscn     Rafi: body, rig, animations
scenes/levels/test_level.tscn   Flat ground, camera, touch controls (main scene)
scenes/ui/touch_controls.tscn   Left-thumb walk stick
scripts/characters/rafi.gd      Walking, facing and animation switching
scripts/levels/test_level.gd    Draws the test ground
scripts/ui/touch_move_stick.gd  Touch stick that presses move_left / move_right
```

## Rafi's rig

```
Rafi (CharacterBody2D)
├─ CollisionShape2D
├─ Visual (Node2D, scale 0.25; its x sign is the facing direction)
│  └─ Skeleton2D
│     └─ Hip ─ Pelvis
│        ├─ ThighBack ─ ShinBack ─ BootBack
│        ├─ ThighFront ─ ShinFront ─ BootFront
│        └─ Torso ─ TorsoPart
│           ├─ UpperArmBack ─ ForearmBack ─ HandBack
│           ├─ Head ─ HeadPart
│           └─ UpperArmFront ─ ForearmFront ─ HandFront
└─ AnimationPlayer (RESET, idle, walk)
```

Each body part is a Sprite2D sitting under its Bone2D, so it follows the bone when the bone rotates. The animations only key bone rotations (plus the hip's height), never the sprites, so swapping an image doesn't touch the animations. Draw order is set with each part's **Z Index**.

### Where the parts come from

The 15 images in `assets/characters/rafi/parts/` were cut out of one intact drawing, `assets/characters/rafi/source/rafi_side_v4.jpg`: Rafi in side view, facing right, mid-stride, gun held forward. Every part keeps its exact size and position from that drawing, so the rest pose (the RESET animation) is the drawing itself. (The earlier sheets in the same folder are kept but no longer used. Godot ignores that folder.)

How the joints stay hidden:

- No outline was added along any cut.
- The part that sits underneath at a joint is extended past the joint with a rounded end, filled with its own colours, so a turning joint never opens a gap. The part on top covers it: the collar covers the neck, the torso covers the back shoulder, the sleeve cuffs cover the elbows, the gloves cover the wrists, the pelvis covers the hips, the thighs cover the knees, and the trouser hems cover the boots.
- Each thigh turns under a rounded hip, so nothing square swings out from under the belt. The tool pouch and its wrenches belong to the pelvis and hang over the near thigh.
- Pivots sit at the real joint centres.

"Front" parts are the near side (the gun arm and the leg stepping back in the drawing); "back" parts are the far side and are drawn about 12% darker.

| File | Part | Joint it turns around |
|---|---|---|
| `head.png` | Head with cap | neck |
| `torso.png` | Chest with overalls bib | waist |
| `pelvis.png` | Belt, tool pouch, top of the trousers | the hip bone itself |
| `upper_arm_front.png`, `upper_arm_back.png` | Upper arms | shoulder |
| `forearm_front.png`, `forearm_back.png` | Forearms | elbow |
| `hand_front.png` | Gloved hand holding the revolver | wrist |
| `hand_back.png` | Gloved fist | wrist |
| `thigh_front.png`, `thigh_back.png` | Thighs | hip |
| `shin_front.png`, `shin_back.png` | Shins with the trouser hem | knee |
| `boot_front.png`, `boot_back.png` | Boots | ankle |

### Animations

- **walk:** a run-and-gun walk. The gun arm stays level with only a small bob, the far arm swings, and the legs take full strides. The hip height is fitted frame by frame so a boot is always on the ground.
- **idle:** feet under the body and the gun arm lowered a little.

Rafi is about 322 pixels tall in the art and about 80 game pixels tall on screen.

### Swapping in new art

1. Export the new part as a PNG with a transparent background, facing right, at the same size as the file it replaces.
2. Save it over the old file with the **same name** in `assets/characters/rafi/parts/`. Godot re-imports it when you switch back to the editor, and the rig picks it up with no other changes.
3. If the joint sits somewhere else in the new drawing, open `scenes/characters/rafi.tscn`, select the part's Sprite2D (for example `ThighFrontPart`) and change **Offset** in the Inspector until the joint sits on the bone's origin. Rotating the bone in the editor is a quick way to check.
4. If the proportions change, move the bones to the new joints, then select `Skeleton2D` and use **Skeleton2D > Overwrite Rest Pose** in the toolbar above the 2D view. The `Hip:position` keys in the RESET, idle and walk animations set how high the hip sits so the boots touch the ground; adjust them if the legs get longer or shorter.

If you'd rather keep different file names, drag the new image onto the Sprite2D's **Texture** slot in the Inspector instead of overwriting the file.

Godot creates a `.import` file next to each image (and `.uid` files next to scripts). Commit those; the `.godot/` cache folder is ignored.
