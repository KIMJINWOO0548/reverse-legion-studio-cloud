extends "res://phase5/pixel_fighters.gd"

const NATIVE_SIZE := Vector2(432, 142)
const CELL := Vector2(96, 96)
const ALLY_MARK := Vector2(135, 123)
const ENEMY_MARK := Vector2(297, 123)
const IMPACT_HOLD := 0.15

func _get_texture(file_name: String) -> Texture2D:
	var path := "res://phase6/art/" + file_name + ".png"
	if ResourceLoader.exists(path, "Texture2D"):
		return load(path) as Texture2D
	if not FileAccess.file_exists(path):
		return null
	var source := Image.load_from_file(path)
	return ImageTexture.create_from_image(source) if source != null and not source.is_empty() else null

func frame_for(pose: StringName) -> int:
	match pose:
		&"windup": return 2
		&"attack": return 3 if reduced_effects or pose_age < IMPACT_HOLD else 4
		&"guard", &"telegraph": return 5
		&"hit": return 6
		&"down": return 7
	return 0 if reduced_effects else int(clock * 2.8) % 2

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, NATIVE_SIZE), Color("#2a3530"))
	if arena_texture:
		draw_texture(arena_texture, Vector2.ZERO)
	_draw_native_actor(ally_texture, ALLY_MARK, 1.0, ally_pose, AQUA)
	_draw_native_actor(enemy_texture, ENEMY_MARK, -1.0, enemy_pose, RED)
	for effect in effects:
		_draw_native_effect(effect)

func _draw_native_actor(texture: Texture2D, feet: Vector2, direction: float, pose: StringName, color: Color) -> void:
	var offset := 0.0
	if not reduced_effects:
		match pose:
			&"windup":
				offset = -10.0 * clampf(pose_age / 0.16, 0.0, 1.0)
			&"attack":
				offset = 76.0 if pose_age < IMPACT_HOLD else lerpf(76.0, 0.0, clampf((pose_age - IMPACT_HOLD) / 0.26, 0.0, 1.0))
			&"hit":
				offset = -8.0 * maxf(0.0, 1.0 - pose_age / 0.25)
	var cell_origin := feet + Vector2(roundf(direction * offset) - CELL.x * 0.5, -93)
	var frame := frame_for(pose)
	if texture:
		var source := Rect2(Vector2(frame * CELL.x, 0), CELL)
		draw_texture_rect_region(texture, Rect2(cell_origin, CELL), source)
	else:
		draw_rect(Rect2(feet - Vector2(8, 35), Vector2(16, 35)), color)
	if reduced_effects and pose in [&"windup", &"guard", &"telegraph", &"hit"]:
		var marker_color := GOLD if pose in [&"windup", &"telegraph"] else color
		_diamond(feet + Vector2(0, -83), 4, marker_color)

func _draw_native_effect(effect: Dictionary) -> void:
	var feet := ALLY_MARK if effect["ally"] else ENEMY_MARK
	var direction := 1 if effect["ally"] else -1
	var center := feet + Vector2(direction * 11, -46)
	var t: float = effect["age"] / FX_AGE
	var alpha := 1.0 - t
	var color := Color(GOLD, alpha)
	var radius := lerpf(7.0, 33.0, t)
	match effect["kind"]:
		&"guard":
			color = Color(AQUA, alpha)
			_diamond(center, radius, color)
		&"absorb":
			color = Color(AQUA, alpha)
			radius = lerpf(32.0, 6.0, t)
			_diamond(center, radius, color)
		&"telegraph":
			center = feet + Vector2(0, -77)
			_diamond(center, radius * 0.40, color)
		&"burst":
			_diamond(center, radius, color)
			_diamond(center, radius * 1.45, Color(AQUA, alpha))
		&"hit":
			color = Color(RED, alpha)
			if t < 0.28:
				draw_rect(Rect2(center + Vector2(-5, 0), Vector2(11, 1)), color)
				draw_rect(Rect2(center + Vector2(0, -5), Vector2(1, 11)), color)
	for index in range(8):
		var displacement := Vector2.from_angle(index * TAU / 8.0) * radius
		draw_rect(Rect2((center + displacement).round(), Vector2(2, 2)), color)
