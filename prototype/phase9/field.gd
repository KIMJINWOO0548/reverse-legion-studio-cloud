extends "res://phase9/ink.gd"

const Book := preload("res://phase9/chronicle.gd")
const Voyage := preload("res://phase9/voyage.gd")
const LANES := ["위", "가운데", "아래"]
const BEAT := 1.18
var voyage = Voyage.new()
var mode := "title"
var selected := -1
var motion := 0.0
var result := {}
var before: Array = []
var time_left := 0.0
var duration := 3.0
var entry := 0
const ROSTER := ["guard","archer","monk","blade","mage","imp","brute","ghost","boatman","tiger"]
const TALES := {
	"guard":["탈판의 방패병","일반 공격으로 받는 피해가 1 줄어듭니다.","가람은 방패 안쪽에 동생의 키를 해마다 새겼다."],
	"archer":["산길의 각궁수","같은 줄의 맨 뒤를 먼저 노립니다.","깃털이 젖지 않게 전립을 벗어 아이에게 씌웠다."],
	"monk":["산사의 호법승","공격 전에 가장 많이 다친 아군의 체력을 4 회복합니다.","염주가 한 알 모자란다. 그날 아이 손에 쥐여 주었다."],
	"blade":["수문을 지킨 환도 검사","맨 앞을 공격합니다. 방패병 뒤에서 큰 힘을 냅니다.","물살에 떠내려간 집의 문패를 허리춤에 달고 다닌다."],
	"mage":["길을 여는 도사","뒤쪽 적을 노립니다. 궁수진의 효과도 받습니다.","부채의 주름마다 돌아올 이름을 하나씩 적어 두었다."],
	"imp":["삐딱 도깨비","줄 가장 앞의 아군을 공격합니다.","누가 불러 주면 대답하려고 하루 종일 문간에 서 있다."],
	"brute":["돌장승","앞줄의 병사부터 공격합니다. 체력이 높습니다.","돌쇠가 크게 웃으면 돌가루가 떨어져 동네 길이 하얘졌다."],
	"ghost":["길 잃은 초롱","앞줄을 지나 맨 뒤의 아군을 노립니다.","늦게 오는 식구를 마중 나온 불빛이다."],
	"boatman":["노 젓는 영감","가장 가까운 줄의 맨 앞을 공격합니다.","배삯은 받지 않는다. 대신 집으로 가는 길을 묻는다."],
	"tiger":["해를 문 산군","앞줄을 강하게 공격합니다. 오래 버틸 병사를 세우세요.","새벽을 입에 물었다가 까치한테 잔소리만 실컷 들었다."]
}
var manual := false
var fast := false

func foot(u: Dictionary, friend: bool) -> Vector2:
	var x: int = 678 - u.slot * (174 if voyage.stage < 4 else 148) - (u.lane % 2) * 28
	return Vector2(x if friend else 1600 - x, 374 + u.lane * 162)

func alive(team: Array) -> int:
	var n := 0
	for u in team:
		n += int(u.hp > 0)
	return n

func bar(pos: Vector2, w: int, h: int, current: int, maximum: int, color: Color) -> void:
	var amount := roundf(w * clampf(float(current) / maxi(maximum, 1), 0, 1))
	draw_rect(Rect2(pos - Vector2(4,4), Vector2(w+8,h+8)), INK)
	draw_rect(Rect2(pos, Vector2(w,h)), Color("#523849"))
	draw_rect(Rect2(pos, Vector2(amount,h)), color)
	draw_rect(Rect2(pos, Vector2(amount, floori(h * 0.4))), color.lightened(0.28))

func army(friend: bool) -> void:
	var team: Array = voyage.allies if friend else voyage.enemies
	var age := 1.0 - motion / BEAT
	var size := 2.56 if voyage.stage < 2 else (2.44 if voyage.stage < 4 else 2.28)
	for i in team.size():
		var u: Dictionary = team[i]
		var hp: int = u.hp
		var prev := hp
		if motion > 0:
			prev = before[0 if friend else 1][i]
			if age < 0.48:
				hp = prev
		if hp <= 0 and (prev <= 0 or age > 0.80):
			continue
		var p := foot(u, friend)
		var dir := 1 if friend else -1
		var hover := false
		var chosen := friend and selected == i and mode == "prepare"
		if mode == "prepare":
			hover = hot(("ally" if friend else "foe") + str(i), Rect2(p.x-71,p.y-144,142,154))
		var pace := 0.0
		var offset := fposmod(0.17 * i + (0.0 if friend else 0.37), 1.0)
		var pose := 0 if quiet_motion else floori(clock * 2.65 + offset * 4) % 2
		if motion > 0:
			var phase := clampf((age - offset * 0.13) * 1.32, 0, 1)
			pace = sin(phase * PI)
			if phase > 0.28 and phase < 0.72:
				pose = 2
			if not quiet_motion:
				p.x += dir * roundi(pace * (9 if u.slot == 0 else 3)) * 4
				p.y -= roundi(pace * 2) * 4
				if hp < prev and age < 0.62:
					p.x -= dir * 12
		cut(Rect2(p.x - 44, p.y - 8, 88, 16), Color("#11132670"), 12)
		if chosen or hover:
			cut(Rect2(p.x - 52, p.y - 12, 104, 20), GOLD if chosen else JADE, 8)
			diamond(p - Vector2(0,136), 10, GOLD if chosen else JADE)
		var tint := Color.WHITE
		if hp < prev and age < 0.62:
			tint = Color(1.0,0.52,0.42)
		if hp <= 0:
			tint.a = clampf((0.8-age)*4.5,0,1)
		actor(u.kind, p, size, pose, not friend, tint)
		if hp > 0:
			bar(p - Vector2(42,144), 84, 8, hp, u.max_hp, JADE if friend else RED)

func hits() -> void:
	if motion <= 0:
		return
	var age := 1.0 - motion / BEAT
	for hit in result.hits:
		var src_team: Array = voyage.allies if hit.ally else voyage.enemies
		var target_side: bool = hit.ally == hit.heal
		var dst_team: Array = voyage.allies if target_side else voyage.enemies
		if hit.src < 0 or hit.dst < 0 or hit.src >= src_team.size() or hit.dst >= dst_team.size():
			continue
		var src: Dictionary = src_team[hit.src]
		var dst: Dictionary = dst_team[hit.dst]
		var start := foot(src, hit.ally) - Vector2(0,56)
		var end := foot(dst, target_side) - Vector2(0,52)
		var tint := JADE if hit.heal else (GOLD if hit.ally else RED)
		var phase := clampf((age - (hit.src % 3)*0.034 - (0.06 if hit.ally else 0.0) - 0.1) * 2.8, 0, 1)
		if not quiet_motion and phase > 0 and phase < 1:
			var ranged: bool = src.kind in ["archer","mage","monk","ghost","boatman"]
			if ranged:
				for tail in range(4, -1, -1):
					var f := maxf(phase - tail*0.026,0.0)
					var pos := start.lerp(end,f) - Vector2(0,sin(PI*f)*68)
					var r := 12 - tail * 2
					draw_rect(Rect2(pos.snapped(Vector2(4,4)), Vector2(r,r)), PAPER if tail == 0 else tint)
			elif phase > 0.72:
				draw_line(end + Vector2(-26,28), end + Vector2(28,-32), tint, 12)
				draw_line(end + Vector2(-16,24), end + Vector2(32,-30), PAPER, 5)
		if not quiet_motion and age > 0.48 and age < 0.75:
			for n in 4:
				var spark := Vector2.RIGHT.rotated(n * PI * 0.5 + hit.dst) * (age - 0.46) * 250
				draw_rect(Rect2((end + spark).snapped(Vector2(4,4)),Vector2(8,8)), tint)
	if age >= 0.48:
		for side in [0,1]:
			var team: Array = voyage.allies if side == 0 else voyage.enemies
			for i in team.size():
				var diff: int = team[i].hp - before[side][i]
				if diff != 0:
					var p := foot(team[i],side==0)
					label(("%+d" % diff), p.x, p.y - 66 - (0 if quiet_motion else (age-0.48)*88),32,JADE if diff > 0 else PAPER,1)

func header() -> void:
	draw_rect(Rect2(0,0,1600,104), INK)
	draw_rect(Rect2(0,100,1600,4), BRASS)
	label("가람 군단  %d명" % alive(voyage.allies), 44, 44, 30, JADE)
	label("%d / %d" % [voyage.hp,voyage.max_hp], 536, 43, 26, PAPER, 2)
	bar(Vector2(44,64),492,16,voyage.hp,voyage.max_hp,Color("#349f96"))
	label("%s  %d명" % [voyage.enemy_name,alive(voyage.enemies)], 1064, 44, 30, RED)
	label("%d / %d" % [voyage.enemy_hp,voyage.enemy_max_hp], 1440, 43, 26, PAPER, 2)
	bar(Vector2(1064,64),376,16,voyage.enemy_hp,voyage.enemy_max_hp,Color("#d85650"))
	link("pause","메뉴",Rect2(1464,12,120,76))
	center("%d / 5   %s" % [voyage.stage+1, Book.PLACES[voyage.stage]], 43, 30)
	center("되찾은 이름  %d" % voyage.names, 83, 24, GOLD)

func forecast() -> void:
	if motion > 0:
		var phrase: String = ["자동 교전","반격 성공","군단 총공세"][result.action]
		if result.remembered:
			phrase = "이름을 되찾았다!"
		elif result.gained > 0:
			phrase = "흡수   +1칸"
		cut(Rect2(620,124,360,60), Color("#171526e8"))
		center(phrase,165,30,GOLD)
		return
	var warn: Dictionary = voyage.intent()
	var y: int = 316 + warn.lane * 162
	var accent := GOLD if warn.knock else RED
	for side in [-1, 1]:
		var x: int = 800 + side*658
		for k in range(-2,3):
			draw_rect(Rect2(x - side * absi(k)*12, y+k*12, 16,12), INK)
			draw_rect(Rect2(x - side * absi(k)*12 + 4, y+k*12, 8,12), accent)
	var text := "%s줄  %s  -%d" % [LANES[warn.lane], warn.name, warn.damage]
	if warn.pierce:
		text = "관통  " + text
	if warn.knock:
		text = "톡 톡!  " + text
	cut(Rect2(556,120,488,58),Color("#141329eb"))
	center(text,159,28,accent,450)
	if mode == "battle":
		var upcoming: Dictionary = voyage.intent(1)
		cut(Rect2(606,180,388,40), Color("#141329d9"))
		center("다음  %s줄 %s -%d" % [LANES[upcoming.lane],upcoming.name,upcoming.damage],208,22,PAPER,364)

func orders() -> void:
	draw_rect(Rect2(0,716,1600,184),INK)
	draw_rect(Rect2(0,716,1600,4),BRASS)
	if mode == "prepare":
		var text := "두 병사를 차례로 선택해 자리를 바꾸세요."
		if selected >= 0:
			text = "%s 선택 중   ·   맞바꿀 아군을 고르세요." % NAMES[voyage.allies[selected].kind]
		if focus_id.begins_with("ally") or focus_id.begins_with("foe"):
			var friend := focus_id.begins_with("ally")
			var team: Array = voyage.allies if friend else voyage.enemies
			var u: Dictionary = team[int(focus_id.substr(4 if friend else 3))]
			text = "%s   공격 %d   ·   %s" % [NAMES[u.kind],Voyage.STATS[u.kind].attack,TALES[u.kind][1]]
		var inspect: int = selected
		if focus_id.begins_with("ally"):
			inspect = int(focus_id.substr(4))
		if inspect >= 0 and voyage.stage < 4:
			var who: Dictionary = voyage.allies[inspect]
			var cx := 146
			panel(Rect2(cx-128,268,256,356), Color("#272437"), GOLD)
			label(NAMES[who.kind],cx,318,28,GOLD,1)
			actor(who.kind,Vector2(cx,544),4.0)
			label("체력 %d   공격 %d" % [who.hp,Voyage.STATS[who.kind].attack],cx,594,21,PAPER,1)
		link("codex","병사 도감",Rect2(1214,725,170,52))
		label(text,44,763,26,JADE,0,910)
		link("gear","보유 유물 %d" % voyage.relics.size(),Rect2(1010,725,200,52))
		for i in 3:
			var rect := Rect2(32+i*380,780,368,100)
			var active := hot("pick"+str(i),rect)
			var picked: bool = voyage.doctrine == i
			var data: Dictionary = Voyage.DOCTRINES[i]
			panel(rect, Color("#20515b") if picked else SLATE, PAPER if active else (JADE if picked else Color("#64516a")))
			label("%d  %s" % [i+1,data.name],rect.get_center().x,824,28,GOLD if picked else PAPER,1)
			label(data.desc,rect.get_center().x,860,22,PAPER,1,336)
		button("start","출진  ▶",Rect2(1200,778,364,102),true,true,34)
		return
	label("역전로",44,772,28,GOLD)
	for i in 2:
		panel(Rect2(46+i*94,796,86,60), Color("#e99439") if voyage.charge > i else SLATE, GOLD if voyage.charge > i else WINE)
		if voyage.charge > i:
			diamond(Vector2(89+i*94,826),15,PAPER)
	var warn: Dictionary = voyage.intent()
	var hint := "공격을 받아 충전하세요.  1칸은 특수 공격을 막고 2칸은 총공세를 펼칩니다."
	if warn.knock:
		hint = "두 번의 두드림!   1칸을 써서 이름을 되찾으세요." if voyage.charge > 0 else "충전이 부족합니다. 다음 두드림에 답할 수 있도록 한 칸을 남겨 두세요."
	elif warn.pierce:
		hint = "관통 공격!   충전할 수 없습니다." if warn.gain == 0 else "노가 관통을 받아냅니다."
	if motion > 0:
		hint = "군단이 교전 중입니다."
	label(hint,284,765,24,GOLD if warn.knock else PAPER,0,1010)
	link("speed", "직접 진행" if manual else ("속도 x2" if fast else "속도 x1"),Rect2(1336,722,228,54))
	for i in 3:
		var rect := Rect2(274+i*434,780,422,98)
		var available: bool = voyage.charge >= i and motion <= 0
		var active := hot("action"+str(i),rect,available)
		var surge: bool = warn.knock and i == 1 and available
		panel(rect, Color("#964536") if surge else (Color("#294d56") if available else SLATE), PAPER if active else (GOLD if surge or available else WINE))
		var text: String = ["0  받아내기", "1  응답 반격" if warn.knock else "1  반격", "2  총공세"][i]
		label(text, rect.get_center().x,822,29, PAPER if available else ASH,1)
		var desc: String = [("충전 +1" if warn.gain else "자동 공격"),"1칸  ·  차단 후 피해 %d" % voyage.damage_for(1),"2칸  ·  세 줄에 각각 %d" % int(voyage.damage_for(2)/3.0)][i]
		if i == 0 and not manual and motion <= 0:
			desc += "  %.1f초" % (time_left / (2 if fast else 1))
		label(desc,rect.get_center().x,858,22,JADE if available else ASH,1)
	if motion <= 0 and not manual:
		draw_rect(Rect2(280,886,1280*time_left/duration,6),GOLD)

func draw_field() -> void:
	header()
	army(true)
	army(false)
	hits()
	forecast()
	orders()
