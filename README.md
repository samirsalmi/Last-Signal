# Last Signal

A 2D side-scrolling run-and-gun for phones, made with **Godot 4.8** (Mobile renderer).

The first milestone is small: Rafi "Wrench", the junkyard mechanic, walks left and right on flat ground. Rafi is a cutout rig (separate body-part images on a Skeleton2D), currently drawn with placeholder shapes until the real art is ready.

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
assets/characters/rafi/parts/   Rafi's 14 body-part images (placeholders for now)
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
│        ├─ Torso ─ TorsoPart
│        │  ├─ UpperArmBack ─ ForearmBack
│        │  ├─ Head ─ HeadPart
│        │  └─ UpperArmFront ─ ForearmFront (+ HandSpare, hidden)
│        └─ ThighFront ─ ShinFront ─ BootFront
└─ AnimationPlayer (RESET, idle, walk)
```

Each body part is a Sprite2D sitting under its Bone2D, so it follows the bone when the bone rotates. The animations only key bone rotations (plus the hip's height), never the sprites, so swapping the images doesn't touch the animations.

### The 14 part images

All in `assets/characters/rafi/parts/`:

| File | Part | Pivot (joint) |
|---|---|---|
| `head.png` | Head | bottom center (neck) |
| `torso.png` | Torso | bottom center (waist) |
| `pelvis.png` | Pelvis | center (hip) |
| `upper_arm_front.png`, `upper_arm_back.png` | Upper arms | top center (shoulder) |
| `forearm_front.png`, `forearm_back.png` | Forearm with hand | top center (elbow) |
| `thigh_front.png`, `thigh_back.png` | Thighs | top center (hip joint) |
| `shin_front.png`, `shin_back.png` | Shins | top center (knee) |
| `boot_front.png`, `boot_back.png` | Boots | top, near the heel (ankle) |
| `hand_spare.png` | Spare hand (hidden until needed) | wrist |

"Front" is the side nearer the camera, "back" the far side. Back parts are drawn behind the body, front parts in front of it.

### Swapping in the real art

1. Draw Rafi **facing right**, with each part on a transparent background, exported as PNG.
2. Draw at **4x** game size: Rafi is about 75 game pixels tall, so about 300 pixels tall in the art. The `Visual` node scales everything by 0.25, which keeps the parts sharp on phone screens.
3. Save each part over the placeholder with the **same file name** in `assets/characters/rafi/parts/`. Godot re-imports it when you switch back to the editor, and the rig picks it up with no other changes.
4. Open `scenes/characters/rafi.tscn` and line each part up with its joint. Select the part's Sprite2D (for example `ThighFrontPart`) and change **Offset** in the Inspector until the joint in the drawing sits on the bone's origin. Rotating the bone in the editor is a quick way to check the pivot.
5. If Rafi's proportions differ from the placeholder, move the bones to the real joints. Then select `Skeleton2D` and use **Skeleton2D > Overwrite Rest Pose** in the toolbar above the 2D view. If you move `Hip`, also update the `Hip:position` keys in the RESET, idle and walk animations, since they set the hip height.

If you'd rather keep different file names, drag the new image onto the Sprite2D's **Texture** slot in the Inspector instead of overwriting the file.

Godot creates a `.import` file next to each image (and `.uid` files next to scripts). Commit those; the `.godot/` cache folder is ignored.
