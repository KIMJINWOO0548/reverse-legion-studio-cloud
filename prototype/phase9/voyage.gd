extends RefCounted

# A turn is resolved by the presentation clock. Forecasting never advances the run.
const DOCTRINES := [
	{"name": "방패진", "desc": "일반 예고 피해 3 감소"},
	{"name": "궁수진", "desc": "궁수·술사 피해 +1"},
	{"name": "호법진", "desc": "1칸 반격 시 부상병 6 회복"},
]

# Deployment is column-major. Indices 0,1,2 occupy the three leading slots.
const STARTERS := ["guard", "blade", "guard", "archer", "monk", "mage"]
const STATS := {
	"guard": {"hp": 34, "attack": 3},
	"blade": {"hp": 27, "attack": 5},
	"archer": {"hp": 18, "attack": 4},
	"monk": {"hp": 20, "attack": 2},
	"mage": {"hp": 17, "attack": 3},
	"imp": {"hp": 19, "attack": 4},
	"ghost": {"hp": 15, "attack": 4},
	"brute": {"hp": 26, "attack": 5},
	"boatman": {"hp": 22, "attack": 4},
	"tiger": {"hp": 47, "attack": 6},
}

const FOES := [
	{"name": "돌쇠", "drop": "horn", "units": ["imp", "brute", "imp", "imp", "imp", "imp"]},
	{"name": "등불지기", "drop": "wick", "swap_at": 2,
		"units": ["imp", "boatman", "imp", "ghost", "imp", "ghost", "imp"]},
	{"name": "쌍도깨비", "drop": "twins", "swap_at": 2,
		"units": ["brute", "imp", "brute", "imp", "ghost", "imp", "imp", "imp"]},
	{"name": "저승 뱃사공", "drop": "oar", "swap_at": 3,
		"units": ["imp", "brute", "imp", "ghost", "boatman", "ghost", "imp", "boatman", "imp"]},
	{"name": "산군", "swap_at": 1,
		"units": ["imp", "tiger", "imp", "imp", "boatman", "imp", "ghost", "imp", "ghost", "imp", "ghost", "imp"]},
]

const RELICS := {
	"horn": {"name": "금 간 뿔", "desc": "1칸 반격 피해 +4", "kind": "blade"},
	"wick": {"name": "꺼지지 않는 심지", "desc": "매 전투를 1칸 충전한 채 시작", "kind": "mage"},
	"twins": {"name": "쌍둥이 매듭", "desc": "2칸 총공세 각 줄 피해 +4", "kind": "archer"},
	"oar": {"name": "거슬러 가는 노", "desc": "관통도 흡수하면 1칸 충전", "kind": "guard"},
	"tile": {"name": "처마 끝 기와", "desc": "일반 예고 피해 2 감소", "kind": "guard"},
	"charm": {"name": "문지방 부적", "desc": "관통 예고 피해 4 감소", "kind": "mage"},
	"ink": {"name": "이름 먹물", "desc": "이름을 되찾으면 부상병 10 회복", "kind": "monk"},
	"rice": {"name": "새벽 주먹밥", "desc": "모든 아군의 최대 체력 +3", "kind": "guard"},
	"string": {"name": "홍실 한 타래", "desc": "1칸 반격마다 부상병 4 회복", "kind": "monk"},
	"reed": {"name": "마른 갈대", "desc": "매 턴 첫 아군 공격 피해 +3", "kind": "archer"},
	"bell": {"name": "서낭 방울", "desc": "2칸 총공세 시 부상병 9 회복", "kind": "blade"},
	"ember": {"name": "불씨 주머니", "desc": "체력 절반 이하인 아군 피해 +2", "kind": "blade"},
}

# Each row has a distinct rhythm: impact, memory, safe beat or pierce.
const PATTERNS := [
	[["돌밀기", 4], ["문 두드림", 10, "knock"], ["어깨치기", 5], ["돌망치", 13], ["돌밀기", 4]],
	[["등불 흔들기", 5], ["혼불", 6, "pierce"], ["뱃전 두드림", 12, "knock"], ["물안개", 4], ["길 잃은 불", 10, "pierce"]],
	[["첫째의 발길질", 5], ["둘째의 장난", 4], ["마주 두드림", 14, "knock"], ["엇박자", 7], ["겹망치", 15], ["돌가루", 5, "pierce"]],
	[["물살 가르기", 6], ["저승 물결", 9, "pierce"], ["물보라", 4], ["빈 노 두드림", 13, "knock"], ["물귀신", 11, "pierce"], ["역류", 5]],
	[["앞발 휘두르기", 6], ["산울림", 5], ["심장 두드림", 16, "knock"], ["산안개", 5], ["범의 눈", 10, "pierce"], ["포효", 14], ["발톱 자국", 6]],
]

const NAMES_TO_RETURN := 3

var stage := 0
var state := "prepare"
var enemy_name: String
var hp: int
var max_hp: int
var enemy_hp: int
var enemy_max_hp: int
var charge := 0
var turn := 1
var names := 0
var doctrine := 0
var allies: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var relics: Array[Dictionary] = []
var offers: Array[Dictionary] = []
var _lineup: Array = STARTERS.duplicate()
var _seed: int
var _pattern: Array
var _entry_names := 0

func _init(run_seed: int = 1) -> void:
	_seed = run_seed & 0x7fffffff
	_prepare()

func _rng(run_seed: int, crossing: int, salt: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 1009 + crossing * 101 + salt
	return rng

func _deploy(kinds: Array, bonus: int) -> Array[Dictionary]:
	var troops: Array[Dictionary] = []
	for index in range(kinds.size()):
		var kind: String = kinds[index]
		var life: int = STATS[kind].hp + bonus
		troops.append({"kind": kind, "hp": life, "max_hp": life,
			"lane": index % 3, "slot": floori(index / 3.0)})
	return troops

func _total(troops: Array[Dictionary]) -> int:
	var total := 0
	for unit in troops:
		total += unit.hp
	return total

func swap_allies(a: int, b: int) -> bool:
	if state != "prepare" or a == b or mini(a, b) < 0 or maxi(a, b) >= _lineup.size():
		return false
	var first: String = _lineup[a]
	_lineup[a] = _lineup[b]
	_lineup[b] = first
	allies = _deploy(_lineup, 3 if _has("rice") else 0)
	return true

func _prepare() -> void:
	state = "prepare"
	_entry_names = names
	enemy_name = FOES[stage].name
	allies = _deploy(_lineup, 3 if _has("rice") else 0)
	enemies = _deploy(FOES[stage].units, stage + 1 if stage > 0 else 0)
	hp = _total(allies)
	max_hp = hp
	enemy_hp = _total(enemies)
	enemy_max_hp = enemy_hp
	turn = 1
	charge = 1 if _has("wick") else 0
	offers.clear()
	_pattern = PATTERNS[stage].duplicate(true)
	# Keep the first tutorial fixed, and vary later windows without hiding intent.
	if stage > 0:
		var rng := _rng(_seed, stage, 43)
		if rng.randi_range(0, 1) == 1:
			var index: int = FOES[stage].swap_at
			var first: Array = _pattern[index]
			_pattern[index] = _pattern[index + 1]
			_pattern[index + 1] = first
		for attack in _pattern:
			attack[1] += rng.randi_range(-1, 1)

func begin(index: int) -> bool:
	if state != "prepare" or index < 0 or index >= DOCTRINES.size():
		return false
	doctrine = index
	state = "battle"
	return true

# A fighter switches lanes only when its lane is empty. Scan in slot order
# to break ties; ranged attacks pressure the back line.
func _target(units: Array[Dictionary], lane: int, rear := false) -> int:
	var best := -1
	var distance := 3
	for index in range(units.size()):
		var unit := units[index]
		if unit.hp == 0:
			continue
		var gap := absi(lane - unit.lane)
		if gap < distance or (gap == distance and rear):
			best = index
			distance = gap
			if gap == 0 and not rear:
				break
	return best

func intent(offset: int = 0) -> Dictionary:
	var attack: Array = _pattern[posmod(turn - 1 + offset, _pattern.size())]
	var pierce := attack.has("pierce")
	var knock := attack.has("knock") and names == _entry_names
	var damage: int = attack[1]
	if pierce:
		if _has("charm"):
			damage -= 4
	else:
		if doctrine == 0:
			damage -= 3
		if _has("tile"):
			damage -= 2
	var lane := posmod(turn + offset + stage * 2, 3)
	var focused := _target(allies, lane, pierce)
	if focused != -1:
		lane = allies[focused].lane
	var can_absorb := not pierce or _has("oar")
	return {
		"name": attack[0], "damage": maxi(damage, 0), "knock": knock, "pierce": pierce,
		"gain": 1 if can_absorb and charge < 2 else 0, "lane": lane
	}

func damage_for(action: int) -> int:
	if action == 1:
		return 10 if _has("horn") else 6
	if action == 2:
		return 42 if _has("twins") else 30
	return 0

func _strike(friendly: bool, src: int, dst: int, power: int, hits: Array) -> void:
	if power <= 0 or dst < 0 or src < 0:
		return
	var target := enemies[dst] if friendly else allies[dst]
	var amount := mini(target.hp, power)
	target.hp -= amount
	if friendly:
		enemy_hp -= amount
	else:
		hp -= amount
	hits.append({"ally": friendly, "src": src, "dst": dst, "amount": amount, "heal": false})

func _heal(src: int, power: int, hits: Array) -> void:
	var wounded := -1
	var missing := 0
	for index in range(allies.size()):
		var unit := allies[index]
		if unit.hp > 0 and unit.max_hp - unit.hp > missing:
			wounded = index
			missing = unit.max_hp - unit.hp
	if wounded < 0:
		return
	var amount := mini(missing, power)
	allies[wounded].hp += amount
	hp += amount
	hits.append({"ally": true, "src": src, "dst": wounded, "amount": amount, "heal": true})

func _advance_army(friendly: bool, hits: Array) -> void:
	var troops := allies if friendly else enemies
	var opponents := enemies if friendly else allies
	var first := true
	for index in range(troops.size()):
		var unit := troops[index]
		if unit.hp == 0:
			continue
		var ranged: bool = unit.kind in ["archer", "mage", "ghost"]
		var dst := _target(opponents, unit.lane, ranged)
		if dst < 0:
			break
		var power: int = STATS[unit.kind].attack
		if friendly:
			if doctrine == 1 and ranged:
				power += 1
			if first and _has("reed"):
				power += 3
			if unit.hp * 2 <= unit.max_hp and _has("ember"):
				power += 2
			if unit.kind == "monk":
				_heal(index, 4, hits)
		elif opponents[dst].kind == "guard":
			power -= 1
		_strike(friendly, index, dst, power, hits)
		first = false

func _command(action: int, incoming: Dictionary, hits: Array) -> void:
	var src := _target(allies, incoming.lane)
	if action == 1:
		_strike(true, src, _target(enemies, incoming.lane), damage_for(1), hits)
		var recovery := 6 if doctrine == 2 else 0
		if _has("string"):
			recovery += 4
		if incoming.knock:
			names += 1
			if _has("ink"):
				recovery += 10
		if recovery > 0:
			_heal(src, recovery, hits)
	elif action == 2:
		var power := floori(damage_for(2) / 3.0)
		for lane in range(3):
			_strike(true, _target(allies, lane), _target(enemies, lane), power, hits)
		if _has("bell"):
			_heal(src, 9, hits)

func resolve(action: int = 0) -> Dictionary:
	if state != "battle":
		return {}
	if action < 0 or action > charge:
		action = 0
	var incoming := intent()
	var gained: int = incoming.gain if action == 0 else 0
	charge += gained - action
	var initial_hp := hp
	var initial_foe_hp := enemy_hp
	var hits := []
	_command(action, incoming, hits)
	_advance_army(true, hits)
	var healed := hp - initial_hp
	if enemy_hp > 0:
		if action != 1:
			var src := _target(enemies, incoming.lane)
			var dst := _target(allies, incoming.lane, incoming.pierce)
			_strike(false, src, dst, incoming.damage, hits)
		_advance_army(false, hits)
	if enemy_hp == 0:
		if stage == FOES.size() - 1:
			state = "victory"
		else:
			state = "reward"
			offers = _offers_for(_seed, stage, relics)
	elif hp == 0:
		state = "defeat"
	else:
		turn += 1
	return {
		"action": action, "dealt": initial_foe_hp - enemy_hp, "taken": initial_hp + healed - hp,
		"healed": healed, "gained": gained, "blocked": action == 1,
		"remembered": action == 1 and incoming.knock, "hits": hits
	}

func _has(id: String) -> bool:
	for item in relics:
		if item.id == id:
			return true
	return false

func _relic(id: String) -> Dictionary:
	return {"id": id, "name": RELICS[id].name, "desc": RELICS[id].desc, "kind": RELICS[id].kind}

func _offers_for(run_seed: int, crossing: int, taken: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var pool: Array = RELICS.keys()
	# Keep all encounter-specific items for their owners' reward screens.
	for foe in FOES:
		pool.erase(foe.get("drop"))
	for item in taken:
		pool.erase(item.id)
	var rng := _rng(run_seed, crossing, 17)
	var unique_index := rng.randi_range(0, 2)
	for index in range(3):
		if index == unique_index:
			result.append(_relic(FOES[crossing].drop))
		else:
			result.append(_relic(pool.pop_at(rng.randi_range(0, pool.size() - 1))))
	return result

func choose(index: int) -> bool:
	if state != "reward" or index < 0 or index >= offers.size():
		return false
	var relic := offers[index]
	relics.append(relic)
	_lineup.append(relic.kind)
	stage += 1
	_prepare()
	return true

func retry() -> bool:
	if state != "defeat":
		return false
	names = _entry_names
	_prepare()
	return true

func ending() -> String:
	if state != "victory":
		return ""
	return "home" if names >= NAMES_TO_RETURN else "embers"

func snapshot() -> Dictionary:
	var cleared := state in ["reward", "victory"]
	var ids: Array[String] = []
	for item in relics:
		ids.append(item.id)
	var health: Array[int] = []
	for unit in allies:
		health.append(unit.hp if cleared else unit.max_hp)
	return {
		"version": 2, "seed": _seed, "stage": stage, "doctrine": doctrine,
		"hp": hp if cleared else max_hp, "names": names if cleared else _entry_names,
		"state": state if cleared else "prepare", "relics": ids,
		"lineup": _lineup.duplicate(), "health": health
	}

func _whole(value: Variant) -> bool:
	if typeof(value) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	return is_finite(value) and value >= 0 and value <= 0x7fffffff and floor(value) == value

func restore(data: Dictionary) -> bool:
	for key in ["version", "seed", "stage", "doctrine", "hp", "names"]:
		if not _whole(data.get(key)):
			return false
	if int(data.version) not in [1, 2] or data.stage >= FOES.size() or data.doctrine >= DOCTRINES.size():
		return false
	if data.get("state") not in ["prepare", "reward", "victory"]:
		return false
	if data.state != "prepare" and (data.state == "victory") != (data.stage == FOES.size() - 1):
		return false
	if not data.get("relics") is Array or data.relics.size() != data.stage:
		return false
	if data.hp <= 0 or data.names > data.stage + int(data.state != "prepare"):
		return false
	var items: Array[Dictionary] = []
	var roster: Array = STARTERS.duplicate()
	for index in range(data.relics.size()):
		var id = data.relics[index]
		if not id is String or not RELICS.has(id):
			return false
		var item := _relic(id)
		if not _offers_for(int(data.seed), index, items).has(item):
			return false
		items.append(item)
		roster.append(item.kind)

	# The previous duel checkpoint had one pooled health total. Regroup that
	# squad on migration, keeping collected names, relics and the next reward.
	if data.version == 2:
		if not data.get("lineup") is Array or not data.get("health") is Array:
			return false
		if data.lineup.size() != roster.size() or data.health.size() != roster.size():
			return false
		var remaining := roster.duplicate()
		var total := 0
		for i in range(roster.size()):
			var kind = data.lineup[i]
			var life = data.health[i]
			if not kind is String or not remaining.has(kind) or not _whole(life):
				return false
			remaining.erase(kind)
			var limit: int = STATS[kind].hp + (3 if data.relics.has("rice") else 0)
			if life > limit or (data.state == "prepare" and life != limit):
				return false
			total += int(life)
		if total != data.hp:
			return false
		roster = data.lineup.duplicate()
	elif data.hp > (44 if data.relics.has("rice") else 36):
		return false

	_seed = int(data.seed)
	stage = int(data.stage)
	doctrine = int(data.doctrine)
	names = int(data.names)
	relics = items
	_lineup = roster
	_prepare()
	state = data.state
	if state != "prepare":
		if data.version == 2:
			for index in range(allies.size()):
				allies[index].hp = int(data.health[index])
			hp = _total(allies)
		for foe in enemies:
			foe.hp = 0
		enemy_hp = 0
		if state == "reward":
			offers = _offers_for(_seed, stage, relics)
	return true
