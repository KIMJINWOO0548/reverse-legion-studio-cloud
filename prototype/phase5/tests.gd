extends SceneTree

const Scene = preload("res://phase5/battle.tscn")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(900, 700)
	var scene := Scene.instantiate()
	root.add_child(scene)
	var stage := scene.find_child("PixelFighters", true, false) as Node2D
	var effects := scene.find_child("ReducedEffects", true, false) as CheckButton
	var timer := scene.find_child("TurnTimer", true, false) as Timer
	var one := scene.find_child("BurstOne", true, false) as Button
	var two := scene.find_child("BurstTwo", true, false) as Button
	var restart := scene.find_child("Restart", true, false) as Button
	var events := scene.find_child("Events", true, false) as Label
	var status := scene.find_child("Status", true, false) as Label
	var forecast := scene.find_child("Forecast", true, false) as Label
	var ready := stage != null and effects != null and timer != null and one != null and two != null
	ready = ready and restart != null and events != null and status != null and forecast != null
	_check(ready, "pixel scene contains stage, options and existing combat controls")
	if ready:
		_check(stage.get("arena_texture") != null and stage.get("ally_texture") != null and stage.get("enemy_texture") != null, "arena and sprite sheets load")
		_check(stage.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and stage.get_parent().clip_contents, "nearest art is clipped to the stage")
		_check(stage.get("ally_pose") == &"idle" and is_equal_approx(timer.wait_time, 1.6), "initial idle pose and unchanged automatic cadence")
		timer.timeout.emit()
		_check(stage.get("ally_pose") == &"attack" and "충전 기회" in forecast.text, "automatic attack animates before the next telegraph")
		timer.timeout.emit()
		_check(stage.get("ally_pose") == &"guard" and "충전 +1" in events.text, "block pose and charge feedback follow automatic defense")
		_check(stage.call("effect_count") > 0 and not one.disabled and two.disabled, "defense spawns effects and unlocks one charge")
		effects.button_pressed = true
		_check(stage.call("effect_count") == 0 and "차단 8" in events.text, "reduced mode clears motion effects and retains event feedback")
		timer.timeout.emit()
		one.pressed.emit()
		_check("4 / 8" in status.text and one.disabled, "one-charge selection queues without advancing the encounter")
		timer.timeout.emit()
		_check("취소" in events.text and stage.call("effect_count") == 0, "reduced mode preserves the cancellation result")
		for index in range(3):
			timer.timeout.emit()
		_check("승리" in status.text and timer.is_stopped(), "early path still wins and stops the timer")
		restart.pressed.emit()
		_check(effects.button_pressed and stage.get("ally_pose") == &"idle" and not timer.is_stopped(), "restart keeps presentation choice and resets the fight")
		for index in range(5):
			timer.timeout.emit()
		two.pressed.emit()
		timer.timeout.emit()
		_check("승리" in status.text and "25" in events.text, "full burst still wins for 25 damage")
		restart.pressed.emit()
		for index in range(8):
			timer.timeout.emit()
		_check("패배" in status.text and stage.get("ally_pose") == &"down" and timer.is_stopped(), "unattended loss still plays and stops")
		await process_frame
		await process_frame
		_check(_controls_fit([one, two, restart, effects]), "all controls fit at 900 by 700 after resolution")
		events.text = "적 피해 12 → 차단 8 → 아군 체력 −4\n역전로 충전 +1 · 2 / 2\n이번 틱 강공격 취소"
		await process_frame
		await process_frame
		_check(events.get_visible_line_count() == 3 and _controls_fit([one, two, restart, effects]), "all three event lines and controls fit at 900 by 700")
		var controls_y := one.get_global_rect().position.y
		events.text = "적 피해 12 → 차단 8 → 아군 체력 −4   ".repeat(20)
		await process_frame
		await process_frame
		_check(events.get_visible_line_count() == 3 and one.get_global_rect().position.y == controls_y and _controls_fit([one, two, restart, effects]), "wrapped feedback cannot push controls out of the viewport")
	scene.free()
	print("%s: %d of %d phase 5 checks passed" % ["PASS" if failures == 0 else "FAIL", checks - failures, checks])
	quit(int(failures > 0))

func _controls_fit(controls: Array[Control]) -> bool:
	var viewport := root.get_visible_rect()
	for control in controls:
		if not viewport.encloses(control.get_global_rect()):
			return false
	return true

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL: " + description)
