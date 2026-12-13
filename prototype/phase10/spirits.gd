extends RefCounted
## Stage art in 64-pixel cells. A frame is inked only on first use.
## All silhouettes face right; the battlefield handles team direction.

# The same restrained mineral palette is shared by fur, dyed cloth and painted stone.
const INK := 0x251f23
const NAVY := 0x233540
const INDIGO := 0x31556a
const BLUE := 0x527d89
const CELADON := 0x91b19b
const MINT := 0xc3d0ad
const TEAL := 0x416b65
const LEAF := 0x698054
const MOSS := 0xa8ad60
const PLUM := 0x542d2c
const WINE := 0x833933
const RED := 0xb44731
const CORAL := 0xe46e44
const BLUSH := 0xf5a764
const RUST := 0x92502b
const AMBER := 0xc47d37
const GOLD := 0xeaaa4e
const SUN := 0xf7d180
const FUR := 0xc3996a
const LINEN := 0xe1ca9c
const PAPER := 0xf6e6bd
const WHITE := 0xfff5d8
const SLATE := 0x565c59
const STONE := 0x898979
const CHALK := 0xb6b39b

var _frames := {}
var _inks := {}
var _sheet: Image
var _x := 0
var _y := 0
var _pose := 0

func get_frame(kind: String, pose: int) -> Texture2D:
	var key := kind + str(pose)
	if _frames.has(key):
		return _frames[key]
	_sheet = Image.create_empty(64,64,false,Image.FORMAT_RGBA8)
	_origin()
	_pose = clampi(pose,0,6)
	match kind:
		"imp": _trickster()
		"brute": _guardian()
		"ghost": _lantern()
		"boatman": _ferryman()
		"tiger": _mountain_spirit()
	_frames[key] = ImageTexture.create_from_image(_sheet)
	_sheet = null
	return _frames[key]

func _origin(x := 0, y := 0) -> void:
	_x = x
	_y = y

func _color(c: int) -> Color:
	if not _inks.has(c):
		_inks[c] = Color.hex((c << 8) | 0xff)
	return _inks[c]

func _bar(c: int,x: int,y: int,w: int,h := 1) -> void:
	var rect := Rect2i(_x+x,_y+y,w,h).intersection(Rect2i(0,0,64,64))
	if rect.has_area():
		_sheet.fill_rect(rect,_color(c))

func _o(c: int,x: int,y: int,w: int,h: int,rim := -1) -> void:
	if rim >= 0:
		_o(rim,x,y,w+1,h+1)
	for dy in range(-h,h+1):
		var r := floori((w+0.35)*sqrt(1.0-pow(float(dy)/(h+0.25),2)))
		_bar(c,x-r,y+dy,2*r+1)

func _l(c: int,pts: Array,width := 1) -> void:
	var tint := _color(c)
	var r := width >> 1
	for i in range(2,pts.size(),2):
		var ax: int = _x + pts[i-2]
		var ay: int = _y + pts[i-1]
		var dx: int = pts[i]-pts[i-2]
		var dy: int = pts[i+1]-pts[i-1]
		var length := maxi(1,maxi(absi(dx),absi(dy)))
		for k in range(length+1):
			var px := ax + roundi(float(dx*k)/length)
			var py := ay + roundi(float(dy*k)/length)
			if width == 1:
				if px>=0 and py>=0 and px<64 and py<64:
					_sheet.set_pixel(px,py,tint)
			else:
				_bar(c,px-_x-r,py-_y-r,width,width)

func _p(c: int,pts: Array,rim := -1) -> void:
	var low: int = pts[1]
	var high := low
	for i in range(3,pts.size(),2):
		low = mini(low,pts[i])
		high = maxi(high,pts[i])
	var cuts: Array[float] = []
	for y in range(low,high):
		cuts.clear()
		for i in range(0,pts.size(),2):
			var a: int = pts[i-1]
			var b: int = pts[i+1]
			if (a <= y) == (b <= y):
				continue
			cuts.append(pts[i-2]+(pts[i]-pts[i-2])*(y+0.5-a)/(b-a))
		cuts.sort()
		for j in range(0,cuts.size()-1,2):
			_bar(c,roundi(cuts[j]),y,roundi(cuts[j+1])-roundi(cuts[j]))
	_l(rim if rim >= 0 else c,pts+[pts[0],pts[1]])

# A stooping trickster in an off-centre russet mask. Alternating raised
# knees, long white cuffs and a sash sweeping in the opposite direction.
func _trickster() -> void:
	var dx: int = [0,1,-2,1,-4,5,-3][_pose]
	var dy: int = [0,1,0,-2,2,-2,2][_pose]
	var swing: int = [-2,-1,4,-4,6,-6,2][_pose]
	var toe: int = [36,37,39,44,33,48,34][_pose]
	var lift: int = [1,0,6,9,3,12,1][_pose]
	for rear in [true,false]:
		var x: int = 20+swing if rear else toe
		var y: int = 58-(4 if _pose==2 else 0) if rear else 58-lift
		var knee: int = x+5 if rear else x-3
		var limb := [26+dx,42+dy,knee,y-8,x,y-2]
		_l(INK,limb,9)
		_l(LINEN,limb,7)
		_l(PAPER,[27+dx,41+dy,knee+1,y-9,x+2,y-4],4)
		_l(WHITE,[knee+1,y-8,knee+3,y-7])
		_l(TEAL,[x-3,y-3,x+2,y-2],2)
		_p(NAVY,[x-4,y-1,x,y-1,x+6,y-3,x+7,y,x+4,y+2,x-4,y+2],INK)
		_l(BLUE,[x-2,y,x+1,y,x+5,y-2])
	_origin(dx,dy)
	# The far arm lifts a forked white dance sleeve.
	var wrist: int = 47 if _pose!=5 else 52
	var h: int = [27,29,23,33,20,30,39][_pose]
	_p(WINE,[32,30,39,31,wrist-5,h-3,wrist+2,h+2,42,39,33,37],INK)
	_l(CORAL,[35,31,39,33,wrist-5,h],2)
	_p(PAPER,[wrist-4,h-1,wrist,h-5,wrist+3,h-4,wrist+3,h+2,wrist+5,h+9,wrist+1,h+7,wrist-2,h+2],INK)
	_l(LINEN,[wrist,h-1,wrist+2,h+3,wrist+3,h+7])
	# Knee-length jacket with interlocked sashes.
	_p(INDIGO,[22,27,33,26,40,34,36,39,42,46,31,47,23,43,14,46,17,39,14,35],INK)
	_p(TEAL,[25,31,32,31,36,38,26,39])
	_l(LINEN,[22,30,30,36,36,30],3)
	_l(RED,[20,30,32,40,39,43],2)
	_l(GOLD,[19,38,33,39,36,37],2)
	_l(CORAL,[17,39,11,44,7,42,5,43+swing],3)
	_l(SUN,[16,39,12,43,9,42])
	# The near sleeve streams left.
	var elbow: int = [16,16,13,16,17,25,16][_pose]
	var cuff: int = [10,11,9,13,12,25,11][_pose]
	var cuff_y: int = [27,29,32,24,22,39,35][_pose]
	_l(INK,[23,31,elbow,34,cuff,cuff_y],9)
	_l(RED,[23,31,elbow,34,cuff,cuff_y],7)
	_l(CORAL,[22,29,elbow,32,cuff+1,cuff_y-2],2)
	_l(TEAL,[cuff-2,cuff_y+2,cuff+3,cuff_y-2],4)
	_l(SUN,[cuff-3,cuff_y+1,cuff+2,cuff_y-3])
	_p(PAPER,[cuff-4,cuff_y+1,cuff+1,cuff_y-4,cuff-3,cuff_y-7,cuff-6,cuff_y-5,cuff-7,cuff_y+2,cuff-5,cuff_y+8,cuff-7,cuff_y+12,cuff-2,cuff_y+10,cuff-1,cuff_y+6],INK)
	_l(LINEN,[cuff-5,cuff_y-1,cuff-3,cuff_y+6,cuff-4,cuff_y+9])
	# Black hood, frizz, a raised topknot and a turned wooden cheek.
	_p(NAVY,[21,14,16,14,18,19,14,25,19,24,15,31,22,29,23,33,31,30,35,13,28,10],INK)
	_o(INK,26,9,5,4)
	_l(INDIGO,[23,8,26,6,28,7])
	_l(RED,[22,12,29,12],2)
	_l(GOLD,[20,11,26,11,32,10])
	_p(WINE,[24,15,30,11,38,11,42,14,43,18,40,21,43,23,40,27,34,31,29,29,24,24,22,20],INK)
	_p(RED,[26,15,31,12,38,12,41,15,38,21,41,23,36,28,33,29,29,24])
	_p(CORAL,[27,15,31,13,37,13,40,15,35,15,33,17,29,16])
	_l(BLUSH,[31,13,36,13])
	_l(PLUM,[25,18,29,16,33,17])
	_l(PLUM,[36,16,40,15,42,16])
	_l(INK,[26,19,29,18,32,19])
	_l(INK,[37,18,39,17,41,17])
	_l(BLUSH,[28,20,31,20])
	_l(CORAL,[36,19,39,19])
	_p(CORAL,[34,17,36,18,38,21,34,22,32,21],PLUM)
	_bar(BLUSH,34,19,2)
	_l(CORAL,[25,21,28,23,31,23])
	_l(INK,[29,23,31,25,35,26,39,23,41,23])
	_l(BLUSH,[33,27,35,27,38,25])
	_l(PLUM,[36,29,38,27,40,26])
	_origin()

# A walking wayside stone. Rounded shoulders and blunt chisel scars
# keep the rock separate from the warm lacquer on the wooden masks.
func _guardian() -> void:
	var dx: int = [0,0,-1,1,-3,3,-4][_pose]
	var dy: int = [0,1,-1,0,2,-2,1][_pose]
	var stride: int = [0,0,3,-3,-2,3,-2][_pose]
	for side in [-1,1]:
		var x: int = 31+side*(11+stride)
		var y := 58-(4 if (_pose==2 and side<0) or (_pose==3 and side>0) else 0)
		_p(SLATE,[x-6,y-9,x+6,y-9,x+9,y-2,x+6,y+2,x-7,y+2,x-9,y-1],INK)
		_l(STONE,[x-7,y-3,x,y-4,x+7,y-2],3)
		_bar(CHALK,x+2,y-4,4)
		_l(NAVY,[x-3,y-3,x-4,y])
	_origin(dx,dy)
	var fist_x: int = [49,49,50,48,43,53,46][_pose]
	var fist_y: int = [42,43,40,43,37,35,49][_pose]
	_l(INK,[37,37,fist_x,fist_y],15)
	_l(SLATE,[37,37,fist_x,fist_y],13)
	_o(STONE,fist_x,fist_y,6,7,INK)
	_l(CHALK,[fist_x-3,fist_y-5,fist_x+3,fist_y-5,fist_x+5,fist_y-1],2)
	_l(SLATE,[fist_x-1,fist_y-2,fist_x+6,fist_y-2])
	_l(SLATE,[fist_x,fist_y+2,fist_x+6,fist_y+2])
	_p(STONE,[15,13,22,8,41,8,47,15,46,33,42,39,47,51,41,56,20,56,13,49,16,37,12,25],INK)
	_p(SLATE,[16,14,24,13,22,22,25,31,21,39,24,54,20,54,15,48,17,37,13,26])
	_p(CHALK,[25,14,39,12,45,16,45,26,41,31,42,35,35,40,27,35,23,23])
	_l(LINEN,[28,15,39,14,43,16])
	# A weathered capstone, with a sprig of moss in its crack.
	_p(SLATE,[12,9,21,7,26,4,37,5,41,7,49,9,47,14,30,13,20,15,10,14],INK)
	_p(STONE,[13,10,25,6,37,6,42,9,46,10,29,9,17,12])
	_l(CHALK,[17,10,25,7,34,6,38,7])
	_l(INK,[33,6,30,9,31,11,27,12])
	_l(LEAF,[12,9,17,7,21,7,25,10],3)
	_l(MOSS,[12,8,16,6,20,7],2)
	_bar(MOSS,19,9,3)
	_l(INK,[21,17,26,15,31,16,34,18],2)
	_l(INK,[38,17,42,15,46,16],2)
	_l(STONE,[24,19,28,18,33,20])
	_l(INK,[23,22,26,20,29,20,32,21],2)
	_l(INK,[39,21,42,19,45,20],2)
	_l(LINEN,[24,23,28,22,31,23])
	_l(LINEN,[40,22,43,21])
	_p(STONE,[34,17,37,18,41,25,39,28,32,28,30,26,34,24],SLATE)
	_l(LINEN,[36,19,37,23,39,25])
	_l(INK,[32,26,34,27,38,26,40,27])
	_l(WINE,[21,24,24,26,28,25])
	_l(WINE,[42,24,45,23])
	_p(INK,[22,27,27,29,34,31,40,30,45,27,43,33,39,36,30,35,26,33])
	_p(PAPER,[33,30,38,30,37,34,34,33])
	_bar(WHITE,35,31,2)
	_l(LINEN,[27,35,32,37,39,37])
	_l(SLATE,[16,21,19,23,17,26,21,29])
	_l(INK,[15,18,19,17,18,20])
	_l(CHALK,[19,34,23,37,35,40,42,38])
	# A woven straw rope with dangling paper strips.
	_l(INK,[17,40,29,43,43,41],6)
	_l(AMBER,[17,40,29,43,43,41],4)
	for i in 6:
		var x := 19+i*4
		var y := 43-absi(3-i)
		_l(SUN,[x,y+1,x+2,y-1])
		_l(RUST,[x+2,y+2,x+4,y])
	_p(PAPER,[28,44,33,45,32,53,30,51,27,52],SLATE)
	_p(LINEN,[38,43,41,43,43,49,41,48,40,52],SLATE)
	var hand_x: int = [12,13,11,15,11,28,11][_pose]
	var hand_y: int = [43,44,41,46,33,45,47][_pose]
	_l(INK,[17,34,hand_x,hand_y],15)
	_l(SLATE,[17,34,hand_x,hand_y],13)
	_o(STONE,16,34,7,7,INK)
	_p(CHALK,[10,32,14,28,19,29,21,32,15,31,12,35])
	_o(STONE,hand_x,hand_y,7,7,INK)
	_l(CHALK,[hand_x-5,hand_y-4,hand_x,hand_y-6,hand_x+5,hand_y-4],2)
	_l(SLATE,[hand_x-4,hand_y,hand_x+3,hand_y-2,hand_x+4,hand_y+1])
	_l(SLATE,[hand_x-5,hand_y+3,hand_x+3,hand_y+2])
	_bar(LEAF,hand_x-3,hand_y-6,4,2)
	_origin()

# Two silk panels, the red panel tied above the indigo one. A burning
# wick shines through the fabric and animates the folded paper wishes.
func _lantern() -> void:
	var sway: int = [-1,1,-4,3,-3,6,-5][_pose]
	var bob: int = [0,2,1,-2,3,-3,4][_pose]
	_origin(sway,bob)
	var flutter: int = [0,1,4,-4,-2,4,2][_pose]
	for x in [24,37]:
		var tx: int = x-sway
		_p(LINEN,[x-3,41,x+2,41,tx+1,47,tx+flutter,51,tx+flutter-4,56,tx+flutter-3,51,tx-4,48],NAVY)
		_l(PAPER,[x-1,43,tx-1,47,tx+flutter-2,51,tx+flutter-4,54],2)
		_l(WINE,[x-1,44,tx-1,47,tx+flutter-2,49])
	_l(INK,[22,15,25,8,30,5,35,8,38,14],3)
	_l(GOLD,[22,14,25,8,30,5,35,8,38,14])
	_o(RED,30,6,2,2,PLUM)
	_bar(SUN,29,5,2)
	_p(WINE,[17,14,42,14,46,20,47,32,44,40,41,43,20,43,15,38,14,25],INK)
	_p(RED,[19,15,40,15,44,20,46,28,17,28,17,20])
	_p(CORAL,[24,15,37,15,40,19,41,28,22,28,22,21])
	_p(BLUSH,[27,15,34,15,36,19,37,28,26,28,25,22])
	_p(NAVY,[15,28,46,28,46,34,43,40,41,42,20,42,16,37])
	_p(INDIGO,[17,29,44,29,43,35,40,41,21,41,17,36])
	_p(BLUE,[22,29,40,29,38,37,35,40,25,40,22,35])
	_p(CELADON,[26,29,36,29,34,36,29,39,26,35])
	# Lotus painted on silk.
	_p(GOLD,[30,21,33,25,34,29,31,33,28,30,28,26],RUST)
	_p(SUN,[21,26,28,28,30,33,24,31],RUST)
	_p(SUN,[40,26,35,28,31,33,38,31],RUST)
	_l(PAPER,[31,24,30,28,31,31])
	_l(TEAL,[24,34,31,35,38,33])
	_l(MINT,[25,35,30,36,37,35])
	for y in [13,41]:
		_bar(INK,17,y-1,27,5)
		_bar(RUST,19,y,23,3)
		_bar(GOLD,20,y,21)
		_bar(SUN,26,y,9)
		_bar(NAVY,22,y+2,17)
	_l(PLUM,[29,44,31,49,29,55,27,59],4)
	_l(RED,[29,44,31,49,29,55,27,59],2)
	_o(GOLD,30,47,2,2,WINE)
	_bar(WHITE,30,46,1,2)
	for i in 3:
		var cx: int = [11,49,12][i]
		var cy: int = [31,19,13][i]+flutter
		_l(SUN,[cx-2,cy,cx+2,cy])
		_l(PAPER,[cx,cy-2,cx,cy+2])
	if _pose==5:
		_l(BLUSH,[44,25,49,23,54,26],2)
		_l(PAPER,[48,23,52,23])
	_origin()

func _ferryman() -> void:
	var dx: int = [0,0,-1,1,-4,3,-3][_pose]
	var dy: int = [0,1,-1,0,2,-2,1][_pose]
	var gait: int = [0,0,4,-4,-2,3,-2][_pose]
	for side in [-1,1]:
		var x: int = 30+side*(8+gait)
		var y := 59-(3 if (_pose==2 and side<0) or (_pose==3 and side>0) else 0)
		_l(INK,[31+dx,43,x-2,y-6,x,y],11)
		_l(STONE,[31+dx,43,x-2,y-6,x,y],9)
		_l(LINEN,[31+dx,43,x+1,y-5,x+2,y],4)
		_l(INDIGO,[x-4,y-4,x+3,y-5],2)
		_o(RUST,x+1,y,6,2,INK)
		_l(SUN,[x-4,y-1,x+4,y-1,x+7,y-2])
	_origin(dx,dy)
	_p(INDIGO,[20,27,39,26,43,37,40,43,46,53,33,51,25,55,13,52,17,43],INK)
	_p(BLUE,[31,32,38,30,40,39,35,42,31,49,28,44])
	_l(PAPER,[24,27,34,39,39,29],3)
	_l(TEAL,[23,28,34,40,39,32])
	_l(WINE,[18,40,34,42,42,39],3)
	_l(CORAL,[20,39,35,41,41,39])
	_l(BLUE,[26,45,20,50,16,51])
	# Rain cape with two overlapping tiers of straw.
	_p(RUST,[20,23,29,28,24,42,21,50,19,47,15,52,14,49,10,50,11,46,6,49,8,43,5,45,10,33],INK)
	for i in 6:
		var x := 8+i*3
		var y := 45+(i*3)%5
		_l(AMBER,[17+i,27,x+3,37,x,y],2)
		_l(GOLD,[x+3,36,x,y-2])
	_p(AMBER,[17,24,33,26,28,36,27,34,23,40,21,37,17,39,15,37,9,40,12,34,7,37],PLUM)
	for i in 6:
		var x := 11+i*3
		_l(GOLD,[18+i*2,25,x,35+i%3],2)
		_l(SUN,[19+i*2,25,x+1,32+i%3])
	# Weathered face under the brim, smile and a small forked white beard.
	_o(RUST,32,22,11,10,INK)
	_p(FUR,[26,16,41,16,42,20,45,23,41,24,40,28,36,31,28,28,26,24])
	_p(LINEN,[30,18,41,18,41,21,43,23,39,24,36,26,30,23])
	_l(INK,[28,20,32,19,34,20])
	_l(INK,[38,20,40,19,42,19])
	_l(PLUM,[37,20,38,23,41,23])
	_l(RED,[29,23,31,24,33,23])
	_l(INK,[32,25,36,27,41,25])
	_p(CHALK,[23,21,27,22,30,26,35,28,41,26,39,31,36,34,35,32,30,33,26,28],SLATE)
	_l(WHITE,[27,24,30,28,34,30,37,29,40,27])
	_l(PAPER,[31,30,34,32])
	_l(PAPER,[32,24,35,24,37,25,40,24])
	# Straw hat, woven bands and an indigo top binding.
	_p(RUST,[6,21,15,15,24,8,27,5,33,5,40,10,53,16,45,17,29,18,17,21],INK)
	_p(AMBER,[10,19,27,6,33,6,49,15,32,15,19,17])
	for x in range(13,50,4):
		_l(RUST,[30,7,x,16])
	_l(GOLD,[14,16,25,12,36,11,46,14])
	_l(SUN,[22,11,28,6,32,6])
	_l(PAPER,[12,19,28,16,47,15])
	_bar(TEAL,25,6,11,2)
	_bar(CELADON,27,6,4)
	# The oar slides through both hands as the ferryman rows.
	var tip_x: int = [52,51,49,52,41,56,47][_pose]
	var tip_y: int = [15,17,12,19,8,39,11][_pose]
	var end_x: int = [11,11,13,10,21,6,17][_pose]
	var shaft := [end_x,57,tip_x,tip_y]
	_l(INK,shaft,5)
	_l(RUST,shaft,3)
	_l(GOLD,shaft)
	_p(AMBER,[tip_x-5,tip_y+4,tip_x-4,tip_y-1,tip_x,tip_y-6,tip_x+4,tip_y-4,tip_x+3,tip_y+2,tip_x-3,tip_y+6],INK)
	_l(SUN,[tip_x-4,tip_y+2,tip_x,tip_y-4])
	_l(RUST,[tip_x-1,tip_y+2,tip_x+2,tip_y-3])
	for ratio in [0.38,0.68]:
		var hx := roundi(lerpf(end_x,tip_x,ratio))
		var hy := roundi(lerpf(57,tip_y,ratio))
		if ratio<0.5:
			_l(INK,[23,35,19,41,hx-2,hy],10)
			_l(INDIGO,[23,35,19,41,hx-2,hy],8)
			_l(BLUE,[21,35,18,40,hx-2,hy-2],3)
			_l(PAPER,[hx-4,hy+2,hx-2,hy-3],2)
		_o(FUR,hx,hy,3,3,PLUM)
		_l(LINEN,[hx-2,hy-1,hx,hy-2,hx+2,hy-1])
		_bar(RUST,hx,hy+1,3)
	_origin()

func _magpie(x: int,y: int,wing: int) -> void:
	_origin(x,y)
	# The magpie balances behind the tiger's ear, tail cocked.
	_l(INK,[0,4,-1,8,-3,8])
	_l(INK,[3,4,4,8,6,8])
	_l(INK,[0,3,-6,1,-11,0,-15,-3],3)
	_l(BLUE,[-1,3,-8,1,-14,-2])
	_o(PAPER,0,2,6,4,INK)
	_o(NAVY,5,-2,4,4,INK)
	_l(INK,[7,-2,13,-1,8,0])
	_bar(WHITE,6,-3,1)
	_p(INDIGO,[2,0,-2,-1,-6,-3-wing,-10,-2-wing,-6,1,-3,3,1,3],INK)
	_l(BLUE,[-7,-2-wing,-4,-1-wing,0,1])
	_l(WHITE,[-3,-1,0,0,2,2])
	_origin()

func _mountain_spirit() -> void:
	var dx: int = [0,0,-1,0,-2,2,-3][_pose]
	var dy: int = [0,1,-1,0,2,-3,1][_pose]
	var gait: int = [0,0,4,-4,-3,4,-2][_pose]
	# The long banded tail hooks back towards the magpie.
	var tip := 12+dy
	var tail := [19,41,9,39,5,33,4,21,8,16,14,17,15,21,tip,24]
	_l(INK,tail,6)
	_l(AMBER,tail,4)
	_l(GOLD,[8,38,5,32,5,22,9,17,14,18])
	for y in [24,30,35]:
		_l(INK,[2 if y<34 else 5,y,5 if y<34 else 9,y-1],2)
	_l(INK,[6,16,9,19],2)
	_l(INK,[14,17,12,19],2)
	_o(INK,tip,24,2,2)
	# Staggered paws. On the pounce one front paw leaves the ground.
	for side in [1,-1]:
		for hind in [true,false]:
			var hip := 18 if hind else 42
			var step: int = hip+side*(6+gait*(-1 if hind else 1))
			var up: bool = (_pose==2 and side==1) or (_pose==3 and side==-1)
			var y := 59-(5 if up else 0)
			if _pose==5 and not hind and side==1:
				y=47
				step=54
			var leg := [hip,42+dy,step-2,50+dy,step,y]
			_l(INK,leg,9)
			_l(RUST if side>0 else AMBER,leg,7)
			_l(INK,[step-4,52+dy,step+1,53+dy],2)
			_o(LINEN,step+2,y,5,2,INK)
			_o(PAPER,step+3,y-1,4,1)
			_bar(INK,step+3,y,1,2)
			_bar(INK,step+5,y,1,2)
	_origin(dx,dy)
	_o(AMBER,25,40,17,12,INK)
	_o(GOLD,24,37,14,7)
	_p(PAPER,[14,47,22,46,29,44,36,37,45,45,37,51,24,51])
	_p(LINEN,[16,47,22,48,30,47,24,50,19,49])
	for x in [13,19,25]:
		_p(INK,[x-1,33,x+2,31,x+3,36,x+7,40,x+2,39])
		_l(INK,[x,42,x+5,43])
		_l(RUST,[x-1,40,x+2,41])
		_l(SUN,[x+3,32,x+5,36])
	# A mane of short cream and indigo brushstrokes.
	_p(LINEN,[28,33,48,32,54,41,49,40,50,46,46,44,43,51,40,47,36,52,31,44,27,45,27,41,23,40],INK)
	_l(PAPER,[28,37,32,40,35,47,38,43,42,46,46,40],3)
	_l(RUST,[29,39,33,42,35,45])
	_l(RUST,[46,39,42,44])
	_l(INK,[28,36,34,39,37,44])
	_l(INK,[46,37,42,41,39,42])
	# Turned cheek, smiling slits and sideways grin, like a painted fan.
	for x in [28,51]:
		_o(INK,x,19,5,5)
		_o(FUR,x,19,3,3)
		_o(PLUM,x,20,2,2)
		_bar(PAPER,x-1,17,3)
	_p(AMBER,[23,25,27,20,35,16,45,16,51,19,55,23,55,28,59,31,56,32,58,36,51,36,46,41,34,40,27,38,21,38,23,34,18,32,23,30,20,27],INK)
	_p(GOLD,[26,24,31,20,38,17,45,17,53,23,51,30,44,33,32,31])
	_p(PAPER,[22,32,29,32,27,28,35,29,41,32,51,30,55,28,57,31,54,32,56,35,50,34,46,39,38,39,30,36,24,37,27,34])
	_l(INK,[34,18,39,19,48,18],2)
	_l(INK,[36,21,46,21],2)
	_l(INK,[41,17,42,23],2)
	_l(INK,[21,28,26,30,23,25,30,27],2)
	_l(INK,[51,21,54,25,51,24])
	_l(PAPER,[29,25,33,23,38,24],3)
	_l(PAPER,[45,24,49,23,52,25],3)
	_l(INK,[29,24,32,22,38,23])
	_l(INK,[45,22,49,21,52,23])
	_l(INK,[30,28,32,26,36,26,38,27],2)
	_l(INK,[46,26,48,25,51,26],2)
	_l(SUN,[32,28,36,28])
	_l(SUN,[46,28,50,27])
	_p(INK,[32,32,37,34,43,34,51,31,48,36,43,38,38,37,35,35])
	_l(RED,[39,36,43,37,47,35])
	_p(WHITE,[35,33,38,34,38,36])
	_p(WHITE,[46,33,49,32,47,35])
	_o(PAPER,38,31,5,2)
	_o(PAPER,48,30,4,2)
	_p(WINE,[39,29,46,29,44,32,42,32],INK)
	_bar(BLUSH,41,29,4)
	_l(PLUM,[43,32,43,34])
	for i in 3:
		_l(INK,[35,30+i*2,29,30+i*2,21,29+i*4])
		_l(INK,[50,30+i,55,29+i*2,60,28+i*3])
		_bar(RUST,36+i,30+i%2,1)
	_origin()
	var wing: int = [0,0,1,2,0,5,4][_pose]
	_magpie(26+dx,17+dy-(2 if _pose==5 else 0),wing)
