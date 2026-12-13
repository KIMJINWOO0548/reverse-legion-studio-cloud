extends RefCounted

# Ink, cloth, metals and skin each use ordered shades. Dots are transparent.
const PALETTE := {
	"X": Color("#272036"), "x": Color("#3b2944"), "w": Color("#51364b"),
	"h": Color("#be7962"), "s": Color("#edac7c"), "H": Color("#ffd3a0"),
	"L": Color("#fff0c5"), "n": Color("#92635c"), "r": Color("#9c3c51"),
	"R": Color("#e25958"), "f": Color("#ffa279"), "b": Color("#344763"),
	"B": Color("#526b87"), "g": Color("#85a6b1"), "Q": Color("#ceebdd"),
	"t": Color("#235962"), "T": Color("#327e7c"), "E": Color("#4ba99b"),
	"A": Color("#83d9b2"), "y": Color("#9f6547"), "Y": Color("#db9b54"),
	"Z": Color("#f8cc77"), "v": Color("#684061"), "V": Color("#955986"),
	"P": Color("#ca8cb6"), "p": Color("#efd2dc"), "d": Color("#714a42"),
	"m": Color("#bf673e"), "M": Color("#f1a554"), "c": Color("#ffce83"),
	"G": Color("#a5c4bf"), "q": Color("#fff6da"), "z": Color("#edb55e"),
	"a": Color("#1d4c51"), "S": Color("#ffd4aa"), "e": Color("#b6e4b8"),
	"k": Color("#57333b"), "C": Color("#fbc372"),
}

const SPRITES := {
	# Garam with the red scarf, round helmet, and round guard shield.
	"guard": [
		"...........XXX",
		"...........XZX",
		".........XXYgXX",
		"........XggBBBBX",
		".......XgBBBBgBbX",
		"......XgBBbBbBbbbX",
		"......XBBBBbBbBBbX",
		".....XXYYZZYZZYYXX",
		".....XbBBbhsssHBXB",
		"......XbBbhHsXHsX",
		"....XXXbBBbhHHHsX",
		"...XRRRRXbBhsshX.....XXX",
		".XXRrXXRRXhHHhX...XXYYYXX",
		"XrRrX..XRRRrXX...XYZZTYYX",
		".XXX..XXrrRRXX..XYZEEETYX",
		".....XTTbBBbAXX.XZEAETAEX",
		"....XTTtBBBBYXX.XYAEAZETX",
		"....XbTXBBBYXXhXXYTEEAETX",
		".....XX.XXYXbbssXYTTTETYX",
		".......XTTbbXXXX.XYYTYYX",
		"......XTEETTX....XXYYXX",
		"......XbbXbXX......XX",
		".....XBBbXXbX",
		".....XXXXXXXX",
	],
	# Green court archer, a curved bow strung with a single light pixel.
	"archer": [
		".........XXXX",
		"........XTYEEX.....XXX",
		".......XAYYAYAX...XZZYX",
		"......XYZYEYYZYX..XZXX",
		"....XXYZZZZZZYZZXX.YBX",
		"...XYZYYYZZYZZZYYX.YBX",
		"...XXXXXXTTXXXXXX..YBX",
		"....XETXbhhHhX.....XYZX",
		"....XAXsHHLXsX.....XYYX",
		"...XXEXTsHHHsX......XYYX",
		"..XATX.XXhshX.......XYYX",
		"..XTX..XAEEXXXX.....XYYX",
		"..XX...XTTETXhhsXXXXXYYX",
		"......XATTXhHLZQQgQQLgQX",
		".....XETATXXXAXXX...XYYX",
		"....XATEATYyYyTX....XYYX",
		".....XXETEYZZYTX...XYZX",
		"......XTTETTALTX...XYZX",
		".....XTAETTEEXX....YBX",
		".....XATTTTXX......YBX",
		".....XTXbbXbX......YBX",
		".....XXBBXXBX......XYZX",
		"....XBBBXXBBX.......XX",
		"....XXXXXXXXX",
	],
	# Pilgrim monk, striped amber robes and a ringed pilgrimage staff.
	"monk": [
		"....................XXX",
		"...................XZZYX",
		".........XXXXX....XZy.X",
		".......XXssHHhX...XYy.X",
		"......XsshHHHhhX..XXZYX",
		"......XHsHLLHLshX..XZX",
		".....XHLLLHLHHHsX..XYX",
		".....XHLLHHHsHsXX..XYX",
		".....XHsHsHLshsHX..XYX",
		"......XshHHLXHsX...XYX",
		"......XhssHHHsX....XYX",
		"......XXTsshhX.....XYX",
		".....XZyXYZXX......XYX",
		"....XYZZyyXZyX.....XYX",
		"....XZZYXZYyZXX...XhYX",
		"...XYZZYZZyyZXhXXXHsYX",
		"...XZYZyYYZyyXhhsshXYX",
		"....XyYYZYYYTyXXXXXXYX",
		"....XYZYYZYTEyX....XYX",
		"....XYYZYYTEYyX....XYX",
		".....XyXYyTyYXX....XYX",
		".....XbXXbbXX......XYX",
		"....XBBbXBBBbX.....XYX",
		"....XXXXXXXXXX.....XXX",
	],
	# Ivory sleeve and jade headband keep the swordsman clear of the archer.
	"blade": [
		"..........XXX",
		".........XbxBX",
		"........XXBXXBX",
		".......XbbBbXX",
		"......XbBggBXxX........XX",
		".....XbbBbBBBBxX......XQLX",
		".....XAtEATAAEXX.....XQggX",
		".....XbBBbhsssHX....XQgBX",
		".....XbXhsHHLXsX...XQgBX",
		".....XXssHHLHsX...XQgBX",
		"......XnhHsHsX...XQgBX",
		"....XXXrXXhhhX..XQgBX",
		"...XRRRrrXAXXX.XQgBX",
		"...XXXxrXALLgXXXXBX",
		"..XTT.XELLLAgXxZYX",
		".XTAX.XTLLgAgXHsX",
		".XXX..XEQgALghshX",
		"......XTAgATXhsX",
		".....XTATAAAXXX",
		".....XTTTTTEAX",
		"......XtbbXTXX",
		"......XBBXXBbX",
		".....XBBBXXBBbX",
		".....XXXXXXXXXX",
	],
	# A broad black gat and paper charm define the court sorcerer.
	"mage": [
		"..........XXXX",
		".........XbBBBXX",
		".........XgbBbbX",
		"........XbbBbbbX",
		"........XgbBbbbX",
		"........XBBbBYbX",
		"......XXggBbbBBbXX",
		"....XXgBBgBBbBbbBXXX.....X",
		"..XXbBggBBBBBBBBBBBbXX..XYX",
		".XbbbBbbBBbbBBBbbBbBbbXXZYX",
		"..XXyYyyYyyYyYYyYyyXX..XZZX",
		"....XXXXXbbsHhsXXX.....XYZX",
		".........XhsHLXsX.....XZZYX",
		"........XXTssHsX......XYYZX",
		".......XATAThhhX.....XZZyX",
		"......XAEYZYEXXX..XX.YXZX",
		".....XAETAATEEXXXhHsXXZX",
		".....XTEAXTEAEhXhhssXXX",
		".....XATTXXAAEXXXXATX",
		".....XTEYZZYEYZYEXXX",
		"....XETYTEAETTYTTX",
		"....XTAETAAXTEATX",
		".....XXbXXXbbXXX",
		".....XBBX.XBBX",
		".....XXXX.XXXX",
	],
	# Peach cheeks and curved bone horns on the mischievous club imp.
	"imp": [
		"......XX.............XX",
		".....XQX............XQX",
		"....XQLX...XXXX....XQLX",
		"....XQLXX.XVVVVX..XLLX",
		".....XLLXXXPVPPXXXQLXX",
		"..XX..XXVVPPVPPVVXXX",
		".XvVX.XPPPPPVVPVPPX",
		".XvVVXXXVVVVwVXvPPXX",
		"..XXPVwXHvXHfXsVXVPX",
		"....XVvRfsXHsXHhVPPX",
		".....XVfRHfHfHRhVPX",
		".....XvVRRhshRhVwXX...XX",
		"......XXvXXLsXXvwX...XcMX",
		".......XXvvrRvwXX...XMMmmX",
		".....XXVPvXVXXXXX..XcmMX",
		"....XVPvPXvvPVXhX.XcMmX",
		"....XVPVXVVVPVXhhXXmYX",
		".....XXXvXVVVPVXXXYyX",
		".......XvVXRVvX.XXyX",
		"......XVVXvXVvXX",
		"......XVvX.XXXvX",
		".....XvXX...XvvX",
		".....XXXX...XXXX",
	],
	# Translucent colors are hand-picked opaque pixels against a curling tail.
	"ghost": [
		"..........XXXXX",
		".......XXXpppppXXX",
		"......XpppLLLLppppX",
		".....XpLLLLLLLLLpppX",
		"....XpLLLLLLLLLLLpppX",
		"....XpLLLLLLpLLLpLppX",
		"...XpLLLpppLLLLpLpPppX",
		"...XpLLpLLLLwXLwXLppppX",
		"....XpLLLLLLXXLXXLpppX",
		"....XpPLLpLLLLLLfffppX",
		"....XPpLLpLLLLLXXLppPX",
		".....XPpppLLLLLXLLppX",
		"....XXvPPppLLLLpppPX",
		"...XPVXvXXXXppPPXX",
		"..XpPXXXXVVXXXXXYXX",
		".XpPpPVVXvvVYZYVvVX",
		"XPPpPppPVvVPvVZVPVX",
		".XXPvPVpPPvVVVYVPX",
		"..XXvPVVVVPVvVPVX",
		"...XXvVPVVPPPVXX",
		"....XPXPPPPVXXX",
		".....XXXXXXX",
	],
	# Stocky gate brute with a dark boar crest and a huge plated fist.
	"brute": [
		"......XX.............XX",
		".....XgX............XggX",
		".....XgbX..........XgbX",
		"......XgbX..XXXXX.XgbX",
		".......XgXXXRRRrrXXbX",
		"......XXrRfRRRRRRrrXX",
		".....XrrRfRfRRRfRRrVRX",
		"....XXrRRRffffRRRrVrRRX",
		"....XRRrrXrRrrrrXRRrRXX",
		"....XfrXHsxRfXHsXRrVRX",
		"....XrVRrfXfRfXHfrRRRX",
		".....XVRfRfHHfsfHfRRrX",
		"......XVrrRXXfRRRrrrrX...XXXX",
		"......XVrrXpXXLpXrvrXX..XfRRRX",
		".......XXvrrffrrrvrX..XXfRRrRX",
		".....XXVvvXrrXrvvXrXX.XfRRrVrX",
		"....XVPPVVXXXXXXXRRrXXRXrVrXXX",
		"...XVVPVXVVVvVrXXrRyrfRRrrXX",
		"...XVPXXVVXVvVvvXXyYRrrrrXX",
		"...XVVvXVvVvvXRXXvYyrrXXX",
		"...XvvXXVvVXrXvrvvXXX",
		"....XXXVvXXrVrXXvvXXX",
		"......XVrrrRRRrvVvvX",
		"......XvrRRrrrvVvX",
		"......XvVvXvvVvvX",
		"......XVvX.XXVVvX",
		".....XvvvX..XvvvX",
		".....XXXX...XXXXX",
	],
	# Ferryman, face obscured by his coat and a wide russet reed hat.
	"boatman": [
		"...........XX",
		"..........XYyX",
		".........XXyXyXX",
		"........XyYYdYyyX",
		"......XXyYZYdYYyyX",
		".....XdYZYyyYYyydyX",
		"...XXYYZyyyYyyZyddyXX....XX",
		"..XyYYyyZyyYdyYYdyddyX..XyyX",
		".XXXdyydydddydyydydXXXXXyYYX",
		"...XXXddXxXddXXXXX....XyYdX",
		".....XvXXxXXPXX......XyYdX",
		".....XvXXvLXpX.......XyYX",
		"....XXVvVXvXX.......XyYX",
		"...XPVXvVPVXX......XyYX",
		"..XPVPVXVVVPVXX...XyYX",
		"..XVVvXvVPVvvvXX.XyYX",
		"..XVPVXVPVvXvVVXXdYX",
		"...XVvXVvVPXXXXnnyX",
		"....XvVVvVXVVXvXnyX",
		"....XvVvVvvvXxX.XYX",
		"...XvVvVVPvvvX..XYX",
		"...XvvVvVvvvXX..XyX",
		"....XXXXvXXXXX...XYX",
		"......XwXXwX.....XYX",
		".....XwwXXwwX....XXX",
		".....XXXXXXXX",
	],
	# San-gun, four heavy paws, pale cheek ruff and a raised striped tail.
	"tiger": [
		"...................XXXX",
		".................XXcMmmX",
		"................XcLccMmmX",
		"...............XMcLXcMmMX",
		"..XXXX....XXXXXXMMMxmcMmmX",
		".XccMmX.XXcMMMcMcMcMMmcmmX",
		"XcMXXMX.XcMmXXMcXXMMMxmmMmX",
		"XMxX.XMXcMMmXXMMXXcMcMcMMmX",
		"XMxX.XcMMmmmMXXMMXXcMMMxMmX",
		"XMMX.XMMmXcMMXXMMXXcMxxmMMmX",
		".XMmXXXMcMmmMMXXcMXXMMMcMccMX",
		"..XMMMXcMMMMMmXXccMXXXLcMccMX",
		"...XXXcMMMcMmmXXMMXMcLXMcMLMX",
		"....XXcMXXMMccXXMMLHLLLccLLLX",
		"...XMMMcXXmcMMMXcMHLLLLLMMHLX",
		"...XcMMmMXXMMcMXcHLLmXXHHXXLX",
		"...XMMMmMXXmmMMmLHLmmhXXwLLXX",
		"....XcMMMMXXmMMmLLLMmmLhXXLX",
		"....XcMMmMXXmmMMXHLmLLLLLLX",
		"....XMMmmXXMMcmXMmhHLLLHHX",
		"....XMMmMXXMcMmXmMLHHLHHX",
		"....XMcMXXcmmMXmMmXLHXxXX",
		".....XmmMXMMMXXmmMXLLXMX",
		".....XcMMXmMX.XmMMHXMMMX",
		"....XcMMXXMX..XmLLXcMMMX",
		"....XccHXXXX.XmLLXXcsHXX",
		"....XXXX.....XXXXX.XXXXX",
	],
}


# Fine ornaments and expressions drawn on the full-resolution pixel grid.
const DETAILS := {
	"guard": [
		[Vector2i(9, 0), [
			"......XXXXX...",
			"....XXRRRRfXX.",
			"...XRfRrRRRrfX",
			"..XRfRrXXXrRX.",
			".XRfrrX...XX..",
			"XRfrrX........",
			"XrrXX.........",
			".XX...........",
		]],
		[Vector2i(13, 7), [
			".......ggg...........",
			".....ggGgGgg.........",
			"....BgGgBgggBgB......",
			"...BgGBgBBgBggBB.....",
			"..BgGBgB.BBgBggBB....",
			".BgGBgg....ggBggBB...",
			".gGBg.......gBgggB...",
			"y....Z....Y....Z...y.",
			".yYYYZZYYYZYZZZYYYYy.",
			"..yZyYyYyYZyYyYZYyy..",
		]],
		[Vector2i(20, 18), [
			"..hhHHLXsHH...",
			".hhHLXqXsHs...",
			"hhssHXXsHHs...",
			"..ssHHHHLsX...",
			"...hHHLssXX...",
			"....hshhhh....",
		]],
		[Vector2i(9, 29), [
			".....gg...g....",
			"...ggBggBggB...",
			".GggBBgBy.BB...",
			"BggB.ZBBZYBBy..",
			".BbybBBBBBBZBy.",
			"..yYYybbBBBBYy.",
			".....YyZbYyYy..",
			"......yyYy.....",
		]],
		[Vector2i(34, 24), [
			"....yZYZZy...",
			"..yZYYYYYZY..",
			".yZYTTTTTYZy.",
			"yZETyyXyYTYZy",
			"ZETyYyXXyYTYZ",
			"ZEXYZyYyZYYTZ",
			"ZYyZXLZXZZYTZ",
			"ZTXyZXyXZYYTZ",
			"ZTYZLyyYLZYTZ",
			"ZYTYLZyZLYTTy",
			"yZTZYXLXYTTZy",
			".ZYTYyyYTTYy.",
			".yZYTTETYYy..",
			"..yZYTTYYy...",
			"...yZZYyy....",
			".....yy......",
		]],
	],
	"archer": [
		[Vector2i(9, 0), [
			".........X....",
			".......XXAX...",
			"......XAEAAX..",
			".....XAAETAX..",
			"....XAAETAX...",
			"...XAAETAX....",
			"..XAAETAX.....",
			".XAAETAX......",
			"XEAEAX........",
			".XXX..........",
		]],
		[Vector2i(12, 6), [
			".....yyZZyzyy.........",
			"....YZZZYZZZYZZY......",
			"...YZZYzYYZYYzYYZY....",
			"..YYZYzYYZYYzYYYZZY...",
			".YYYzYYZYYYzYYYYZYYY..",
			"YYzYYYYYYYzYYYYyYzYYY.",
			".ZZZYZZZZYZZZZZZZZZY..",
			"..yyyyyyyyyyyyyyy.....",
		]],
		[Vector2i(14, 15), [
			".hHsHHLHsh..",
			"hHLXLsXHsh..",
			".sHqXHXXHs..",
			"..sHHHHHhs..",
			"..hsHLHhs...",
			"...hsssh....",
		]],
		[Vector2i(11, 25), [
			"...AAEA.yYy.....",
			"..AEqAE.yZYy....",
			".EATqAET.yYyy...",
			".EATqATE..YZYy..",
			"ETTqAETT...yYyy.",
			".TTqAETT...yZYy.",
			"..EtATTT....yYy.",
			"..EtATAA....yyy.",
			"..tTAEEEE....y..",
			"...YYZZZZYYYYy..",
			".AyYYYYZZYyZZYy.",
			"...yyyyyyyyyy...",
		]],
		[Vector2i(23, 26), [
			"......YYZZqQQGQQGQQgQq.....",
			"....yyYyyyyyyGGGQQggGqQg...",
			"......y....................",
		]],
	],
	"monk": [
		[Vector2i(12, 8), [
			"........HHH.....",
			".....HHLqLHs....",
			"...HLqLLLHssH...",
			"..HLqLLHLLHssH..",
			".HLqLLHLLLHssHs.",
			"HLqLLLsLLHsHHHsh",
			"HLLsHhLsHLHsHssh",
			".HHHhhLssLsXHssh",
			"..sHLHHLHLXXHsh.",
			"...sHHHLHHHhsSh.",
			"....hsHHHsShh...",
			".....hssshh.....",
		]],
		[Vector2i(10, 25), [
			"...xYx.....xYx...",
			"..xYZYx...xYZYx..",
			".xYYyYx...xYyYx..",
			".xYyYx..xYZYx....",
			"..xx..xxYyYx.....",
			"..xYx.xYZYx..Z...",
			".xYZYxxYyYx..Y...",
			".xYyYx.xxx..Zy...",
			"..xxx..yT..YZy...",
			"...yTYTY..YZy....",
			"....YTY..YZy.....",
			".....TY.YZy......",
		]],
		[Vector2i(36, 0), [
			"....xyyYX..",
			"..xyYZZZyX.",
			".xYZZy.yZyX",
			"xYZy...yZyX",
			"xYy....yYyX",
			".xYy..yZyX.",
			"..xyZZZyx..",
			"....xZx....",
			"....xYx....",
		]],
	],
	"blade": [
		[Vector2i(15, 0), [
			"....XXXX...",
			"...XgBBbX..",
			"...XgbBbX..",
			"...XXBbBXX.",
			"..XnYYbBBX.",
			".XXRyYzBbX.",
			"XgBbyZyBbX.",
			"XBBBBbbBbX.",
			".XXBbBXX...",
		]],
		[Vector2i(11, 11), [
			".....G..GG........",
			"..AAEAAATATat.....",
			".AqAAAAATATTTTA...",
			"EAAAAAAEATAATAAT..",
			".TTETTAETATAEATt..",
			"...ttttttttttt....",
			".......hHLXsHLh...",
			"........sHqXssH...",
			".........ssHHLh...",
			"..........sHLh....",
		]],
		[Vector2i(13, 26), [
			"..gLLLLLqLgg.....",
			".gLqLqLLqLgA.....",
			".gLqLLqLLLgAA....",
			"gLLLqLgLLgAAgB...",
			".gLLLgLLgAEgBg...",
			".gQLLgLgAEgGg....",
			"..gQLggAEQgg.....",
			"...gggAEQGEA.....",
			"....gAEGATE......",
		]],
		[Vector2i(31, 8), [
			"..............XXX..",
			".............XqLQX.",
			"............XqLQgX.",
			"...........XqLQgX..",
			"..........XqLQgX...",
			".........XqLQgX....",
			"........XqLQgX.....",
			".......XqLQgX......",
			"......XqLQgX.......",
			".....XqLQgX........",
			"....XqLQgX.........",
			"...XqLQgX..........",
			"..XqLQgX...........",
			".XqLQgX............",
			"XqLQgX.............",
			"XQggX..............",
			"XggX...............",
		]],
	],
	"mage": [
		[Vector2i(12, 7), [
			"........GgBBgGg...............",
			".......gGBgBBgBg..............",
			"......gBbGBbBgBb..............",
			"......gBBGBbBgBb..............",
			".....gGBBGbBBgBbg.............",
			"....gGBBBGbBBgBBbg............",
			"...gBBGGBGBBBgBBGBG...........",
			"..GBBBGBGGBGGgGBBGGBg.........",
			".ggBBBGGBGBGGgGBBGGBBB........",
			"gBBBBBgGBBBGGgGBBBgBBBGBB.....",
			".bbBBGBBGBBGGgGBBBgBBGBBBBg...",
			"..bbgggggggggggggggggggggggg..",
			"...yZyYyZyYyZyYyZyYyZyYyZyYy..",
			"....yyyyyyyyyyyyyyyyyyyyyy....",
		]],
		[Vector2i(17, 21), [
			"G............G",
			"x..hhHsXLs...x",
			"Xd.hhHqXHsh..x",
			".X..hssHHs...X",
			".X...ssHh...X.",
			"..X...hh...X..",
			"..xX......Xx..",
			"...xXXX.XXx...",
			"....xyYyx.....",
			".....yZy......",
		]],
		[Vector2i(17, 31), [
			"..EAAEA.yZyYy...",
			".AtAEAE.yZYy....",
			".EtqAEA.yYy.....",
			"EtqAAE.yZYy.....",
			"EtqAAE.yYy...y..",
			".EtqEA.yZy..yZy.",
			".EtAEA.yYy.YrRZY",
			"..tAAA.yZyyRrrZY",
			"..tATA.yYyRYREy.",
			".tATAA.yZyZEeTy.",
			".tATAA.yyYEAeTy.",
			".tATAE.yyYAEAtY.",
			"..tATEy...yyy...",
		]],
		[Vector2i(44, 16), [
			"....X....",
			"...XZYX..",
			"..XYZYZX.",
			".XYZZZYX.",
			".XZYYZYX.",
			".XZRRZYX.",
			".XZYrZYX.",
			"XZRRrZYX.",
			"XZYRZZYX.",
			"XZYrRZYX.",
			"XZZrYZYX.",
			"XZRRrZYX.",
			"XZZYZZYX.",
			"YZYZYZYX.",
			".YYYZYX..",
			"...YX....",
		]],
	],
	"imp": [
		[Vector2i(7, 1), [
			".....GQQ............",
			"....GQqG............",
			"...GQqGg............",
			"...QqGg.............",
			"..QqGg..............",
			"..QqGG......x.......",
			"...QqGG...xPv.......",
			"....QqGG.xPVv.......",
			".....QGGxPVPV.......",
			"......XxVPPPV.......",
		]],
		[Vector2i(36, 1), [
			".......Qq...",
			"......QqG...",
			".....qQGG...",
			"....qQGG....",
			"...qQGG.....",
			"..qQGG......",
			".qQGg.......",
			"qQGg........",
		]],
		[Vector2i(13, 12), [
			"..vVPPPVVVPVVPv....",
			".vVpPPVxPvVPPPVv...",
			"vVpPPVPPPVPVPPPVv..",
			".vVxwxxVPxxwPVv....",
			"..xZLqXPRXqLZx.....",
			"..xLqXXfRXqXZx.....",
			"..wRfhsRfhsfRw.....",
			"...RsfRffsRfR......",
			"...vrRrfrrfrv......",
			"...xXXrRrrXXXx.....",
			"...xqLXXXxLqx......",
			"...xYqLLLLqYx......",
			"....xYLLrLYx.......",
			".....xrrRrx........",
		]],
		[Vector2i(14, 28), [
			"vPvPv...vPVv...",
			"xVPVv...vPVVv..",
			".VPVv..vVVPVv..",
			"..VPVvvVPvPVv..",
			"...VPvvVPvVv...",
			"...PVvVVPVv....",
			"..yYZYzYYZy....",
			"...yyZZYyyy....",
			".....yZZy......",
			".....yZyy......",
			"....rRYy.......",
			"...rRry........",
		]],
		[Vector2i(38, 22), [
			"....xYx..",
			"...xcMx..",
			"..xcYmx..",
			".xcmMmx..",
			"xMmcMmx..",
			"xcMmcMx..",
			".xmmMZx..",
			"..xYYYx..",
			"...xyx...",
		]],
	],
	"ghost": [
		[Vector2i(7, 8), [
			"....ppp..............",
			"...pLLp..............",
			"..pLLp...............",
			".pLLp......pp........",
			".pLpp....pLLp........",
			"pLLp...pLLLpp........",
			"pLpp..pLppp..........",
			"pLp..pLpp.....f......",
		]],
		[Vector2i(21, 13), [
			".....p..p.p.......",
			"..XqLqLXXLLp......",
			".XqXXqLXqXXp......",
			".XqXXqLXqXXLp.....",
			"..XXXqLqXXXLp.....",
			".ffqpqLqLpffp.....",
			".fpLLxXXqLLfp.....",
			"..pLqXrXqLp.......",
			"...pLLXLp.........",
		]],
		[Vector2i(9, 23), [
			"vvvp....pPVv..........",
			"vVPpP..pPVVv..........",
			".vVPpPpPVVv...........",
			"..vVPpPVVv...v........",
			"...vVVVVv...vVv.......",
			"....vPVv...vVZVv......",
			"....vVVv..vVZrZVv.....",
			".....yYZZZZYrrYZy.....",
			".....vYyYYZYYZZy......",
			".....vYVZyZryZy.......",
			".....vYvPYZYZy........",
			"....vPV...yyy.........",
		]],
	],
	"brute": [
		[Vector2i(7, 0), [
			".....XGX........",
			"....XGgGX.......",
			"....XGgGBX......",
			"....XGggBX......",
			"....XGggBBX.....",
			".....XGGgBBX....",
			"......XGGgBBX...",
			".......XGGgBBX..",
			"........XGBBBB..",
			".........XXXX...",
		]],
		[Vector2i(17, 10), [
			".....RfRRfR..R........",
			"...RRfRRfRRRfRR.......",
			"..RRfRRfRRRRRRRR......",
			".RRfRrRRrrrrRfRRR.....",
			".RrrrRRRrRrRRRRRr.....",
			"..rXXRrrRXrrrRRr......",
			"..xqXqXfRXqXLXr.......",
			"..xqXXqfRXqXXLr.......",
			"...fRRffRfRrRR........",
			"...RrfHHfHRRR.........",
			"...XRRfRrRrXR.........",
			"...XqfXXXfLXR.........",
			"...XqXXXXXqX..........",
			"....yqXXXqYX..........",
			".....XrRrX............",
		]],
		[Vector2i(10, 29), [
			".....PVP...YyvV.........",
			"...PPVVVP..YyVPV........",
			"..PPVVVPV..YyPVVv.......",
			".PVVPVVPV..YyVPVv.......",
			"PVVPVVPVv..YyPVVVv......",
			".VVPVVPV...YyVPVv.......",
			"..VPVVPV..ZYyPVVv.......",
			"...PVVPV.yZYYyVVv.......",
			"....VVPyYZZZYYyV........",
			".....VyYZyYzZYYy........",
			"......YZYZYYyYy.........",
			".....yYYZRRyYYy.........",
			".......yRRRYyy..........",
			".......yRRRYy...........",
			"......yYrRRRy...........",
			"......yYRrRYy...........",
		]],
		[Vector2i(44, 27), [
			"....xfRRx....",
			"...xfRRRx....",
			"..xRfRxRrx...",
			".xRfRRxRrx...",
			"xRffRrxRrrx..",
			"xRRRRrxRrrx..",
			".RxRxrxfRRx..",
			"..yZyYyRRx...",
			"...YZYyyx....",
			"....yyy......",
		]],
	],
	"boatman": [
		[Vector2i(10, 3), [
			"...........yZzZy..............",
			".........yYYZYZYYy............",
			"........yZYzYzYYZZy...........",
			"......yZZYzYYzYYYZYy..........",
			".....yZZYzYYYzYYYZZYy.........",
			"....yZZYzYYYYzYYYYZZYy........",
			"...yZZYzYYYyYzYyYYZZZYy.......",
			"..yZZYzYYYYyYzYyYYYZZZYy......",
			".yZZYzYYYYYYyzYyYYYyZZZYy.....",
			"yZZYzYYYyYYYYYzYYYYyYZZZYy....",
			".YZZZZyZZZZZZyZZZZZZyZZZZYy...",
			"..yyYyYyYyYyYyYyYyYyYyYyyyy...",
		]],
		[Vector2i(12, 17), [
			"..dyyyyyyyyyyy...",
			"....XvxxxXvXX....",
			"....XxXXXvXXx....",
			"...xXXxXXqAXx....",
			"...XxXxXXAXx.....",
			"...vXxXXXXX......",
			"..VPVxXXXvx......",
			".PVPPVvVVvxx.....",
			"PVPPVvVPvXxVv....",
			".VPPVVPvXx.VVv...",
			"..PPVVPvXX..VVv..",
			"...VVVVvvv...VVv.",
		]],
		[Vector2i(15, 28), [
			"VPVPVPV.........",
			".PVPVPVv........",
			"..PVPVPVv.......",
			"...PVPVPVv......",
			"....PVPVPVv.....",
			".....PVPVPVv....",
			"......PVPVPVv...",
			".......PVPVPVv..",
			"......yYYZyYyy..",
			".......yZyZyYy..",
			"........yZy.....",
			".......yYZy.....",
			".......yyy......",
		]],
		[Vector2i(43, 14), [
			".......xyyyx",
			"......xyZYyx",
			".....xyZYyx.",
			"....xyZYyx..",
			"...xyZYyx...",
			"..xyZYyx....",
			".xyZYyx.....",
			"xyZYyx......",
			"xyYyx.......",
			"xyyx........",
		]],
	],
	"tiger": [
		[Vector2i(31, 6), [
			"......XQcM........",
			".....XQqCMx.......",
			"....XQqCLMX.......",
			"...XQqLCLMmx......",
			"..XQqLLCMmmX......",
			"..xCcMcCMkcM......",
			".xCcCcMXkkMM......",
			"xcCcccMXkMCM......",
			"xMcCcCMXkMCMm.....",
			"xCMCCCXkMCMmmm....",
			"xCCMXkMCMmmXkk....",
			".CCMXkMCMMXkMm...",
			".CMXkMCMmXkMCM...",
			"..XXkMcMMXkMcM...",
		]],
		[Vector2i(35, 19), [
			"....MMkkMcMmm......",
			"...McMXkMXkcmm.....",
			"..McMXLqXLqXcmm....",
			".cmcMXLXcLXXMMm....",
			".cmcMXLXXLXXMMm....",
			"cMcHLHLHcHCMMMm....",
			"mCHLqLLLLHcMMMm....",
			"mCLqLLLqLLccmMm....",
			"HLLLqLLqLLLLHhm....",
			"LqLLqLLqLLHLLLh....",
			"LLHLLqLhLLLXXLLh...",
			"LHLLqLLhHLLxXLLh...",
			"LLHLLqLhLLLLHLLh...",
			".LHqLLLhHLLLpXh....",
			"..HLLqLLhLHLLXh....",
			"...HLLqLLhLLXh.....",
			"....hHqLLhhXh......",
			".....hHLLhhh.......",
		]],
		[Vector2i(10, 16), [
			"......xkX..........",
			".....xkX...xkX.....",
			".....xkX....xkX....",
			"......xkX...xkX....",
			"......xkX....xkX...",
			".......xkX...xkX...",
			".......xkX....xkX..",
			".......xkX....xkX..",
			"........xkX...xkX..",
			"........xkX....xkX.",
			".......xkX.....xkX.",
			"......xkX......xkX.",
			".....xkX.......xkX.",
			"....xkX........xkX.",
			"...xkX........xkX..",
			"..xkX........xkX...",
			"..xkX.......xkX....",
			"...xkX.....xkX.....",
			"....xkX...xkX......",
			".....xkX..xkX......",
			".....xkX..xkX......",
			"....xkX...xkX......",
			"...xkX....xkX......",
			"...xkX...xkX.......",
		]],
		[Vector2i(38, 45), [
			".hmcmHh.......",
			".mcmHLLh......",
			".mcHLqLh......",
			".mHLqLLHh.....",
			".HLLqHLLh.....",
			"HLqHLLqLh.....",
			"HLLXLXLXh.....",
			".hhXhXhXh.....",
		]],
	],
}

const FOOT_SPLIT := {
	"guard": 9, "archer": 8, "monk": 9, "blade": 9, "mage": 9,
	"imp": 10, "brute": 10, "boatman": 8, "tiger": 12,
}

var _frames: Dictionary = {}


func get_frame(kind: String, pose: int) -> Texture2D:
	var rows: Array = SPRITES.get(kind, [])
	if rows.is_empty():
		return null
	var frame := clampi(pose, 0, 2)
	var key := "%s:%d" % [kind, frame]
	if not _frames.has(key):
		_frames[key] = _draw_frame(kind, rows, frame)
	return _frames[key]


func _draw_frame(kind: String, rows: Array, pose: int) -> ImageTexture:
	var width := 0
	var height := rows.size()
	for row: String in rows:
		width = maxi(width, row.length())

	var sprite := Image.create_empty(width * 2, height * 2, false, Image.FORMAT_RGBA8)
	for y in height:
		var row: String = rows[y]
		for x in row.length():
			var pixel: String = row[x]
			if pixel != ".":
				sprite.fill_rect(Rect2i(x * 2, y * 2, 2, 2), PALETTE[pixel])

	for ornament: Array in DETAILS[kind]:
		var origin: Vector2i = ornament[0]
		var grid: Array = ornament[1]
		for y in grid.size():
			var row: String = grid[y]
			for x in row.length():
				var pixel: String = row[x]
				var point := origin + Vector2i(x, y)
				if pixel != "." and point.x < sprite.get_width() and point.y < sprite.get_height():
					sprite.set_pixelv(point, PALETTE[pixel])

	if pose != 0:
		sprite = _animate(sprite, kind, pose)
	if pose == 2:
		_attack_pixels(sprite, kind)
	return ImageTexture.create_from_image(sprite)


func _animate(source: Image, kind: String, pose: int) -> Image:
	var size := source.get_size()
	var scene_bounds := Rect2i(Vector2i.ZERO, size)
	var result := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var foot_split: int = FOOT_SPLIT.get(kind, 0) * 2
	for y in size.y:
		for x in size.x:
			var paint := source.get_pixel(x, y)
			if paint.a == 0.0:
				continue
			var point := Vector2i(x, y)
			if pose == 1:
				if kind == "ghost":
					point.y = maxi(y - 2, 0)
				elif y >= size.y - 6 and (x < 36 or kind == "tiger"):
					var forward_foot := x >= foot_split
					point.x += 2 if forward_foot else -2
					if forward_foot:
						point.y -= 2
			elif pose == 2 and y < size.y - 8:
				point.x = mini(x + 2, size.x - 1)
			if scene_bounds.has_point(point):
				result.set_pixelv(point, paint)
	return result


func _attack_pixels(sprite: Image, kind: String) -> void:
	var points: Array
	var shade: String
	match kind:
		"guard":
			points = [Vector2i(23, 14), Vector2i(23, 15)]
			shade = "Q"
		"archer":
			points = [Vector2i(22, 13), Vector2i(23, 13)]
			shade = "Z"
		"monk":
			points = [Vector2i(21, 3), Vector2i(21, 4)]
			shade = "L"
		"blade":
			points = [Vector2i(21, 7), Vector2i(20, 8)]
			shade = "L"
		"mage":
			points = [Vector2i(23, 13), Vector2i(23, 14)]
			shade = "L"
		"imp":
			points = [Vector2i(24, 13), Vector2i(23, 14)]
			shade = "L"
		"ghost":
			points = [Vector2i(16, 8), Vector2i(17, 8)]
			shade = "Z"
		"brute":
			points = [Vector2i(26, 14), Vector2i(27, 14)]
			shade = "f"
		"boatman":
			points = [Vector2i(25, 9), Vector2i(24, 10)]
			shade = "Z"
		_:
			points = [Vector2i(22, 11), Vector2i(23, 11)]
			shade = "L"
	for point: Vector2i in points:
		var detail_position := point * 2
		if detail_position.x < sprite.get_width() and sprite.get_pixelv(detail_position).a > 0.0:
			sprite.set_pixelv(detail_position, PALETTE[shade])
