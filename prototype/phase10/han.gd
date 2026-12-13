extends RefCounted
## A mask troupe in 64px cels. All roles share the pulse of the dance.

const EDGE := Color("2a2023")
const HAIR := Color("392e30")
const LIGHT := Color("fff6ce")
const GLINT := Color("fbffff")
const SKIN := [Color("ae575b"), Color("e58760"), Color("ffba82"), Color("ffdb9c")]
const IRON := [Color("28304b"), Color("3f4c67"), Color("617999"), Color("aecdd0")]
const JADE := [Color("153e52"), Color("176274"), Color("20948a"), Color("6ed9ae")]
const BLUE := [Color("273359"), Color("2d5286"), Color("2a7190"), Color("83d2df")]
const GOLD := [Color("833d36"), Color("c16e36"), Color("d69a42"), Color("ffe083")]
const RED := [Color("782d27"), Color("b32b44"), Color("d3442c"), Color("ff9272")]
const WHITE := [Color("605358"), Color("a59883"), Color("e2d8b5"), Color("fffbe3")]
const SAFFRON := [Color("973543"), Color("d95728"), Color("f58c2b"), Color("ffd052")]
const WOOD := [Color("512339"), Color("893e39"), Color("c17147"), Color("edac6a")]
const TEAMS := {"guard":BLUE, "archer":JADE, "monk":SAFFRON, "blade":JADE, "mage":WHITE}
const IDLE := 0
const BREATH := 1
const STEP := 2
const STRIDE := 3
const READY := 4
const ACTION := 5
const HIT := 6

var _cache := {}
var _cel: Image
var _key := 0
var _shift := Vector2i.ZERO

func get_frame(kind: String, pose: int) -> Texture2D:
	pose = clampi(pose, IDLE, HIT)
	var id := kind + str(pose)
	if not _cache.has(id):
		_cel = Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		_key = pose
		_paint(kind if TEAMS.has(kind) else "guard")
		_cache[id] = ImageTexture.create_from_image(_cel)
		_cel = null
	return _cache[id]

func _box(c: Color, x: int, y: int, w := 1, h := 1) -> void:
	var box := Rect2i(Vector2i(x,y) + _shift, Vector2i(w,h)).intersection(Rect2i(0,0,64,64))
	if box.has_area():
		_cel.fill_rect(box,c)

func _dot(c: Color, x: int, y: int) -> void:
	x += _shift.x
	y += _shift.y
	if x >= 0 and x < 64 and y >= 0 and y < 64:
		_cel.set_pixel(x,y,c)

func _oval(c: Color, x: int, y: int, rx: int, ry: int) -> void:
	for j in range(-ry,ry+1):
		var span := floori((rx + 0.41) * sqrt(1.0-pow(j/(ry+0.37),2)))
		_box(c,x-span,y+j,2*span+1)

func _stroke(c: Color, coords: Array, width := 1) -> void:
	for i in range(2,coords.size(),2):
		var a := Vector2(coords[i-2],coords[i-1])
		var b := Vector2(coords[i],coords[i+1])
		var n := maxi(1,ceili(maxf(absf(b.x-a.x),absf(b.y-a.y))))
		for k in n+1:
			var u := a.lerp(b,k/float(n)).round()
			if width == 1:
				_dot(c,int(u.x),int(u.y))
			else:
				var r := floori(width * 0.5)
				_box(c,int(u.x)-r,int(u.y)-r,width,width)

# Scanline fills avoid antialiasing on the shared pixel grid, including oblique folds.
func _poly(c: Color, coords: Array) -> void:
	var lo := 99
	var hi := -99
	for i in range(1,coords.size(),2):
		lo = mini(lo,coords[i])
		hi = maxi(hi,coords[i])
	for y in range(lo,hi):
		var row: Array[int] = []
		var j := coords.size()-2
		for i in range(0,coords.size(),2):
			var a: int = coords[i+1]
			var b: int = coords[j+1]
			if (a <= y and b > y) or (b <= y and a > y):
				row.append(roundi(coords[i]+(y+0.5-a)*(coords[j]-coords[i])/float(b-a)))
			j = i
		row.sort()
		for i in range(0,row.size()-1,2):
			_box(c,row[i],y,row[i+1]-row[i])

func _bead(x: int, y: int, ramp: Array, r := 2) -> void:
	_oval(EDGE,x,y,r+1,r+1)
	_oval(ramp[0],x,y,r,r)
	_oval(ramp[2],x,y-1,r,maxi(1,r-1))
	_box(ramp[3],x-1,y-r,r)
	_dot(LIGHT,x,y-r)

# All five wear a black cloth hood under a carved theatre mask. The gestures
# follow a lifted heel, bent knee and thrown sleeve, each on its own timing.
func _paint(kind: String) -> void:
	var cloth: Array = TEAMS[kind]
	var dx: int = [0,0,-1,1,-2,2,-2][_key]
	var dy: int = [0,1,0,-1,3,0,2][_key]
	_shift = Vector2i.ZERO
	_leg(false)
	_leg(true)
	_shift = Vector2i(dx,dy)
	_streamers(kind)
	_jacket(cloth,kind)
	_near_sleeve(kind,cloth)
	var root := _shift
	_shift += Vector2i(1 if _key == ACTION else 0,1 if _key == READY else 0)
	_mask(kind)
	_hat(kind)
	_shift = root
	match kind:
		"guard": _shield()
		"archer": _bow()
		"blade": _sword()
		"mage": _fan()
		"monk": _drum()

func _leg(front: bool) -> void:
	var x: int = [39,39,36,42,40,44,38][_key] if front else [20,20,26,19,22,16,21][_key]
	var y: int = 62
	if (front and _key == STEP) or (not front and _key == STRIDE):
		y = 54
	var k: int = x + (6 if front else -2)
	var cloth: Array = WHITE
	# The leg billows at the knee, gathering at the ankle tie.
	_poly(EDGE,[21,40,37,40,k+6,y-15,k+7,y-9,x+4,y-5,x+4,y-1,x-5,y-1,x-6,y-6,k-7,y-9,k-7,y-14])
	_poly(cloth[1],[22,41,36,41,k+5,y-14,k+5,y-10,x+3,y-5,x-4,y-5,k-6,y-10,k-5,y-14])
	_poly(cloth[2],[26,41,34,41,k+4,y-14,k+4,y-10,x+2,y-7,k-3,y-10,k-4,y-13])
	_poly(cloth[3],[31,42,35,42,k+4,y-13,k+3,y-10,k-1,y-11])
	_stroke(cloth[1],[k+2,y-9,k-2,y-11,k-4,y-11])
	_box(RED[0],x-4,y-6,8,2)
	_box(RED[2],x-1,y-6,5)
	_poly(EDGE,[x-5,y-4,x+3,y-4,x+5,y-3,x+10,y-5,x+10,y-2,x+6,y+1,x-5,y+1])
	_poly(cloth[3],[x-4,y-4,x+2,y-4,x+5,y-2,x+9,y-4,x+6,y-1,x-4,y-1])
	_box(cloth[1],x-4,y-3,3,2)

func _streamers(kind: String) -> void:
	var a: int = [1,3,-3,4,3,-7,5][_key]
	var b: int = [0,-2,2,-3,4,-5,5][_key]
	# Double waist ties with contrasting folded ends.
	_poly(EDGE,[30,37,22,44,11,48+a,3,45+a,6,52+a,14,54+a,27,48,34,40])
	_poly(BLUE[2],[29,39,23,45,11,50+a,5,47+a,7,51+a,14,53+a,26,47])
	_stroke(BLUE[3],[22,46,12,51+a,8,50+a])
	_poly(EDGE,[25,37,16,40+b,9,38+b,3,40+b,8,43+b,5,45+b,15,46+b,24,42])
	_poly(RED[2],[25,38,16,41+b,9,39+b,6,40+b,10,43+b,8,44+b,15,45+b,23,42])
	_stroke(RED[3],[8,40+b,16,42+b,24,38])
	if kind == "archer":
		_poly(EDGE,[19,27,9,11,10,8,14,10,15,7,17,9,23,28])
		_stroke(WHITE[3],[11,11,19,25])
		_stroke(RED[2],[13,11,21,26])
		_stroke(GOLD[2],[16,11,22,27])
		_poly(EDGE,[11,21,21,17,32,40,21,44])
		_poly(WOOD[1],[13,22,20,19,29,39,22,42])
		_stroke(GOLD[3],[13,23,21,20],2)

func _jacket(c: Array, kind: String) -> void:
	# Side vents and flared coat skirt, with a narrow double woven hem.
	_poly(EDGE,[22,26,36,25,42,30,39,39,47,46,37,50,30,47,24,50,11,46,19,37,18,31])
	_poly(c[1],[23,27,35,27,40,31,37,39,45,45,37,48,30,46,24,48,13,45,21,37,20,31])
	_poly(c[2],[30,29,36,28,39,31,36,38,41,46,36,47,33,40,29,46,21,46])
	_poly(c[3],[32,39,35,40,38,46,35,45])
	_stroke(c[0],[26,37,23,43,19,45])
	_stroke(GOLD[2],[14,45,24,48,30,46,37,49,44,46])
	_stroke(c[0],[23,28,30,36,39,29],4)
	_stroke(WHITE[3],[24,28,30,35,38,28],2)
	_stroke(RED[0],[21,28,38,39],5)
	_stroke(RED[2],[21,28,38,39],3)
	_stroke(RED[3],[24,29,38,38])
	_stroke(BLUE[0],[38,28,23,39],5)
	_stroke(BLUE[2],[38,28,23,39],3)
	_stroke(BLUE[3],[38,27,23,38])
	_box(EDGE,21,37,18,4)
	_box(GOLD[2],21,38,17,2)
	_bead(30,39,RED,2)
	if kind == "monk":
		for point in [[23,28],[24,31],[26,33],[28,35],[31,36],[34,35],[37,33],[39,30]]:
			_bead(point[0],point[1],WOOD,1)

func _near_sleeve(kind: String, c: Array) -> void:
	var x: int = [13,14,12,16,14,11,18][_key]
	var h: int = [27,29,19,34,36,16,32][_key]
	if kind == "archer" or kind == "monk":
		x += 2
		h += 3
	# Deep cuffs and a hanging hansam. The cloth lags behind the wrist.
	var tail: int = [5,6,8,4,6,4,10][_key]
	_poly(EDGE,[25,28,22,26,x,h-4,x-4,h-1,x-5,h+6,14,38,22,41,26,37])
	_poly(c[1],[24,29,22,28,x,h-2,x-3,h,x-3,h+5,15,37,21,39,25,36])
	_poly(c[2],[22,29,x+1,h-1,x-2,h,x,h+5,19,36,24,35])
	_stroke(c[3],[21,30,x+1,h])
	_stroke(c[0],[17,35,21,38,23,37])
	_stroke(EDGE,[x-3,h+3,x+4,h-2],5)
	_stroke(GOLD[2],[x-3,h+3,x+4,h-2],3)
	_stroke(RED[2],[x-3,h+3,x+4,h-2])
	var end: int = mini(51,h+13)
	_poly(EDGE,[x+1,h-2,x-2,h-6,x-7,h-4,tail-1,h+5,tail,end,tail+5,end-1,tail+4,h+6,x-2,h])
	_poly(WHITE[2],[x,h-2,x-2,h-5,x-6,h-3,tail,h+5,tail+1,end-1,tail+4,end-2,tail+3,h+5,x-2,h-1])
	_stroke(WHITE[3],[x-2,h-4,x-5,h-3,tail+1,h+4,tail+2,end-2],2)

func _mask(kind: String) -> void:
	# Lacquered, carved profiles. Sloping brows, two short dark slits and an
	# asymmetric jaw carry the expression, without drawn pupils or eye whites.
	var face: Array = WOOD
	if kind == "archer":
		face = [Color("994f43"),Color("cb7954"),Color("ebba80"),Color("ffe8b7")]
	elif kind == "monk":
		face = [Color("722e24"),Color("a03e28"),Color("cd6636"),Color("f09b51")]
	elif kind == "blade":
		face = [Color("623624"),Color("9c5533"),Color("e28b42"),Color("ffbd6f")]
	elif kind == "mage":
		face = [Color("70442c"),Color("a96135"),Color("db9361"),Color("ffd592")]
	_poly(EDGE,[20,12,34,8,43,13,42,23,38,29,24,29,19,32,20,24,17,25])
	_poly(HAIR,[21,14,27,10,26,24,21,29,22,21,19,23])
	_stroke(IRON[2],[21,15,22,22,21,25])
	_poly(EDGE,[23,12,26,10,38,10,42,13,42,19,44,21,41,22,41,25,37,29,31,30,25,27,22,21])
	_poly(face[0],[24,13,27,11,38,11,41,14,41,20,43,21,40,22,40,25,37,28,31,29,26,26,23,21])
	_poly(face[1],[25,13,28,11,38,12,41,15,40,20,41,21,40,24,37,27,30,27,26,24,24,20])
	_poly(face[2],[27,13,36,12,40,14,40,18,36,18,33,17,27,19,25,17])
	_poly(face[2],[25,21,28,19,32,19,35,21,32,24,28,24])
	_box(face[2],38,19,3,4)
	_stroke(face[3],[27,20,30,19,32,20])
	_stroke(face[0],[27,14,31,13,36,14])
	_stroke(face[3],[28,15,31,14,35,15])
	if kind == "mage":
		_stroke(EDGE,[26,14,29,15,33,16],2)
		_stroke(EDGE,[37,16,41,14],2)
	else:
		_stroke(EDGE,[26,17,29,15,32,15,33,16])
		_stroke(EDGE,[37,16,39,15,41,16])
	_stroke(EDGE,[27,19,30,18,32,18,33,19])
	_stroke(EDGE,[37,18,39,17,41,18])
	# Bridge in light, nose casting left. The cheek fold turns into the grin.
	_stroke(face[0],[34,17,34,20,33,21,35,22,39,21])
	_stroke(face[3],[35,16,36,20,38,21])
	_dot(EDGE,34,21)
	_dot(EDGE,38,22)
	_stroke(face[0],[32,21,30,22,29,24])
	_dot(face[3],40,19)
	if kind == "archer":
		_box(RED[2],27,20,3,2)
		_box(RED[2],39,20,2,2)
		_box(RED[1],34,24,4)
		_stroke(face[2],[32,26,35,27,38,26])
	elif kind == "blade":
		_stroke(EDGE,[28,25,31,23,36,25,40,22])
		_stroke(face[3],[29,26,31,25,35,26])
		_dot(face[3],39,24)
	else:
		var open: int = 1 if _key in [ACTION,STEP,BREATH] else 0
		_poly(EDGE,[29,22,34,24,38,24,41,22,38,25+open,34,26+open,30,24+open])
		_stroke(face[3],[30,23,34,24,38,24])
		_stroke(face[2],[32,26+open,35,27+open,38,26+open])
	if kind == "mage":
		_stroke(HAIR,[30,24,34,23,36,24,39,23,42,24])
		_poly(EDGE,[30,26,35,28,40,26,36,31,31,32,32,30,29,31])
		_stroke(WHITE[2],[32,28,34,30,37,28])

func _hat(kind: String) -> void:
	if kind == "mage" or kind == "archer":
		if kind == "mage":
			_poly(EDGE,[23,12,25,2,37,2,40,12])
			_poly(HAIR,[24,11,26,3,36,3,38,11])
			_box(IRON[1],27,4,2,6)
			_box(IRON[1],31,4,1,5)
			_stroke(IRON[2],[26,3,36,3])
			_box(JADE[2],22,10,18,2)
		else:
			_oval(EDGE,30,11,11,8)
			_oval(IRON[1],30,11,10,7)
			_stroke(IRON[2],[22,9,24,6,29,5])
			_box(RED[1],20,9,21,3)
			_box(RED[3],24,9,15)
			_poly(EDGE,[25,11,17,3,10,2,16,9])
			_stroke(JADE[2],[13,3,18,5,22,9],3)
			_stroke(GOLD[3],[14,4,25,11])
			_bead(22,10,GOLD,1)
		_poly(EDGE,[12,12,25,10,40,10,51,12,48,14,38,13,22,14,13,15])
		_stroke(IRON[1],[14,13,29,11,47,12])
		_stroke(IRON[2],[15,13,27,12])
		_stroke(EDGE,[20,14,22,24,24,29])
		for j in 4:
			_box(JADE[3] if j%2 else GOLD[3],20+j,15+j*3,2,2)
	elif kind == "monk":
		_poly(EDGE,[20,14,22,9,20,2,30,4,38,7,42,13,34,12,27,13])
		_poly(WHITE[2],[22,13,24,9,22,3,29,5,37,8,40,12,33,11])
		_poly(WHITE[3],[24,4,35,8,38,11,30,9])
		_stroke(WHITE[1],[25,6,27,10,24,12])
		_box(RED[1],23,11,14)
		_dot(RED[1],35,14)
	elif kind == "blade":
		# Sangmo ribbon turns outward when the blade arm opens.
		var flick: int = [3,5,0,4,6,-1,8][_key]
		_stroke(EDGE,[29,5,21,4,14,5+flick,8,10+flick,6,17+flick,10,20+flick],4)
		_stroke(WHITE[3],[29,5,21,4,14,5+flick,8,10+flick,6,17+flick,10,20+flick],2)
		_oval(EDGE,30,10,11,5)
		_oval(IRON[1],30,10,9,4)
		_box(EDGE,17,11,27,3)
		_box(RED[2],19,11,24,2)
		_box(GOLD[3],27,11,7)
		_bead(30,5,GOLD,2)
	else:
		_poly(EDGE,[18,16,19,9,25,5,34,4,39,7,43,13,30,12])
		_poly(BLUE[1],[20,14,20,10,26,6,34,5,38,8,41,12,30,11])
		_poly(BLUE[2],[23,11,28,6,34,5,39,10,32,9])
		_stroke(BLUE[3],[26,8,30,6,34,6])
		_stroke(EDGE,[19,14,26,11,35,10,42,12],4)
		_stroke(RED[2],[19,14,26,11,35,10,42,12],2)
		_stroke(GOLD[3],[23,11,35,9,41,11])
		_bead(30,5,GOLD,2)
		_stroke(RED[1],[23,9,16,13,14,17],3)
		_stroke(RED[3],[21,10,17,13,15,16])

func _hand(x: int,y: int) -> void:
	_oval(EDGE,x,y,4,4)
	_oval(WOOD[1],x,y,3,3)
	_box(SKIN[2],x-2,y-2,5,3)
	_box(LIGHT,x-2,y-2,3)
	_box(WOOD[0],x+1,y,2)

func _far_arm(x: int,y: int,c: Array) -> void:
	_poly(EDGE,[38,28,x+2,y-5,x+4,y+4,x-1,y+9,35,36])
	_poly(c[1],[39,29,x+1,y-3,x+2,y+3,x-2,y+7,37,35])
	_stroke(c[3],[39,30,x,y-2],2)
	_stroke(WHITE[3],[x-4,y-2,x-2,y+5],3)
	_stroke(RED[2],[x-6,y-1,x-4,y+4])
	_hand(x,y)

func _shield() -> void:
	var x: int = [46,45,46,45,39,49,41][_key]
	var y: int = [39,40,42,36,42,33,44][_key]
	_far_arm(x-4,y,BLUE)
	# Painted tricolour whirl inside the stitched leather rim.
	_oval(EDGE,x,y,12,13)
	_oval(WOOD[0],x,y,11,12)
	_oval(GOLD[2],x+1,y-1,10,11)
	_oval(EDGE,x+1,y-1,9,10)
	_oval(GOLD[3],x+1,y-1,8,9)
	_oval(RED[2],x+1,y-4,7,6)
	_oval(BLUE[1],x+3,y+2,6,6)
	_oval(GOLD[3],x-3,y+1,4,5)
	_oval(RED[2],x-1,y-2,3,3)
	_oval(BLUE[2],x+4,y+1,3,4)
	_stroke(GOLD[3],[x-7,y-9,x-3,y-11,x+3,y-12])
	for d in [[-9,-6],[-9,5],[-5,9],[5,8],[10,2],[9,-6]]:
		_box(WHITE[3],x+d[0],y+d[1],2,1)

func _bow() -> void:
	var x: int = [45,45,44,46,44,48,41][_key]
	var y: int = [34,35,37,33,35,31,38][_key]
	var pull: int = x - (15 if _key == READY else 2)
	_far_arm(x,y,BLUE)
	_stroke(EDGE,[x,y-17,x+6,y-12,x+8,y-6,x+5,y,x+8,y+6,x+6,y+12,x,y+17],4)
	_stroke(GOLD[2],[x,y-17,x+6,y-12,x+8,y-6,x+5,y,x+8,y+6,x+6,y+12,x,y+17],2)
	_stroke(LIGHT,[x+1,y-17,x+6,y-12,x+8,y-7])
	_stroke(HAIR,[x,y-16,pull,y,x,y+16])
	_stroke(EDGE,[pull-2,y,59,y],3)
	_stroke(WHITE[3],[pull-2,y,59,y])
	_poly(EDGE,[56,y-3,61,y,56,y+3])
	_box(JADE[3],57,y-1,2,2)
	_hand(pull,y+2)

func _sword() -> void:
	var x: int = [41,41,40,42,42,42,38][_key]
	var y: int = [38,39,40,35,35,33,42][_key]
	var tx: int = [58,58,57,59,43,60,57][_key]
	var ty: int = [18,19,20,17,6,36,33][_key]
	_far_arm(x,y,JADE)
	_stroke(EDGE,[x-4,y+5,x,y,tx,ty],5)
	_stroke(IRON[2],[x,y,tx,ty],3)
	_stroke(LIGHT,[x+1,y-1,tx,ty-1])
	_stroke(GOLD[2],[x-1,y-4,x+5,y],3)
	_stroke(WOOD[0],[x-4,y+5,x,y],3)
	_hand(x-1,y+1)
	_stroke(RED[2],[x-4,y+5,x-3,y+10,x-6,y+14],2)
	if _key == ACTION:
		_stroke(WHITE[3],[53,15,58,22,60,29],2)
		_stroke(JADE[3],[50,16,55,23,57,28])

func _drum() -> void:
	var y: int = [40,41,42,38,43,37,43][_key]
	_far_arm(44,y,SAFFRON)
	_oval(EDGE,43,y,12,10)
	_oval(RED[1],43,y,11,9)
	_oval(WOOD[0],45,y-1,9,9)
	_oval(GOLD[2],45,y-1,8,8)
	_oval(WHITE[3],46,y-2,7,7)
	_oval(RED[1],46,y-3,3,3)
	_oval(BLUE[1],46,y,3,2)
	_stroke(GOLD[3],[33,y-4,35,y+4,36,y-6,38,y+6])
	var lift: int = 1 if _key == ACTION else (-13 if _key == READY else -7)
	_stroke(EDGE,[24,41,44,y+lift],4)
	_stroke(WOOD[2],[24,41,44,y+lift],2)
	_bead(44,y+lift,RED,2)
	_hand(26,41)

func _fan() -> void:
	var x: int = [47,47,46,47,45,48,44][_key]
	var y: int = [39,40,41,38,42,35,43][_key]
	_far_arm(x-1,y,WHITE)
	if _key==READY or _key==HIT:
		_stroke(EDGE,[x,y,x+6,y-18],6)
		_stroke(GOLD[2],[x,y,x+6,y-18],4)
		_stroke(WHITE[3],[x,y,x+6,y-18],2)
	else:
		_poly(EDGE,[x,y+2,x-5,y-14,x,y-19,x+8,y-18,x+13,y-12,x+13,y-5])
		_poly(GOLD[2],[x,y,x-4,y-13,x,y-18,x+7,y-17,x+12,y-12,x+12,y-6])
		_poly(WHITE[3],[x,y-3,x-2,y-13,x+1,y-16,x+7,y-15,x+11,y-11,x+11,y-7])
		for i in 4:
			_stroke(WOOD[2],[x,y,x-3+i*5,y-13+absi(i-1)*3])
		_stroke(RED[2],[x+1,y-12,x+5,y-13,x+8,y-10],2)
		_dot(JADE[1],x+6,y-9)
	_hand(x,y)
	_stroke(RED[1],[x,y+3,x+2,y+8,x,y+12],2)
	_bead(x+1,y+5,JADE,1)
