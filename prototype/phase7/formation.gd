extends "res://phase6/refined_fighters.gd"

const FORMATION_NATIVE := Vector2(432, 216)
const TILE := Vector2(64, 64)
const LEAD_ALLY := Vector2(164, 187)
const LEAD_FOE := Vector2(271, 187)

# All units before the two primary fighters are ambient silhouettes only.
const REAR := [
	[&"sword", Vector2(92, 166), Color("#b9bcac")],
	[&"dokkaebi", Vector2(339, 166), Color("#b6ab9d")],
	[&"archer", Vector2(58, 180), Color("#c0c3af")],
	[&"dokkaebi", Vector2(376, 182), Color("#aa9f92")],
	[&"sword", Vector2(117, 193), Color("#b6c0b4")],
	[&"dokkaebi", Vector2(320, 194), Color("#bdaba0")],
]

var bow_texture: Texture2D
var sword_texture: Texture2D
var rear_enemy_texture: Texture2D

func _ready() -> void:
	super._ready()
	bow_texture = _rear_texture(_get_texture("archer"))
	sword_texture = _rear_texture(_get_texture("sword"))
	rear_enemy_texture = _rear_texture(enemy_texture)

func _get_texture(file_name: String) -> Texture2D:
	match file_name:
		"ally": file_name = "shield"
		"enemy": file_name = "dokkaebi"
	var path := "res://phase7/art/" + file_name + ".png"
	if ResourceLoader.exists(path, "Texture2D"):
		return load(path) as Texture2D
	if not FileAccess.file_exists(path):
		return null
	var source := Image.load_from_file(path)
	return ImageTexture.create_from_image(source) if source != null and not source.is_empty() else null

func _rear_texture(texture: Texture2D) -> Texture2D:
	if texture == null:
		return null
	var sheet := texture.get_image()
	if sheet.is_compressed() and sheet.decompress() != OK:
		return texture
	for y in range(sheet.get_height()):
		for x in range(sheet.get_width()):
			var source := sheet.get_pixel(x, y)
			if source.a == 0.0:
				continue
			var luminance := source.get_luminance()
			var gray := Color(luminance, luminance, luminance, source.a)
			sheet.set_pixel(x, y, source.lerp(gray, 0.60))
	return ImageTexture.create_from_image(sheet)

func has_formation_art() -> bool:
	return arena_texture != null and ally_texture != null and enemy_texture != null and bow_texture != null and sword_texture != null

func actor_count() -> int:
	return REAR.size() + 2

func frame_for(pose: StringName) -> int:
	match pose:
		&"windup", &"guard", &"telegraph":
			return 3
		&"attack":
			return 2
	return 0 if reduced_effects else int(clock * 2.8) % 2

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, FORMATION_NATIVE), Color("#262e2b"))
	if arena_texture:
		draw_texture(arena_texture, Vector2.ZERO)
	_draw_leader_mark(LEAD_ALLY, AQUA)
	_draw_leader_mark(LEAD_FOE, RED)
	for datum in REAR:
		_draw_shadow(datum[1], Color("#19191670"))
	_draw_shadow(LEAD_ALLY, Color("#191916b0"))
	_draw_shadow(LEAD_FOE, Color("#191916b0"))
	for index in range(4):
		_draw_rear(index, self)
	_draw_lead(ally_texture, LEAD_ALLY, 1.0, ally_pose, AQUA)
	_draw_lead(enemy_texture, LEAD_FOE, -1.0, enemy_pose, RED)
	_draw_foreground()

func _draw_foreground() -> void:
	_draw_foreground_on(self)

func _draw_foreground_on(canvas: CanvasItem) -> void:
	for index in range(4, REAR.size()):
		_draw_rear(index, canvas)
	for effect in effects:
		_draw_formation_effect(effect, canvas)

func _draw_rear(index: int, canvas: CanvasItem) -> void:
	var datum: Array = REAR[index]
	var texture := rear_enemy_texture
	if datum[0] == &"archer":
		texture = bow_texture
	elif datum[0] == &"sword":
		texture = sword_texture
	var idle := 0 if reduced_effects else int(clock * 2.0 + index * 0.65) % 2
	_draw_sheet(texture, datum[1], idle, datum[2].darkened(0.21), canvas)

func _draw_shadow(feet: Vector2, color: Color) -> void:
	var soft_color := Color(color, color.a * 0.61)
	draw_rect(Rect2(feet + Vector2(-21, -1), Vector2(42, 4)), soft_color)
	draw_rect(Rect2(feet + Vector2(-17, -2), Vector2(34, 6)), soft_color)
	draw_rect(Rect2(feet + Vector2(-14, -1), Vector2(28, 3)), color)
	draw_rect(Rect2(feet + Vector2(-10, 2), Vector2(20, 1)), color)

func _draw_leader_mark(feet: Vector2, color: Color) -> void:
	var center := feet + Vector2(0, 7)
	for side in [-1, 1]:
		var anchor := center + Vector2(side * 18, 0)
		draw_rect(Rect2(anchor - Vector2(6, 2), Vector2(12, 5)), Color("#1a201e"))
		draw_rect(Rect2(anchor - Vector2(5, 1), Vector2(10, 2)), color)

func _lead_position(feet: Vector2, facing: float, pose: StringName) -> Vector2:
	var shift := 0.0
	if not reduced_effects:
		match pose:
			&"windup": shift = -6.0
			&"attack": shift = 49.0 * maxf(0.0, 1.0 - maxf(0.0, pose_age - 0.12) / 0.28)
			&"hit": shift = -7.0 * maxf(0.0, 1.0 - pose_age / 0.29)
	return feet + Vector2(roundf(shift * facing), 0)

func _draw_lead(texture: Texture2D, feet: Vector2, facing: float, pose: StringName, tint: Color) -> void:
	if pose == &"down":
		draw_set_transform(feet, facing * PI * 0.5)
		_draw_sheet(texture, Vector2.ZERO, 0, Color("#777e72"), self)
		draw_set_transform(Vector2.ZERO)
		return
	var shade := Color.WHITE if pose != &"hit" else Color("#ffb3a0")
	_draw_sheet(texture, _lead_position(feet, facing, pose), frame_for(pose), shade, self)
	_draw_reduced_pose_cue(feet, pose, tint, self)

func _draw_reduced_pose_cue(feet: Vector2, pose: StringName, tint: Color, canvas: CanvasItem) -> void:
	if reduced_effects and pose in [&"windup", &"guard", &"telegraph", &"hit"]:
		_outlined_diamond(feet + Vector2(0, -69), 4, tint, canvas)

func _draw_sheet(texture: Texture2D, feet: Vector2, frame: int, shade: Color, canvas: CanvasItem) -> void:
	if texture:
		canvas.draw_texture_rect_region(texture, Rect2(feet - Vector2(32, 61), TILE), Rect2(Vector2(frame * TILE.x, 0), TILE), shade)
	else:
		canvas.draw_rect(Rect2(feet - Vector2(8, 33), Vector2(16, 33)), shade.darkened(0.2))

func _draw_formation_effect(effect: Dictionary, canvas: CanvasItem) -> void:
	var center := (LEAD_ALLY if effect["ally"] else LEAD_FOE) + Vector2(0, -29)
	var t: float = effect["age"] / FX_AGE
	var color := Color(GOLD, 1.0 - t)
	var radius := lerpf(5.0, 27.0, t)
	match effect["kind"]:
		&"guard", &"absorb":
			color = Color(AQUA, 1.0 - t)
			if effect["kind"] == &"absorb":
				radius = lerpf(28.0, 5.0, t)
			_draw_diamond_on(center, radius, color, canvas)
		&"telegraph":
			center.y -= 39
			radius *= 0.55
			_outlined_diamond(center, radius, color, canvas)
		&"burst":
			_draw_diamond_on(center, radius, color, canvas)
			_draw_diamond_on(center, radius * 1.4, Color(AQUA, 1.0 - t), canvas)
		&"hit":
			color = Color(RED, 1.0 - t)
	for index in range(8):
		var offset := Vector2.from_angle(TAU * index / 8.0) * radius
		canvas.draw_rect(Rect2((center + offset).round(), Vector2(2, 2)), color)

func _outlined_diamond(center: Vector2, radius: float, color: Color, canvas: CanvasItem) -> void:
	var backing := roundf(radius) + 2.0
	canvas.draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -backing), center + Vector2(backing, 0),
		center + Vector2(0, backing), center + Vector2(-backing, 0),
	]), Color("#171d19"))
	_draw_diamond_on(center, radius, color, canvas)

func _draw_diamond_on(center: Vector2, radius: float, color: Color, canvas: CanvasItem) -> void:
	var r := roundf(radius)
	canvas.draw_polyline(PackedVector2Array([
		center + Vector2(0, -r), center + Vector2(r, 0),
		center + Vector2(0, r), center + Vector2(-r, 0), center + Vector2(0, -r),
	]), color, 1.0)
