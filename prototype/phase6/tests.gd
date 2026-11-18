extends SceneTree

const Scene = preload("res://phase6/battle.tscn")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(900, 700)
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	var stage := scene.find_child("RefinedFighters", true, false) as Node2D
	var timer := scene.find_child("TurnTimer", true, false) as Timer
	var reduced := scene.find_child("ReducedEffects", true, false) as CheckButton
	var one := scene.find_child("BurstOne", true, false) as Button
	var two := scene.find_child("BurstTwo", true, false) as Button
	var restart := scene.find_child("Restart", true, false) as Button
	var events := scene.find_child("Events", true, false) as Label
	var status := scene.find_child("Status", true, false) as Label
	var ready := stage != null and timer != null and reduced != null and one != null and two != null
	ready = ready and restart != null and events != null and status != null
	_check(ready, "refined battle keeps stage, timer, choices, feedback and restart")
	if ready:
		_check(_texture_size(stage, "arena_texture") == Vector2(432, 142), "new arena art loads at native dimensions")
		_check(_texture_size(stage, "ally_texture") == Vector2(768, 96) and _texture_size(stage, "enemy_texture") == Vector2(768, 96), "eight-frame native sheets load")
		_check(stage.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and stage.get_parent().clip_contents, "stage uses nearest and clips visuals")
		_check(_integer_transform(stage, 2), "900 by 700 uses two physical pixels per source pixel at a whole origin")
		_check(_fits([one, two, restart, reduced]), "controls fit in the default viewport")
		root.size = Vector2i(760, 590)
		await process_frame
		await process_frame
		_check(_integer_transform(stage, 1), "smaller window selects one-to-one physical pixels")
		_check(_fits([one, two, restart, reduced]), "controls fit when resized")
		root.size = Vector2i(1200, 940)
		await process_frame
		await process_frame
		_check(_integer_transform(stage, 2), "fractionally stretched HUD still uses integer stage pixels")
		root.size = Vector2i(900, 700)
		await process_frame
		await process_frame
		_check(is_equal_approx(timer.wait_time, 1.6) and not timer.is_stopped(), "original automatic cadence is retained")
		timer.start(0.15)
		await process_frame
		await process_frame
		_check(stage.get("ally_pose") == &"windup" and stage.call("frame_for", &"windup") == 2, "anticipation uses the windup frame before resolution")
		timer.timeout.emit()
		_check(stage.get("ally_pose") == &"attack" and stage.call("frame_for", &"attack") == 3, "contact uses the impact frame")
		await create_timer(0.20).timeout
		_check(stage.call("frame_for", &"attack") == 4, "impact moves to the recovery frame")
		timer.timeout.emit()
		_check(stage.get("ally_pose") == &"guard" and "차단 8" in events.text, "automatic defense has its own pose and result")
		_check(stage.call("effect_count") > 0 and not one.disabled and two.disabled, "defense effects follow the unchanged charge rule")
		reduced.button_pressed = true
		_check(stage.call("effect_count") == 0 and stage.call("frame_for", &"guard") == 5, "reduced motion keeps a readable static guard pose")
		timer.timeout.emit()
		one.pressed.emit()
		timer.timeout.emit()
		_check("취소" in events.text and stage.call("effect_count") == 0, "reduced motion preserves early cancellation")
		for index in range(3):
			timer.timeout.emit()
		_check("승리" in status.text and timer.is_stopped(), "early path still wins")
		restart.pressed.emit()
		for index in range(5):
			timer.timeout.emit()
		two.pressed.emit()
		timer.timeout.emit()
		_check("승리" in status.text and "25" in events.text and stage.get("enemy_pose") == &"down", "full charge and down pose follow the original result")
		restart.pressed.emit()
		for index in range(8):
			timer.timeout.emit()
		_check("패배" in status.text and stage.get("ally_pose") == &"down" and timer.is_stopped(), "unattended loss shows defeat and stops")
	scene.free()
	print("%s: %d of %d phase 6 checks passed" % ["PASS" if failures == 0 else "FAIL", checks - failures, checks])
	quit(int(failures > 0))

func _integer_transform(stage: Node2D, expected: int) -> bool:
	var physical := root.get_final_transform() * stage.get_global_transform_with_canvas()
	var origin := physical.origin
	return physical.x.is_equal_approx(Vector2(expected, 0)) and physical.y.is_equal_approx(Vector2(0, expected)) and origin.is_equal_approx(origin.round())

func _fits(controls: Array[Control]) -> bool:
	for control in controls:
		if not root.get_visible_rect().encloses(control.get_global_rect()):
			return false
	return true

func _texture_size(stage: Node2D, key: String) -> Vector2:
	var texture := stage.get(key) as Texture2D
	return Vector2.ZERO if texture == null else texture.get_size()

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL: " + description)
