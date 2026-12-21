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
assets/characters/rafi/parts/   Rafi's 14 body-part images used by the rig
assets/characters/rafi/source/  The original parts sheet (ignored by Godot)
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
│        ├─ ThighBack ─ LowerLegBack
│        ├─ ThighFront ─ LowerLegFront
│        └─ Torso ─ TorsoPart
│           ├─ UpperArmBack ─ ForearmBack ─ HandBack
│           ├─ Head ─ HeadPart
│           └─ UpperArmFront ─ ForearmFront ─ HandFront (+ HandSpare, hidden)
└─ AnimationPlayer (RESET, idle, walk)
```

Each body part is a Sprite2D sitting under its Bone2D, so it follows the bone when the bone rotates. The animations only key bone rotations (plus the hip's height), never the sprites, so swapping an image doesn't touch the animations. Draw order is set with each part's **Z Index**: the back arm and back leg sit behind the body, the front arm in front of everything.

### The part images

`assets/characters/rafi/parts/` holds the 14 parts the rig uses, cut out of the parts sheet in `assets/characters/rafi/source/rafi_parts_sheet.jpg` (kept as the original; Godot ignores that folder).

| File | Part | Joint it turns around |
|---|---|---|
| `head.png` | Head with cap | neck |
| `torso.png` | Chest with overalls bib | waist |
| `pelvis.png` | Waist with tool belt | the hip bone itself |
| `upper_arm_front.png`, `upper_arm_back.png` | Upper arms | shoulder |
| `forearm_front.png`, `forearm_back.png` | Forearms | elbow |
| `hand_front.png` | Gloved hand holding the revolver | wrist |
| `hand_back.png` | Gloved fist | wrist |
| `hand_spare.png` | Open gloved hand, hidden until needed | wrist |
| `thigh_front.png`, `thigh_back.png` | Thighs | hip joint |
| `lower_leg_front.png`, `lower_leg_back.png` | Shin with the boot attached | knee |

"Front" is the side nearer the camera. For now the boots are part of the lower legs, so the ankles don't bend. Separate boots can be added later as their own bones under the lower legs. The torso still has the short sleeve stubs from the sheet; the front one is covered by the front upper arm, and the back one reads as the far shoulder.

All parts are drawn facing right, with limbs hanging straight down, at about 4x game size (Rafi is about 300 pixels tall in the art and about 76 game pixels tall on screen). The two forearms and the fist were turned upright when they were cut out, since the sheet has them lying sideways.

### Swapping in new art

1. Export the new part as a PNG with a transparent background, facing right, at the same size as the file it replaces.
2. Save it over the old file with the **same name** in `assets/characters/rafi/parts/`. Godot re-imports it when you switch back to the editor, and the rig picks it up with no other changes.
3. If the joint sits somewhere else in the new drawing, open `scenes/characters/rafi.tscn`, select the part's Sprite2D (for example `ThighFrontPart`) and change **Offset** in the Inspector until the joint sits on the bone's origin. Rotating the bone in the editor is a quick way to check.
4. If the proportions change, move the bones to the new joints, then select `Skeleton2D` and use **Skeleton2D > Overwrite Rest Pose** in the toolbar above the 2D view. The `Hip:position` keys in the RESET, idle and walk animations set how high the hip sits so the boots touch the ground; adjust them if the legs get longer or shorter.

If you'd rather keep different file names, drag the new image onto the Sprite2D's **Texture** slot in the Inspector instead of overwriting the file.

Godot creates a `.import` file next to each image (and `.uid` files next to scripts). Commit those; the `.godot/` cache folder is ignored.
