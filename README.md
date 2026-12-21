# Last Signal

A 2D side-scrolling run-and-gun for phones, made with **Godot 4.8** (Mobile renderer).

Rafi "Wrench", the junkyard mechanic, is drawn as small frame-by-frame pixel sprites (about 64 pixels tall), in the spirit of classic arcade run-and-guns. The test level lets him run, jump and fire.

## Running it

1. Open the folder in Godot 4.8 (Project Manager > Import > pick `project.godot`).
2. Press **F5**. The test level opens with Rafi standing on the ground.

Controls:

- **Desktop:** A/D or the left/right arrow keys to run, Space (or W) to jump, J (or X) to fire forward. In the air it shoots diagonally down. Next to an enemy, fire swings the wrench instead. Two Crawlers wait to the right.
- **Phone:** put your left thumb anywhere on the left half of the screen and slide it left or right to run. Jumping and firing have no touch buttons yet. On desktop, clicking and dragging on the left half does the same, because mouse clicks are treated as touches.

The right half of the screen is left free for the planned aim-and-shoot thumb.

## Screen setup

- Base resolution 640x360, landscape. The window opens at 1280x720 on desktop.
- Stretch mode `viewport` with integer scaling and aspect `expand`: the game is drawn at 640x360 and scaled up by a whole number (3x on a 1080p phone), so pixels stay square and sharp. Wider phones show a bit more of the level.
- Textures use nearest filtering, and 2D transforms snap to whole pixels.
- Orientation is sensor landscape (either way up).

## Project layout

```
assets/characters/rafi/sprites/   Rafi's sprite frames, one folder per animation
assets/characters/rafi/sprites/rafi_frames.tres   SpriteFrames with all animations
assets/characters/rafi/source/    The original sheets and drawings (ignored by Godot)
assets/characters/rafi/parts/     Body parts of the old cutout rig (kept, unused)
assets/characters/crawler/sprites/   Crawler frames and crawler_frames.tres
assets/characters/crawler/source/    The Crawler's sheet and concept (ignored by Godot)
scenes/combat/bullet.tscn         A shot, used by Rafi and enemies
scenes/enemies/crawler.tscn       The Crawler enemy
scenes/characters/rafi.tscn       Rafi: body, collision, AnimatedSprite2D
scenes/characters/rafi_cutout_rig.tscn   The old cutout rig (kept, unused)
scenes/levels/test_level.tscn     Flat ground, camera, touch controls (main scene)
scenes/ui/touch_controls.tscn     Left-thumb run stick
scripts/characters/rafi.gd        Running, jumping, firing and picking the animation
scripts/combat/bullet.gd          Flies straight and hits the first thing it touches
scripts/enemies/crawler.gd        Crawler: walk up, stop, shoot, get hit, die
scripts/levels/test_level.gd      Draws the test ground
scripts/ui/touch_move_stick.gd    Touch stick that presses move_left / move_right
```

## Rafi's sprites

Rafi is an `AnimatedSprite2D` using `rafi_frames.tres`. Every frame was cut out of the sheets in `assets/characters/rafi/source/`, with the green removed and the edges made crisp: idle and death from `rafi_sheet1_idle_run.jpg` and `rafi_sheet4_melee_hit_death.jpg`, shooting from `rafi_sheet2_shoot.jpg`, air shooting from `rafi_sheet3_jump.jpg`, and run, jump and melee from the redrawn `rafi_fix_run.jpg`, `rafi_fix_jump.jpg` and `rafi_fix_melee.jpg`. In all of them the revolver is in Rafi's near hand (the wrench takes that hand during melee).

The sheets came at slightly different scales, so each sheet was resized to match the others by head size, with Rafi about 64 pixels tall standing. Every frame sits on the same 120x76 canvas with the feet on one line and the body centred, so switching animations never makes him jump. The sprite's offset puts the feet at the node's origin. Facing left is `flip_h`.

| Animation | Frames | Speed (fps) | Loops |
|---|---|---|---|
| `idle` | 4 | 6 | yes |
| `run` | 8 | 12 | yes |
| `shoot_forward`, `shoot_diag_up`, `shoot_up` | 3 each (aim, fire, recover) | 12 | no |
| `jump_rise` | 2 (crouch, rise) | 12 | no |
| `jump_peak`, `jump_fall`, `jump_land` | 1 each | | no |
| `air_shoot_diag_down`, `air_shoot_down` | 3 each | 12 | no |
| `melee` | 4 (short wind-up, longer impact) | about 0.22 s in total | no |
| `hit` | 2 | 10 | no |
| `death` | 6 | 8 | no |

The controller in `rafi.gd` plays idle, run, the jump frames (by vertical speed) and the landing frame. The fire button shoots (`shoot_forward` on the ground, `air_shoot_diag_down` in the air), except when an enemy is within reach in front of Rafi on the ground: then he swings the wrench (`melee`) instead. Melee never has its own button. Reach is the `MeleeRange` area in front of him; anything in the `enemies` group inside it counts, and on the impact frame each one gets `take_hit()` if it has it. Firing or swinging on the ground plants Rafi's feet for those few frames, since there's no separate upper body yet. The other animations are in the SpriteFrames, ready to be wired up.

Shots leave the gun on the flash frame of `shoot_forward` and `air_shoot_diag_down`. A wrench hit counts as two bullets. When an enemy shot lands, Rafi plays `hit` and blinks for 0.8 s, during which further shots pass through. There are no lives yet.

### Replacing a frame

Each frame is its own PNG, for example `assets/characters/rafi/sprites/run/run_03.png`. To swap one, draw it on the same 120x76 canvas with the feet touching row 74 and the body centred on column 60, then save it over the old file. Godot re-imports it and the animation picks it up.

Godot creates a `.import` file next to each image (and `.uid` files next to scripts). Commit those; the `.godot/` cache folder is ignored.

## The Crawler

The first enemy, a small walking gun turret about half Rafi's height. Its frames were cut from `crawler_sheet.jpg` the same way as Rafi's and sit on a 70x40 canvas with the feet on row 38, centred on column 35. The art faces left; facing right is `flip_h`.

| Animation | Frames | Speed (fps) | Loops |
|---|---|---|---|
| `idle` | 4 | 6 | yes |
| `walk` | 6 | 10 | yes |
| `shoot_forward`, `shoot_diag_up` | 3 each (aim, fire, recover) | 12 | no |
| `hit` | 2 | 12 | no |
| `death` | 6, ending in a smoking wreck | 10 | no |

`crawler.gd` walks toward Rafi (the node in the `player` group) and stops 140 px away. From there it fires every 1.2 s: straight ahead at knee height, which Rafi can jump over, or diagonally up when he is in the air above and in front of it. It has 4 health: a bullet takes 1, the wrench takes 2. When it dies it leaves the `enemies` group, stops blocking, plays the death frames, keeps the wreck for 1 s and fades out.

Rafi's gun fires at chest height, above a Crawler's head. Until Rafi has a crouching shot, the Crawler's `Hurtbox` area reaches up to his gun line so that his shots count. The body that Rafi bumps into and can stand on is only the Crawler's real size.

## The old cutout rig

Before the sprites, Rafi was a Skeleton2D cutout rig. Its scene (`scenes/characters/rafi_cutout_rig.tscn`), script (`scripts/characters/rafi_cutout.gd`) and part images (`assets/characters/rafi/parts/`) are kept for reference but aren't used by the game.
