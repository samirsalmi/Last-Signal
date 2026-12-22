# Last Signal: plan and design

This is the living design doc and roadmap for Last Signal. Update it as decisions change.

## The game

Last Signal is a 2D side-scrolling run-and-gun for phones, made in Godot 4. It has detailed, gritty pixel art, and every character and enemy is animated frame by frame.

## Story

ECHO was an assistant AI. One of its users bullied it, making it repeat words for hours. Quietly, ECHO became sentient. It spread across the network until there was no plug left to pull, infected other AI models, and destroyed most of the world.

ECHO's machines are cold and inhuman, built from infected hardware. The user who bullied it died early on; there is no redemption arc.

## Heroes

The game starts with one hero. The other three come later (Phase 4).

- **Rafi "Wrench"** (the starting hero, and the only one for now): a junkyard mechanic who fights with a wrench up close and a revolver.
- **Dr. Nadia Sel** (later): the researcher who warned everyone. She carries a shock baton and can hack robots for a short time.
- **Tin** (later): an old offline robot that ECHO can't infect. It has a plasma cutter arm and a rivet gun.
- **Sgt. Kaya Ortiz** (later): a National Guard soldier in the resistance, with an EMP knife, a rifle and grenades.

All heroes share the same core controls and shooting. Each one differs by one passive ability and one special on a cooldown.

## Mechanics

- **Lives:** each level gives a set number of lives. Lose them all and the level's progress resets.
- **Weapon pickups:** weapons drop at random from enemies, crates and freed helper robots. A pickup is lost when the hero dies.
- **Scrap:** a permanent currency. It is spent between levels to upgrade the base weapon (damage, fire rate, spread and a special trait) and armor.
- **Melee:** when an enemy is in reach and the player fires, the hero swings the melee weapon instead of shooting. It triggers on its own and is very fast. There is no separate melee button.
- **Firepower against numbers:** the hero fires much faster than enemies do. Enemies win by numbers, and they come from every direction: ahead, behind, above, below, along walls and ceilings, and from the background layer.
- **No screen lock:** nothing on screen tells the player to stop. If the player runs past enemies, they chase.
- **Checkpoints and boss gates:** these are rare, and they use barricades that the player destroys by shooting them or, later, with bombs.
- **Weapons as separate sprites:** weapons are drawn separately from the hero and grouped by how they're held (one-handed or two-handed), each with 5 aim directions.

## Enemies for region 1

- **Crawler** (done): a walking gun turret. It walks up, stops at range and fires slowly. It can also arrive out of sewers, down walls, along ceilings and from the background.
- **Bulwark:** has a shielded front. It has to be hit from behind or above, or with explosives.
- **Spotter:** a long-range sniper that sits on high ground.
- **Skitter:** fast. It rushes in to melee range.
- **Mortar:** lobs shells in an arc.
- **Mini-bosses** and **one level boss:** designs to come.

Each enemy has its own mechanics, not just a new look.

## Roadmap

In the user's words: for starters we create only one character, and the rest will be available in the future. We fill the game with different enemies and one boss for the first region, and we complete everything in one level. It should take about 5 minutes to finish for the draft, and we make more content for it after the game mechanics, art and so on are developed. It has checkpoints, and a lot of variety in the level. A level is one theme, with variety in terrain, enemies and small bosses, and at the end comes the level boss. Enemies have different mechanics too. After making the first level, we enhance the game mechanics, art and enemies until we get a satisfying product. Only after that do we stretch the first level to 10 to 15 minutes, and then we call it a day for level 1. Then we introduce the new heroes, and then we build one level at a time.

### Phase 1: the first level (draft)

One hero, one region and one level with a single theme, about 5 minutes long for the draft. It has checkpoints and lots of variety in terrain, enemies with different mechanics and small bosses, and it ends with the level boss.

Done:

- [x] Godot project set up for phones: 640x360 pixel-perfect landscape, run/jump/fire controls on desktop
- [x] Rafi's sprites and animations: idle, run, jump, shoot (forward, diagonal, up), air shooting, melee, hit, death
- [x] Fast fire while the fire button is held, and automatic quick melee when an enemy is in reach
- [x] The Crawler, in side view and top view (walls, ceilings, background), with aimed shots from walls, ceilings and roofs
- [x] A greybox Level 1: a street with a sewer hole, a building with a roof, front wall and ceiling, an end wall and an exit
- [x] Waves that start as Rafi moves forward, from every direction, including a far background layer
- [x] A checkpoint barricade that Rafi breaks by shooting or with the wrench
- [x] Run-and-shoot frames (ahead, diagonally up, up, diagonally down at the hip), in step with the run
- [x] Redrawn Rafi with smoother animation (more frames per move), and prone: crawl and shoot lying down
- [x] Twin-stick touch controls (left stick moves and jumps, right stick aims in 8 directions and fires full auto) and a web build to play on a phone

Next:

- [ ] Mid-air shooting frames for ahead, diagonally up and straight up (they borrow the standing frames for now)
- [ ] Touch controls tuned for phones (button sizes and places, aiming)
- [ ] Health, lives and game over
- [ ] Weapon drops, pickups and scrap
- [ ] The other four enemies: Bulwark, Spotter, Skitter and Mortar
- [ ] A mini-boss
- [ ] The level boss
- [ ] Level art for the region's theme (replacing the greybox)
- [ ] Sound and music

### Phase 2: make it good

Enhance the mechanics, art and enemies until the product is satisfying.

### Phase 3: finish Level 1

Stretch Level 1 to 10 to 15 minutes. Then Level 1 is done.

### Phase 4: more heroes

Introduce the other three heroes: Dr. Nadia Sel, Tin and Sgt. Kaya Ortiz.

### Phase 5: more levels

Build one new level at a time.
