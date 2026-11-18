extends SceneTree

const Combat = preload("res://phase4/combat.gd")
const Scene = preload("res://phase4/battle.tscn")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_combat()
	await _test_scene()
	print("%s: %d of %d phase 4 checks passed" % ["PASS" if failures == 0 else "FAIL", checks - failures, checks])
	quit(int(failures > 0))

func _test_combat() -> void:
	var fight := Combat.new()
	_check(not fight.reserve(1) and fight.turn == 1, "unfunded request does not advance time")
	var idle := _advance(fight, 8)
	_check(fight.result == &"defeat" and fight.turn == 8 and fight.charge == 0, "no input loses on the eighth tick")
	_check(_kinds(idle) == [&"enemy_hit", &"end"], "lethal heavy hit stops before timeout")
	_check(fight.resolve().is_empty() and not fight.reserve(1), "terminal battle rejects work")
	fight = Combat.new()
	var replay := Combat.new()
	_check(_advance(fight, 3) == _advance(replay, 3), "fixed battle replays ordered events")
	_check(fight.ally_hp == 20 and fight.enemy_hp == 16 and fight.charge == 1, "first defense blocks 8 and earns one charge")
	_check(fight.reserve(1) and fight.turn == 4 and fight.enemy_hp == 16, "valid request queues without dealing damage")
	_check(not fight.reserve(1) and not fight.reserve(2), "only the first valid same-turn request queues")
	_check(_kinds(fight.resolve()) == [&"burst", &"cancel"] and fight.ally_hp == 20, "early burst cancels turn-four heavy hit")
	fight.resolve()
	_check(fight.charge == 0 and not fight.reserve(1), "spent reactor cannot charge or reserve again")
	_advance(fight, 2)
	_check(fight.result == &"win" and fight.turn == 7 and fight.ally_hp == 20, "early path wins on turn 7 with 20 HP")
	fight = Combat.new()
	_advance(fight, 5)
	_check(fight.charge == 2 and fight.ally_hp == 8, "late path earns full charge while taking turn-four heavy hit")
	_check(fight.reserve(2) and not fight.reserve(1), "a two-charge selection locks the other selection")
	var late := fight.resolve()
	_check(_kinds(late) == [&"burst", &"end"] and late[0].get("damage") == 25, "full burst wins immediately for 25 damage")
	_check(fight.result == &"win" and fight.turn == 6 and fight.ally_hp == 8, "full path wins on turn 6 with 8 HP")
	fight = Combat.new()
	_advance(fight, 7)
	_check(fight.charge == 2 and fight.reserve(1), "one charge can be explicitly chosen with two available")
	_check(_kinds(fight.resolve()) == [&"burst", &"cancel", &"end"] and fight.result == &"win" and fight.ally_hp == 8 and fight.charge == 0, "one-charge lethal burst takes precedence on final turn")

func _test_scene() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	var timer := scene.find_child("TurnTimer", true, false) as Timer
	var one := scene.find_child("BurstOne", true, false) as Button
	var two := scene.find_child("BurstTwo", true, false) as Button
	var restart := scene.find_child("Restart", true, false) as Button
	var status := scene.find_child("Status", true, false) as Label
	var forecast := scene.find_child("Forecast", true, false) as Label
	var events := scene.find_child("Events", true, false) as Label
	var ready := timer != null and one != null and two != null and restart != null and status != null and forecast != null and events != null
	_check(ready, "actual scene exposes countdown, choices and feedback")
	if ready:
		_check(not timer.is_stopped() and is_equal_approx(timer.wait_time, 1.6) and one.disabled and two.disabled, "timer runs automatically with empty reactor")
		timer.start(0.01)
		await get_tree_timer()
		_check("2 / 8" in status.text and "12" in forecast.text, "real elapsed time advances the scene and shows upcoming hit")
		timer.timeout.emit()
		_check(not one.disabled and two.disabled and "차단 8" in events.text, "first automatic block enables only one charge")
		timer.timeout.emit()
		one.pressed.emit()
		_check("4 / 8" in status.text and one.disabled and two.disabled, "pressing burst locks choices without advancing the timer")
		timer.timeout.emit()
		_check("취소" in events.text, "timer resolves the reserved burst and displays cancellation")
		for index in range(3):
			timer.timeout.emit()
		_check("승리" in status.text and timer.is_stopped(), "victory stops the timer")
		restart.pressed.emit()
		_check("1 / 8" in status.text and not timer.is_stopped() and one.disabled and two.disabled, "restart clears the result and restarts the timer")
		for index in range(5):
			timer.timeout.emit()
		_check(not one.disabled and not two.disabled, "both choices are available at two charges")
		two.pressed.emit()
		timer.timeout.emit()
		_check("승리" in status.text and "25" in events.text and timer.is_stopped(), "two-charge button resolves full damage")
	scene.free()

func get_tree_timer() -> Signal:
	return create_timer(0.05).timeout

func _advance(fight: RefCounted, turns: int) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for index in range(turns):
		events = fight.resolve()
	return events

func _kinds(events: Array[Dictionary]) -> Array[StringName]:
	var result: Array[StringName] = []
	for event in events:
		result.append(event["kind"])
	return result

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL: " + description)
