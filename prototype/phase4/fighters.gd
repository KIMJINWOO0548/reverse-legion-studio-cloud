extends Node2D

const ALLY_FEET := Vector2(225, 190)
const ENEMY_FEET := Vector2(595, 190)
const INK := Color("#20232a")
const ALLY_ARMOR := Color("#438b91")
const ENEMY_ARMOR := Color("#a84f3f")
const METAL := Color("#aabcc4")
const HIT_MARK := Color("#fff2d0")
const MAGIC := Color("#d8f4f0")

var _ally_pose: StringName = &"idle"
var _enemy_pose: StringName = &"idle"
var _ally_pose_age := 0.0
var _enemy_pose_age := 0.0
var _effects: Array[Dictionary] = []


func set_pose(ally_pose: StringName, enemy_pose: StringName) -> void:
	if _ally_pose != ally_pose:
		_ally_pose = ally_pose
		_ally_pose_age = 0.0
	if _enemy_pose != enemy_pose:
		_enemy_pose = enemy_pose
		_enemy_pose_age = 0.0
	queue_redraw()


func play_effect(kind: StringName, target_is_ally: bool) -> void:
	_effects.append({"kind": kind, "ally": target_is_ally, "age": 0.0})
	# Keep a small, fixed upper bound on concurrent draw work.
	if _effects.size() > 6:
		_effects.pop_front()
	queue_redraw()


func reset_visuals() -> void:
	_ally_pose = &"idle"
	_enemy_pose = &"idle"
	_ally_pose_age = 0.0
	_enemy_pose_age = 0.0
	_effects.clear()
	queue_redraw()


func _process(delta: float) -> void:
	_ally_pose_age += delta
	_enemy_pose_age += delta
	for index in range(_effects.size() - 1, -1, -1):
		_effects[index]["age"] += delta
		if _effects[index]["age"] >= 0.55:
			_effects.remove_at(index)
	queue_redraw()


func _draw() -> void:
	_draw_fighter(ALLY_FEET, 1.0, true, _ally_pose, _ally_pose_age)
	_draw_fighter(ENEMY_FEET, -1.0, false, _enemy_pose, _enemy_pose_age)
	for effect in _effects:
		_draw_effect(effect)


func _draw_fighter(
	feet: Vector2, facing: float, is_ally: bool, pose: StringName, age: float
) -> void:
	draw_set_transform(feet, 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, 38, Color("#00000055"))

	var shift := Vector2.ZERO
	var tilt := 0.0
	var armor := ALLY_ARMOR if is_ally else ENEMY_ARMOR
	match pose:
		&"attack", &"lunge":
			shift.x = facing * 122.0 * sin(PI * clampf(age / 0.42, 0.0, 1.0))
			tilt = facing * 0.19
		&"guard", &"block":
			shift.y = 10.0
			tilt = -facing * 0.14
		&"telegraph", &"windup":
			shift.x = -facing * 12.0
			tilt = -facing * 0.18
		&"hit":
			shift.x = -facing * 24.0 * maxf(1.0 - age / 0.32, 0.0)
			if age < 0.13:
				armor = HIT_MARK
		&"down", &"dead":
			shift.y = 20.0
			tilt = facing * 1.46
			armor = armor.darkened(0.42)
		_:
			shift.y = -2.0 - 2.0 * sin(age * 4.0)

	var guard := pose == &"guard" or pose == &"block"
	draw_set_transform(feet + shift, tilt, Vector2(facing, 1.0))
	draw_line(Vector2(-12, -49), Vector2(-24, -7), INK, 16.0, true)
	draw_line(Vector2(9, -49), Vector2(21, -7), INK, 16.0, true)
	draw_line(Vector2(-30, -4), Vector2(-13, -4), METAL, 9.0, true)
	draw_line(Vector2(14, -4), Vector2(33, -4), METAL, 9.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-29, -94), Vector2(27, -94), Vector2(20, -42), Vector2(-19, -42),
	]), armor)
	draw_line(Vector2(-22, -53), Vector2(22, -53), INK, 8.0, true)
	draw_circle(Vector2(0, -119), 21, METAL if is_ally else armor)
	draw_rect(Rect2(-20, -121, 43, 11), INK)
	draw_line(Vector2(6, -116), Vector2(15, -116), HIT_MARK, 3.0, true)

	if is_ally:
		var shield_height := -17.0 if guard else 0.0
		draw_set_transform(feet + shift + Vector2(0, shield_height), tilt, Vector2(facing, 1.0))
		var shield := PackedVector2Array([
			Vector2(11, -96), Vector2(49, -96), Vector2(53, -63),
			Vector2(30, -39), Vector2(9, -61),
		])
		draw_colored_polygon(shield, INK)
		draw_polyline(PackedVector2Array([shield[0], shield[1], shield[2], shield[3], shield[4], shield[0]]), METAL, 4.0, true)
		draw_circle(Vector2(31, -74), 7, METAL)
	else:
		var club_tip := Vector2(45, -129)
		if pose == &"attack" or pose == &"lunge":
			club_tip = Vector2(84, -81)
		draw_line(Vector2(21, -64), club_tip, INK, 12.0, true)
		draw_line(club_tip, club_tip + Vector2(8, -12), METAL, 24.0, true)

	draw_set_transform(Vector2.ZERO)


func _draw_effect(effect: Dictionary) -> void:
	var progress: float = effect["age"] / 0.55
	var feet := ALLY_FEET if effect["ally"] else ENEMY_FEET
	var direction := 1.0 if effect["ally"] else -1.0
	var center := feet + Vector2(direction * 26.0, -79)
	var tint := Color(MAGIC, 1.0 - progress)
	match effect["kind"]:
		&"guard", &"absorb", &"absorption", &"charge", &"block":
			for index in 4:
				var ray := Vector2.from_angle(TAU * index / 4.0 + PI / 4.0)
				var radius := lerpf(56.0, 10.0, progress)
				draw_line(center + ray * radius, center + ray * (radius + 12.0), tint, 4.0, true)
		&"burst", &"counter", &"reversal":
			var radius := lerpf(18.0, 104.0, progress)
			draw_arc(center, radius, 0.0, TAU, 24, tint, 4.0, true)
			draw_arc(center, radius * 0.72, 0.0, TAU, 20, tint, 2.0, true)
		&"telegraph", &"windup":
			var width := lerpf(105.0, 76.0, progress)
			draw_rect(Rect2(feet - Vector2(width / 2.0, 12), Vector2(width, 24)), tint, false, 3.0)
		&"hit", &"impact":
			tint = Color(HIT_MARK, 1.0 - progress)
			for index in 6:
				var ray := Vector2.from_angle(TAU * index / 6.0)
				draw_line(center + ray * 7.0, center + ray * lerpf(12.0, 40.0, progress), tint, 3.0, true)
