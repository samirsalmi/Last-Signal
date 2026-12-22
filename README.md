# Last Signal

A 2D side-scrolling run-and-gun for phones, made with **Godot 4.8** (Mobile renderer).

Rafi "Wrench", the junkyard mechanic, is drawn as small frame-by-frame pixel sprites (about 64 pixels tall), in the spirit of classic arcade run-and-guns. The first level is a greybox of plain blocks where he fights waves of Crawlers.

The game's design and roadmap are in [docs/PLAN.md](docs/PLAN.md).

## Running it

1. Open the folder in Godot 4.8 (Project Manager > Import > pick `project.godot`).
2. Press **F5**. Level 1 (the greybox) opens with Rafi at the start.

Controls:

- **Desktop:** A/D or the left/right arrow keys to run, Space (or K) to jump, J (or X) to fire; hold it to keep firing. Hold W or the up arrow to aim up (diagonally while running), and S or the down arrow in the air to shoot straight down. On the ground, hold S, the down arrow or C to lie prone: A/D crawl, fire shoots ahead, let go to stand; otherwise shots go ahead on the ground and diagonally down in the air. Next to an enemy (or a barricade), fire swings the wrench instead.
- **Phone (twin sticks):** the left stick (anywhere on the left half) only moves: slide it to run, flick it up to jump, hold it down to lie prone (lean it left or right to crawl, let go to stand). The right stick (anywhere on the right half) aims and fires: Rafi fires full auto while your thumb is down, in the direction it points, snapped to 8 ways (ahead, diagonal up, up, and in the air diagonal down and down; pointing back turns him around, so he can run one way and shoot the other). A JUMP button sits in the bottom-right corner too. Running while shooting plays the run-and-shoot frames. Lying prone, the right stick fires ahead whichever way it points (it still turns Rafi around). On desktop, clicking does the same, because mouse clicks are treated as touches.

### Web build

`export_presets.cfg` has a Web preset (single-threaded, so it needs no special server headers). With the Godot 4.8 web export templates installed, export with:

```
godot --headless --export-release "Web" build/web/index.html
```

Serve the `build/web` folder from any web server and open `index.html`. `build/` is ignored by git. The preset adds `web/head_include.html` to the page: a Full screen button (which also turns the phone to landscape where the browser allows it) and a note to turn the phone sideways when it is held upright.

## Screen setup

- Base resolution 640x360, landscape. The window opens at 1280x720 on desktop.
- Stretch mode `viewport` with fractional scaling and aspect `expand`: the game is drawn at 640x360 and scaled up to fill the screen, even when that isn't a whole number (whole-number scaling left the game small in a phone browser). Wider phones show a bit more of the level.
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
scenes/enemies/background_crawler.tscn   A far-away Crawler that leaps into the street
scenes/characters/rafi.tscn       Rafi: body, collision, AnimatedSprite2D
scenes/characters/rafi_cutout_rig.tscn   The old cutout rig (kept, unused)
scenes/levels/level1_greybox.tscn Level 1 as plain blocks, with waves from every side (main scene)
scenes/levels/test_level.tscn     Flat ground with endless Crawler waves
scenes/ui/touch_controls.tscn     Twin sticks (move, aim and fire) and a JUMP button
scripts/characters/rafi.gd        Running, jumping, firing and picking the animation
scripts/combat/bullet.gd          Flies straight and hits the first thing it touches
scripts/enemies/crawler.gd        Crawler: walk up, stop, shoot, get hit, die
scripts/levels/crawler_waves.gd   Test level: sends Crawlers in small groups, one group after another
scripts/levels/level1.gd          Level 1 greybox root
scripts/levels/grey_block.gd      A solid block (ground, building, wall) sized in the inspector
scripts/levels/greybox_decor.gd   Signs, the sewer hole, pillars (no collision)
scripts/levels/background_layer.gd   Far buildings that scroll slower than the street
scripts/levels/wave_trigger.gd    Starts a wave when Rafi first walks into its zone
scripts/levels/spawn_point.gd     Where and how a wave's Crawlers arrive
scripts/levels/level_exit.gd      The end of the level
scripts/levels/barricade.gd       A checkpoint barricade Rafi has to shoot down
scripts/levels/debris_burst.gd    Chunks and dust when something breaks
scripts/enemies/background_crawler.gd   Climbs a far wall, then leaps into the street
scripts/levels/test_level.gd      Draws the test ground
scripts/ui/touch_move_stick.gd    Left stick: move_left / move_right, flick up to jump, hold down for prone
scripts/ui/touch_aim_stick.gd     Right stick: aims in 8 directions and fires while held
scripts/ui/touch_button.gd        Round touch button that holds an input action
```

## Rafi's sprites

Rafi is an `AnimatedSprite2D` using `rafi_frames.tres`. Every frame was cut out of the six `rafi_v2_*.jpg` sheets in `assets/characters/rafi/source/` (movement, run, run-and-shoot, standing shots and melee, mid-air and run-up shots, prone), with the green removed and the edges made crisp. The older sheets stay there for reference.

Each sheet is scaled so a standing Rafi is 60 pixels tall. Upright frames sit on a 120x76 canvas and prone ones on 160x76, with the feet (or belly) on one line and the body centred, so switching animations never makes him jump. Every run row (plain and shooting) uses the same legs: the four clearly different leg poses of the movement sheet's 12-frame run, in stride order (foot lands, passes under the body, pushes off behind, knee comes through) and played twice (`rafi_legs.py`), scaled to match by head size. The leg farther from the camera is shaded darker, and it changes every four frames: in frames 0-3 the light (near) leg lands, in frames 4-7 the dark (far) one does, so the legs alternate. The upper body, arms and gun come from the 8-frame run sheets, joined at the belt (`rafi_run12.py`). The generated run sheets repeat the same two or three leg poses, so they couldn't be used as they were. The sprite's offset puts the feet at the node's origin. Facing left is `flip_h`.

| Animation | Frames | Speed (fps) | Loops |
|---|---|---|---|
| `idle` | 8 | 8 | yes |
| `run` | 8 (four leg poses, once per leg) | 14 | yes |
| `run_shoot_forward`, `run_shoot_diag_up`, `run_shoot_up`, `run_shoot_diag_down` | 8 each, same legs as `run` frame for frame, muzzle flash on every other frame | 14 | yes |
| `shoot_forward` | 4 (aim, fire, recoil, smoke) | 14 | no |
| `shoot_diag_up` | 3 (fire, hold, hold) | 14 | no |
| `shoot_up` | 4 (aim, fire, hold, hold) | 14 | no |
| `jump_rise` | 4 (push off, rising) | 14 | no |
| `jump_peak`, `jump_fall`, `jump_land` | 2, 3, 2 | 10, 12, 14 | no |
| `air_shoot_diag_down`, `air_shoot_down` | 4 each, legs tucked | 14 | no |
| `melee` | 6 (wind up, swing, impact on frame 3, follow through, recover) | 20 | no |
| `hit` | 3 | 12 | no |
| `death` | 8, ending flat on the ground | 10 | no |
| `go_prone`, `get_up` | 4 each | 22 | no |
| `prone_crawl` | 4 | 9 | yes (paused on frame 0 when still) |
| `prone_shoot` | 4 (aim, fire, recoil, settle) | 14 | no |

The controller in `rafi.gd` plays idle, run, the jump frames (by vertical speed) and the landing frame. Firing aims as the Controls section describes. Standing still, a shot plays its shooting frames and plants Rafi's feet for them. Running on the ground while firing switches to the matching run-and-shoot row (ahead, diagonally up, steeply up when the stick points straight up, or diagonally down at the hip), carrying on from the same frame of the stride, and a bullet leaves from the muzzle on every frame with a flash. In the air the air-shooting frames play (shots ahead and upward borrow the standing frames until there are mid-air ones). Holding down on the ground drops Rafi prone: his body box shrinks to a strip along the ground, he crawls slowly, fires ahead only, and stands up when down is let go (or jumps straight from the ground). When an enemy (or a barricade) is within reach in front of Rafi on the ground, firing swings the wrench (`melee`) instead; melee never has its own button. Reach is the `MeleeRange` area in front of him, and on the impact frame each thing in reach gets `take_hit()`. All frames come from the six `rafi_v2_*.jpg` sheets in `source/`, cut by `rafi_v2.py` (kept with the setup tools) to a 60 px tall standing Rafi.

Holding fire shoots every 0.14 s. Shots leave the gun on the flash frame of `shoot_forward` and `air_shoot_diag_down`. A jump can cut a ground shot short, so holding fire never pins Rafi down. A wrench hit counts as three bullets. Rafi runs at 130 px/s, and his animations play at 1.25x their listed speed (the sprite's `speed_scale`). He walks through enemies rather than bumping into them. When an enemy shot lands, Rafi plays `hit` and blinks for 0.8 s, during which further shots pass through. There are no lives yet.

### Replacing a frame

Each frame is its own PNG, for example `assets/characters/rafi/sprites/run/run_03.png`. To swap one, draw it on the same 120x76 canvas with the feet touching row 74 and the body centred on column 60, then save it over the old file. Godot re-imports it and the animation picks it up.

Godot creates a `.import` file next to each image (and `.uid` files next to scripts). Commit those; the `.godot/` cache folder is ignored.

## The Crawler

The first enemy, a walking gun turret a little taller than Rafi (78 px to his 64), sized so its gun fires at the height of his belt and lower chest. Its frames were cut the same way as Rafi's, at a size where its pixels match his. The walk comes from `crawler_walk_v2.jpg` and everything else from `crawler_sheet.jpg`. Every frame sits on a 170x94 canvas with the feet on row 91, centred on column 85. The art faces left; facing right is `flip_h`.

| Animation | Frames | Speed (fps) | Loops |
|---|---|---|---|
| `idle` | 4 | 6 | yes |
| `walk` | 6 | 10 | yes |
| `shoot_forward`, `shoot_diag_up` | 3 each (aim, fire, recover) | 12 | no |
| `hit` | 2 | 12 | no |
| `death` | 6, ending in a smoking wreck | 10 | no |

Like Rafi's, these play at 1.25x. `crawler.gd` walks toward Rafi (the node in the `player` group) and stops about 160 to 200 px away. From there it fires every 1.6 to 2.1 s, much slower than Rafi: straight ahead at his torso, which he can jump over, or diagonally up when he is in the air above and in front of it. It has 6 health: a bullet takes 1, the wrench takes 3. When it dies it leaves the `enemies` group, plays the death frames, keeps the wreck for 1 s and fades out. Its collision box is its real body, and Rafi's shots hit it there.

`crawler_waves.gd` (the `CrawlerWaves` node in the test level) sends groups of 2, 3, 2 and 4 Crawlers, then starts over. Each group walks in from just off screen, usually ahead of Rafi and every third one from behind. The next group comes 1.2 s after the last Crawler of the previous group is gone. Each Crawler further back in a group stops a bit further away, so a group lines up.

## Level 1 greybox

`level1_greybox.tscn` is the first level as plain coloured blocks, to test the layout and the waves before any art. It is about four screens long: a street with a sewer hole, a building whose upper floors stand over the street on two pillars (Rafi walks underneath), and an end wall with the exit in front of it. Far buildings scroll at 60% speed behind it.

Crawlers arrive from every side, in six ways (`SpawnPoint.kind`):

| Kind | How it arrives |
|---|---|
| `WALK` | On its feet: ahead, from behind, or off the roof (it walks off the edge and drops) |
| `FALL` | Drops in from above the screen |
| `SEWER` | Climbs up out of the ground at the marker, hidden behind the street until it is out |
| `WALL` | Walks head first down a wall, shooting at Rafi on the way, then steps off |
| `CEILING` | Hangs under a ceiling, crawls toward Rafi shooting at him, and drops when it is over him |
| `BACKGROUND` | Small and dark on a far building, climbs down, then leaps into the street and becomes a normal Crawler. It can't be hit before it lands |

Waves are set off by how far Rafi has got. Each `WaveTrigger` under `Waves` has a zone (`zone_x`, `width`); the first time Rafi walks into it, every `SpawnPoint` under that trigger sends its Crawlers (`count`, `delay`, `interval`, and `spread` to set each one further along than the last). The screen keeps scrolling: if Rafi runs on, the Crawlers he left behind chase him. Leave the triggers at the level's origin, so a spawn point's position is its place in the level, and drag the markers to move them. In the editor, trigger zones show as yellow strips and spawn points as labelled dots.

Rafi is only held back at special places, like a checkpoint or, later, a boss, and then by something in the level rather than on screen: a `Barricade` (under `Barricades`) blocks the street until he breaks it. Sandbags and scrap plates stand in for the art. His bullets (1 each) and wrench (3) wear it down; Crawler shots don't. It flashes and shakes when hit, cracks and loses its top rows as it weakens, and bursts into chunks and dust when it breaks. A bomb can use the same `take_hit` later. The greybox level has one, 20 hits strong, at x 2160, before the last wave at the end wall.

The level has five waves: two Crawlers ahead; two from the sewer and one from behind; two from the far building and one from the sky; two off the roof, one down the building's front and one along its ceiling; and at the end, two down the end wall, one from behind and one from the far building.

The blocks use `grey_block.gd`: the node's position is the block's top-left corner and `size` sets both the drawing and the collision.

A Crawler only stops to shoot when Rafi is about level with it. Higher up (on the roof) it keeps walking toward him, firing aimed shots on the way, and drops off the edge. On walls and ceilings it stops to fire aimed shots at the same slow rate. Off screen it always walks in rather than shooting from out of sight, and Crawlers standing close on the same floor push apart. A Crawler on a wall waits rather than climb over another one lower down.

### Top-view art for walls and ceilings

On walls, ceilings and the far buildings a Crawler is seen from above. Those frames come from `crawler_topview.jpg` and sit in `crawler_frames.tres` as `top_walk` (6 frames), `top_shoot` (3, the shot on the second) and `top_death` (4). They are sized like the side view (the shell's length matches the side view's shell width) and centred on the shell, front pointing up; the canvas is 108x194.

`crawler.gd` turns them to face where the Crawler is going: head down on a wall, head first along a ceiling. To shoot it turns to face Rafi and the bullet leaves from the muzzle flash (`MUZZLE_TOP`, 60 px ahead of the centre). It dies where it is with `top_death`. On a wall it is drawn on the wall's face (`top_inset`), with a hit area that reaches out past the face so Rafi's shots land; under a ceiling it hangs `top_ceiling_inset` below. If the top animations are ever removed, the turned side view comes back.

## The old cutout rig

Before the sprites, Rafi was a Skeleton2D cutout rig. Its scene (`scenes/characters/rafi_cutout_rig.tscn`), script (`scripts/characters/rafi_cutout.gd`) and part images (`assets/characters/rafi/parts/`) are kept for reference but aren't used by the game.
