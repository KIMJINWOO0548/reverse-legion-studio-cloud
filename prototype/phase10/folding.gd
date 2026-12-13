extends RefCounted
## A painted game board, authored at 480 by 270. Folds affect the pigment,
## not the type or the figures. The paper is made once and kept in memory.
const COAL := Color("312c28")
const CELADON := Color("488276")
const LINEN := Color("f3dfac")
const CREAM := Color("ffedbe")
const BLUE := Color("335a62")
const VERMILION := Color("b64934")
const GILT := Color("c49149")
var _page := Image.create_empty(480,270,false,Image.FORMAT_RGB8)
var _print: ImageTexture
var _rng := RandomNumberGenerator.new()

func _rect(x:int,y:int,w:int,h:int,c:Color) -> void:
	var area := Rect2i(x,y,w,h).intersection(Rect2i(0,0,480,270))
	if area.has_area():
		_page.fill_rect(area,c)

func _stroke(a:Vector2, b:Vector2, width:int, c:Color) -> void:
	var ticks := maxi(1,ceili(a.distance_to(b)))
	for n in range(ticks+1):
		var p := a.lerp(b,n/float(ticks)).round()
		_rect(int(p.x)-floori(width/2.0),int(p.y)-floori(width/2.0),width,width,c)

func _oval(cx:int, cy:int, rx:int, ry:int, c:Color) -> void:
	for y in range(-ry,ry+1):
		var span := roundi(sqrt(maxf(0,1-pow(y/(ry+0.25),2)))*rx)
		_rect(cx-span,cy+y,span*2+1,1,c)

func _arc(cx:int, cy:int, rx:int, ry:int, init:float, end:float, c:Color) -> void:
	var p := Vector2(cx+rx*cos(init),cy+ry*sin(init))
	for i in range(1,37):
		var theta := lerpf(init,end,i/36.0)
		var q := Vector2(cx+rx*cos(theta),cy+ry*sin(theta))
		_stroke(p,q,1,c)
		p=q

func _pine(a:Vector2, b:Vector2, w:int) -> void:
	_stroke(a,b,w+2,COAL)
	_stroke(a,b,w,Color("804837"))
	if w>=4:
		_stroke(a+Vector2(0,-1),b+Vector2(0,-1),1,Color("c88751"))
		for k in range(7):
			var p := a.lerp(b,k/7.0)
			_stroke(p,p+Vector2(3,-2),1,Color("432d29"))

func _needles(x:int,y:int,sz:int) -> void:
	for offset in [Vector2(-0.55,0.12),Vector2(0.44,0.14),Vector2(0.0,-0.21)]:
		var pos: Vector2 = Vector2(x,y)+offset*sz
		var r := roundi(sz*0.68)
		_oval(int(pos.x),int(pos.y),r,roundi(sz*0.34),COAL)
		_oval(int(pos.x),int(pos.y)-1,r-1,roundi(sz*0.34)-1,Color("27534c"))
		for j in 26:
			var angle := PI+j*PI/25.0
			var q := pos+Vector2(cos(angle)*r,sin(angle)*sz*0.37)
			_stroke(q.lerp(pos,_rng.randf_range(0.12,0.58)), q,1,[Color("386d58"),Color("6e925e"),Color("193e3f")][j%3])
		for j in 7:
			_oval(int(pos.x)+_rng.randi_range(-r+2,r-2),int(pos.y)+_rng.randi_range(-4,1),1,1,Color("294c42"))

func _ridge(kind:int, peaks:Array, shade:Color, face:Color, outline:Color) -> void:
	var off := 0
	for x in range(int(peaks[0].x),480):
		while off<peaks.size()-2 and x>peaks[off+1].x:
			off+=1
		var a:Vector2=peaks[off]
		var b:Vector2=peaks[off+1]
		var k := (x-a.x)/(b.x-a.x)
		var z := 0.5-0.5*cos(k*PI)
		var y := roundi(lerpf(a.y,b.y,lerpf(k,z,0.6))+sin(x*0.26)*1.4+sin(x*1.2)*0.57)
		var flank := roundi((sin(x*0.075)+1)*6+4)
		if y < 216:
			_rect(x,y,1,216-y,shade)
		_rect(x,y,1,flank+4,face)
		_rect(x,y,1,1,outline)
		if kind>0:
			if x%3==0:
				_rect(x,y+3,1,_rng.randi_range(3,10),shade)
			if x%7==0:
				_stroke(Vector2(x,y+flank),Vector2(x+4,y+flank+19),1,outline)
			if _rng.randf()<0.28:
				_rect(x,y+1,2,1,Color("f0d491"))

func _spray(x:int, y:int, size:int, c:Color) -> void:
	for j in 6:
		var theta := TAU*j/6
		_oval(x+roundi(cos(theta)*size),y+roundi(sin(theta)*size),size,size,c)
	_oval(x,y,size,size,Color("efbf5b"))
	_rect(x,y,1,1,COAL)

func _cloud(x:int, y:int, length:int) -> void:
	for n in range(3):
		var h: int = [6,10,5][n]
		var cx := x+12*n
		_oval(cx,y,h+2,h,Color("cfa571"))
		_oval(cx,y,h+1,h-1,CREAM)
	_rect(x-14,y,length,5,CREAM)
	_rect(x-12,y+5,length-5,1,Color("d4ab75"))
	_arc(x+12,y,6,5,PI,TAU,Color("d9ad6b"))
	_rect(x-26,y+8,length-9,1,CREAM)

func _hillock(cx:int,cy:int,rx:int,ry:int,base:Color) -> void:
	_oval(cx,cy,rx,ry,COAL)
	_oval(cx,cy+2,rx-1,ry,base)
	for i in range(rx):
		var x := _rng.randi_range(-rx+2,rx-2)
		var y := cy-roundi(sqrt(1.0-pow(float(x)/rx,2))*ry)+_rng.randi_range(4,ry-1)
		_rect(cx+x,y,_rng.randi_range(1,4),1,base.darkened(0.15))

func texture() -> Texture2D:
	if _print:
		return _print
	_rng.seed=889
	_page.fill(LINEN)
	for y in range(0,210):
		var f := clampf((170-y)/240.0,0,1)
		_rect(0,y,480,1,LINEN.lerp(Color("dfb775"),f))
	_oval(318,70,40,40,Color("d88950"))
	_oval(318,70,38,38,Color("c85236"))
	_cloud(245,53,66)
	_cloud(345,43,68)
	_cloud(288,83,42)
	_ridge(0,[Vector2(153,213),Vector2(216,72),Vector2(247,114),Vector2(276,66),Vector2(318,106),Vector2(370,59),Vector2(416,118),Vector2(452,91),Vector2(480,98)],Color("94a07d"),Color("a9b18c"),Color("667c65"))
	_ridge(1,[Vector2(148,222),Vector2(215,115),Vector2(257,85),Vector2(274,132),Vector2(313,101),Vector2(351,128),Vector2(409,74),Vector2(467,113),Vector2(480,97)],Color("467370"),Color("75967c"),BLUE)
	_ridge(2,[Vector2(173,215),Vector2(219,149),Vector2(242,159),Vector2(282,118),Vector2(310,152),Vector2(373,94),Vector2(421,162),Vector2(480,108)],Color("315860"),Color("517e70"),Color("203d41"))
	for x in range(196,480):
		var y := 157+roundi(6*sin(x*0.042))
		_rect(x,y,1,110,Color("6a978a"))
		for n in range(2):
			if _rng.randf()<0.3:
				_rect(x,y+_rng.randi_range(2,21),_rng.randi_range(1,11),1,Color("c8c59b"))
	for k in range(8):
		_stroke(Vector2(370+k,112),Vector2(359+k,160),1,CREAM if k%3 else Color("77aca6"))
	for j in range(13):
		var x := 218+j*20
		_arc(x,171,12,7,PI,TAU,LINEN)
		_arc(x,171,9,4,PI,TAU,LINEN)
	_hillock(291,242,117,65,Color("b6a467"))
	_hillock(429,235,100,58,Color("bba665"))
	_hillock(369,262,187,71,Color("d8bd7b"))
	_hillock(230,260,73,43,Color("929952"))
	for i in 35:
		var x := _rng.randi_range(160,476)
		var y := _rng.randi_range(217,268)
		_stroke(Vector2(x-3,y-6),Vector2(x,y),1,CELADON)
		_stroke(Vector2(x+4,y-4),Vector2(x,y),1,BLUE)
		if i%3==0:
			_spray(x,y-6,2,VERMILION if i%2 else CREAM)
	_pine(Vector2(478,200),Vector2(442,158),18)
	_pine(Vector2(442,158),Vector2(458,109),17)
	_pine(Vector2(458,109),Vector2(425,78),14)
	_pine(Vector2(425,78),Vector2(418,39),11)
	_pine(Vector2(418,39),Vector2(395,23),8)
	_pine(Vector2(423,74),Vector2(383,69),6)
	_pine(Vector2(383,69),Vector2(372,59),4)
	_pine(Vector2(448,131),Vector2(405,103),5)
	_pine(Vector2(422,58),Vector2(459,44),6)
	_needles(392,22,35)
	_needles(454,37,31)
	_needles(413,43,22)
	_needles(369,58,26)
	_needles(407,96,20)
	_needles(470,85,17)
	for i in range(17):
		_spray(_rng.randi_range(420,476),_rng.randi_range(222,263),_rng.randi_range(2,5),VERMILION if i%2 else CREAM)
	# A cream paper opening behind the title. Leave pinholes of pigment.
	for x in range(14,218):
		for y in range(10,260):
			var rate:=clampf(float(x-157)/56.0+0.045*sin(0.1*y+x*0.055),0,1)
			var color:=LINEN.lerp(CREAM,0.16+0.2*sin(y*0.015))
			_page.set_pixel(x,y,color.lerp(_page.get_pixel(x,y),rate*rate))
	for side in range(2):
		for i in 8:
			var p := Vector2(8+i*18,11+i*3 if side==0 else 258-i*3)
			_stroke(p,p+Vector2(19,3 if side==0 else -3),2,Color("684033"))
			_spray(roundi(p.x+11),roundi(p.y)+_rng.randi_range(-4,4),_rng.randi_range(1,3),VERMILION)
	for x in range(480):
		for y in range(270):
			var c:=_page.get_pixel(x,y)
			var shade:=_rng.randf_range(-0.036,0.032)
			if x%80<6:
				shade-=0.008*(6-x%80)
			if x%80>=78:
				shade+=0.027
			_page.set_pixel(x,y,Color(c.r+shade,c.g+shade,c.b+shade))
	for i in range(5):
		var rim:Color=[COAL,BLUE,Color("427063"),GILT,COAL][i]
		_rect(i,i,480-2*i,1,rim)
		_rect(i,269-i,480-2*i,1,rim)
		_rect(i,i,1,270-2*i,rim)
		_rect(479-i,i,1,270-2*i,rim)
	_print=ImageTexture.create_from_image(_page)
	return _print
