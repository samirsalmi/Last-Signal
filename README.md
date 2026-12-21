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
assets/characters/rafi/parts/   Rafi's 16 body-part images used by the rig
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
│           └─ UpperArmFront ─ ForearmFront ─ HandFront (+ HandSpare, hidden)
└─ AnimationPlayer (RESET, idle, walk)
```

Each body part is a Sprite2D sitting under its Bone2D, so it follows the bone when the bone rotates. The animations only key bone rotations (plus the hip's height), never the sprites, so swapping an image doesn't touch the animations. Draw order is set with each part's **Z Index**, following the full-body reference on the sheet: the fist arm hangs in front of the body, the gun arm's upper arm sits behind the overalls bib, and the far leg is behind the near leg.

### The part images

`assets/characters/rafi/parts/` holds the 16 images the rig uses. They were cut out of `assets/characters/rafi/source/rafi_parts_sheet_v2.png` (the earlier sheet is kept next to it; Godot ignores that folder).

The pieces on the sheet were not drawn at one common scale, so each piece was resized on its own to match the full-body reference figure in the sheet's top-right cell, and every joint was placed where it sits on that figure.

| File | Part | Joint it turns around |
|---|---|---|
| `head.png` | Head with cap | neck |
| `torso.png` | Chest with overalls bib | waist |
| `pelvis.png` | Waist with tool belt | the hip bone itself |
| `upper_arm_front.png`, `upper_arm_back.png` | Upper arms (sleeves) | shoulder |
| `forearm_front.png`, `forearm_back.png` | Forearms | elbow |
| `hand_front.png` | Gloved hand holding the revolver | wrist |
| `hand_back.png` | Gloved fist | wrist |
| `hand_spare.png` | Open gloved hand, hidden until needed | wrist |
| `thigh_front.png`, `thigh_back.png` | Thighs | hip joint |
| `shin_front.png`, `shin_back.png` | Shins | knee |
| `boot_front.png`, `boot_back.png` | Boots with the pant cuff | ankle |

"Front" and "back" follow the rows of the parts sheet. The sheet has no separate back shin or back boot, so `shin_back.png` and `boot_back.png` are darker copies of the front ones. The back forearm and the fist are turned slightly in the scene (their Sprite2D **Rotation**) so the arm hangs like it does on the reference. The torso keeps the navy sleeve stub from the sheet; the fist arm's upper arm covers it.

Rafi is about 323 pixels tall in the art and about 81 game pixels tall on screen.

### Swapping in new art

1. Export the new part as a PNG with a transparent background, facing right, at the same size as the file it replaces.
2. Save it over the old file with the **same name** in `assets/characters/rafi/parts/`. Godot re-imports it when you switch back to the editor, and the rig picks it up with no other changes.
3. If the joint sits somewhere else in the new drawing, open `scenes/characters/rafi.tscn`, select the part's Sprite2D (for example `ThighFrontPart`) and change **Offset** in the Inspector until the joint sits on the bone's origin. Rotating the bone in the editor is a quick way to check.
4. If the proportions change, move the bones to the new joints, then select `Skeleton2D` and use **Skeleton2D > Overwrite Rest Pose** in the toolbar above the 2D view. The `Hip:position` keys in the RESET, idle and walk animations set how high the hip sits so the boots touch the ground; adjust them if the legs get longer or shorter.

If you'd rather keep different file names, drag the new image onto the Sprite2D's **Texture** slot in the Inspector instead of overwriting the file.

Godot creates a `.import` file next to each image (and `.uid` files next to scripts). Commit those; the `.godot/` cache folder is ignored.
