"""Render the original phase-six pixel assets with Python 3 and Pillow."""

import random
from pathlib import Path

from PIL import Image, ImageDraw

OUTPUT = Path(__file__).resolve().parent
INK = "#172027"


def arena():
    width, height = 432, 142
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

    for y in range(102, 142):
        t = (y-102)/40
        draw.line((0, y, 431, y), tuple(int(a+(b-a)*t) for a, b in zip((143, 130, 113), (83, 83, 77))))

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
    for y in (114, 122, 132, 140):
        draw.line((0, y, 431, y), "#66675e")
        for x in range(-15+dice.randrange(30),433,29+(y-114)*2):
            draw.line((x, y, x+(x-215)//31, y+5), "#5d615a")
            draw.line((x+6, y+1, x+21, y+1), "#a18c77")
    for _ in range(860):
        x, y = dice.randrange(432), dice.randrange(111, 142)
        draw.line((x, y, x+dice.randint(0,3), y), dice.choice(["#777365","#8b7a65","#a08e76","#6a6a60","#8a8373"]))
    for x in (25, 406):
        draw.rectangle((x-4, 108, x+4, 124), "#344042")
        draw.rectangle((x-3,109,x+2,121),"#756852")
        draw.rectangle((x-3,102,x+2,109),"#4c4141")
        draw.rectangle((x-2,103,x+1,107),"#e5a063")
        draw.point((x,104),"#ffe1a8")
        draw.polygon([(x-6,102),(x,98),(x+6,102)], "#3a4347")
    return image


class Sprite:
    def __init__(self, flip=False):
        self.image = Image.new("RGBA", (96, 96))
        self.draw = ImageDraw.Draw(self.image)
        self.flip = flip

    def polygon(self, x, y, points, color):
        self.draw.polygon([(x+a,y+b) for a,b in points], color)

    def line(self, x, y, points, color, width=1):
        self.draw.line([(x+a,y+b) for a,b in points], color, width)

    def ellipse(self, x, y, dimensions, color):
        a,b,c,d = dimensions
        self.draw.ellipse((x+a,y+b,x+c,y+d), color)

    def finish(self):
        return self.image.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if self.flip else self.image


def boot(s, x, y, leg_x, leg_y, forward, metal):
    s.line(0,0,[(leg_x,leg_y),(x,y-6)],INK,11)
    s.line(0,0,[(leg_x,leg_y+2),(x,y-7)],metal,6)
    s.polygon(x,y,[( -5,-8),(4,-8),(4,-6),(forward,-4),(forward+1,-1),(-5,-1)],INK)
    s.line(x,y,[(-3,-3),(forward-1,-3)],metal,2)


def human(frame):
    s = Sprite()
    # hips, head, back foot, lead foot, shield centre, sword tip
    poses = [
        ((43,62),(43,31),30,55,(56,58),(23,36)),
        ((43,63),(43,32),30,55,(56,59),(23,37)),
        ((40,62),(37,30),26,56,(51,56),(8,35)),
        ((51,64),(56,35),24,68,(28,63),(92,48)),
        ((50,67),(51,38),29,63,(55,69),(71,71)),
        ((42,67),(40,39),27,57,(56,54),(24,49)),
        ((36,65),(31,36),25,54,(51,66),(12,52)),
    ]
    if frame == 7:
        return fallen(False)
    (hx,hy),(fx,fy),rear,lead,(sx,sy),(tx,ty) = poses[frame]
    iron, steel, pale = "#455865", "#789199", "#b8c6bd"
    gold, bronze, silk = "#d4b078", "#947358", "#4e817b"
    s.polygon(hx,hy,[(-14,-26),(-4,-30),(0,-3),(-10,22),(-22,23),(-18,5)],INK)
    s.polygon(hx,hy,[(-12,-24),(-6,-23),(-5,-4),(-12,18),(-20,20),(-16,5)],"#315a5b")
    s.line(hx,hy,[(-11,-18),(-12,-2),(-17,15)],silk,2)
    boot(s,rear,94,hx-7,hy+4,8,iron)
    boot(s,lead,94,hx+5,hy+4,8,steel)
    s.line(rear,92,[(-1,-3),(1,-3)],pale)
    s.line(lead,92,[(-1,-3),(4,-3)],pale)

    grip = (hx-7,hy-15) if frame in (0,1,2,5,6) else (hx+16,hy-11)
    s.line(0,0,[(hx-6,hy-22),grip],INK,9)
    s.line(0,0,[(hx-6,hy-21),grip],steel,5)
    s.line(0,0,[grip,(tx,ty)],INK,5)
    s.line(0,0,[grip,(tx,ty)],pale,2)
    s.line(0,0,[(grip[0]-2,grip[1]-3),(grip[0]+3,grip[1]+3)],bronze,3)

    s.polygon(hx,hy,[(-12,-28),(4,-30),(14,-24),(13,-10),(10,4),(7,10),(-11,9),(-15,2),(-14,-20)],INK)
    s.polygon(hx,hy,[(-10,-26),(4,-28),(12,-23),(10,-12),(8,3),(-11,5),(-12,-15)],iron)
    s.polygon(hx,hy,[(-10,-24),(-4,-27),(5,-27),(10,-23),(7,-19),(-10,-17)],steel)
    for row,y in enumerate((-17,-12,-7,-2,3)):
        s.line(hx,hy,[(-10,y+1),(8,y)],INK)
        s.line(hx,hy,[(-8,y),(5,y-1)],steel)
        for x in range(-7+row%2,8,4):
            s.line(hx,hy,[(x,y-2),(x,y-1)],pale)
    s.line(hx,hy,[(-12,3),(9,2)],bronze,2)
    s.polygon(hx,hy,[(-3,1),(2,1),(3,4),(-2,5)],gold)
    s.polygon(hx,hy,[(3,5),(8,4),(9,16),(5,20),(2,12)],silk)

    s.polygon(fx,fy,[(-13,1),(-13,-8),(-10,-14),(-4,-18),(4,-18),(10,-13),(13,-6),(13,1),(8,9),(2,14),(-8,12),(-12,7)],INK)
    s.polygon(fx,fy,[(-11,-8),(-8,-13),(-3,-16),(4,-16),(10,-11),(11,-5),(6,-3),(-10,-2)],steel)
    s.polygon(fx,fy,[(-8,-11),(-3,-15),(3,-14),(5,-12),(-5,-10)],pale)
    s.line(fx,fy,[(-2,-17),(-1,-19),(1,-19),(2,-17)],bronze)
    s.line(fx,fy,[(-11,-2),(-5,-3),(6,-4),(11,-5)],gold,2)
    s.polygon(fx,fy,[(-1,0),(10,-2),(12,1),(9,3),(10,5),(7,9),(2,9),(-2,5)],"#bd8b69")
    s.line(fx,fy,[(5,1),(9,0)],INK)
    s.line(fx,fy,[(7,2),(8,3),(10,3)],"#e4af7d")
    s.line(fx,fy,[(6,6),(8,6)],"#734843")
    s.polygon(fx,fy,[(-11,0),(-4,0),(-3,6),(2,11),(-7,10),(-11,7)],iron)
    s.line(fx,fy,[(-9,2),(-8,6),(-6,8)],steel)

    # Distinct pentagonal shield; its raised position reads during brace.
    s.polygon(sx,sy,[(-9,-12),(7,-15),(15,-8),(15,8),(6,20),(-6,15),(-11,6)],INK)
    s.polygon(sx,sy,[(-7,-10),(7,-13),(13,-7),(13,7),(6,17),(-4,13),(-9,5)],gold)
    s.polygon(sx,sy,[(-5,-8),(6,-10),(10,-6),(10,6),(5,14),(-3,10),(-7,5)],silk)
    s.polygon(sx,sy,[(-5,-7),(5,-9),(9,-6),(7,-4),(3,-6),(-4,-4)],"#91a995")
    s.polygon(sx,sy,[(0,-4),(4,-6),(8,-3),(8,2),(3,7),(-1,4),(-2,0)],iron)
    s.polygon(sx,sy,[(0,-2),(4,-4),(6,-2),(6,2),(3,5),(0,3)],pale)
    for x,y in [(-6,-8),(9,-9),(-7,8),(7,12)]:
        s.line(sx,sy,[(x,y),(x+1,y)],pale)
    return s.finish()


def dokkaebi(frame):
    s = Sprite(flip=True)
    # Width, horn placement and hammer give the opponent a distinct outline.
    poses = [
        ((44,65),(44,34),28,60,(18,27),(30,54)),
        ((44,66),(44,35),28,60,(18,28),(30,55)),
        ((38,60),(40,30),24,57,(14,16),(22,42)),
        ((55,67),(55,40),28,68,(81,60),(61,55)),
        ((52,67),(51,43),29,66,(76,75),(58,61)),
        ((40,66),(38,38),23,62,(20,14),(31,52)),
        ((36,67),(31,38),21,54,(16,55),(23,58)),
    ]
    if frame == 7:
        return fallen(True)
    (hx,hy),(fx,fy),rear,lead,(mx,my),grip = poses[frame]
    stone, light, deep = "#777b79", "#b2aa90", "#49565c"
    red, shadow, flesh, bright = "#82453e", "#573a42", "#b37a59", "#dc9f69"
    boot(s,rear,94,hx-12,hy+3,10,deep)
    boot(s,lead,94,hx+10,hy+3,10,deep)
    s.line(rear,91,[(-3,0),(7,0)],light)
    s.line(lead,91,[(-3,0),(7,0)],light)

    s.polygon(hx,hy,[(-23,-28),(-9,-35),(10,-36),(24,-30),(30,-18),(25,-7),(16,-3),(15,8),(-15,10),(-20,2),(-25,-12),(-27,-19)],INK)
    s.polygon(hx,hy,[(-22,-27),(-9,-32),(9,-33),(22,-27),(27,-18),(22,-9),(14,-6),(12,6),(-14,7),(-18,1),(-23,-14)],flesh)
    s.polygon(hx,hy,[(-22,-25),(-13,-29),(-8,-26),(-11,-20),(-14,-14),(-21,-16)],bright)
    s.polygon(hx,hy,[(11,-30),(22,-26),(25,-20),(23,-13),(16,-9),(12,-15),(14,-22)],red)
    s.line(hx,hy,[(-21,-19),(-17,-21),(-13,-19)],shadow,2)
    s.line(hx,hy,[(17,-24),(23,-20),(21,-17)],shadow,2)
    s.polygon(hx,hy,[(-13,-11),(-1,-18),(13,-15),(17,-10),(16,4),(-4,11),(-18,5),(-18,-4)],shadow)
    s.polygon(hx,hy,[(-16,-4),(-5,-8),(13,-13),(15,-7),(15,-2),(1,7),(-13,8)],red)
    s.line(hx,hy,[(-13,-3),(-4,-5),(11,-11)],bright,2)
    s.polygon(hx,hy,[(0,-4),(6,-7),(9,-5),(7,-1),(2,0)],light)
    s.line(hx,hy,[(-14,4),(-7,5),(-3,4)],"#bf694d")
    s.line(hx,hy,[(-10,-15),(-7,-11),(0,-13),(6,-12)],"#815348")

    s.polygon(fx,fy,[(-18,-12),(-22,-21),(-26,-25),(-18,-24),(-10,-18),(2,-19),(11,-21),(19,-25),(24,-26),(21,-18),(17,-10),(18,-3),(15,3),(10,11),(-5,13),(-14,8),(-19,4),(-24,-1),(-21,-8)],INK)
    s.polygon(fx,fy,[(-18,-13),(-20,-20),(-23,-23),(-17,-22),(-11,-17),(-12,-13)],light)
    s.polygon(fx,fy,[(10,-15),(15,-21),(22,-24),(19,-18),(15,-11)],light)
    s.line(fx,fy,[(-20,-20),(-16,-18),(-13,-15)],"#e0c79a")
    s.line(fx,fy,[(19,-21),(16,-17)],"#e0c79a")
    s.polygon(fx,fy,[(-16,-11),(-9,-15),(4,-17),(12,-14),(16,-8),(15,0),(11,6),(7,10),(-5,11),(-13,6),(-17,1),(-21,-2),(-18,-6)],flesh)
    s.polygon(fx,fy,[(-14,-10),(-7,-14),(5,-15),(10,-13),(5,-10),(-5,-9),(-10,-6)],bright)
    s.polygon(fx,fy,[(-16,-7),(-7,-9),(-2,-6),(2,-8),(10,-10),(14,-8),(14,-4),(8,-2),(3,-3),(-2,-1),(-12,-2),(-16,-3)],shadow)
    for x in (-12,6):
        s.line(fx,fy,[(x,-4),(x+4,-5)],"#f4cd83",2)
    s.polygon(fx,fy,[(-3,-5),(1,-4),(5,0),(2,2),(-2,1)],bright)
    s.polygon(fx,fy,[(-10,2),(-4,4),(2,3),(10,1),(10,5),(7,8),(-3,9),(-9,6)],INK)
    s.polygon(fx,fy,[(-11,2),(-8,2),(-6,7),(-9,7)],"#d7bc92")
    s.polygon(fx,fy,[(9,2),(12,0),(10,7),(7,7)],"#d7bc92")
    s.line(fx,fy,[(-3,7),(1,8),(6,6)],"#a65747")

    s.line(0,0,[(hx+4,hy-16),grip],INK,12)
    s.line(0,0,[(hx+4,hy-16),grip],flesh,7)
    s.line(0,0,[grip,(mx,my)],INK,7)
    s.line(0,0,[grip,(mx,my)],"#947054",4)
    s.line(0,0,[(grip[0]-2,grip[1]-2),(grip[0]+2,grip[1]+1)],bright,4)
    s.polygon(mx,my,[(-13,-5),(-8,-12),(6,-12),(12,-8),(13,2),(8,10),(-6,11),(-12,6)],INK)
    s.polygon(mx,my,[(-11,-4),(-7,-10),(6,-10),(10,-7),(11,1),(7,8),(-5,9),(-10,5)],deep)
    s.polygon(mx,my,[(-10,-4),(-6,-9),(6,-9),(10,-5),(5,2),(-6,4)],stone)
    s.polygon(mx,my,[(-10,-5),(-5,-9),(4,-9),(1,-6),(-5,-5),(-8,0)],light)
    s.line(mx,my,[(1,-9),(0,-3),(3,-1),(2,3),(5,5),(3,8)],"#343f48")
    s.line(mx,my,[(-8,5),(-5,8),(-1,7)],"#85887e")
    return s.finish()


def fallen(is_enemy):
    s = Sprite(flip=is_enemy)
    s.polygon(49,88,[(-39,0),(-31,-5),(-18,-7),(-7,-11),(9,-11),(19,-12),(28,-8),(36,-5),(37,4),(-29,5)],INK)
    s.polygon(49,87,[(-35,0),(-25,-5),(-15,-6),(-5,-9),(9,-8),(17,-4),(12,2),(-10,4),(-28,4)],"#854f46" if is_enemy else "#4f696f")
    s.line(49,87,[(-17,-5),(-8,-7),(5,-6)],"#b98162" if is_enemy else "#8a9d9e",2)
    s.ellipse(71,84,(-9,-9,11,7),"#bb855e" if is_enemy else "#859a9c")
    s.line(71,84,[(-4,0),(0,-1),(4,0)],INK,2)
    if is_enemy:
        s.polygon(70,84,[(-8,-5),(-10,-12),(-5,-10),(-2,-5)],"#bca984")
        s.polygon(71,84,[(7,-6),(13,-10),(13,-6),(10,-3)],"#bca984")
        s.line(47,88,[(-5,2),(2,-1),(17,-5)],"#8d745c",3)
        s.polygon(49,88,[(14,-8),(24,-11),(28,-6),(26,-1),(16,0)],"#777b79")
    else:
        s.polygon(53,86,[(-15,2),(-11,-5),(3,-8),(12,-4),(13,2),(8,5),(-6,5)],"#d4b078")
        s.polygon(53,86,[(-11,1),(-8,-3),(3,-6),(9,-3),(10,2),(6,3),(-6,3)],"#4e817b")
        s.line(54,86,[(-1,0),(3,-2),(6,0)],"#b8c6bd",2)
    return s.finish()


def main():
    arena().save(OUTPUT / "arena.png", optimize=True)
    for name, actor in [("ally", human), ("enemy", dokkaebi)]:
        strip = Image.new("RGBA", (768, 96))
        for frame in range(8):
            strip.paste(actor(frame), (96*frame, 0))
        strip.save(OUTPUT / f"{name}.png", optimize=True)


if __name__ == "__main__":
    main()
