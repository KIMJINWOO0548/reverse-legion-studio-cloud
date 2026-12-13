extends SceneTree

const Voyage = preload("res://phase9/voyage.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	_test_first_crossing()
	_test_checkpoints()
	_test_runs()
	print("Voyage: %d of %d checks passed" % [checks - failures, checks])
	quit(1 if failures else 0)

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func _test_first_crossing() -> void:
	var game = Voyage.new(19)
	_check(game.state == "prepare" and game.stage == 0, "starts in formation")
	_check(not game.begin(9) and game.resolve(0).is_empty(), "cannot skip formation")
	_check(game.allies.size() == 6 and game.enemies.size() == 6, "six per side at the ford")
	var untouched: Array = game.allies.duplicate(true)
	_check(game.swap_allies(0, 4) and game.allies[0].kind == "monk" and game.allies[4].kind == "guard", "swap across lanes")
	_check(not game.swap_allies(-1, 0) and not game.swap_allies(1, 6), "reject bad slots")
	_check(game.swap_allies(0, 4) and game.allies == untouched, "swap twice is reversible")
	var guard_damage: int = game.intent().damage
	game.doctrine = 1
	_check(game.intent().damage == guard_damage + 3, "formation previews")
	_check(game.begin(0) and not game.begin(1) and not game.swap_allies(0, 4), "formation locked in battle")
	var opening: Dictionary = game.resolve(2)
	_check(opening.action == 0 and opening.gained == 1 and game.charge == 1, "unfunded move becomes normal action")
	var allied_sources: Dictionary = {}
	var hostile_sources: Dictionary = {}
	for hit in opening.hits:
		if hit.ally:
			allied_sources[hit.src] = true
		else:
			hostile_sources[hit.src] = true
	_check(allied_sources.size() == 6 and hostile_sources.size() >= 5, "the whole army fights")
	_check(opening.hits[0].dst == 0 and opening.hits[3].dst == 3, "guard pins the front, archer shoots the rear")
	var swapped = Voyage.new(19)
	swapped.swap_allies(0, 3)
	swapped.begin(0)
	var flank: Dictionary = swapped.resolve()
	_check(flank.hits[0].dst == 3 and flank.hits[3].dst == 0, "swapped roles retain attack targeting")
	_check(swapped.allies[0].hp < swapped.allies[0].max_hp and swapped.allies[3].hp == swapped.allies[3].max_hp, "formation determines exposure")
	_check(game.intent().knock and game.intent().lane in [0, 1, 2], "echo after opening absorption")
	var counter: Dictionary = game.resolve(1)
	_check(counter.blocked and counter.remembered and counter.taken > 0 and game.names == 1, "cancel special only and remember")
	_check(game.charge == 0 and game.turn == 3, "counter spends one charge")
	_check(counter.healed > 0, "a monk treats a wounded ally")
	var greedy = Voyage.new(19)
	greedy.begin(0)
	greedy.resolve()
	greedy.resolve()
	var burst: Dictionary = greedy.resolve(2)
	_check(burst.dealt > counter.dealt and greedy.names == 0 and greedy.charge == 0, "burst trades a name for damage")
	_check(greedy.state == "battle" and burst.taken > 0, "surviving foes answer a burst")
	while greedy.state == "battle":
		greedy.resolve(1)
	_check(greedy.resolve().is_empty() and not greedy.choose(-1) and not greedy.choose(3), "reward is a decision boundary")

func _verify_hits(game, action: int) -> void:
	var before: Array = game.allies.duplicate(true)
	var opposite: Array = game.enemies.duplicate(true)
	var result: Dictionary = game.resolve(action)
	var dealt := 0
	var taken := 0
	var healed := 0
	for hit in result.hits:
		var sources := before if hit.ally else opposite
		var targets := opposite if hit.ally else before
		if hit.heal:
			targets = sources
		var source: Dictionary = sources[hit.src]
		var target: Dictionary = targets[hit.dst]
		_check(source.hp > 0 and target.hp > 0 and hit.amount > 0, "living source and target")
		if hit.heal:
			target.hp += hit.amount
			healed += hit.amount
		else:
			target.hp -= hit.amount
			if hit.ally:
				dealt += hit.amount
			else:
				taken += hit.amount
		_check(target.hp >= 0 and target.hp <= target.max_hp, "hit and heal cap")
	_check(game.allies == before and game.enemies == opposite, "all unit mutations are replayable from hits")
	_check(result.dealt == dealt and result.taken == taken and result.healed == healed, "event sums match")
	var hp := 0
	var enemy_hp := 0
	for ally in before:
		hp += ally.hp
	for foe in opposite:
		enemy_hp += foe.hp
	_check(game.hp == hp and game.enemy_hp == enemy_hp, "aggregate matches live units")

func _roundtrip(game):
	var restored = Voyage.new(123)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(game.snapshot()))
	_check(restored.restore(saved), "valid checkpoint accepted")
	return restored

func _test_checkpoints() -> void:
	var game = Voyage.new(523)
	var legacy := {"version": 1, "seed": 523, "stage": 0, "doctrine": 1,
		"hp": 36, "names": 0, "state": "prepare", "relics": []}
	_check(game.restore(JSON.parse_string(JSON.stringify(legacy))) and game.allies.size() == 6, "regroup old pooled-health save")
	game.swap_allies(3, 5)
	game.begin(1)
	game.resolve()
	game.resolve(1)
	var before = _roundtrip(game)
	_check(before.allies[3].kind == "mage", "deployment survives mid-battle checkpoint")
	_check(before.state == "prepare" and before.hp == before.max_hp and before.names == 0 and before.doctrine == 1, "suspended battle resumes before first hit")
	while game.state == "battle":
		game.resolve(1)
	var restored = _roundtrip(game)
	_check(restored.allies == game.allies, "survivors restored at reward screen")
	if restored.offers.is_empty():
		_check(false, "reward should still have offers")
		return
	var recruit: String = restored.offers[0].kind
	_check(restored.state == "reward" and restored.offers == game.offers and restored.names == 1, "reward identity and name survive JSON")
	_check(restored.choose(0) and not restored.choose(0), "only one relic can be claimed")
	var next = _roundtrip(restored)
	_check(next.allies.size() == 7 and next.allies[6].kind == recruit and next.hp == next.max_hp, "recruit and regroup")
	_check(next.stage == 1 and next.relics == restored.relics and next.hp == restored.hp and next.intent(3) == restored.intent(3), "load next crossing")
	var clean: Dictionary = next.snapshot()
	var forged: Dictionary = clean.duplicate(true)
	forged.relics = ["oar"]
	_check(not next.restore(forged) and next.snapshot() == clean, "cannot take the fourth crossing reward at the first")
	for key in ["lineup", "health", "stage", "hp", "names", "relics", "state", "doctrine", "seed", "version"]:
		var broken: Dictionary = clean.duplicate(true)
		broken[key] = -55 if key != "relics" else ["not_a_relic"]
		_check(not next.restore(broken) and next.snapshot() == clean, "ignores malformed " + key)
	forged = clean.duplicate(true)
	forged.lineup[1] = "guard"
	_check(not next.restore(forged) and next.snapshot() == clean, "reject substituted extra guard")
	forged = clean.duplicate(true)
	forged.health[1] += 1
	_check(not next.restore(forged) and next.snapshot() == clean, "reject inflated unit HP")

func _test_runs() -> void:
	var victories := [0, 0, 0]
	var lost := 0
	var endings: Dictionary = {}
	var boss_echoes: Dictionary = {}
	var seen: Dictionary = {}
	var beats := [0, 0, 0, 0, 0]
	var battles := [0, 0, 0, 0, 0]
	for run_seed in range(1, 33):
		for order in range(5):
			var game = Voyage.new(run_seed)
			var turns := 0
			while game.state in ["prepare", "reward"] and turns < 200:
				if game.state == "reward":
					var distinct: Dictionary = {}
					for offer in game.offers:
						seen[offer.id] = true
						distinct[offer.id] = true
					_check(distinct.size() == 3 and distinct.has(Voyage.FOES[game.stage].drop), "three alternatives include enemy's relic")
					game.choose((run_seed + game.stage) % 3)
				_check(game.allies.size() == 6 + game.stage and game.enemies.size() >= game.allies.size(), "armies scale by crossing")
				game.begin(2 if order == 4 else order % 3)
				if game.stage == 4:
					# A player who took the echo must be able to charge up again.
					for offset in range(7):
						if game.intent(offset).knock:
							boss_echoes[offset] = true
							_check(not game.intent(offset + 1).pierce, "boss echo leaves an absorption window")
				while game.state == "battle" and turns < 200:
					var action := 0
					if order < 3:
						action = _counterplay(game)
					elif order == 4:
						action = 1 if game.charge > 0 else 0
					if run_seed == 1:
						_verify_hits(game, action)
					else:
						game.resolve(action)
					turns += 1
				if order < 3:
					beats[game.stage] += game.turn
					battles[game.stage] += 1
			_check(turns < 200 and game.state in ["victory", "defeat"], "run terminates")
			if game.state == "victory":
				if order < 3:
					victories[order] += 1
				endings[game.ending()] = true
				_check(game.ending() == ("home" if game.names >= 3 else "embers"), "ending follows names")
			else:
				if order == 3:
					lost += 1
				var previous: int = game.stage
				var formation: Array = game.snapshot().lineup
				_check(game.retry() and game.stage == previous and game.state == "prepare" and game.hp == game.max_hp and game.snapshot().lineup == formation, "retry keeps crossing")
	_check(seen.size() >= 10, "loot pool spans at least ten relics")
	_check(boss_echoes.size() == 2, "two distinct boss rhythms are reachable")
	_check(endings.has("home") and endings.has("embers"), "both endings are reachable")
	_check(victories.min() >= 6, "each doctrine can clear a range of seeds")
	_check(lost == 32, "unattended play cannot auto-clear")
	print("32 seeds per doctrine, victories %s, unattended losses %d" % [victories, lost])
	var averages := []
	for crossing in range(5):
		averages.append(snappedf(float(beats[crossing]) / maxi(1, battles[crossing]), 0.1))
	print("Mean beats by crossing for the three active strategies: ", averages)

func _counterplay(game) -> int:
	var intent: Dictionary = game.intent()
	if game.charge >= 1 and intent.knock:
		return 1
	if game.charge == 2 and (game.enemy_hp <= game.damage_for(2) or intent.damage <= 4):
		return 2
	if game.charge > 0 and (intent.damage >= 7 or intent.pierce or game.hp <= intent.damage):
		return 1
	return 0
