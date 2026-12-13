extends "res://phase9/gate.gd"

const Front := preload("res://phase10/front.gd")
const FOLK := ["guard","archer","monk","blade","mage"]
const VERMILION := Color("#b94039")
const TEAL := Color("#126265")
const BONE := Color("#ffe3a4")
const CAPTIONS := ["북쪽 길", "수문 앞", "남쪽 길"]
var folk := preload("res://phase10/han.gd").new()
var spirits := preload("res://phase10/spirits.gd").new()
var lane := 1
var effects: Array[Dictionary] = []
var thought := false
var flash := 0.0
var message := ""
var echo_turn := -1
var cooldown := 0.0
var finish_wait := 0.0
var breach_lane := -1
var total_help := 0
var saved_names := 0
var staged_knock := false

func _ready() -> void:
	voyage = Front.new()
	super()
	get_window().title = "역전군단  ·  돌아오는 등불"
	# Start with the new campaign, keeping old scenes runnable for comparison.
	if not saved.is_empty() and not voyage.restore(saved):
		saved = {}

func _new_run(skip: bool) -> void:
	run_code = randi_range(1,2147483646)
	voyage = Front.new(run_code)
	_record()
	_enter("prepare" if skip else "intro")

func _enter(next: String) -> void:
	effects.clear()
	offsets=[{},{}]
	projections=[{},{}]
	staged_knock=false
	flash = 0
	thought = false
	finish_wait = 0
	if next in ["prepare","battle"]:
		lane = voyage.intent().lane
		breach_lane = -1
		total_help = 0
		saved_names = voyage.names
		echo_turn = -1
	super(next)
	if mode=="title":
		river.visible=false
		lanterns.visible=false

func _telegraph() -> void:
	if echo_turn == voyage.turn:
		return
	echo_turn = voyage.turn
	music.cue("knock" if voyage.intent().knock else "turn")

func _announce(text: String, seconds := 1.5) -> void:
	message = text
	flash = seconds

func _orders(action: int) -> void:
	if mode != "battle" or layer != "" or voyage.state != "battle":
		return
	if not voyage.command(action, lane):
		if action == 0:
			_announce("보급이 한 칸 차면 지원병이 옵니다.")
		elif action == 1 and voyage.intent().blocked:
			_announce("이미 막아 냈습니다.")
		elif voyage.charge < action:
			_announce("역전로 충전이 부족합니다.")
		elif action == 1:
			_announce("%d번 길을 선택하세요." % (voyage.intent().lane + 1))
		else:
			_announce("이 길에는 적이 없습니다.")
		return
	if action == 0:
		total_help += 1
	if action == 1 and voyage.names > saved_names:
		saved_names = voyage.names
		_announce("두드림에 응답했다!   이름 +1",1.85)
	else:
		_announce(["지원군 도착","반격 성공","총공세"][action],0.85)
	music.cue(["turn","guard","burst"][action])
	_collect()
	queue_redraw()

func _collect() -> void:
	for event in voyage.events:
		if event.type == "breach":
			breach_lane = event.lane
			_announce("%s 돌파당함   등불 -1" % CAPTIONS[breach_lane])
			music.cue("lose")
		if event.type in ["hit","shot","knock"] and cooldown <= 0:
			music.cue("hit")
			cooldown = 0.42
		event.age = 0.0
		effects.append(event)
	voyage.events.clear()
	if voyage.state != "battle" and finish_wait <= 0:
		finish_wait = 0.88
		if voyage.state != "defeat":
			_record()

func _process(delta: float) -> void:
	if mode != "battle":
		super(delta)
		return
	if layer != "":
		return
	delta = minf(delta, 0.12)
	flash = maxf(0, flash-delta)
	cooldown -= delta
	if finish_wait > 0:
		finish_wait -= delta
		if finish_wait <= 0:
			_enter("choice" if voyage.state == "victory" else voyage.state)
			return
	var dt := delta * (0.0 if thought else (0.5 if manual else (1.7 if fast else 1.0)))
	clock += dt
	if voyage.state == "battle" and dt > 0:
		var wave: int = voyage.wave
		voyage.tick(dt)
		if wave != voyage.wave:
			_announce("두 번째 적군이 몰려옵니다!",1.7)
			music.cue("page")
		_telegraph()
		_collect()
	for i in range(effects.size()-1,-1,-1):
		effects[i].age += dt
		if effects[i].age > 0.74:
			effects.remove_at(i)
	queue_redraw()

func _activate(id: String) -> void:
	if layer == "" and mode == "battle":
		if id.begins_with("lane"):
			lane = int(id.substr(4))
			queue_redraw()
			return
		if id.begins_with("cmd"):
			_orders(int(id.substr(3)))
			return
		if id == "hold":
			thought = not thought
			hills.set_process(not thought and not quiet_motion)
			queue_redraw()
			return
	super(id)

func _key(key: Key, shift: bool) -> String:
	if mode == "battle" and layer == "":
		match key:
			KEY_1, KEY_2, KEY_3: return "lane"+str(key-KEY_1)
			KEY_UP: return "lane"+str(posmod(lane-1,3))
			KEY_DOWN: return "lane"+str((lane+1)%3)
			KEY_Q: return "cmd0"
			KEY_W: return "cmd1"
			KEY_E: return "cmd2"
			KEY_SPACE: return "hold"
	if mode == "prepare" and key == KEY_ENTER and layer == "":
		return "start"
	return super(key,shift)

func _input(event: InputEvent) -> void:
	if layer == "" and mode == "battle" and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		var at := over(event.position)
		if at.begins_with("lane"):
			lane = int(at.substr(4))
			_orders(0)
		return
	super(event)

func frame(kind: String, pose: int) -> Texture2D:
	return folk.get_frame(kind, pose) if kind in FOLK else spirits.get_frame(kind,pose)

func model(kind: String, base: Vector2, size: float, pose: int, reverse: bool, tint := Color.WHITE) -> void:
	var scaled := Vector2(size,size)
	var point := (base - Vector2(size * 0.5, size * 0.975)).round()
	draw_texture_rect(frame(kind,pose), Rect2(point,Vector2(-scaled.x if reverse else scaled.x,scaled.y)), false,tint)

func actor(kind: String, base: Vector2, scale_px := 2.0, pose := 0, reverse := false, tint := Color.WHITE) -> void:
	model(kind,base,roundf(56*scale_px),pose,reverse,tint)

func y_of(row: int) -> int:
	return 367+row*161

func position_of(u: Dictionary, friend: bool) -> Vector2:
	var x: float = u.x * 2.5
	if mode == "prepare":
		x = 595 - u.slot * 143 if friend else 1005 + u.slot * 143
		x -= 24 if u.lane == 1 else 0
	return Vector2(x,y_of(u.lane))

func pose_for(u: Dictionary, offset: int) -> int:
	if quiet_motion:
		return 5 if u.swing > 0.16 else 0
	if u.hurt > 0.085:
		return 6
	if u.swing > 0.0:
		return 4 if u.swing > 0.30 else 5
	if u.moving:
		return 2+floori(clock*7.25+offset)%2
	return floori(clock*2.2+offset*0.37)%2

# The simulation measures reach from each soldier's feet. Draw followers
# behind the leader with sufficient room for broad sleeves and health bars.
var offsets := [{},{}]
var projections := [{},{}]
var last_frame := -1.0

func space_rows() -> void:
	var dt := clampf(clock-last_frame,0,0.12)
	last_frame=clock
	for side in 2:
		var units: Array = voyage.allies if side==0 else voyage.enemies
		var direction := -1.0 if side==0 else 1.0
		for row in 3:
			var order: Array[int] = []
			for i in units.size():
				if units[i].lane==row and units[i].hp>0:
					order.append(i)
			order.sort_custom(func(i:int,j:int) -> bool:
				return units[i].x*direction < units[j].x*direction)
			if order.is_empty():
				continue
			var lead: float=units[order.front()].x*2.5
			var span := maxf(0.0,lead-176 if side==0 else 1534-lead)
			var gap := minf(111.0,span/maxi(order.size()-1,1))
			var prev := lead-direction*gap
			for i in order:
				var raw: float=units[i].x*2.5
				var x := maxf(raw*direction,prev*direction+gap)*direction
				x=clampf(x,145,1540)
				var prior: float=offsets[side].get(i,x)
				offsets[side][i]=move_toward(prior,x,dt*500)
				prev=x
				projections[side][i]=Vector3(raw,row,offsets[side][i])

func effect_anchor(raw:float, row:int, friend:bool) -> float:
	var closest:=32.0
	var x:=raw
	var side:=0 if friend else 1
	for i in projections[side]:
		var p: Vector3=projections[side][i]
		var distance:=absf(p.x-raw)
		if int(p.y)==row and distance<closest:
			closest=distance
			x=p.z
	return x

func squad(side: bool, row: int) -> void:
	var army_set: Array = voyage.allies if side else voyage.enemies
	for idx in range(army_set.size()-1,-1,-1):
		var u: Dictionary = army_set[idx]
		if u.lane != row or u.hp <= 0:
			continue
		var p := position_of(u,side)
		if mode=="battle":
			p.x = offsets[0 if side else 1].get(idx,p.x)
		var chosen := mode == "prepare" and selected == idx and side
		var lit := false
		if mode == "prepare":
			lit = hot(("ally" if side else "foe")+str(idx),Rect2(p.x-67,p.y-138,134,150))
		var size := 154.0 if mode == "prepare" else 122.0
		if u.kind in ["brute","tiger"]:
			size += 12
		if u.kind in ["imp","ghost"]:
			size -= 8
		if mode == "battle":
			p.y += 5 if idx%2 == 0 else -5
		cut(Rect2(p.x-44,p.y-10,88,18),Color("#12112465"),14)
		if chosen or lit:
			cut(Rect2(p.x-58,p.y-11,116,21),GOLD if chosen else JADE)
		var state := pose_for(u,idx)
		var pos := p
		if state == 5 and not quiet_motion:
			pos.x += 9 if side else -9
		if state == 6:
			pos.x += -6 if side else 6
		model(u.kind,pos,size,state,not side,Color("#ffb698") if state == 6 else Color.WHITE)
		var color := JADE if side else RED
		if mode == "battle":
			bar(p-Vector2(31,131),62,6,u.hp,u.max_hp,color)
		elif chosen or lit:
			diamond(p-Vector2(0,151),11,GOLD if chosen else JADE)

func fx() -> void:
	for event in effects:
		var t: float = event.age
		var p := Vector2(event.x*2.5,y_of(event.lane)-66)
		var tint := GOLD if event.ally else RED
		var origin := Vector2(event.from_x*2.5,y_of(event.from_lane)-64)
		var path: String = event.type
		if not event.has("victim"):
			event.victim=effect_anchor(p.x,event.lane,not event.ally or path in ["heal","block","summon"])
			event.thrower=effect_anchor(origin.x,event.from_lane,event.ally)
		p.x=event.victim
		origin.x=event.thrower
		if path == "shot" and t < 0.2 and not quiet_motion:
			for j in 5:
				var a := clampf(t*5-j*0.036,0,1)
				var v := origin.lerp(p,a)-Vector2(0,48*sin(a*PI))
				diamond(v, 9-j, PAPER if j==0 else tint)
		if path == "burst" and t < 0.52:
			var edge := minf(1580,168+t*3000)
			var y := p.y
			draw_rect(Rect2(148,y-42,edge-148,84),Color(GOLD,0.35*(1-1.8*t)))
			for i in range(13):
				var h := i*10-60
				draw_rect(Rect2(edge-absf(h)*0.7,y+h,14,10),BONE)
		if path == "block" or path == "summon" or path == "heal":
			if t < 0.4:
				for j in 8:
					var angle := TAU*j/8+t
					var v := p+Vector2(cos(angle),sin(angle))*(42+80*t)
					diamond(v,8,JADE)
		if path in ["hit","shot","heal","knock"]:
			var life := t - (0.15 if path == "shot" else 0.0)
			if life < 0:
				continue
			if path == "heal":
				tint = JADE
			if life < 0.19 and not quiet_motion:
				for j in range(5):
					var a: float = j*1.257+event.amount*0.12
					var point := p+Vector2(cos(a),sin(a))*(16+life*240)
					diamond(point,7,PAPER if j==0 else tint)
			if life <= 0.47 and event.amount > 0:
				var text := ("+" if path=="heal" else "-")+str(event.amount)
				var x := p.x+(31 if event.ally else -31)
				var y := p.y-15-56*life
				cut(Rect2(x-23,y-23,46,29),Color("#272524bd"),4)
				label(text,x,y,23,JADE if path=="heal" else PAPER,1)
