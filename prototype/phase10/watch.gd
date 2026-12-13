extends "res://phase10/bank.gd"

# Paper lanterns act as the gate's three lives. The knot and tassel share the
# same ink outline as the characters so the player can count them at a glance.
func lamp(cx: int, cy: int, lit: bool, k: int) -> void:
	var tint := Color("#ee6842") if lit else Color("#574557")
	var top := cy-20
	draw_rect(Rect2(cx-2,top-10,4,12),BRASS)
	cut(Rect2(cx-18,top,36,40), INK,6)
	cut(Rect2(cx-15,top+3,30,34), tint,5)
	cut(Rect2(cx-9,top+4,18,32), GOLD if lit else SLATE,4)
	draw_rect(Rect2(cx-10,top-3,20,6),BRASS)
	draw_rect(Rect2(cx-10,cy+17,20,5),BRASS)
	draw_rect(Rect2(cx-2,cy+22,4,8),VERMILION)
	diamond(Vector2(cx,cy+30),4,GOLD if lit else ASH)
	if lit:
		diamond(Vector2(cx,cy), 7+int(sin(clock*4+k)) if not quiet_motion else 7,PAPER)

const WOOD := Color("#332920")
const JADE_INK := Color("#193f39")
const RUST := Color("#a83f2a")
var painting := preload("res://phase10/folding.gd").new()

func ink_type(words: String, at: Vector2, px: int, tint: Color, middle := false) -> void:
	var dx := 0.0
	if middle:
		dx = font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5
	draw_string(font,(at-Vector2(dx,0)).round(),words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func ribbon(id: String, words: String, box: Rect2, accent := false) -> void:
	var chosen := hot(id,box)
	var color := RUST if accent else JADE_INK
	if chosen:
		color = color.lightened(0.13)
	var x := box.position.x
	var y := box.position.y
	var w := box.size.x
	var h := box.size.y
	for i in range(0,int(h),4):
		var start := float((i*17%11)+3)
		var end := float((i*31%17)+5)
		draw_rect(Rect2(x+start,y+i,w-start-end,4),color)
		if i%12==0:
			draw_rect(Rect2(x+w-end-9,y+i,20,3),color)
	for side in [0,1]:
		var cx: float = x+42 if side==0 else x+w-42
		diamond(Vector2(cx,y+h*0.5),8 if chosen else 6,GOLD)
	ink_type(words,Vector2(x+w*0.5,y+h*0.5+12),32,PAPER,true)

func title_view() -> void:
	draw_texture_rect(painting.texture(),SCREEN,false)
	var beat := 0 if quiet_motion else floori(clock*2.2)
	var breath := 0.0 if quiet_motion else sin(clock*1.6)
	var shade := Color("#4e321e48")
	# A circle of dancers. The magpie looks back at the tiger from the right.
	for group in [["tiger",1310,688,343,true],["mage",815,618,225,false],["archer",1000,588,197,false],["monk",709,736,211,false],["guard",909,778,270,false],["blade",1112,747,233,true]]:
		var x: int = group[1]
		var y: int = group[2]
		var span: float = group[3]*0.36
		cut(Rect2(x-span,y-17,span*2,24),shade,17)
		var phase := 0
		if not quiet_motion:
			if group[0]=="tiger":
				phase = floori(beat/2.0)%2
			else:
				phase = [0,2,1,3,0,1,4,5][posmod(beat+int(x/23.0),8)]
		model(group[0], Vector2(x,y+(3.0*breath if phase==3 else 0)),group[3],phase,group[4])
	for i in 4:
		var p := Vector2(86+i*129,278+(-6 if i==0 or i==3 else 0))
		ink_type("역전군단"[i],p+Vector2(2,5),127,Color("#bb8751"))
		ink_type("역전군단"[i],p,127,WOOD)
		ink_type("역전군단"[i],p+Vector2(3,0),127,WOOD)
	var stamp := Rect2(614,176,45,80)
	cut(stamp,RUST,4)
	ink_type("탈",Vector2(623,208),27,PAPER)
	ink_type("판",Vector2(623,244),27,PAPER)
	ink_type("돌 아 오 는   등 불",Vector2(351,352),34,RUST,true)
	rule(114,180,337,BRASS)
	rule(521,589,337,BRASS)
	if saved.is_empty():
		ribbon("new","첫 마당 열기",Rect2(129,439,440,84),true)
		ribbon("practice","바로 전투",Rect2(129,548,440,76))
	else:
		var loc: String = Book.PLACES[int(saved.stage)] if saved.state!="victory" else "마지막 나루"
		ribbon("resume","이어하기 · "+loc,Rect2(110,439,478,84),true)
		ribbon("new","새 원정",Rect2(129,548,440,76))
	for i in 4:
		var rect := Rect2(100+126*i,655,124,68)
		var active := hot(["codex","help","settings","quit"][i],rect)
		ink_type(["도감","조작법","설정","종료"][i],rect.get_center()+Vector2(0,10),28,RUST if active else WOOD,true)
		if active:
			rule(rect.position.x+26,rect.end.x-26,714,RUST)
	if history.size()>0:
		ink_type("결말  %d / 3" % history.size(),Vector2(350,785),22,JADE_INK,true)

func skybar() -> void:
	draw_rect(Rect2(0,0,1600,110),JADE_INK)
	woven_band(100)
	for i in 3:
		lamp(58+i*48,46,i<voyage.wall_hp,i)
	label("수문",202,49,30,GOLD)
	label("이름  %d" % voyage.names,202,83,23,JADE)
	if mode == "prepare":
		center("제 %d 마당     %s" % [voyage.stage+1,Book.PLACES[voyage.stage]],52,36,PAPER)
		center("가람 군단 %d명    대    %s 부대 %d명" % [voyage.allies.size(),voyage.enemy_name,voyage.enemies.size()],88,23,ASH)
		link("gear","유물 %d" % voyage.relics.size(),Rect2(1170,18,122,66))
		link("codex","도감",Rect2(1300,18,108,66))
	else:
		label("%s    %d / 5" % [Book.PLACES[voyage.stage],voyage.stage+1],378,49,28)
		label("적 지원군   %d초 후" % ceili(voyage.wave_at - voyage.elapsed) if voyage.wave==1 else "마지막 공세",378,83,22,RED)
		var status := "아군 %d    적 %d" % [alive(voyage.allies),alive(voyage.enemies)]
		label(status,922,53,26,PAPER,1)
		label("공세  %d / 2" % voyage.wave,922,86,22,GOLD,1)
		link("speed","느리게" if manual else ("쾌속" if fast else "보통"),Rect2(1100,19,132,66))
		button("hold","재개" if thought else "멈춤",Rect2(1244,18,138,66),thought,true,25)
	link("pause","메뉴",Rect2(1448,18,120,66))

func preview() -> void:
	var prompt := "아군 둘을 눌러 자리 교환    ·    두 차례 몰려오는 적을 막으세요."
	var friend := true
	var idx := selected
	if focus_id.begins_with("ally") or focus_id.begins_with("foe"):
		friend = focus_id.begins_with("ally")
		idx = int(focus_id.substr(4 if friend else 3))
	if idx >= 0:
		var u: Dictionary = voyage.allies[idx] if friend else voyage.enemies[idx]
		var kind: String = u.kind
		var stats: Dictionary = Front.TROOPS[kind]
		prompt = "%s     체력 %d     공격 %d     %s     %.2f초마다 공격" % [NAMES[kind],u.max_hp,Voyage.STATS[kind].attack,("원거리" if stats.reach>=90 else "근거리"),stats.delay]
		if selected >= 0:
			prompt += "     ·     맞바꿀 아군 선택"
		# Portrait occupies the middle gap, never a deployment slot.
		panel(Rect2(672,202,256,396),Color("#191b31"), GOLD if friend else RED)
		label(NAMES[kind],800,266,30,GOLD,1)
		model(kind, Vector2(800,508),235,0 if quiet_motion else floori(clock*2)%2,not friend)
		label("체력 %d    공격 %d" % [u.hp,Voyage.STATS[kind].attack],800,557,22,PAPER,1)
	else:
		panel(Rect2(704,300,192,166),SLATE,BRASS)
		center("첫 위협",349,24,ASH)
		center(CAPTIONS[voyage.intent().lane],400,32,GOLD)
		center(voyage.intent().name,439,23,PAPER,166)
	center(prompt,754,26,PAPER,1520)
	for i in 3:
		var rect := Rect2(30+i*384,778,370,100)
		var hover := hot("pick"+str(i),rect)
		var active: bool = voyage.doctrine==i
		panel(rect,TEAL if active else SLATE,PAPER if hover else (JADE if active else Color("#635373")))
		var item: Dictionary = Voyage.DOCTRINES[i]
		label("%d    %s" % [i+1,item.name],rect.get_center().x,820,28,GOLD if active else PAPER,1)
		label(item.desc,rect.get_center().x,856,22,PAPER,1)
	button("start","판을 열자  ▶",Rect2(1204,778,364,100),true,true,32)

func lane_markers() -> void:
	var threat: Dictionary = voyage.intent()
	for row in 3:
		var ground := y_of(row)
		var zone := Rect2(0,ground-143,1600,161)
		var hovered := hot("lane"+str(row),zone)
		var here := row==lane
		var marked: bool = threat.lane==row and not threat.blocked
		if here or hovered:
			draw_rect(zone,Color("#ffee9b1a") if here else Color("#ffeabd0c"))
		if here:
			draw_rect(Rect2(0,ground+12,1600,4), Color("#fff3b0b3"))
			draw_rect(Rect2(0,ground-143,1600,3),Color("#fff3b08a"))
		var tint := GOLD if here else Color("#d4bd99")
		var rect := Rect2(20,ground-111,116,84)
		panel(rect, TEAL if here else INK, tint)
		label("%d" % (row+1),78,ground-72,29,tint,1)
		label(CAPTIONS[row],78,ground-43,21,PAPER,1)
		if marked:
			var bright := GOLD if threat.knock else RED
			var x := 142
			for k in range(-2,3):
				draw_rect(Rect2(x+16-8*absi(k),ground-72+k*9,11,10), bright)
			draw_rect(Rect2(138,ground-110,5,84), bright)
		elif row==threat.lane:
			diamond(Vector2(160,ground-70),11,JADE)

func command_bar() -> void:
	var danger: Dictionary = voyage.intent()
	var lane_ok: bool = danger.lane==lane
	var focus: String = CAPTIONS[lane]
	var alert := ""
	if danger.blocked:
		alert = "특수 공격 차단   ·   %s" % CAPTIONS[danger.lane]
	elif danger.knock:
		alert = "%s   톡, 톡!    %.1f초 남음" % [CAPTIONS[danger.lane],voyage.remaining]
	else:
		alert = "%s    %s    -%d     %.1f초" % [CAPTIONS[danger.lane],danger.name,danger.damage,voyage.remaining]
	var tint := JADE if danger.blocked else (GOLD if danger.knock else RED)
	cut(Rect2(506,124,588,66),Color("#151323ec"))
	center(alert,167,28,tint,555)
	if not danger.blocked:
		draw_rect(Rect2(520,183,560*clampf(voyage.remaining/6.85,0,1),5),tint)
	var help := "1~3   길 선택      우클릭   즉시 지원      Space   작전 정지"
	if danger.knock and not danger.blocked:
		help = "%d번 길을 고르고 W로 두드림에 답하세요." % (danger.lane+1) if voyage.charge>0 else "아직 역전로가 비었습니다. 다음 공격을 흡수하세요."
	if thought:
		help = "작전 정지 중에도 명령을 내릴 수 있습니다.    Space   재개"
	if flash>0:
		help = message
	label(help,425,753,25, GOLD if flash>0 or danger.knock else PAPER,0,1140)
	label("%s 지휘 중" % focus,40,753,26,JADE)
	label("역전로",42,807,23,GOLD)
	for i in 2:
		panel(Rect2(42+72*i,821,65,54),Color("#cc6937") if i<voyage.charge else SLATE,GOLD if i<voyage.charge else WINE)
		if i<voyage.charge:
			diamond(Vector2(74+72*i,848),12,PAPER)
	label("보급  %d/3" % floori(voyage.supply),224,807,23,JADE)
	for i in 3:
		bar(Vector2(228+i*50,837),40,16,roundi((voyage.supply-i)*100),100,JADE)
	var recruit: String = NAMES[voyage.summon_kind(lane)]
	var names := ["Q    "+recruit+" 지원", "W    응답" if danger.knock else "W    반격", "E    총공세"]
	var charge_needed := "역전로 1칸"
	if danger.blocked:
		charge_needed = "공격 차단 완료"
	elif not lane_ok:
		charge_needed = "%d번 길로 이동" % (danger.lane+1)
	var ready := [voyage.supply>=1, voyage.charge>=1 and lane_ok and not danger.blocked, voyage.charge>=2]
	var values := ["보급 1    ·    "+focus,charge_needed,"역전로 2칸    ·    한 길 전체"]
	for i in 3:
		var rect := Rect2(410+i*388,773,374,104)
		var active := hot("cmd"+str(i),rect)
		var glow: bool = ready[i]
		var bg := (VERMILION if i==1 and danger.knock else TEAL) if glow else SLATE
		panel(rect,bg.lightened(0.09) if active else bg,PAPER if active else (GOLD if glow else Color("#64516c")))
		label(names[i],rect.get_center().x,819,30,PAPER if glow else ASH,1)
		label(values[i],rect.get_center().x,855,22,JADE if glow and i!=1 else PAPER,1)

func draw_field() -> void:
	skybar()
	if mode == "battle":
		space_rows()
		lane_markers()
	for row in 3:
		squad(true,row)
		squad(false,row)
	if mode == "battle":
		fx()
	draw_rect(Rect2(0,707,1600,193),Color("#242b2a"))
	woven_band(706)
	if mode == "prepare":
		preview()
	else:
		command_bar()

func woven_band(y: int) -> void:
	draw_rect(Rect2(0,y,1600,10),Color("#93613f"))
	draw_rect(Rect2(0,y+2,1600,5),Color("#cdaa62"))
	for i in 50:
		draw_rect(Rect2(12+i*32,y+2,9,5),RUST if i%2 else JADE_INK)

func panel(rect: Rect2, fill := SLATE, line := BRASS) -> void:
	var dye := fill
	if fill==SLATE:
		dye=Color("#344842")
	elif fill==WINE:
		dye=Color("#57362e")
	elif fill==Color("#903d40"):
		dye=RUST
	var thread := line
	if line in [WINE,Color("#64516c"),Color("#635373"),Color("#82687b")]:
		thread=Color("#94704d")
	super(rect,dye,thread)
	if rect.size.x>=120 and rect.size.y>=62:
		for edge in [rect.position.x+12,rect.end.x-19]:
			for seam in [rect.position.y+12,rect.end.y-20]:
				draw_rect(Rect2(edge,seam,7,7),thread)

func defeat_view() -> void:
	draw_rect(SCREEN,Color("#151422d9"))
	center("마지막 등불이 꺼졌다",216,54,GOLD)
	center("%s에서 마지막 적이 수문을 통과했습니다." % CAPTIONS[maxi(breach_lane,0)],313,29)
	center("%d초 방어   ·   지원 %d회   ·   %d차 공세" % [voyage.elapsed,total_help,voyage.wave],374,26,JADE)
	center("수비가 비는 길에 우클릭으로 지원군을 보내세요.",456,28,PAPER)
	button("retry","진형 다시 짜기",Rect2(550,535,500,80),true)
	button("home","제목으로",Rect2(550,641,500,72))

func overlay_view() -> void:
	if layer not in ["help","settings"]:
		super()
		return
	regions.clear()
	draw_rect(SCREEN,Color("#121625df"))
	panel(Rect2(264,85,1072,744))
	center("수문 방어" if layer=="help" else "설정",185,44,GOLD)
	rule(354,1246,232)
	if layer=="help":
		var lines := [
			"두 차례의 공세를 막으세요. 적 한 명이 통과하면 등불 하나가 꺼집니다.",
			"출진 전 아군 둘을 차례로 누르면 자리를 맞바꿉니다.",
			"1~3    길 선택     ·     Q    지원병 호출     ·     우클릭    해당 길에 즉시 지원",
			"적의 특수 공격을 받아내면 역전로가 한 칸 충전됩니다. 관통은 예외입니다.",
			"W    예고된 길에서 한 칸을 써서 공격을 막습니다. 두드림이면 이름을 찾습니다.",
			"E    두 칸을 써서 선택한 길에 있는 적을 모두 밀어냅니다.",
			"Space    작전 정지와 재개     ·     Esc    메뉴"
		]
		for i in lines.size():
			label(lines[i],346,306+i*56,25, JADE if i in [2,4,5] else PAPER,0,908)
	else:
		button("mute","소리     "+("끔" if muted else "켬"),Rect2(534,295,532,76))
		button("motion","동작 줄이기     "+("켬" if quiet_motion else "끔"),Rect2(534,402,532,76))
		button("speed","속도     "+("느리게" if manual else ("빠르게" if fast else "보통")),Rect2(534,509,532,76))
	button("back","돌아가기",Rect2(606,686,388,76),true)
