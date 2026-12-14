extends RefCounted
class_name SheetFrames

## Builds a SpriteFrames resource from a grid sprite sheet at runtime.
##
## Godot will import a sheet as one big texture. You can cheat with Hframes /
## Vframes on Sprite2D, but the moment you need named animations with their own
## speed, you end up in the SpriteFrames panel clicking "Add frames from sprite
## sheet" once per animation. This does the same thing in two lines.
##
## The AtlasTexture regions created here all share one texture, so this costs
## nothing extra in VRAM compared to the original PNG.

## One animation covering the whole grid, left to right, top to bottom.
static func from_grid(
	texture: Texture2D,
	columns: int,
	rows: int,
	anim_name: String = "default",
	fps: float = 12.0,
	loop: bool = true
) -> SpriteFrames:
	assert(columns > 0 and rows > 0, "columns and rows must be positive")
	var frames := SpriteFrames.new()
	if anim_name != "default":
		frames.remove_animation("default")
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)

	var cell := Vector2(
		float(texture.get_width()) / float(columns),
		float(texture.get_height()) / float(rows)
	)
	for y in rows:
		for x in columns:
			frames.add_frame(anim_name, _cell_texture(texture, Vector2(x, y), cell))
	return frames


## One animation per row: row 0 becomes anim_names[0], row 1 becomes
## anim_names[1], and so on. If anim_names is shorter than rows, the extra
## rows are named row_0, row_1, ...
static func from_rows(
	texture: Texture2D,
	columns: int,
	rows: int,
	anim_names: PackedStringArray = PackedStringArray(),
	fps: float = 12.0,
	loop: bool = true
) -> SpriteFrames:
	assert(columns > 0 and rows > 0, "columns and rows must be positive")
	var frames := SpriteFrames.new()
	frames.remove_animation("default")

	var cell := Vector2(
		float(texture.get_width()) / float(columns),
		float(texture.get_height()) / float(rows)
	)
	for y in rows:
		var name := anim_names[y] if y < anim_names.size() else "row_%d" % y
		frames.add_animation(name)
		frames.set_animation_speed(name, fps)
		frames.set_animation_loop(name, loop)
		for x in columns:
			frames.add_frame(name, _cell_texture(texture, Vector2(x, y), cell))
	return frames


## Frames from an explicit list of column indexes, for irregular sheets where
## one animation does not occupy a full row.
static func from_columns(
	texture: Texture2D,
	columns: int,
	rows: int,
	row: int,
	column_indexes: PackedInt32Array,
	anim_name: String = "default",
	fps: float = 12.0,
	loop: bool = true
) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if anim_name != "default":
		frames.remove_animation("default")
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)

	var cell := Vector2(
		float(texture.get_width()) / float(columns),
		float(texture.get_height()) / float(rows)
	)
	for x in column_indexes:
		frames.add_frame(anim_name, _cell_texture(texture, Vector2(x, row), cell))
	return frames


static func _cell_texture(texture: Texture2D, cell_index: Vector2, cell_size: Vector2) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = texture
	at.region = Rect2(cell_index * cell_size, cell_size)
	# Trim to the cell so a sheet with transparent padding does not bleed.
	at.filter_clip = true
	return at


## Pivot note: SpriteFrames has no per-frame pivot. Set the pivot once on the
## Sprite2D / AnimatedSprite2D Offset (bottom-centre of the feet for a grounded
## character) instead of nudging individual frames. That is what stops the
## "character bobs between frames" look.
