extends Node2D
## A hand-painted screen at 400 × 225. Only paper lights, falls and petals move.

# Sky, haze, sun, paper, three ridge depths, ink, three pine needle shades,
# red pine, bark, and five lane pigments. The fourth crossing is moonlit.
const PALETTES := [
	"50858a e9d7a2 c9472e fff2cd 9aaf92 5e9b88 37686e 233339 213f3d 3e7057 8c9b5f 7f4333 c7854b b4a172 e5cc98 edd8ab f1dfb2 c75239",
	"536d83 f5be8d d55137 fff0c1 b5ae9d 67928a 425f72 293343 2c4547 46715f 9a9d72 814336 d78a4e ab9373 e1c39b eed2a8 f8dfb1 ca5539",
	"a26450 f6c07f b73a2d fbe5b1 c19174 946951 5b5552 352f35 464132 756a35 ba863f 793e34 c47841 b48c5e e5b778 edc88f f7d799 b63626",
	"203650 7b98a1 e7be78 f4e8c4 617f89 435e78 2c415d 1d2336 1f3642 325352 637f74 51373b 976a4a 6b777a 9da9a3 aeb7ac c6c9b4 f39365",
	"743b39 e8ae68 f4b949 ffe6a6 ac8466 5a7368 384f58 2c2837 253b36 465c43 a58544 763a2d bf6a3c 986544 cc915e d8a677 e8bc87 b9302f",
]
enum { SKY, HAZE, SUN, CLOUD, HIGH, LOW, SHORE, INK, SHADE, LEAF, TIP, WOOD, RIM,
	GRASS, TURF, DRY, LIME, BLOOM }
var _palette: Array[Color] = []
var _land: ImageTexture
var _pixels: Image
var _rng := RandomNumberGenerator.new()
var _stage := -1
var _clock := 0.0
var _lamps: Array[Vector2i] = []
var _falls: Array[Vector2i] = []


func configure(stage_index: int, reduced: bool) -> void:
	set_process(not reduced)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _stage == stage_index and _land:
		return
	_stage = clampi(stage_index, 0, 4)
	_rng.seed = 23977 + _stage * 217
	_clock = 0.0
	_lamps.clear()
	_falls.clear()
	_palette.clear()
	for hex in PALETTES[_stage].split(" "):
		_palette.append(Color(hex))
	_pixels = Image.create(400, 225, false, Image.FORMAT_RGBA8)
	_sky()
	_bank()
	_ground()
	_pine(0,1)
	_pine(399,-1)
	_magpie(37,54,1)
	if _stage==4:
		_magpie(363,54,-1)
	_verge()
	_land = ImageTexture.create_from_image(_pixels)
	_pixels = null
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	if not _land:
		return
	draw_texture(_land, Vector2.ZERO)
	for lamp in _lamps:
		var alpha := 0.24 + 0.19 * sin(_clock * 3.0 + lamp.x)
		draw_rect(Rect2i(lamp.x-2, lamp.y-2, 6, 7), Color(Color("ffa647"), alpha * 0.55))
		draw_rect(Rect2i(lamp.x, lamp.y, 2, 3), Color(Color("ffffcb"), alpha))
	for p in _falls:
		if posmod(p.y - int(_clock * 12.0),8)==0:
			draw_rect(Rect2i(p.x-2,p.y,2,2),_palette[CLOUD])
	for i in 19:
		var t := _clock + i * 8.17
		var x := floori(fposmod(8 * t + 6 * sin(t * 1.3), 400))
		var dy := -7.0 if _stage == 4 else 6.0
		var y := 22 + floori(fposmod(dy * t + 10.0 * cos(i * 5.6), 155))
		var size := 1 if _stage == 3 or sin(t * 2.0) < 0.4 else 2
		var color: Color = _palette[SUN if _stage == 3 else BLOOM]
		draw_rect(Rect2i(x, y, size, 1), Color(color, 0.67 + 0.24 * sin(t)))


func _r(lo: int, hi: int) -> int:
	return _rng.randi_range(lo, hi)


func _bar(x: int, y: int, w: int, h: int, c: Color) -> void:
	if w > 0 and h > 0 and x < 400 and y < 225 and x + w > 0 and y + h > 0:
		_pixels.fill_rect(Rect2i(x, y, w, h), c)


func _oval(x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(-h, h + 1):
		var dx := roundi(w * sqrt(1.0 - pow(j / (h + 0.16), 2)))
		_bar(x-dx, y+j, dx * 2 + 1, 1, c)


func _stroke(x: int, y: int, ex: int, ey: int, tint: Color, width: int = 1) -> void:
	var steps: int = maxi(absi(ex-x), absi(ey-y))
	for j in range(steps+1):
		var t: float = float(j) / maxi(steps, 1)
		_bar(roundi(lerpf(x,ex,t)),roundi(lerpf(y,ey,t)),width,width,tint)


# Nested bands turn back on themselves like a scroll of auspicious clouds.
func _cloud(cx: int, cy: int, facing: int, pigment: Color) -> void:
	var shade: Color = pigment.lerp(_palette[WOOD],0.27)
	_bar(cx-24 if facing>0 else cx-8,cy+1,33,1,shade)
	_bar(cx-30 if facing>0 else cx-11,cy,42,1,pigment)
	_bar(cx-36 if facing>0 else cx+18,cy+3,19,1,pigment)
	for i in 3:
		var x: int = cx+(i-1)*facing*7
		var y: int = cy-2 if i==1 else cy-1
		var r: int = 5 if i==1 else 3
		_oval(x,y,r+2,r,shade)
		_oval(x,y,r+1,r-1,pigment)
	_bar(cx-12,cy,24,1,pigment)
	_bar(cx-4,cy-3,9,1,shade)
	_bar(cx+4*facing,cy-3,1,2,shade)
	_bar(cx if facing>0 else cx-4,cy-1,5,1,shade)
	_bar(cx-2,cy-5,5,1,shade)


func _sky() -> void:
	var c: Array[Color] = _palette
	for y in 70:
		_bar(0,y,400,1,c[SKY].lerp(c[HAZE],clampf((y-26.0)/32.0,0.0,1.0)))
	var sun_x: int = 93 if _stage != 3 else 307
	var moon_x: int = 400-sun_x
	var radius: int = 12 if _stage==4 else 10
	_oval(sun_x,40,radius+2,radius+2,c[HAZE].lerp(c[CLOUD],0.35))
	_oval(sun_x,40,radius+1,radius+1,c[WOOD])
	_oval(sun_x,40,radius,radius,c[SUN])
	if _stage==4:
		_oval(sun_x-2,38,9,9,c[INK])
	_oval(moon_x,39,10,10,c[SHORE].lerp(c[CLOUD],0.55))
	_oval(moon_x,39,9,9,c[CLOUD])
	_cloud(115,44,1,c[CLOUD])
	_cloud(284,43,-1,c[CLOUD])
	_cloud(53,36,-1,c[CLOUD].lerp(c[HAZE],0.34))
	_cloud(350,38,1,c[CLOUD].lerp(c[HAZE],0.34))
	# A thin strip of distant stone shows through the near ridges.
	for x in 400:
		var y: int = 49+roundi(3*sin(x*0.13)+2*sin(x*0.39))
		_bar(x,y,1,70-y,c[HIGH])
		_bar(x,y,1,1,c[HIGH].lerp(c[CLOUD],0.4))

	# Five blue-green massifs. Their carved ridges lean into the valleys.
	for i in 5:
		var cx: int = [49,133,200,267,351][i]
		var crown: int = [39,33,29,33,39][i]
		_peak(cx,crown,57,c[SHORE],c[LOW])
	for i in 6:
		var x: int = [9,98,155,237,302,391][i]
		_peak(x,54+(i%3)*2,43,c[INK].lerp(c[SHORE],0.46),c[LOW])
	for i in 8:
		var x: int = 14+i*51
		_bar(x,58+i%4,30,1,c[HIGH].lerp(c[HAZE],0.4))
		_bar(x+16,60+i%4,22,1,c[HAZE].lerp(c[CLOUD],0.3))


func _peak(cx: int, crown: int, span: int, dark: Color, green: Color) -> void:
	var c: Array[Color] = _palette
	var line: Color = dark.lerp(c[INK],0.48)
	var light: Color = green.lerp(c[HIGH],0.48)
	for k in range(-span,span+1):
		var u: float = absf(float(k)/span)
		var relief: float = 0.5-0.5*cos(u*PI)
		var cut: float = (1.5*sin(k*0.38)+0.7*sin(k*0.88))*(1.0-u)
		var y: int = mini(69,roundi(lerpf(crown,68,relief)+cut))
		var x: int = cx+k
		_bar(x,y,1,70-y,line)
		var sweep: int = roundi(4.0+sin(k*0.54)*2.8)
		_bar(x,y+1,1,69-y,dark)
		_bar(x,y+1,1,mini(68-y,sweep+2),green)
		_bar(x,y+1,1,mini(67-y,sweep),light)
		if posmod(k,7)<2:
			_bar(x,y+1,1,1,c[HIGH].lerp(c[CLOUD],0.28))
		if k%5==0:
			var drift: int = 1 if k>0 else -1
			var length: int = mini(68-y, _r(4,13))
			_stroke(x,y+2,x+drift*3,y+length,line)
			_stroke(x+1,y+3,x+drift*3+1,y+length,green)
			_bar(x+drift*3,y+length+1,1,1,light)


func _bank() -> void:
	var c: Array[Color] = _palette
	_bar(0,66,400,15,c[SHORE])
	for i in 95:
		var x: int = _r(0,399)
		var y: int = _r(65,75)
		var wave: Color = c[HIGH] if i%4 else c[CLOUD]
		_bar(x,y,_r(2,15),1,wave)
		_bar(x+3,y+1,5,1,c[LOW])
	for k in range(2):
		var direction: int = 1 if k==0 else -1
		var x: int = 63 if k==0 else 337
		var top: int = 45 + k*2
		var foam: Color = c[CLOUD].lerp(c[HIGH],0.13)
		for y in range(top,69):
			var fall_x: int = x+direction*(int((y-top)/7.0)+int(sin(y*0.45)))
			_bar(fall_x-5,y,11,1,c[INK])
			_bar(fall_x-4,y,9,1,c[HIGH])
			_bar(fall_x-3,y,3,1,foam)
			_bar(fall_x+2,y,2,1,foam)
			if y%4:
				_bar(fall_x+1,y,1,1,c[LOW])
			_falls.append(Vector2i(fall_x,y))
		for p in 10:
			var splash_x: int = x+direction*3+_r(-7,7)
			var splash_y: int = _r(66,69)
			_oval(splash_x,splash_y,3,2,c[HIGH])
			_oval(splash_x,splash_y-1,2,1,foam)
		_bar(x-9,70,20,1,foam)
		_bar(x-14,72,29,1,c[HIGH])
	if _stage in [1,3]:
		for x: int in [83,142,231,278,322]:
			_bar(x-4,70,9,1,c[INK])
			_bar(x-3,71,7,1,c[RIM])
			_lamp(x,67)
		_gate(291 if _stage==1 else 111,70,false)
	else:
		_gate(287,69,_stage==2)
		if _stage==4:
			_gate(113,69,false)
	for i in 115:
		var x: int = _r(0,399)
		var height: int = _r(1,3)
		_oval(x,77,_r(2,7),height,c[SHADE] if i%3 else c[LEAF])
		_bar(x-2,75-height,4,1,c[TIP])


func _lamp(x: int, y: int) -> void:
	_bar(x-1, y, 4, 3, Color("a83c25"))
	_bar(x, y, 2, 3, Color("ffb83f"))
	_lamps.append(Vector2i(x,y))


func _gate(x: int, y: int, tower: bool) -> void:
	var c: Array[Color] = _palette
	var roof := c[INK]
	var tile := c[INK].lerp(c[HIGH], 0.36)
	if _stage in [1,3]:
		for n in range(-25,26,10):
			_bar(x+n-1, y-1, 3, 5, roof)
			_bar(x+n, y, 1, 3, c[RIM])
			_bar(x+n-2, y+4, 5, 1, tile)
		_bar(x-30, y-3, 61, 3, roof)
	else:
		_bar(x-28, y-3, 57, 10, roof)
		for j in 3:
			for n in range(7):
				_bar(x-29+n*8+j%2*2, y-3+j*3, 7, 2, tile)
			_bar(x-10-j*2, y-3+j*2, 21+j*4, 2, roof)
			_bar(x-10-j*2, y-3+j*2, 21+j*4, 1, c[LOW])
	_bar(x-30, y-4, 61, 1, c[LOW])
	for j: int in [-20,-9,9,20]:
		_bar(x+j-1, y-17, 3, 14, roof)
		_bar(x+j, y-16, 1, 12, c[RIM])
		_bar(x+j-2, y-17, 5, 3, c[WOOD])
	for j: int in [-15,14]:
		_bar(x+j-3,y-13,8,9, c[WOOD])
		_bar(x+j-2,y-12,2,6, Color("ffbd62"))
		_bar(x+j+1,y-12,2,6, Color("ffbd62"))
		_bar(x+j-2,y-9,5,1, c[WOOD])
	if tower:
		_bar(x-14, y-29, 29, 11, c[WOOD])
		for j in range(-12,13,4):
			_bar(x+j,y-28,2,5, Color("e99249"))
	for i in (2 if tower else 1):
		var row := y-17-i*11
		var width := 33-i*9
		_bar(x-width+9,row-3,width*2-17,4,roof)
		_bar(x-width+12,row,width*2-23,1,c[RIM])
		# Painted beams with green, cinnabar and gold bracket ends.
		_bar(x-width+10,row-1,width*2-19,2,Color("238178").lerp(roof,0.25))
		for j in range(-width+13,width-10,5):
			_bar(x+j-1,row,3,2,Color("b54c37"))
			_bar(x+j,row,1,1,Color("f5c86a"))
		for j in range(-width,width+1):
			var u := absf(j) / width
			var top := row - 9 + int(clampf((u - 0.27) * 11, 0, 5)) - int(pow(u,9)*3)
			var base := row - 1 - int(pow(u,5) * 5)
			_bar(x+j,top,1,base-top+1,roof)
			_bar(x+j,top+1,1,base-top-2, tile if j % 3 else roof)
			_bar(x+j,base-1,1,1,c[SHORE])
		_bar(x-11,row-10,23,2,roof)
		_bar(x-12,row-12,2,3,roof)
		_bar(x+11,row-12,2,3,roof)
	_lamp(x-26,y-17)
	_lamp(x+25,y-17)


func _ground() -> void:
	var c: Array[Color] = _palette
	_bar(0,76,400,149,c[TURF])
	for x in 400:
		var depth: int = 2+roundi(1.5*sin(0.13*x)) + _r(0,2)
		_bar(x,76,1,depth,c[GRASS])
		_bar(x,76+depth,1,1,c[DRY])
	# Soft earthen tracks on a paper ground. Only the edges carry dark accents.
	for lane: int in [91,132,172]:
		for x in 400:
			var phase: float = x*0.031+float(lane)*0.1
			var bend: int = roundi(2.6*cos(phase)+sin(1.9*phase+1.0))
			var y: int = lane-9+bend
			var w: int = 14+roundi(2.0*sin(phase*1.31))
			_bar(x,y,1,w,c[TURF].lerp(c[DRY],0.50))
			_bar(x,y+2,1,w-5,c[TURF].lerp(c[DRY],0.82))
			if _r(0,5)>1:
				_bar(x,y+w+1,1,1,c[TURF].lerp(c[GRASS],0.32))
		for i in 31:
			_bar(_r(0,399),lane+_r(-6,4),_r(2,13),1,c[LIME].lerp(c[DRY],0.35))
	var patina: Color = c[TURF].lerp(c[GRASS],0.6)
	for i in 150:
		var x: int = _r(0,399)
		var y: int = (107 if i%2 else 148)+_r(-5,5)
		_bar(x,y,6,1,patina)
		_bar(x+2,y-1,1,1,patina)
		if i%4==0:
			_bar(x+4,y-2,1,2,patina)
			_bar(x+1,y+1,2,1,c[DRY])
	for i in 540:
		var x: int = _r(0,399)
		var y: int = _r(80,180)
		var shade: Color = _pixels.get_pixel(x,y)
		var dye: Color = c[LIME] if i%2 else c[GRASS]
		_bar(x,y,_r(1,5),1,shade.lerp(dye,0.39))
	# Distant page creases and short, pale horizontal fibres.
	for x in range(50,400,50):
		for y in range(28,179):
			var paper: Color = _pixels.get_pixel(x,y)
			var fold: Color = c[WOOD] if x%100 else c[CLOUD]
			_bar(x,y,1,1,paper.lerp(fold,0.05))
	for i in 1100:
		var x: int = _r(0,399)
		var y: int = _r(28,178)
		var fibre: Color = _pixels.get_pixel(x,y)
		_bar(x,y,_r(1,3),1,fibre.lerp(c[CLOUD] if i%2 else c[WOOD],0.10))


func _pine(edge: int, facing: int) -> void:
	var c: Array[Color] = _palette
	var path: Array[Vector2i] = [
		Vector2i(6,87),Vector2i(17,74),Vector2i(11,63),Vector2i(17,55),
		Vector2i(35,49),Vector2i(31,39),Vector2i(22,36),Vector2i(23,29),
	]
	for layer in range(3):
		var tint: Color = c[INK] if layer==0 else (c[WOOD] if layer==1 else c[RIM])
		for i in range(path.size()-1):
			var a: Vector2i = path[i]
			var b: Vector2i = path[i+1]
			var width: int = maxi(1,10-i-layer*3)
			var off: int = floori(float(width)/2.0)
			var highlight: int = facing*layer
			_stroke(edge+a.x*facing-off+highlight,a.y-off,
					edge+b.x*facing-off+highlight,b.y-off,tint,width)
	for j in range(50):
		var i: int = _r(0,path.size()-2)
		var start: Vector2i = path[i]
		var end: Vector2i = path[i+1]
		var a: Vector2 = Vector2(start).lerp(Vector2(end),_rng.randf())
		_bar(edge+facing*(roundi(a.x)+_r(-2,2)),roundi(a.y),1,_r(1,3),c[INK])

	# Short, level boughs bend upwards at their tips.
	for twig: Vector4i in [Vector4i(15,57,4,45),Vector4i(15,58,34,61),
			Vector4i(31,49,50,47),Vector4i(29,38,49,33),Vector4i(23,36,6,32)]:
		var x: int = edge+twig.x*facing
		var ex: int = edge+twig.z*facing
		_stroke(x,twig.y,ex,twig.w,c[INK],3)
		_stroke(x+1,twig.y,ex,twig.w,c[RIM])
		_stroke(ex,twig.w,ex+3*facing,twig.w-4,c[WOOD],2)
		_fan(ex+3*facing,twig.w-4,facing)
	_fan(edge+27*facing,32,facing)
	_fan(edge+9*facing,62,facing)
	for i in 14:
		var x: int = edge+_r(0,27)*facing
		var y: int = _r(77,86)
		_oval(x,y,7,3,c[SHADE])
		_oval(x+facing,y-1,5,2,c[LEAF])
		_bar(x-2,y-3,6,1,c[TIP])


func _fan(cx: int, cy: int, facing: int) -> void:
	var c: Array[Color] = _palette
	for j in range(5):
		var dx: int = facing*(j-2)*5
		var x: int = cx+dx
		var y: int = cy+absi(j-2)-_r(0,2)
		_stroke(cx,cy+4,x,y,c[WOOD])
		_oval(x,y,6,3,c[INK])
		_oval(x,y-1,5,3,c[SHADE])
		for i in range(-3,4):
			var h: int = _r(3,5)-absi(i)
			_stroke(x,y,x+i*2,y-h,c[LEAF])
			if i%2:
				_bar(x+i*2,y-h,1,1,c[TIP])
		if _stage==3:
			_bar(x-4,y-4,7,1,c[CLOUD])


func _magpie(x: int, y: int, facing: int) -> void:
	var c: Array[Color] = _palette
	_stroke(x-5*facing,y+2,x-3*facing,y+5,c[INK])
	_stroke(x-1*facing,y+2,x-2*facing,y+5,c[INK])
	_stroke(x-5*facing,y+1,x-15*facing,y+6,c[INK],2)
	_stroke(x-5*facing,y+2,x-14*facing,y+7,c[LOW])
	_oval(x-3*facing,y,5,3,c[INK])
	_oval(x-1*facing,y+1,3,2,c[CLOUD])
	_oval(x-5*facing,y-1,4,2,c[INK])
	_bar(x-6*facing-1,y-2,3,2,c[CLOUD])
	_oval(x+facing,y-3,3,3,c[INK])
	_bar(x+2*facing,y-4,1,1,c[CLOUD])
	_stroke(x+3*facing,y-4,x+6*facing,y-3,c[INK])


func _verge() -> void:
	var c: Array[Color] = _palette
	for side in 2:
		for i in 16:
			var x: int = _r(0,28)
			if side==1:
				x = 399-x
			var y: int = _r(94,184)
			var h: int = _r(5,13)
			var ink: Color = c[SHADE].lerp(c[TURF],0.21)
			_stroke(x,y,x+2,y-h,ink)
			_oval(x-1,y-4,3,2,ink)
			_oval(x+4,y-6,3,2,c[LEAF])
			_bar(x+3,y-7,3,1,c[TIP])
			if i%2:
				_oval(x+2,y-h,4,3,c[WOOD])
				_oval(x+1,y-h-1,3,2,c[BLOOM])
				_bar(x,y-h-2,2,1,c[CLOUD])
				_bar(x+2,y-h,2,1,c[LIME])
				_bar(x+4,y-h-2,1,1,c[RIM])
	for i in 38:
		var x: int = _r(25,375)
		var y: int = (107 if i%2 else 148)+_r(-3,3)
		_bar(x,y,2,1,c[BLOOM].lerp(c[TURF],0.4))
		_bar(x+2,y+1,1,1,c[DRY])
