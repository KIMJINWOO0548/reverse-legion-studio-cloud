extends SceneTree

const Scene = preload("res://phase7/battle.tscn")

var total := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(900, 700)
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	var stage := scene.find_child("Formation", true, false) as Node2D
	var detail := scene.find_child("DetailsToggle", true, false) as Button
	var log := scene.find_child("DetailsOverlay", true, false) as Control
	var timer := scene.find_child("TurnTimer", true, false) as Timer
	var hp := scene.find_child("AllyHPBar", true, false) as ProgressBar
	var enemy_hp := scene.find_child("EnemyHPBar", true, false) as ProgressBar
	var one := scene.find_child("BurstOne", true, false) as Button
	var two := scene.find_child("BurstTwo", true, false) as Button
	var restart := scene.find_child("Restart", true, false) as Button
	var reduced := scene.find_child("ReducedEffects", true, false) as CheckButton
	var forecast := scene.find_child("Forecast", true, false) as Label
	var charge := scene.find_child("Charge", true, false) as Label
	var status := scene.find_child("Status", true, false) as Label
	var events := scene.find_child("Events", true, false) as Label
	var ready := stage != null and detail != null and log != null and timer != null and hp != null and enemy_hp != null
	ready = ready and one != null and two != null and restart != null and reduced != null and forecast != null and charge != null and status != null and events != null
	_check(ready, "formation battle loads arena, gauges, choices and folded details")
	if ready:
		_check(stage.call("has_formation_art") and stage.call("actor_count") >= 5, "rear formation and both foreground sprites are loaded")
		_check(not log.visible and stage.get_parent().clip_contents and stage.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "details are folded and stage visuals use clipped nearest sampling")
		_check(_integer_transform(stage, 2), "432 by 216 arena displays at whole-pixel 2x scale")
		_check(_inside([one, two, restart, reduced, detail, forecast, charge]), "critical controls and cues fit at 900 by 700")
		var forecast_bounds := forecast.get_global_rect()
		var controls_bounds := one.get_global_rect()
		detail.pressed.emit()
		await process_frame
		_check(log.visible and one.get_global_rect() == controls_bounds and forecast.get_global_rect() == forecast_bounds, "opening details does not shift cues or controls")
		detail.pressed.emit()
		_check(not log.visible, "details can be folded again")
		root.size = Vector2i(760, 590)
		await process_frame
		await process_frame
		_check(_integer_transform(stage, 1) and _inside([one, two, restart, forecast, charge]), "resized window keeps integer scaling and playable controls")
		root.size = Vector2i(900, 700)
		timer.timeout.emit()
		_check(enemy_hp.value == 19 and hp.value == 24, "foreground attack changes only the existing combat HP")
		timer.timeout.emit()
		_check(hp.value == 20 and stage.get("ally_pose") == &"guard" and not one.disabled and two.disabled, "block animates and exposes one charge")
		reduced.button_pressed = true
		_check(stage.call("effect_count") == 0 and stage.get("ally_pose") == &"guard", "reduced effects retain a static guard cue")
		timer.timeout.emit()
		one.pressed.emit()
		_check("예약" in charge.text and "강공격" in forecast.text, "reservation stays separate from the attack forecast")
		timer.timeout.emit()
		_check("취소" in events.text and "취소" in forecast.text and hp.value == 20, "cancellation remains visible with the details folded")
		for index in range(3):
			timer.timeout.emit()
		_check("승리" in status.text and timer.is_stopped(), "early victory still stops automation")
		restart.pressed.emit()
		_check(hp.value == 24 and enemy_hp.value == 22 and not timer.is_stopped() and reduced.button_pressed, "restart resets battle and keeps presentation preference")
		for index in range(5):
			timer.timeout.emit()
		two.pressed.emit()
		timer.timeout.emit()
		_check("승리" in status.text and "25" in events.text and hp.value == 8, "full burst retains original combat outcome")
		restart.pressed.emit()
		for index in range(8):
			timer.timeout.emit()
		_check("패배" in status.text and stage.get("ally_pose") == &"down", "unattended defeat retains the down pose")
	scene.free()
	print("%s: %d of %d phase 7 checks passed" % ["PASS" if failures == 0 else "FAIL", total - failures, total])
	quit(int(failures > 0))

func _integer_transform(stage: Node2D, fit: int) -> bool:
	var t := root.get_final_transform() * stage.get_global_transform_with_canvas()
	return t.x.is_equal_approx(Vector2(fit, 0)) and t.y.is_equal_approx(Vector2(0, fit)) and t.origin.is_equal_approx(t.origin.round())

func _inside(controls: Array[Control]) -> bool:
	for control in controls:
		if not root.get_visible_rect().encloses(control.get_global_rect()):
			return false
	return true

func _check(condition: bool, message: String) -> void:
	total += 1
	if not condition:
		failures += 1
		print("FAIL: " + message)
