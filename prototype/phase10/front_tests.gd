extends SceneTree

const Front = preload("res://phase10/front.gd")
var checks := 0
var errors := 0
var effects := {}

func _initialize() -> void:
	_test_controls()
	_test_breakthrough()
	_test_campaign()
	print("Front: %d / %d checks passed" % [checks - errors, checks])
	quit(1 if errors or checks < 100 else 0)

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		printerr("FAIL: ", label)

func _test_controls() -> void:
	var g = Front.new(11)
	_check(g.state == "prepare" and not g.command(0, 0), "no commands before battle")
	_check(g.swap_allies(1, 3) and g.allies[1].kind == "archer", "formation swaps")
	_check(g.allies[1].x > g.allies[3].x, "deployment follows swapped slots")
	_check(g.begin(0) and not g.begin(1), "begin once")
	_check(g.wall_hp == 3 and g.supply == 1.0, "three lanterns and one reinforcement")
	_check(not g.command(1, 1) and not g.command(2, 1) and not g.command(0, 3), "reject invalid orders")
	var x: float = g.allies[1].x
	var rival: float = g.enemies[1].x
	g.tick(0.5)
	_check(g.allies[1].x > x and g.enemies[1].x < rival, "two advancing fronts")
	var kind: String = g.summon_kind(0)
	_check(g.command(0, 0) and not g.command(0, 0), "one reinforcement per supply")
	_check(g.allies.size() == 7 and g.allies[6].lane == 0 and g.allies[6].kind == kind and g.allies[6].x < 80, "reinforcement enters from gate")
	g.tick(g.remaining + 0.01)
	_check(g.charge == 1 and g.intent().knock, "first impact charges the response")
	var lane: int = g.intent().lane
	_check(not g.command(1, (lane + 1) % 3) and g.charge == 1, "wrong lane is free")
	_check(g.command(1, lane) and g.names == 1 and g.charge == 0, "remember a name by matching the knock")
	_check(g.intent().blocked and not g.command(1, lane), "cannot repeatedly counter")
	var saved = Front.new()
	_check(saved.restore(JSON.parse_string(JSON.stringify(g.snapshot()))), "restore during battle")
	_check(saved.state == "prepare" and saved.names == 0 and saved.allies.size() == 6 and saved.allies[1].kind == "archer", "midfight checkpoint keeps only permanent troops")
	var bad: Dictionary = g.snapshot()
	bad.wall_hp = 55
	_check(not saved.restore(bad) and saved.wall_hp == 3, "corrupt lantern count ignored")
	var a = Front.new()
	var b = Front.new()
	a.begin(0)
	b.begin(0)
	a.tick(12.0)
	for i in 720:
		b.tick(1.0 / 60.0)
	_check(a.allies == b.allies and a.enemies == b.enemies and a.events == b.events, "fixed steps are presentation independent")
	a.tick(a.wave_at - a.elapsed + 0.05)
	_check(a.charge == 2 and a.command(2, 1) and a.charge == 0, "burst spends two charges")

func _test_breakthrough() -> void:
	var g = Front.new(1)
	g.begin(0)
	for ally in g.allies:
		ally.hp = 0
	g.hp = 0
	g.tick(1.0)
	_check(g.state == "battle" and g.command(0, 0) and g.allies.back().kind == "guard", "supply can rescue an empty lane")
	g.tick(70.0)
	_check(g.wall_hp == 0 and g.state == "defeat", "crossing the gate extinguishes lanterns")
	_check(g.retry() and g.wall_hp == 3 and g.allies.size() == 6 and g.wave == 1, "retry resets temporary troops, wave and wall")

func _respond(g) -> void:
	var warn: Dictionary = g.intent()
	var pressure := [0, 0, 0]
	for unit in g.enemies:
		if unit.hp > 0:
			pressure[unit.lane] += unit.hp
	var target: int = pressure.find(pressure.max())
	if g.charge > 0 and warn.knock:
		g.command(1, warn.lane)
	elif g.charge == 2 and pressure[target] >= 20:
		g.command(2, target)
	elif g.charge > 0 and warn.damage >= 9 and not g.intent(1).knock:
		g.command(1, warn.lane)
	for unit in g.allies:
		pressure[unit.lane] -= unit.hp
	if g.supply >= 1.0:
		g.command(0, pressure.find(pressure.max()))

func _test_campaign() -> void:
	var wins := [0, 0, 0, 0]
	var lengths := [0.0, 0.0, 0.0, 0.0, 0.0]
	var counts := [0, 0, 0, 0, 0]
	for run_seed in range(1, 9):
		for mode in range(4):
			var g = Front.new(run_seed)
			while g.state == "prepare":
				g.begin(mode % 3)
				while g.state == "battle" and g.elapsed < 90.0:
					if mode < 3:
						_respond(g)
					g.tick(0.5)
					for event in g.events:
						effects[event.type] = true
					g.events.clear()
				_check(g.state in ["reward", "victory", "defeat"], "no softlock")
				if mode < 3:
					lengths[g.stage] += g.elapsed
					counts[g.stage] += 1
				if g.state in ["reward", "victory"]:
					_check(g.wave == 2 and g.enemy_hp == 0 and g.wall_hp > 0, "clear both waves")
					var copy = Front.new()
					_check(copy.restore(JSON.parse_string(JSON.stringify(g.snapshot()))) and copy.state == g.state and copy.allies.size() == 6 + g.stage, "recover a cleared crossing")
					_check(copy.wall_hp == g.wall_hp and copy.wave == 2, "outcome survives JSON round trip")
					if g.state == "reward":
						_check(copy.choose((run_seed + g.stage) % 3), "recruit from restored reward")
						g = copy
					else:
						wins[mode] += 1
	for i in 5:
		lengths[i] = snappedf(lengths[i] / maxi(1, counts[i]), 0.1)
	print("Eight runs per style. Shield, ranged, healer, idle wins: ", wins)
	print("Mean seconds by crossing: ", lengths, " count: ", counts)
	print("Effects: ", effects.keys())
	_check(effects.size() == 9, "all combat effects observed")
	_check(wins[0] > 0 and wins[1] > 0 and wins[2] > 0, "multiple winning approaches")
	_check(wins[3] == 0, "idle play cannot clear the campaign")
