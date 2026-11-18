extends "res://phase4/fighters.gd"

const SIZE := Vector2(450, 180)
const FRAME := Vector2(64, 64)
const ACTOR_SCALE := 1.75
const PIXEL_ALLY_FEET := Vector2(128, 151)
const PIXEL_ENEMY_FEET := Vector2(322, 151)
const FX_AGE := 0.55
const GOLD := Color("#ffdb87")
const AQUA := Color("#9ce9d0")
const RED := Color("#f5aa86")

var arena_texture: Texture2D
var ally_texture: Texture2D
var enemy_texture: Texture2D
var ally_pose: StringName = &"idle"
var enemy_pose: StringName = &"idle"
var reduced_effects := false
var pose_age := 0.0
var clock := 0.0
var effects: Array[Dictionary] = []

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arena_texture = _get_texture("arena")
	ally_texture = _get_texture("ally")
	enemy_texture = _get_texture("enemy")

func _get_texture(file_name: String) -> Texture2D:
	var path := "res://phase5/art/" + file_name + ".png"
	if ResourceLoader.exists(path, "Texture2D"):
		return load(path) as Texture2D
	# Standalone source launch can read the PNG before the editor imports it.
	if FileAccess.file_exists(path):
		var image := Image.load_from_file(path)
		if image != null and not image.is_empty():
			return ImageTexture.create_from_image(image)
	return null

func set_pose(ally: StringName, enemy: StringName) -> void:
	ally_pose = ally
	enemy_pose = enemy
	pose_age = 0.0
	queue_redraw()

func play_effect(kind: StringName, target_is_ally: bool) -> void:
	if reduced_effects:
		return
	effects.append({"kind": kind, "ally": target_is_ally, "age": 0.0})
	queue_redraw()

func effect_count() -> int:
	return effects.size()

func set_reduced_effects(enabled: bool) -> void:
	reduced_effects = enabled
	if reduced_effects:
		effects.clear()
	queue_redraw()

func reset_visuals() -> void:
	effects.clear()
	clock = 0.0
	set_pose(&"idle", &"idle")

func _process(delta: float) -> void:
	if reduced_effects:
		return
	clock += delta
	pose_age += delta
	for index in range(effects.size() - 1, -1, -1):
		effects[index]["age"] += delta
		if effects[index]["age"] >= FX_AGE:
			effects.remove_at(index)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#2a3530"))
	if arena_texture:
		draw_texture(arena_texture, Vector2.ZERO)
	_draw_actor(ally_texture, PIXEL_ALLY_FEET, 1.0, ally_pose, AQUA)
	_draw_actor(enemy_texture, PIXEL_ENEMY_FEET, -1.0, enemy_pose, RED)
	for effect in effects:
		_draw_pixel_effect(effect)

func _draw_actor(texture: Texture2D, feet: Vector2, facing: float, pose: StringName, color: Color) -> void:
	var frame := int(clock * 2.8) % 2 if not reduced_effects else 0
	var offset := Vector2.ZERO
	var tint := Color.WHITE
	match pose:
		&"attack":
			frame = 2
			if not reduced_effects:
				offset.x = facing * roundf(27.0 * sin(PI * clampf(pose_age / 0.45, 0.0, 1.0)))
		&"guard", &"telegraph":
			frame = 3
		&"hit":
			tint = Color("#ffd2be")
			if not reduced_effects:
				offset.x = -facing * roundf(8.0 * maxf(0.0, 1.0 - pose_age / 0.3))
		&"down":
			tint = Color("#949f95")
	if pose == &"down":
		draw_set_transform(feet + Vector2(0, -10), facing * 1.3)
	else:
		draw_set_transform(feet + offset)
	if texture:
		var dest := Rect2(Vector2(-FRAME.x / 2.0, -FRAME.y + 2) * ACTOR_SCALE, FRAME * ACTOR_SCALE)
		draw_texture_rect_region(texture, dest, Rect2(Vector2(frame * FRAME.x, 0), FRAME), tint)
	else:
		draw_rect(Rect2(-9, -39, 18, 37), color * tint)
	draw_set_transform(Vector2.ZERO)
	if reduced_effects and pose in [&"guard", &"telegraph", &"hit"]:
		var marker := feet + Vector2(0, -99)
		var marker_color := GOLD if pose == &"telegraph" else color
		_diamond(marker, 5, marker_color)

func _draw_pixel_effect(effect: Dictionary) -> void:
	var feet := PIXEL_ALLY_FEET if effect["ally"] else PIXEL_ENEMY_FEET
	var center := feet + Vector2(0, -51)
	var t: float = effect["age"] / FX_AGE
	var color := Color(GOLD, 1.0 - t)
	var radius := roundf(10.0 + 22.0 * t)
	match effect["kind"]:
		&"guard", &"absorb":
			color = Color(AQUA, 1.0 - t)
			if effect["kind"] == &"absorb":
				radius = roundf(27.0 - 18.0 * t)
			_diamond(center, radius, color)
		&"telegraph":
			center = feet + Vector2(0, -99)
			_diamond(center, radius * 0.45, color)
		&"burst":
			_diamond(center, radius, color)
			_diamond(center, roundf(radius * 1.5), Color(AQUA, 1.0 - t))
		&"hit":
			color = Color(RED, 1.0 - t)
	for index in range(8):
		var travel := Vector2.from_angle(index * TAU / 8.0) * radius
		draw_rect(Rect2((center + travel).round(), Vector2(2, 2)), color)

func _diamond(center: Vector2, radius: float, color: Color) -> void:
	var r := roundf(radius)
	draw_polyline(PackedVector2Array([
		center + Vector2(0, -r), center + Vector2(r, 0),
		center + Vector2(0, r), center + Vector2(-r, 0), center + Vector2(0, -r),
	]), color, 1.0)
