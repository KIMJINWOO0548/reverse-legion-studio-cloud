extends "res://phase9/views.gd"

const SAVE := "user://crossing.cfg"
var scene := SubViewport.new()
var river := ColorRect.new()
var tide := ShaderMaterial.new()
var lanterns := preload("res://phase9/lanterns.gd").new()
var hills := preload("res://phase9/hills.gd").new()
var music := preload("res://phase9/music.gd").new()
var echo_age := 10.0
var prior_layer := ""
var voiced := false

func _ready() -> void:
	var win := get_window()
	win.content_scale_size = Vector2i(1600,900)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	if DisplayServer.get_name() != "headless":
		var bounds := DisplayServer.screen_get_usable_rect(win.current_screen)
		var factor := minf(1, minf((bounds.size.x-48)/1280.0,(bounds.size.y-88)/720.0))
		win.min_size = Vector2i(800,450)
		win.size = Vector2i(1280*factor,720*factor)
		if win.position.x > -1500:
			win.position = bounds.get_center() - win.size / 2
	win.title = "역전군단  ‧  돌아오는 등불"
	setup_art()
	scene.size = Vector2i(400,225)
	scene.disable_3d = true
	scene.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	scene.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(scene)
	river.size = Vector2(400,225)
	tide.shader = preload("res://phase9/tide.gdshader")
	river.material = tide
	scene.add_child(river)
	lanterns.scale = Vector2(0.25,0.25)
	scene.add_child(lanterns)
	scene.add_child(hills)
	var backdrop := Sprite2D.new()
	backdrop.centered = false
	backdrop.texture = scene.get_texture()
	backdrop.scale = Vector2(4,4)
	backdrop.show_behind_parent = true
	add_child(backdrop)
	add_child(music)
	_load_record()
	music.set_muted(muted)
	_enter("title")

func _load_record() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) != OK and cfg.load(SAVE+".bak") != OK:
		return
	muted = cfg.get_value("settings","mute",false) == true
	quiet_motion = cfg.get_value("settings","quiet",false) == true
	fast = cfg.get_value("settings","fast",false) == true
	manual = cfg.get_value("settings","manual",false) == true
	var seen = cfg.get_value("story","seen",{})
	if seen is Dictionary:
		history = seen
	var data = cfg.get_value("story","voyage",{})
	if data is Dictionary and not data.is_empty():
		if Voyage.new().restore(data):
			saved = data
		else:
			warning = "저장된 원정을 읽을 수 없습니다."

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings","mute", muted)
	cfg.set_value("settings","quiet", quiet_motion)
	cfg.set_value("settings","fast", fast)
	cfg.set_value("settings","manual", manual)
	cfg.set_value("story","seen", history)
	cfg.set_value("story","voyage",saved)
	var path := ProjectSettings.globalize_path(SAVE)
	if cfg.save(SAVE+".tmp") != OK:
		warning = "저장 실패   ·   디스크 여유 공간을 확인하세요."
		return
	if FileAccess.file_exists(SAVE) and DirAccess.rename_absolute(path,path+".bak") != OK:
		warning = "이전 원정을 보관할 수 없어 저장하지 못했습니다."
		return
	if DirAccess.rename_absolute(path+".tmp",path) != OK:
		warning = "저장 실패   ·   이전 기록을 사용합니다."
	else:
		warning = ""

func _record() -> void:
	saved = voyage.snapshot()
	_save()

func _reset_focus() -> void:
	focus_id = ""
	regions.clear()
	queue_redraw()

func _enter(next: String) -> void:
	mode = next
	layer = ""
	page = 0
	selected = -1
	elapsed = 0
	motion = 0
	_reset_focus()
	var on_field := mode in ["battle","prepare","defeat"]
	hills.visible = on_field
	lanterns.visible = not on_field
	river.visible = not on_field
	if mode == "prepare":
		hills.configure(voyage.stage,quiet_motion)
	hills.set_process(on_field and not quiet_motion)
	match mode:
		"title": music.set_scene("title")
		"intro":
			music.set_scene("story")
			_sound("knock")
		"story": music.set_scene("story")
		"prepare":
			music.set_scene("story")
			_record()
		"battle":
			music.set_scene("battle")
			_telegraph()
		"reward":
			music.set_scene("reward")
			music.cue("win")
		"defeat":
			music.set_scene("story")
			music.cue("lose")
		"choice":
			music.set_scene("ending")
			_sound("knock")
		"end":
			music.set_scene("ending")
			_sound("guard" if finale == 2 else "page")
	_update_sky()

func _sound(cue: String) -> void:
	music.cue(cue)
	if cue == "knock" or cue == "guard":
		echo_age = 0

func _update_sky() -> void:
	if not river.visible:
		return
	var dawn := 0.0
	if mode == "end":
		dawn = (0.32 + 0.24*page + minf(0.2,elapsed*0.12)) if not quiet_motion else 0.8
	elif mode in ["story","reward","choice"]:
		dawn = voyage.stage * 0.085
	tide.set_shader_parameter("seconds",0.0 if quiet_motion else clock)
	tide.set_shader_parameter("dawn",dawn)
	lanterns.frame(clock,3 if mode == "title" else voyage.names,echo_age,quiet_motion)

func _telegraph() -> void:
	var warn: Dictionary = voyage.intent()
	duration = 5.5 if warn.knock else 3.0
	if voyage.stage == 0 and voyage.turn <= 2:
		duration += 2.0
	time_left = duration
	_sound("knock" if warn.knock else "turn")
	_reset_focus()

func _resolve(action: int) -> void:
	if motion > 0 or voyage.state != "battle" or action > voyage.charge:
		return
	before = [[],[]]
	for u in voyage.allies:
		before[0].append(u.hp)
	for u in voyage.enemies:
		before[1].append(u.hp)
	result = voyage.resolve(action)
	motion = BEAT
	voiced = false
	_reset_focus()
	if voyage.state in ["reward","victory"]:
		_record()

func _process(delta: float) -> void:
	if layer != "":
		return
	delta = minf(0.1,delta)
	clock += delta
	echo_age += delta
	elapsed += delta
	_update_sky()
	if mode == "battle":
		var dt := delta * (2 if fast and not manual else 1)
		if motion > 0:
			motion = maxf(0, motion-dt)
			if not voiced and motion < BEAT * 0.55:
				music.cue(["hit","guard","burst"][result.action])
				voiced = true
			if motion <= 0:
				match voyage.state:
					"battle": _telegraph()
					"victory": _enter("choice")
					_: _enter(voyage.state)
		elif not manual:
			time_left -= dt
			if time_left <= 0:
				_resolve(0)
	queue_redraw()

func _new_run(skip: bool) -> void:
	run_code = randi_range(1,2147483646)
	voyage = Voyage.new(run_code)
	_record()
	_enter("prepare" if skip else "intro")

func _next() -> void:
	page += 1
	match mode:
		"intro":
			if page == Book.OPENING.size():
				_enter("story")
			else:
				_sound(Book.OPENING[page][2])
		"story":
			if page == Book.BEFORE[voyage.stage].size():
				_enter("prepare")
			else:
				_sound("knock" if voyage.stage == 0 else "page")
		"end":
			if page == Book.FINALE[finale][3].size():
				history[finale] = true
				saved = {}
				_save()
				_enter("title")
			else:
				_sound("knock" if finale == 2 and page == 1 else "page")
	_reset_focus()

func _overlay(kind: String) -> void:
	prior_layer = layer if kind in ["help","settings","gear"] else ""
	layer = kind
	hills.set_process(hills.visible and not quiet_motion and layer == "")
	scene.render_target_update_mode = SubViewport.UPDATE_ALWAYS if layer == "" else SubViewport.UPDATE_DISABLED
	_reset_focus()

func _pick(index: int) -> void:
	match mode:
		"prepare":
			voyage.doctrine = index
			_record()
		"reward":
			if voyage.choose(index):
				_record()
				_enter("story")
		"choice":
			if voyage.names >= Book.FINALE[index][1]:
				finale = index
				_enter("end")

func _activate(id: String) -> void:
	if id == "":
		return
	if not id.begins_with("action") and id not in ["answer","next"]:
		music.cue("click")
	match id:
		"quit": get_tree().quit()
		"codex":
			if selected >= 0:
				entry = ROSTER.find(voyage.allies[selected].kind)
			_overlay(id)
		"help","settings","gear","pause","confirm": _overlay(id)
		"back": _overlay(prior_layer)
		"home":
			_overlay("")
			_enter("title")
		"mute":
			muted = not muted
			music.set_muted(muted)
			_save()
		"motion":
			quiet_motion = not quiet_motion
			if hills.visible:
				hills.configure(voyage.stage,quiet_motion)
				hills.set_process(false)
			_save()
		"speed":
			if manual:
				manual = false
				fast = false
			elif fast:
				manual = true
				fast = false
			else:
				fast = true
			_save()
		"resume":
			if voyage.restore(saved):
				_enter("choice" if voyage.state=="victory" else voyage.state)
		"new":
			if saved.is_empty():
				_new_run(false)
			else:
				_overlay("confirm")
		"replace":
			_overlay("")
			_new_run(false)
		"practice": _new_run(true)
		"answer","next": _next()
		"skip": _enter("prepare")
		"start":
			if voyage.begin(voyage.doctrine):
				_enter("battle")
		"retry":
			if voyage.retry():
				_enter("prepare")
		_:
			if id.begins_with("entry"):
				entry = int(id.substr(5))
			elif id.begins_with("ally"):
				var idx := int(id.substr(4))
				if selected == -1:
					selected = idx
				else:
					if selected != idx and voyage.swap_allies(selected,idx):
						_record()
					selected = -1
			elif id.begins_with("pick"):
				_pick(int(id.substr(4)))
			elif id.begins_with("action"):
				_resolve(int(id.substr(6)))
	queue_redraw()

func _key(key: Key, shift: bool) -> String:
	if key == KEY_ESCAPE:
		if layer != "":
			return "back"
		if mode == "prepare" and selected >= 0:
			selected = -1
			return ""
		return "settings" if mode == "title" else "pause"
	if key in [KEY_UP,KEY_LEFT,KEY_RIGHT,KEY_DOWN,KEY_TAB]:
		focus_step(-1 if shift or key in [KEY_UP,KEY_LEFT] else 1)
		return ""
	if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if not mouse_active and focus_id != "":
			return focus_id
		if layer != "":
			return "back"
		match mode:
			"title": return "resume" if not saved.is_empty() else "new"
			"intro": return "answer" if page == 0 else "next"
			"story","end": return "next"
			"prepare": return "start"
			"battle": return "action0"
			"defeat": return "retry"
	if layer != "":
		return ""
	if key in [KEY_0, KEY_1,KEY_2,KEY_3]:
		var digit := int(key)-KEY_0
		if mode == "intro" and digit == 1 and page == 0:
			return "answer"
		if mode == "battle":
			return "action"+str(digit)
		if mode in ["prepare","reward","choice"] and digit > 0:
			return "pick"+str(digit-1)
	return ""

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_active = true
		focus_id = over(event.position)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if focus_id != "" else Input.CURSOR_ARROW)
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_active = true
		_activate(over(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		var id := _key(event.keycode,event.shift_pressed)
		for zone in regions:
			if zone.id == id:
				_activate(id)
				break

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == "battle" and layer == "":
		_overlay("pause")
