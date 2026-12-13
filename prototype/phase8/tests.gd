extends SceneTree

const Phase7 = preload("res://phase7/battle.tscn")
const Phase8 = preload("res://phase8/battle.tscn")

var total := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(900, 700)
	var scene := Phase8.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	var stage := scene.find_child("Formation", true, false) as Node2D
	var shield := stage.get_node_or_null("ShieldSoldier") as AnimatedSprite2D
	var dokkaebi := stage.get_node_or_null("HammerDokkaebi") as AnimatedSprite2D
	_check(shield != null and dokkaebi != null, "the arena shows both new lead sprites")
	if shield != null and dokkaebi != null:
		_check(_uses_sheet(shield, &"guard") and _uses_sheet(dokkaebi, &"telegraph"), "lead poses use distinct 64 by 64 cells from both new sheets")
		_check(shield.position == Vector2(164, 187) and dokkaebi.position == Vector2(271, 187), "lead sprites share the existing foot anchors")
		var timer := scene.find_child("TurnTimer", true, false) as Timer
		var reduced := scene.find_child("ReducedEffects", true, false) as CheckButton
		timer.start(0.2)
		timer.paused = true
		await process_frame
		await process_frame
		_check(shield.animation == &"ready", "the existing windup time shows the ready sprite")
		timer.paused = false
		reduced.button_pressed = true
		timer.timeout.emit()
		await process_frame
		await process_frame
		_check(shield.animation == &"attack" and dokkaebi.animation == &"hit", "automatic attack and hit show their distinct frames with effects reduced")
		timer.timeout.emit()
		await process_frame
		await process_frame
		_check(shield.animation == &"guard" and dokkaebi.animation == &"attack", "guard and enemy attack still show with effects reduced")
		for index in range(6):
			timer.timeout.emit()
		await process_frame
		await process_frame
		_check(shield.animation == &"down", "a defeated lead uses its drawn down pose")
	scene.free()
	for reduced in [false, true]:
		for path in [[0, 8, &"defeat", 0], [1, 7, &"win", 20], [2, 6, &"win", 8]]:
			var current := _play(Phase8, path[0], reduced)
			var previous := _play(Phase7, path[0], reduced)
			_check(current == previous, "every combat event and timer match phase 7 for cost %d, reduced %s" % [path[0], reduced])
			var final: Array = current.back()
			_check(final[0] == path[1] and final[1] == path[3] and final[5] == path[2] and final[6] and is_equal_approx(final[7], 1.6), "cost %d ends on the expected tick, HP and timer state with reduced %s" % [path[0], reduced])
	print("%s: %d of %d phase 8 checks passed" % ["PASS" if failures == 0 else "FAIL", total - failures, total])
	quit(int(failures > 0))

func _uses_sheet(sprite: AnimatedSprite2D, special: StringName) -> bool:
	if sprite.sprite_frames == null:
		return false
	var clips := [&"idle", &"ready", &"attack", special, &"hit", &"down"]
	var cells: Array[Rect2] = []
	for clip in clips:
		if not sprite.sprite_frames.has_animation(clip):
			return false
		for frame in range(sprite.sprite_frames.get_frame_count(clip)):
			var texture := sprite.sprite_frames.get_frame_texture(clip, frame) as AtlasTexture
			if texture == null or texture.atlas == null or texture.atlas.get_size() != Vector2(448, 64) or texture.region.size != Vector2(64, 64):
				return false
			cells.append(texture.region)
	if cells.size() != 7:
		return false
	for index in range(cells.size()):
		if cells[index].position != Vector2(index * 64, 0):
			return false
	return true

func _play(packed: PackedScene, cost: int, reduced: bool) -> Array:
	var scene = packed.instantiate()
	root.add_child(scene)
	var timer := scene.find_child("TurnTimer", true, false) as Timer
	var effects := scene.find_child("ReducedEffects", true, false) as CheckButton
	var one := scene.find_child("BurstOne", true, false) as Button
	var two := scene.find_child("BurstTwo", true, false) as Button
	effects.button_pressed = reduced
	var timeline: Array = []
	for tick in range(1, 9):
		if cost == 1 and tick == 4:
			one.pressed.emit()
		elif cost == 2 and tick == 6:
			two.pressed.emit()
		timer.timeout.emit()
		var combat: RefCounted = scene.combat
		timeline.append([combat.turn, combat.ally_hp, combat.enemy_hp, combat.charge, combat.reserved, combat.result,
			timer.is_stopped(), timer.wait_time, scene.latest_events.duplicate(true)])
		if timer.is_stopped():
			break
	scene.free()
	return timeline

func _check(condition: bool, message: String) -> void:
	total += 1
	if not condition:
		failures += 1
		print("FAIL: " + message)
