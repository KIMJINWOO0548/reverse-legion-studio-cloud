extends RefCounted

const ALLY_MAX_HP := 24
const ENEMY_MAX_HP := 30
const TURN_LIMIT := 8
const MAX_CHARGE := 2
const ATTACK_DAMAGE := 5
const GUARD_BLOCK := 8
const EARLY_DAMAGE := 10
const FULL_DAMAGE := 25

const ENEMY_ATTACKS := {
	2: {"damage": 12, "kind": &"charge"},
	4: {"damage": 16, "kind": &"heavy"},
	5: {"damage": 8, "kind": &"charge"},
}

var turn := 1
var ally_hp := ALLY_MAX_HP
var enemy_hp := ENEMY_MAX_HP
var charge := 0
var burst_used := false
var result := &"active"

func forecast() -> Dictionary:
	if result != &"active":
		return {}
	return ENEMY_ATTACKS.get(turn, {}).duplicate()

func can_burst() -> bool:
	return result == &"active" and charge > 0 and not burst_used

func step(action: StringName) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if result != &"active" or action not in [&"wait", &"attack", &"guard", &"burst"]:
		return events
	if action == &"burst" and not can_burst():
		return events

	var incoming := forecast()
	if action == &"burst":
		var spent := charge
		var damage := EARLY_DAMAGE if spent == 1 else FULL_DAMAGE
		charge = 0
		burst_used = true
		enemy_hp = maxi(0, enemy_hp - damage)
		_record(events, &"burst", {"damage": damage, "spent": spent, "enemy_hp": enemy_hp})
		if spent == 1 and incoming.get("kind") == &"heavy":
			_record(events, &"cancel", {"damage": incoming["damage"]})
			incoming.clear()
		if enemy_hp == 0:
			_finish(events, &"win")
			return events

	if not incoming.is_empty():
		var raw: int = incoming["damage"]
		var blocked := mini(raw, GUARD_BLOCK) if action == &"guard" else 0
		var lost := mini(ally_hp, raw - blocked)
		ally_hp -= lost
		_record(events, &"enemy_hit", {"raw": raw, "blocked": blocked, "lost": lost, "ally_hp": ally_hp})
		if incoming["kind"] == &"charge" and blocked * 2 >= raw and charge < MAX_CHARGE and not burst_used:
			charge += 1
			_record(events, &"charge", {"charge": charge})
		if ally_hp == 0:
			_finish(events, &"defeat")
			return events

	if action == &"attack":
		var lost := mini(enemy_hp, ATTACK_DAMAGE)
		enemy_hp -= lost
		_record(events, &"ally_hit", {"lost": lost, "enemy_hp": enemy_hp})
		if enemy_hp == 0:
			_finish(events, &"win")
			return events

	if turn == TURN_LIMIT:
		_finish(events, &"timeout")
	else:
		turn += 1
	return events

func _record(events: Array[Dictionary], kind: StringName, values: Dictionary) -> void:
	events.append({"turn": turn, "order": events.size(), "kind": kind}.merged(values))

func _finish(events: Array[Dictionary], outcome: StringName) -> void:
	result = outcome
	charge = 0
	_record(events, &"end", {"result": result, "ally_hp": ally_hp, "enemy_hp": enemy_hp, "charge": charge})
