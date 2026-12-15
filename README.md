# sprite-sheet-toolkit

Small, dependency-free helpers for people who work with 2D sprite sheets in Godot 4 and Unity:
build animation frames from a grid sheet in code, and play them without an Animator.

Two problems this solves, both of which are usually spent on the wrong thing:

1. Slicing a sheet by hand and then re-slicing it every time the art changes.
2. Frames that look "jittery" — which is almost never a slicing bug, it is a pivot bug.

![Sprite sheet workbench](01-workbench.png)

![Before and after: pivot fixed, no jitter](04-before-after.png)

## What's here

| File | What it does |
| --- | --- |
| `sheet_frames.gd` | Godot 4: builds a `SpriteFrames` resource from a grid sheet at runtime — one animation from the whole grid, one animation per row, or an explicit list of columns. |
| `Flipbook.cs` | Unity: plays a `Sprite[]` on a `SpriteRenderer` with no Animator, no Animator Controller, no state machine. |

## The two things that actually go wrong

Blurry frames, animation that plays once and stops, characters that float or sink, frames
offset by one cell — none of these are slicing bugs:

- **Blurry** → the texture importer still has filtering on. Turn Filter off, Mipmaps off, and set the project default texture filter to Nearest for pixel art.
- **Plays once** → in Godot the per-animation `Loop` toggle in the SpriteFrames panel is off. In Unity it's `Loop Time` on the `.anim` clip asset, not on the Animator.
- **Floats / sinks** → the pivot sits at the frame centre instead of the feet. Set it once and apply it to every frame in the animation.
- **Off by one cell** → the grid isn't exactly divisible, or there is padding between cells. Check that width ÷ columns and height ÷ rows are both whole numbers.

## Using the Godot helper

```gdscript
var tex := preload("res://art/hero.png") as Texture2D
$AnimatedSprite2D.sprite_frames = SheetFrames.from_grid(tex, 4, 2, "idle", 10.0)
$AnimatedSprite2D.play("idle")
```

## Using the Unity helper

Drop `Flipbook.cs` on a GameObject with a `SpriteRenderer`, slice the sheet with
Sprite Mode: Multiple, assign the sprites into `frames`, set `fps`. No Animator required,
which is the point: an Animator for a four-frame idle is a lot of machinery.

## Slicing the sheet in the first place

These scripts assume you already have frames or a clean grid. If you only have one flat PNG
and need to cut it, set pivots per frame, tag animations and export the frames plus a JSON
manifest, there is a browser tool that does it locally without uploading anything:

**https://www.spritedev.dpdns.org** — grid slicing, per-frame pivot, collision shapes,
frame ZIP / Atlas JSON / LibGDX export out of the box, engine packs for Godot 4, Unity,
Phaser, Defold, Cocos, GameMaker and Construct 3. Free tier covers 64 frames, no signup.

Not required for these scripts — they work on any already-sliced sheet.

## Licence

MIT. Use it in commercial projects, no attribution needed.

Not affiliated with Unity Technologies or the Godot Foundation. "Unity" and "Godot" are
trademarks of their respective owners, used here only to describe compatibility.
