extends "res://phase9/voyage.gd"

# Positions use the 640-pixel field. The presentation may advance the simulation
# at any frame rate, and owns draining the event queue.
const STEP := 0.05
const GATE := 65.0
const SUPPLY_SECONDS := 7.0
const TROOPS := {
	"guard": {"speed": 30.0, "reach": 33.0, "delay": 1.35},
	"blade": {"speed": 39.0, "reach": 36.0, "delay": 1.04},
	"archer": {"speed": 32.0, "reach": 151.0, "delay": 1.42},
	"mage": {"speed": 29.0, "reach": 128.0, "delay": 1.24},
	"monk": {"speed": 30.0, "reach": 98.0, "delay": 1.75},
	"imp": {"speed": 34.0, "reach": 30.0, "delay": 1.20},
	"brute": {"speed": 25.0, "reach": 36.0, "delay": 1.43},
	"boatman": {"speed": 28.0, "reach": 92.0, "delay": 1.30},
	"ghost": {"speed": 32.0, "reach": 136.0, "delay": 1.28},
	"tiger": {"speed": 42.0, "reach": 39.0, "delay": 1.16},
}
# The second wave concentrates on a different lane on each crossing.
const RESERVES := [
	["imp", "brute", "imp", "imp", "imp", "imp"],
	["imp", "boatman", "imp", "ghost", "imp", "ghost", "imp"],
	["brute", "imp", "brute", "imp", "ghost", "imp", "brute", "imp"],
	["brute", "boatman", "brute", "ghost", "imp", "ghost", "imp", "boatman", "imp"],
	["brute", "brute", "brute", "ghost", "boatman", "ghost", "imp", "imp", "imp", "imp"],
]

var supply := 1.0
var wall_hp := 3
var wave := 1
var wave_at := 16.0
var elapsed := 0.0
var remaining := 5.25
var events: Array[Dictionary] = []
var _blocked := false
var _clock := 0.0
var _reed_ready := true

func _prepare() -> void:
	super()
	events = []
	_clock = 0.0
	elapsed = 0.0
	wall_hp = 3
	supply = 1.0
	wave = 1
	wave_at = 16.0 + stage * 0.7
	_blocked = false
	_reed_ready = true
	remaining = _cadence()

func _deploy(kinds: Array, bonus: int) -> Array[Dictionary]:
	var troops := super(kinds, bonus)
	for u in troops:
		var friend: bool = u.kind in STARTERS
		u.x = (252.0 - 39.0 * u.slot) if friend else (442.0 + 49.0 * u.slot)
		u.x += 5.0 if u.lane == 1 else 0.0
		u.swing = 0.0
		u.hurt = 0.0
		u.moving = false
		u.cooldown = 0.0
		u.rushing = false
	return troops

func _cadence() -> float:
	return 5.25 + 0.4 * posmod(stage + turn - 1, 5)

func intent(offset: int = 0) -> Dictionary:
	var forecast := super(offset)
	# A telegraph stays fixed even if its current target falls before impact.
	forecast.lane = posmod(turn + offset + 2 * stage, 3)
	forecast.blocked = _blocked and offset == 0
	if forecast.blocked:
		forecast.knock = false
		forecast.gain = 0
		forecast.damage = 0
	return forecast

func summon_kind(lane: int) -> String:
	for unit in allies:
		if unit.hp > 0 and unit.lane == lane and unit.kind in ["guard", "blade"] and unit.hp * 3 >= unit.max_hp:
			return "archer"
	return "guard"

func _fx(type: String, x: float, lane: int, amount: int, friend: bool, origin: float, origin_lane: int = -1) -> void:
	events.append({"type": type, "x": x, "lane": lane, "amount": amount,
		"ally": friend, "from_x": origin, "from_lane": lane if origin_lane < 0 else origin_lane})

func _reinforce(lane: int) -> void:
	var unit := _deploy([summon_kind(lane)], 3 if _has("rice") else 0)[0]
	unit.lane = lane
	unit.x = GATE
	for other in allies:
		if other.hp > 0 and other.lane == lane:
			unit.x = maxf(0.0, minf(unit.x, other.x - 24.0))
	unit.rushing = true
	allies.append(unit)
	hp += unit.hp
	max_hp += unit.max_hp
	_fx("summon", unit.x, lane, 1, true, 0.0)

func _second_wave() -> void:
	wave = 2
	var troops := _deploy(RESERVES[stage], 6 + maxi(0, 4 - 2 * stage))
	for u in troops:
		u.x = 512.0 + 35.0 * u.slot
		u.lane = (u.lane + stage) % 3
		enemy_hp += u.hp
		enemy_max_hp += u.hp
		enemies.append(u)

func _front(troops: Array[Dictionary], lane: int, rightmost: bool) -> Dictionary:
	var best := {}
	for u in troops:
		if u.hp == 0 or u.lane != lane:
			continue
		if best.is_empty() or (u.x > best.x if rightmost else u.x < best.x):
			best = u
	return best

func _damage(target: Dictionary, power: int, friendly: bool, origin: float, style: String, push: float, source_lane: int = -1) -> void:
	var lost := mini(power, target.hp)
	if lost <= 0:
		return
	target.hp -= lost
	if friendly:
		enemy_hp -= lost
	else:
		hp -= lost
	target.hurt = 0.2
	_fx(style, target.x, target.lane, lost, friendly, origin, source_lane)
	if target.hp == 0:
		target.moving = false
	else:
		target.x = clampf(target.x + (push if friendly else -push), 0.0, 617.0)

func _mend(power: int, origin: float, lane: int) -> void:
	var patient := {}
	var missing := 0
	for u in allies:
		if u.hp > 0 and absi(lane - u.lane) <= 1 and u.max_hp - u.hp > missing:
			patient = u
			missing = u.max_hp - u.hp
	if missing == 0:
		return
	var amount := mini(missing, power)
	patient.hp += amount
	hp += amount
	_fx("heal", patient.x, patient.lane, amount, true, origin, lane)

func command(action: int, lane: int) -> bool:
	if state != "battle" or lane < 0 or lane > 2:
		return false
	match action:
		0:
			if supply < 1.0:
				return false
			supply -= 1.0
			_reinforce(lane)
		1:
			var forecast := intent()
			if _blocked or charge < 1 or forecast.lane != lane:
				return false
			charge -= 1
			_blocked = true
			var ally := _front(allies, lane, true)
			var origin: float = GATE if ally.is_empty() else ally.x
			_fx("block", origin, lane, forecast.damage, true, GATE)
			var target := _front(enemies, lane, false)
			if not target.is_empty():
				_damage(target, damage_for(1), true, origin, "hit", 20.0)
			var recovery := (6 if doctrine == 2 else 0) + (4 if _has("string") else 0)
			if forecast.knock:
				names += 1
				_fx("name", origin, lane, 1, true, GATE)
				if _has("ink"):
					recovery += 10
			if recovery > 0:
				_mend(recovery, origin, lane)
		2:
			var target := _front(enemies, lane, false)
			if charge < 2 or target.is_empty():
				return false
			charge -= 2
			var power := floori(damage_for(2) / 3.0)
			_fx("burst", target.x, lane, power, true, GATE)
			for u in enemies:
				if u.hp > 0 and u.lane == lane:
					_damage(u, power, true, GATE, "hit", 38.0)
			if _has("bell"):
				_mend(9, GATE, lane)
		_:
			return false
	_finish()
	return true

func _impact() -> void:
	var warn := intent()
	if not _blocked:
		charge += warn.gain
		var target := _front(allies, warn.lane, not warn.pierce)
		if not target.is_empty():
			_damage(target, warn.damage, false, 625.0, "knock", 14.0)
		else:
			_fx("knock", GATE, warn.lane, 0, false, 625.0)
	turn += 1
	_blocked = false
	_reed_ready = true
	remaining = _cadence()

func _fight(unit: Dictionary, target: Dictionary, friend: bool) -> void:
	var stats: Dictionary = TROOPS[unit.kind]
	var ranged: bool = stats.reach >= 90.0
	var power: int = STATS[unit.kind].attack
	if ranged and target.lane == unit.lane:
		# Ranged troops prefer an exposed backliner already within range.
		for u in (enemies if friend else allies):
			if u.hp <= 0 or u.lane != unit.lane or absf(unit.x - u.x) > stats.reach:
				continue
			if (u.x > target.x if friend else u.x < target.x):
				target = u
	if friend:
		if doctrine == 1 and unit.kind in ["archer", "mage"]:
			power += 1
		if _reed_ready and _has("reed"):
			power += 3
			_reed_ready = false
		if unit.hp * 2 <= unit.max_hp and _has("ember"):
			power += 2
		if unit.kind == "monk":
			_mend(4, unit.x, unit.lane)
	elif target.kind == "guard":
		power -= 1
	unit.swing = 0.45
	unit.cooldown = stats.delay
	unit.rushing = false
	var projectile: bool = ranged or unit.lane != target.lane
	_damage(target, power, friend, unit.x, "shot" if projectile else "hit", 1.0 if projectile else 3.5, unit.lane)

func _breach(unit: Dictionary) -> void:
	enemy_hp -= unit.hp
	unit.hp = 0
	unit.moving = false
	wall_hp -= 1
	_fx("breach", GATE, unit.lane, 1, false, unit.x)

func _advance(friend: bool) -> void:
	var group := allies if friend else enemies
	var opposing := enemies if friend else allies
	var fronts := [_front(opposing, 0, not friend), _front(opposing, 1, not friend), _front(opposing, 2, not friend)]
	for unit in group:
		unit.hurt = maxf(unit.hurt - STEP, 0.0)
		unit.swing = maxf(unit.swing - STEP, 0.0)
		unit.moving = false
		if unit.hp <= 0:
			continue
		unit.cooldown = maxf(unit.cooldown - STEP, 0.0)
		var stats: Dictionary = TROOPS[unit.kind]
		var lane: int = unit.lane
		var target: Dictionary = fronts[lane]
		# A cleared line lends short-range fire into the adjacent line that is
		# closest to the gate. The helper remains available for the next rush.
		if friend and target.is_empty():
			for side in range(maxi(0, lane - 1), mini(3, lane + 2)):
				var other: Dictionary = fronts[side]
				if not other.is_empty() and (target.is_empty() or other.x < target.x):
					target = other
		var reach: float = stats.reach
		var goal: float = 395.0 - 27.0 * unit.slot if friend else GATE
		if not target.is_empty():
			if target.lane != lane:
				reach = maxf(85.0, reach)
			goal = target.x - reach if friend else target.x + reach
		# Leave room behind the leading unit. Close fighters can pass a
		# backliner, so a misplaced archer never traps a guard out of reach.
		var direction := 1.0 if friend else -1.0
		for other in group:
			if other.hp <= 0 or other.lane != lane or (other.x - unit.x) * direction <= 0:
				continue
			if stats.reach < 90.0 and TROOPS[other.kind].reach >= 90.0:
				continue
			var limit: float = other.x - 24.0 * direction
			goal = minf(goal, limit) if friend else maxf(goal, limit)
		var speed: float = 91.0 if unit.rushing else stats.speed
		if (goal - unit.x) * direction > 0.01:
			unit.x = clampf(move_toward(unit.x, goal, STEP * speed), 0.0, 618.0)
			unit.moving = true
		if not friend and unit.x <= GATE and target.is_empty():
			_breach(unit)
			if wall_hp <= 0:
				return
		elif not target.is_empty() and unit.cooldown <= 0 and absf(unit.x - target.x) <= reach + 28.0:
			_fight(unit, target, friend)
			if target.hp <= 0:
				fronts[target.lane] = _front(opposing, target.lane, not friend)

func _finish() -> void:
	if wall_hp <= 0:
		state = "defeat"
	elif wave == 2 and enemy_hp == 0:
		# At least one permanent soldier must return to carry the next save,
		# even after a last-stand win by temporary reinforcements alone.
		if not allies.slice(0, _lineup.size()).any(func(u): return u.hp > 0):
			allies[0].hp = 1
			hp += 1
			_fx("heal", allies[0].x, allies[0].lane, 1, true, GATE)
		if stage == FOES.size() - 1:
			state = "victory"
		else:
			state = "reward"
			offers = _offers_for(_seed, stage, relics)

func tick(dt: float) -> void:
	if state != "battle" or not is_finite(dt) or dt <= 0:
		return
	_clock += dt
	while _clock + 0.000001 >= STEP and state == "battle":
		_clock -= STEP
		elapsed += STEP
		supply = minf(3.0, supply + STEP / SUPPLY_SECONDS)
		if wave == 1 and elapsed + 0.000001 >= wave_at:
			_second_wave()
		remaining -= STEP
		if remaining <= 0.000001:
			_impact()
		_advance(true)
		_advance(false)
		_finish()

func snapshot() -> Dictionary:
	var save := super()
	# Recruits from rewards persist. Reinforcements belong to this battle only.
	save.health.resize(_lineup.size())
	save.hp = 0
	for life in save.health:
		save.hp += life
	save.wall_hp = 3 if save.state == "prepare" else wall_hp
	return save

func restore(data: Dictionary) -> bool:
	var lights = data.get("wall_hp", 3)
	if not _whole(lights) or lights < 1 or lights > 3:
		return false
	if not super(data):
		return false
	if state in ["reward", "victory"]:
		wall_hp = int(lights)
		wave = 2
	return true
