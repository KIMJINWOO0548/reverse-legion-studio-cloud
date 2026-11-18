"""Render the original phase-seven pixel assets with Python 3 and Pillow."""

import random
from pathlib import Path

from PIL import Image, ImageDraw

OUTPUT = Path(__file__).resolve().parent
INK = "#172027"


def arena():
    width, height = 432, 108
    image = Image.new("RGB", (width, height))
    draw = ImageDraw.Draw(image)
    dice = random.Random(68107)
    for y in range(height):
        t = min(y // 3 * 3 / 79, 1)
        draw.line((0, y, width, y), tuple(int(a + (b - a) * t) for a, b in zip((44, 58, 76), (218, 163, 127))))
    draw.ellipse((329, 13, 364, 48), "#f5cf93")
    for x, y, length in [(15, 17, 71), (93, 32, 66), (244, 25, 39), (318, 43, 80), (358, 51, 68), (182, 51, 47)]:
        for dy in [0, 2, 4]:
            start = x + dice.randint(-9, 4)
            draw.line((start, y + dy, x + length - dice.randint(0, 28), y + dy), ["#bb8c84", "#cc9c8b", "#cf9d87"][dy // 2])

    ridges = [
        ([(0, 51), (26, 46), (54, 28), (72, 26), (94, 44), (119, 52), (158, 45), (186, 31), (209, 39), (242, 55), (277, 59), (311, 47), (339, 33), (362, 39), (396, 54), (431, 48)], "#a07e83", "#aa8786"),
        ([(0, 64), (28, 58), (49, 64), (83, 48), (107, 52), (130, 70), (159, 74), (197, 62), (223, 67), (248, 52), (266, 43), (293, 51), (319, 62), (367, 72), (398, 62), (431, 60)], "#747181", "#827687"),
        ([(0, 76), (26, 70), (56, 80), (82, 77), (116, 61), (138, 57), (165, 67), (185, 81), (219, 88), (260, 74), (293, 80), (326, 72), (357, 63), (390, 74), (431, 67)], "#526474", "#62717d"),
        ([(0, 83), (25, 86), (53, 87), (75, 94), (109, 88), (139, 83), (184, 94), (214, 98), (250, 93), (273, 87), (293, 89), (335, 91), (359, 85), (396, 80), (431, 87)], "#42555b", "#4f6265"),
    ]
    for points, shadow, light in ridges:
        ridge = []
        for (x, y), (ex, ey) in zip(points, points[1:]):
            ridge.extend([(x, y), ((2*x+ex)//3, (2*y+ey)//3+dice.randint(-2, 2)), ((x+2*ex)//3, (y+2*ey)//3+dice.randint(-2, 2))])
        ridge.append(points[-1])
        draw.polygon(ridge + [(431, 112), (0, 112)], shadow)
        for i in range(0, len(ridge)-6, 6):
            x, y = ridge[i]
            ex, ey = ridge[i+4]
            draw.polygon(ridge[i:i+5] + [(ex-7, ey+8), (x+9, y+10)], light)
    for x in range(432):
        if dice.random() < .4:
            draw.line((x, 94-dice.randint(0, 7), x, 101), dice.choice(["#344b50", "#3f5558", "#536060"]))

    def masonry(left, top, right, bottom):
        draw.rectangle((left, top, right, bottom), "#41454a")
        for row, y in enumerate(range(top+2, bottom, 5)):
            x = left - (row % 2)*7
            while x < right:
                step = dice.randint(9, 18)
                a, b = max(left, x), min(right, x + step - 2)
                if a < b:
                    stone = dice.choice(["#777872", "#82817a", "#706f6a", "#77736a", "#686d69"])
                    draw.polygon([(a, y+1), (a+1, y), (b-1, y), (b, y+1), (b, min(bottom, y+3)), (a, min(bottom, y+3))], stone)
                    draw.line((a+1, y, b-1, y), "#9a9385")
                    if b-a > 7:
                        draw.point((a+3, y+2), "#aba18d")
                x += step
        draw.line((left, top, right, top), "#ad9e84")
        draw.line((left, bottom, right, bottom), "#343e44")

    def hall(left, top, width, height):
        right, bottom = left+width, top+height
        draw.rectangle((left, top, right, bottom), "#4e3837")
        draw.rectangle((left+3, top+2, right-3, top+6), "#4e786b")
        draw.line((left+3, top+3, right-3, top+3), "#bd9b68")
        for x in range(left+5, right-4, 8):
            draw.rectangle((x, top+8, x+4, bottom-3), "#2c3438")
            draw.line((x+1, top+8, x+1, bottom-3), "#986b53")
            draw.line((x, bottom-5, x+4, bottom-5), "#c18d61")
        for x in (left, left+width//3, left+2*width//3, right-1):
            draw.rectangle((x, top+4, x+2, bottom), "#a45944")
            draw.line((x, top+4, x, bottom), "#d08b62")
        draw.line((left, bottom, right, bottom), "#be996b")

    def roof(left, top, span, rise):
        right = left + span
        profile = [(left, top+rise-6), (left+8, top+rise-5), (left+22, top+rise-9), (left+35, top+2), (left+40, top-1), (right-40,top-1), (right-35,top+2), (right-22,top+rise-9), (right-8,top+rise-5), (right,top+rise-6), (right-5,top+rise), (right-13,top+rise+2), (left+13,top+rise+2), (left+5,top+rise)]
        draw.polygon(profile, "#283a46")
        draw.polygon([(left+16,top+rise-3),(left+39,top+2),(right-39,top+2),(right-16,top+rise-3)], "#465c6b")
        for i in range(16):
            x = left+16+i*(span-32)//15
            ridge = left+40+i*(span-80)//15
            draw.line([(ridge,top+3),((x+ridge)//2,top+rise-7),(x,top+rise-3)], "#718086" if i%3==0 else "#546b77")
            draw.point((x,top+rise-2),"#9d9782")
        draw.line((left+40, top, right-40, top), "#aa9b86")
        draw.line((left+13, top+rise+1, right-13, top+rise+1), "#947960")
        draw.line([(left+2,top+rise-6),(left+9,top+rise-5),(left+17,top+rise-7)], "#ac926e")
        draw.line([(right-2,top+rise-6),(right-9,top+rise-5),(right-17,top+rise-7)], "#ac926e")

    masonry(0, 90, 431, 108)
    hall(154, 69, 126, 25)
    roof(132, 52, 170, 18)
    masonry(150, 91, 285, 108)
    draw.rounded_rectangle((198, 89, 237, 109), 10, "#9e927d")
    draw.rounded_rectangle((201, 91, 234, 110), 8, "#30363b")
    draw.rounded_rectangle((204, 94, 231, 110), 7, "#6c5546")
    for x in range(206, 231, 4):
        draw.line((x, 97, x, 109), "#8f6b50")
    draw.line((217, 96, 217, 110), "#292e34")
    draw.rectangle((211, 78, 223, 84), "#a29a73")
    draw.rectangle((212, 79, 222, 83), "#3c5753")
    for x in (214, 218, 220):
        draw.point((x, 81), "#ccb986")

    for left in (-19, 365):
        hall(left+17, 86, 63, 15)
        roof(left, 72, 98, 15)
        masonry(max(0,left), 101, min(431,left+93), 110)
    # Keep the distant skyline crisp and extend the courtyard to four lanes.
    battlefield = Image.new("RGB", (432, 216))
    battlefield.paste(image.crop((0, 0, 432, 108)), (0, 30))
    ground = ImageDraw.Draw(battlefield)
    for y in range(30):
        t = (y // 3 * 3) / 30
        ground.line((0, y, 431, y), tuple(int(a+(b-a)*t) for a,b in zip((26, 41, 57), (44, 58, 76))))
    for y in range(138,216):
        t = (y-138)/78
        ground.line((0,y,431,y),tuple(int(a+(b-a)*t) for a,b in zip((127,116,99),(69,77,75))))
    for y in (141,150,162,177,196,211):
        ground.line((0,y,431,y),"#545952")
        for x in range(-27+dice.randrange(40),432,27+(y-141)//3):
            ground.line((x,y,x+(x-216)//24,y+8),"#525955")
            ground.line((x+5,y+1,x+23,y+1),"#8a806f")
    for _ in range(1150):
        x,y=dice.randrange(432),dice.randrange(139,216)
        ground.line((x,y,x+dice.randint(0,3),y),dice.choice(["#777061","#827461","#64665d","#96846b"]))
    for x in (23,409):
        ground.rectangle((x-8,150,x+8,154),"#424d4a")
        ground.rectangle((x-5,135,x+5,149),"#56594e")
        ground.rectangle((x-7,127,x+7,135),"#393e40")
        ground.polygon([(x-10,127),(x,120),(x+10,127)],"#454949")
        ground.rectangle((x-4,129,x+4,133),"#dfa464")
        ground.point((x,130),"#ffdfa0")
    for edge,sign in ((0,1),(431,-1)):
        for _ in range(70):
            x=edge+sign*dice.randrange(36)
            y=dice.randrange(182,216)
            if abs(edge-x) < (y-181)*1.2:
                ground.line((x,y,x+sign*dice.randint(-3,4),y-dice.randint(1,6)),dice.choice(["#384b44","#536052","#6e7056"]))
    return battlefield


# Palettes are ordered dark, mid, light, and highlight. Primary role recognition
# comes from the shield, bow, extended blade, and stone hammer outlines.
PALETTES = {
    "shield": ("#173e54", "#257d90", "#53c2bd", "#c1ecd5"),
    "archer": ("#204633", "#438349", "#8cc657", "#f3dfa1"),
    "sword": ("#662b43", "#b64049", "#e37054", "#ffe29d"),
    "dokkaebi": ("#453252", "#844676", "#c26d97", "#ffc78d"),
}
OUTLINE = "#1a222c"
SKIN = "#d49669"
SKIN_LIGHT = "#fac38d"
SKIN_DARK = "#9c594f"


def sprite(role, frame):
    image = Image.new("RGBA", (64,64))
    draw = ImageDraw.Draw(image)
    deep,mid,light,shine = PALETTES[role]
    monster = role == "dokkaebi"
    x = 30 + (3 if frame == 2 else 0)
    y = 3 + (1 if frame == 1 else 0) + (3 if frame == 3 and role == "shield" else 0)

    def shape(points, color, width=2):
        draw.polygon(points, fill=color, outline=OUTLINE, width=width)

    def line(points, color, width=1):
        draw.line(points, color, width)

    def head(points, color, width=2):
        shape([(x+a,y+b) for a,b in points],color,width)

    if role == "archer":
        shape([(14,37),(22,36),(24,48),(20,59),(14,54),(10,54)],deep)
        line([(16,47),(12,54)],light)
        shape([(15,22),(17,18),(20,21),(24,43),(20,45)],"#96604c")
        line([(16,24),(19,42)],shine)
    if role == "sword":
        shape([(15,26),(21,22),(28,24),(25,29),(15,30),(8,27),(11,25)],mid)
        line([(11,26),(18,26),(23,24)],light)
    rear, front = (20, 35) if frame != 2 else (17, 41)
    for foot, hip, trim in ((rear,26,deep),(front,34,mid)):
        shape([(hip-4,47),(hip+4,49),(foot+3,55),(foot+7,56),(foot+7,61),(foot-6,61),(foot-7,57)],trim)
        line([(foot-3,58),(foot+4,58)],light)
    shape([(19,37),(27,33),(37,34),(44,39),(41,51),(36,54),(22,53),(17,48)],mid)
    draw.polygon([(21,40),(30,37),(39,39),(36,44),(22,45)],light)
    line([(21,48),(37,47)],OUTLINE,3)
    line([(22,47),(36,46)],"#be8d60")
    if monster:
        shape([(19,34),(23,30),(28,35),(26,43),(21,44),(16,40)],SKIN)
        shape([(37,33),(43,34),(47,38),(44,45),(38,44),(35,40)],SKIN)
        line([(20,36),(23,34),(25,37)],SKIN_LIGHT)
        line([(39,37),(43,37),(44,40)],SKIN_LIGHT)
    elif role == "shield":
        for row in (41,45,49):
            line([(19,row),(27,row-1),(37,row-1)],deep)
            line([(23,row-1),(33,row-2)],shine)
    elif role == "archer":
        line([(22,39),(37,50)],"#8c5944",4)
        line([(22,39),(37,50)],"#c98b54",1)
    else:
        line([(22,38),(26,41),(37,39)],shine,2)
        line([(22,49),(25,53),(31,54)],light)
    draw.rectangle((29,46,32,49), "#dbb674")

    # The large head accounts for about half the standing silhouette.
    if monster:
        head([(-15,11),(-18,4),(-22,0),(-14,1),(-8,6),(5,5),(12,2),(19,0),(17,8),(14,13),(18,18),(17,25),(12,31),(4,34),(-8,33),(-17,28),(-20,21)],SKIN)
        head([(-15,10),(-17,5),(-20,2),(-15,3),(-10,7)],shine,1)
        head([(11,8),(17,2),(16,7),(13,11)],shine,1)
        draw.polygon([(x-17,y+15),(x-12,y+9),(x+4,y+7),(x+11,y+10),(x+15,y+16),(x+8,y+15),(x+1,y+12),(x-9,y+16)], SKIN_LIGHT)
        draw.polygon([(x-18,y+20),(x-10,y+17),(x-3,y+20),(x+3,y+17),(x+13,y+15),(x+16,y+20),(x+12,y+27),(x-2,y+30),(x-12,y+28)],mid)
        line([(x-13,y+18),(x-8,y+17),(x-4,y+20)],OUTLINE,2)
        line([(x+2,y+19),(x+8,y+16),(x+12,y+16)],OUTLINE,2)
        line([(x-11,y+20),(x-6,y+20)],shine,2)
        line([(x+5,y+19),(x+10,y+18)],shine,2)
        draw.rectangle((x-1,y+20,x+3,y+22),SKIN_LIGHT)
        draw.polygon([(x-10,y+23),(x-4,y+25),(x+10,y+22),(x+11,y+26),(x+7,y+30),(x-5,y+30)],OUTLINE)
        draw.polygon([(x-10,y+23),(x-7,y+23),(x-5,y+27),(x-8,y+28)],shine)
        draw.polygon([(x+10,y+22),(x+12,y+21),(x+9,y+27),(x+7,y+27)],shine)
        line([(x-11,y+15),(x-7,y+13)],SKIN_DARK)
    else:
        head([(-16,14),(-11,8),(5,8),(13,13),(15,21),(17,25),(14,30),(9,35),(-4,36),(-13,31),(-15,26),(-18,23)],SKIN)
        draw.polygon([(x-8,y+16),(x+5,y+13),(x+12,y+17),(x+13,y+23),(x+15,y+25),(x+10,y+27),(x+9,y+32),(x-4,y+33),(x-10,y+27)],SKIN_LIGHT)
        line([(x+5,y+21),(x+10,y+20)],SKIN_DARK,2)
        draw.rectangle((x+7,y+22,x+9,y+24),OUTLINE)
        draw.point((x+8,y+22),"#fff0bf")
        line([(x+9,y+29),(x+12,y+28)],SKIN_DARK)
        draw.rectangle((x+1,y+27,x+4,y+28),"#df8970")
        if role == "shield":
            head([(-16,18),(-16,13),(-13,7),(-8,3),(-2,1),(7,3),(13,8),(16,14),(17,17),(5,18),(-6,20),(-12,25),(-16,23)],mid)
            head([(-6,5),(0,3),(8,5),(13,10),(11,12),(-2,12),(-10,15),(-12,12)],light,1)
            line([(x-13,y+18),(x-3,y+16),(x+13,y+15)],shine,2)
            line([(x-8,y+8),(x-5,y+6),(x+1,y+6)],shine,2)
        elif role == "archer":
            head([(-17,24),(-19,17),(-16,11),(-13,7),(-9,3),(-2,2),(6,4),(12,8),(16,14),(14,18),(7,16),(-7,20),(-8,29),(-12,31)],mid)
            draw.polygon([(x-16,y+14),(x-11,y+8),(x-7,y+5),(x-2,y+4),(x+7,y+7),(x+9,y+11),(x-1,y+10),(x-9,y+15)],light)
            draw.polygon([(x+5,y+13),(x+12,y+9),(x+16,y+7),(x+14,y+13),(x+10,y+17)],shine)
            line([(x-14,y+21),(x-12,y+26),(x-10,y+27)],deep,2)
        else:
            head([(-16,21),(-17,13),(-13,7),(-7,5),(-7,1),(-2,0),(4,0),(7,4),(12,5),(16,11),(16,16),(8,15),(1,16),(-8,17),(-10,25),(-14,25)],deep)
            line([(x-7,y+7),(x-2,y+5),(x+6,y+6),(x+11,y+9)],"#936773",2)
            line([(x-14,y+15),(x-3,y+13),(x+14,y+12)],mid,4)
            line([(x-13,y+14),(x-2,y+12),(x+13,y+11)],light)
            draw.rectangle((x+3,y+11,x+6,y+14),shine)

    if role == "shield":
        sx = (46,46,49,46)[frame]
        sy = (42,43,41,34)[frame]
        shape([(sx-10,sy-8),(sx+5,sy-11),(sx+13,sy-6),(sx+13,sy+6),(sx+7,sy+14),(sx,sy+18),(sx-8,sy+12),(sx-12,sy+4)],"#dba967")
        shape([(sx-6,sy-5),(sx+5,sy-8),(sx+9,sy-4),(sx+9,sy+5),(sx+1,sy+14),(sx-5,sy+9),(sx-8,sy+3)],mid,1)
        line([(sx-6,sy-4),(sx+4,sy-7),(sx+8,sy-4)],light)
        draw.polygon([(sx+1,sy-2),(sx+4,sy+2),(sx+1,sy+8),(sx-3,sy+3)],shine)
    elif role == "archer":
        bx,by = (47,40) if frame < 2 else ((50,35) if frame == 2 else (47,33))
        path=[(bx-8,by-13),(bx-2,by-16),(bx+3,by-12),(bx+6,by-5),(bx+6,by+5),(bx+3,by+12),(bx-2,by+16),(bx-8,by+13)]
        line(path,OUTLINE,5)
        line(path,"#d0a166",2)
        line([path[0],(bx-9-(5 if frame==3 else 0),by),path[-1]],"#efdaaa")
        if frame >= 2:
            line([(bx-13,by),(61,by-1)],OUTLINE,3)
            line([(bx-13,by),(61,by-1)],shine)
            draw.polygon([(62,by-1),(58,by-4),(58,by+2)],shine)
        draw.ellipse((bx+1,by-2,bx+5,by+3),fill=SKIN,outline=OUTLINE)
    elif role == "sword":
        grip=(44,44) if frame != 2 else (46,39)
        tip = [(53,20),(53,20),(60,36),(57,39)][frame]
        line([grip,tip],OUTLINE,7)
        line([grip,tip],"#bdcad0",3)
        line([(grip[0]+1,grip[1]-2),tip],"#edf3d8")
        line([(grip[0]-3,grip[1]-2),(grip[0]+4,grip[1]+3)],OUTLINE,5)
        line([(grip[0]-2,grip[1]-2),(grip[0]+3,grip[1]+2)],shine,2)
    else:
        gx,gy=(45,47) if frame!=2 else (47,39)
        mx,my=[(51,36),(51,37),(51,29),(49,15)][frame]
        line([(gx,gy),(mx,my)],OUTLINE,7)
        line([(gx,gy),(mx,my)],"#b57c50",3)
        shape([(mx-9,my-5),(mx-6,my-9),(mx+4,my-10),(mx+8,my-6),(mx+10,my+1),(mx+5,my+7),(mx-5,my+7),(mx-9,my+4)],"#707d80")
        draw.polygon([(mx-6,my-4),(mx-4,my-7),(mx+4,my-8),(mx+7,my-5),(mx+4,my-2),(mx-5,my-1)],"#b5b39a")
        line([(mx+1,my-7),(mx,my-2),(mx+3,my),(mx+2,my+3),(mx+4,my+5)],"#414b55")
        image=image.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    return image


def main():
    arena().save(OUTPUT / "arena.png", optimize=True)
    for name in PALETTES:
        strip = Image.new("RGBA", (256,64))
        for frame in range(4):
            strip.paste(sprite(name,frame),(64*frame,0))
        strip.save(OUTPUT / f"{name}.png", optimize=True)


if __name__ == "__main__":
    main()
