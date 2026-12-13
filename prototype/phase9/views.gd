extends "res://phase9/field.gd"

var layer := ""
var saved := {}
var page := 0
var finale := 0
var muted := false
var elapsed := 0.0
var warning := ""
var stage_time := 0.0
var history := {}
var run_code := 1

func title_view() -> void:
	# Two-tone, stepped game lettering. All four glyphs share the 16px Hangul grid.
	for i in 4:
		var p := Vector2(96+i*144, 282 + (8 if i % 2 else 0))
		var glyph := "역전군단"[i]
		for offset in [Vector2(-8,8),Vector2(8,8),Vector2(0,16),Vector2(-8,-8),Vector2(8,-8)]:
			draw_string(font,p+offset,glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,144,INK)
		draw_string(font,p+Vector2(0,8),glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,144, Color("#b65d3e"))
		draw_string(font,p,glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,144,PAPER if i < 2 else GOLD)
	rule(119,254,344)
	rule(506,641,344)
	label("돌아오는 등불",380,356,32,GOLD,1)
	var units := ["monk","archer","guard","blade","mage"]
	for i in 5:
		var pose := 0 if quiet_motion else floori(clock*2.4+i*0.67)%2
		actor(units[i],Vector2(116+i*132,492),2.56,pose)
	if not saved.is_empty():
		var name: String = "마지막 선택" if saved.state == "victory" else Book.PLACES[int(saved.stage)]
		button("resume","이어하기   ·   "+name,Rect2(152,522,456,74),true)
		button("new","새 원정",Rect2(152,608,456,72))
	else:
		button("new","원정 시작",Rect2(152,528,456,80),true,true,32)
		button("practice","빠른 출진",Rect2(152,624,456,68))
	link("codex","병사 도감",Rect2(94,716,160,64))
	link("help","전투 방법",Rect2(258,716,156,64))
	link("settings","설정",Rect2(422,716,108,64))
	link("quit","나가기",Rect2(534,716,136,64))
	if not history.is_empty():
		label("기록한 결말  %d / 3" % history.size(),380,826,23,ASH,1)

func story_view() -> void:
	var text: Array
	var chapter := ""
	if mode == "intro":
		text = Book.OPENING[page]
		chapter = "그날 밤"
	elif mode == "story":
		text = Book.BEFORE[voyage.stage][page]
		chapter = "%d마당   %s" % [voyage.stage+1, Book.TITLES[voyage.stage]]
	else:
		text = Book.FINALE[finale][3][page]
		chapter = Book.FINALE[finale][2]
	label(chapter,100,203,34,GOLD)
	rule(100,604,233)
	label(text[0],100,344,28,JADE)
	# Wrap at word boundaries to keep the lantern and moon in view.
	var lines := [""]
	for word in text[1].split(" "):
		var current: String = lines.back()
		if (current.length()+1+word.length()) > 18:
			lines.append(word)
		else:
			lines[-1] = (current+" "+word).strip_edges()
	for i in lines.size():
		label(lines[i],100,423+58*i,38,PAPER,0,702)
	if mode == "intro" and page == 0:
		button("answer","1    방패를 한 번 두드린다",Rect2(90,666,532,82),true)
	else:
		var last: bool = mode == "end" and page == Book.FINALE[finale][3].size()-1
		button("next","원정 마치기" if last else "다음   ▶",Rect2(90,666,324,78),true)
	if mode != "end":
		link("skip","건너뛰기",Rect2(648 if mode == "intro" and page == 0 else 440,680,178,56))
	link("pause","메뉴",Rect2(1450,24,122,58))

func rewards_view() -> void:
	draw_rect(SCREEN,Color("#12142b60"))
	center("%s 돌파" % Book.PLACES[voyage.stage],136,54,GOLD)
	center(Book.WHISPERS[voyage.stage],209,30,PAPER,1440)
	for i in 3:
		var item: Dictionary = voyage.offers[i]
		var rect := Rect2(90 + i*484,302,452,390)
		var x := rect.get_center().x
		var active := hot("pick"+str(i),rect)
		panel(rect,Color("#38415a") if active else SLATE, GOLD if active else BRASS)
		label(str(i+1),rect.position.x+28,352,28,GOLD)
		actor(item.kind,Vector2(x,474),3.0,0 if quiet_motion else floori(clock*2.6+i)%2)
		label(NAMES[item.kind]+" 합류",x,521,26,JADE,1)
		rule(x-144,x+144,551)
		label(item.name,x,607,33,GOLD,1)
		label(item.desc,x,650,24,PAPER,1,410)
	center("유물 하나를 고르면 동료가 합류하고 전원이 회복합니다.",792,28)
	link("pause","메뉴",Rect2(1450,24,122,58))

func choice_view() -> void:
	label("마지막 나루",110,186,52,GOLD)
	label("돌아온 이름  %d개" % voyage.names,110,257,30,JADE)
	label("강 건너에서 두 번, 문이 울렸다.",110,344,34)
	for i in 3:
		var option: Array = Book.FINALE[i]
		var unlocked: bool = voyage.names >= option[1]
		var name: String = option[0] if unlocked else "이름 %d개가 필요합니다" % option[1]
		button("pick"+str(i), name, Rect2(100,432+i*108,576,86),i==2 and unlocked,unlocked)
	link("pause","메뉴",Rect2(1450,24,122,58))

func defeat_view() -> void:
	draw_rect(SCREEN,Color("#141224bd"))
	center("전열이 무너졌습니다",220,56,RED)
	center("적군 %d명 생존   ·   %d번째 교전" % [alive(voyage.enemies),voyage.turn],302,30)
	center("같은 적에게 다시 도전합니다. 병사들의 자리를 바꿔 보세요.",390,28,JADE)
	button("retry","재정비",Rect2(570,504,460,82),true)
	button("home","제목으로",Rect2(570,614,460,76))

func roster_view() -> void:
	var kind: String = ROSTER[entry]
	var info: Array = TALES[kind]
	var tint := JADE if entry < 5 else RED
	panel(Rect2(90,80,1420,732), Color("#211e32"), BRASS)
	center("병 사   도 감",164,46,GOLD)
	rule(178,1422,196)
	for i in 10:
		var idx := "entry"+str(i)
		var rect := Rect2(150+148*(i%2),232+101*floori(i/2.0),132,92)
		var chosen := hot(idx,rect)
		panel(rect, Color("#48425d") if i==entry or chosen else SLATE, GOLD if i==entry else (PAPER if chosen else Color("#5e5067")))
		actor(ROSTER[i], rect.get_center()+Vector2(0,36),1.42,0,i>=5)
	cut(Rect2(484,266,372,382), INK)
	for i in range(3):
		var edge := 133-i*12
		draw_arc(Vector2(670,450),edge,0,TAU,64,Color(tint,0.10),4)
	actor(kind,Vector2(672,596),6.0,0,entry>=5)
	label("아군" if entry < 5 else "적군",916,294,26,tint)
	label(info[0],916,360,42,PAPER,0,504)
	label("기본 체력  %d     공격  %d" % [Voyage.STATS[kind].hp,Voyage.STATS[kind].attack],916,419,28,GOLD)
	for row in 2:
		var words: String = info[row+1]
		var split := words.rfind(" ",20) if words.length()>20 else -1
		var tint_row := PAPER if row == 0 else ASH
		label(words.substr(0,split) if split>=0 else words,916,490+row*98,25,tint_row,0,520)
		if split>=0:
			label(words.substr(split+1),916,527+row*98,25,tint_row,0,520)
	button("back","돌아가기",Rect2(1000,684,348,72),true)

func overlay_view() -> void:
	regions.clear()
	draw_rect(SCREEN,Color("#0d101dcc"))
	if layer == "codex":
		roster_view()
		return
	panel(Rect2(312,104,976,696))
	var headings := {"pause":"잠시 멈춤","settings":"설정","help":"전투 방법","confirm":"새 원정","gear":"보유 유물"}
	center(headings[layer],203,44,GOLD)
	rule(396,1204,238)
	match layer:
		"pause":
			for i in 5:
				button(["back","help","gear","settings","home"][i], ["계속하기","전투 방법","보유 유물","설정","제목으로"][i], Rect2(538,274+i*84,524,68),i==0)
			center("전투 도중 나가면 해당 전투의 준비 장면에서 이어집니다.",749,24,ASH,880)
		"settings":
			button("mute","소리     "+("끔" if muted else "켬"),Rect2(520,298,560,76))
			button("motion","동작 줄이기     "+("켬" if quiet_motion else "끔"),Rect2(520,402,560,76))
			button("speed","진행     "+("직접 선택" if manual else ("자동 2배" if fast else "자동 1배")),Rect2(520,506,560,76))
		"help":
			var guide := [
				"출진 전 두 병사를 선택하면 서로 자리를 바꿉니다.",
				"세 줄에서 각자 싸우고 적을 다 쓰러뜨리면 옆줄을 돕습니다.",
				"0   공격을 받아내고 역전로를 한 칸 채웁니다.",
				"1   한 칸으로 특수 공격을 막고 반격합니다.",
				"2   두 칸을 써서 총공세를 펼칩니다. 방어는 없습니다.",
				"두드림에 1로 답하면 이름을 되찾습니다. 전투마다 한 번입니다.",
				"설정에서 직접 진행을 고르면 시간 제한이 사라집니다."
			]
			for i in guide.size():
				label(guide[i],390,302+i*55,25, JADE if i == 5 else PAPER,0,820)
		"confirm":
			center("지금 기록된 원정을 새 원정으로 덮어씁니다.",372,30)
			center("이미 본 결말 기록은 유지됩니다.",436,26,ASH)
			button("replace","새로 시작",Rect2(570,532,460,74),true)
		"gear":
			if voyage.relics.is_empty():
				center("첫 전투에서 승리하면 유물을 고를 수 있습니다.",415,28)
			for i in voyage.relics.size():
				var item: Dictionary = voyage.relics[i]
				label(item.name,390,327+i*88,28,GOLD)
				label(item.desc,1200,327+i*88,26,PAPER,2,550)
	if layer != "pause":
		button("back","돌아가기",Rect2(600,666,400,74),layer != "confirm")

func _draw() -> void:
	regions.clear()
	match mode:
		"title": title_view()
		"intro","story","end": story_view()
		"prepare","battle": draw_field()
		"reward": rewards_view()
		"defeat": defeat_view()
		"choice": choice_view()
	if layer != "":
		overlay_view()
	if warning != "":
		cut(Rect2(328,826,944,62), INK)
		center(warning,867,26,RED)
