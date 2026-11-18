extends RefCounted

const ALLY_HP := 24
const ENEMY_HP := 22
const LIMIT := 8
const BLOCK := 8
const AUTO_DAMAGE := 3
const BURST_DAMAGE := {1: 10, 2: 25}
const ATTACKS := {2: 12, 4: 12, 5: 8, 8: 10}

var turn := 1
var ally_hp := ALLY_HP
var enemy_hp := ENEMY_HP
var charge := 0
var reserved := 0
var burst_used := false
var result := &"active"

func scheduled_damage() -> int:
	return ATTACKS.get(turn, 0)

func is_guard_turn() -> bool:
	return turn == 2 or turn == 5

func can_reserve(cost: int) -> bool:
	return result == &"active" and not burst_used and reserved == 0 and BURST_DAMAGE.has(cost) and charge >= cost

func reserve(cost: int) -> bool:
	if not can_reserve(cost):
		return false
	reserved = cost
	return true

func resolve() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if result != &"active":
		return events
	var raw := scheduled_damage()
	var had_enemy_attack := raw > 0
	var guarding := is_guard_turn()

	if reserved > 0:
		var cost := reserved
		reserved = 0
		charge = 0
		burst_used = true
		var damage: int = BURST_DAMAGE[cost]
		enemy_hp = maxi(0, enemy_hp - damage)
		_record(events, &"burst", {"cost": cost, "damage": damage, "enemy_hp": enemy_hp})
		if cost == 1 and had_enemy_attack and not guarding:
			_record(events, &"cancel", {"damage": raw})
			raw = 0
		if enemy_hp == 0:
			_finish(events, &"win")
			return events

	if raw > 0:
		var blocked := mini(raw, BLOCK) if guarding else 0
		var lost := mini(ally_hp, raw - blocked)
		ally_hp -= lost
		_record(events, &"enemy_hit", {"raw": raw, "blocked": blocked, "lost": lost, "ally_hp": ally_hp})
		if guarding and blocked * 2 >= raw and not burst_used and charge < 2:
			charge += 1
			_record(events, &"charge", {"charge": charge})
		if ally_hp == 0:
			_finish(events, &"defeat")
			return events

	if not had_enemy_attack:
		var lost := mini(enemy_hp, AUTO_DAMAGE)
		enemy_hp -= lost
		_record(events, &"ally_hit", {"lost": lost, "enemy_hp": enemy_hp})
		if enemy_hp == 0:
			_finish(events, &"win")
			return events

	if turn == LIMIT:
		_finish(events, &"timeout")
	else:
		turn += 1
	return events

func _record(events: Array[Dictionary], kind: StringName, values: Dictionary) -> void:
	events.append({"turn": turn, "order": events.size(), "kind": kind}.merged(values))

func _finish(events: Array[Dictionary], outcome: StringName) -> void:
	result = outcome
	charge = 0
	_record(events, &"end", {"result": result, "ally_hp": ally_hp, "enemy_hp": enemy_hp})
