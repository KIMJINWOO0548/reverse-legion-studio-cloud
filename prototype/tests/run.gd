extends SceneTree

const Combat = preload("res://combat.gd")
const Battle = preload("res://battle.tscn")

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_early()
	_test_full()
	_test_defeat()
	_test_scene()
	if failures == 0:
		print("PASS: %d checks (combat and main scene)" % checks)
	else:
		print("FAIL: %d of %d checks" % [failures, checks])
	quit(int(failures > 0))

func _test_early() -> void:
	var combat := Combat.new()
	_check(combat.step(&"burst").is_empty() and combat.turn == 1, "empty burst spends no turn")
	combat.step(&"attack")
	var block := combat.step(&"guard")
	_check(combat.ally_hp == 20 and combat.charge == 1, "partial guard blocks 8 of 12 and charges")
	_check(_events(block) == [&"enemy_hit", &"charge"], "hit and charge events are distinct and ordered")
	combat.step(&"attack")
	var burst := combat.step(&"burst")
	_check(combat.ally_hp == 20 and combat.enemy_hp == 10, "early burst deals 10 and prevents the heavy hit")
	_check(_events(burst) == [&"burst", &"cancel"], "early burst emits cancellation after damage")
	_check(combat.step(&"burst").is_empty() and combat.turn == 5, "spent burst spends no turn")
	combat.step(&"guard")
	_check(combat.ally_hp == 20 and combat.charge == 0 and combat.burst_used, "spent reactor cannot recharge")
	combat.step(&"attack")
	combat.step(&"attack")
	_check(combat.result == &"win" and combat.turn == 7, "early path wins at turn 7")

func _test_full() -> void:
	var combat := Combat.new()
	var replay := Combat.new()
	var same_events := true
	for action: StringName in [&"attack", &"guard", &"attack", &"guard", &"guard"]:
		var events := combat.step(action)
		var repeated := replay.step(action)
		same_events = same_events and events == repeated
	_check(same_events, "fixed inputs replay the same ordered events")
	_check(combat.ally_hp == 12 and combat.charge == 2, "waiting through the heavy attack costs 8 HP")
	var burst := combat.step(&"burst")
	_check(_events(burst) == [&"burst", &"end"], "full burst finishes immediately")
	_check(not burst.is_empty() and burst[0].get("damage") == 25, "full burst deals 25")
	_check(combat.result == &"win" and combat.turn == 6 and combat.charge == 0, "full path wins at turn 6")

func _test_defeat() -> void:
	var combat := Combat.new()
	combat.step(&"wait")
	combat.step(&"attack")
	combat.step(&"wait")
	var ending := combat.step(&"attack")
	_check(combat.ally_hp == 0 and combat.enemy_hp == 25, "lethal enemy hit preempts the ally attack")
	_check(_events(ending) == [&"enemy_hit", &"end"] and combat.result == &"defeat", "lethal hit ends the fight")
	_check(combat.step(&"guard").is_empty() and combat.turn == 4, "terminal input has no effect")

	combat = Combat.new()
	for turn in range(8):
		combat.step(&"guard")
	_check(combat.result == &"timeout" and combat.turn == 8 and combat.charge == 0, "turn-8 timeout clears charge")

	combat = Combat.new()
	for action: StringName in [&"attack", &"guard", &"attack", &"guard", &"guard", &"attack", &"attack", &"burst"]:
		combat.step(action)
	_check(combat.result == &"win" and combat.turn == 8, "a turn-8 kill takes precedence over timeout")

func _test_scene() -> void:
	var battle := Battle.instantiate()
	root.add_child(battle)
	var attack := battle.find_child("Attack", true, false) as Button
	var guard := battle.find_child("Guard", true, false) as Button
	var burst := battle.find_child("Burst", true, false) as Button
	var restart := battle.find_child("Restart", true, false) as Button
	var telegraph := battle.find_child("Telegraph", true, false) as Label
	var events := battle.find_child("Events", true, false) as Label
	var status := battle.find_child("Status", true, false) as Label
	var has_controls := attack != null and guard != null and burst != null and restart != null
	var has_feedback := telegraph != null and events != null and status != null
	_check(has_controls and has_feedback, "main scene exposes actions and combat feedback")
	if has_controls and has_feedback:
		_check(burst.disabled and restart.is_visible_in_tree(), "initial burst disabled and reset available")
		attack.pressed.emit()
		_check("12" in telegraph.text, "attack button advances to the turn-2 telegraph")
		guard.pressed.emit()
		_check(not burst.disabled and "차단 8" in events.text, "guard button exposes the block and enables burst")
		attack.pressed.emit()
		_check("16" in telegraph.text, "current heavy attack is telegraphed before input")
		burst.pressed.emit()
		_check("취소" in events.text and burst.disabled, "burst button displays cancellation and disables reuse")
		guard.pressed.emit()
		attack.pressed.emit()
		attack.pressed.emit()
		_check("승리" in status.text and attack.disabled, "scene shows victory and ends action input")
		restart.pressed.emit()
		_check("1 / 8" in status.text and not attack.disabled and burst.disabled, "restart resets the scene")
		for i in range(4):
			attack.pressed.emit()
		_check("패배" in status.text and attack.disabled, "scene shows defeat and ends action input")
	battle.free()

func _events(events: Array[Dictionary]) -> Array[StringName]:
	var kinds: Array[StringName] = []
	for event in events:
		kinds.append(event["kind"])
	return kinds

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL: " + message)
