"""Regenerate the original pixel art with Python 3 and Pillow."""

from PIL import Image, ImageDraw
from pathlib import Path
import random, math
R=random.Random(5225)
out=Path(__file__).resolve().parent
im=Image.new("RGB",(450,180)); d=ImageDraw.Draw(im)
def poly(p,c): d.polygon(p,fill=c)
def ln(p,c,w=1): d.line(p,fill=c,width=w)
def rect(p,c): d.rectangle(p,fill=c)
def pix(p,c): d.point(p,fill=c)
for y in range(180):
    bands=[(0,(51,65,91)),(31,(107,103,123)),(77,(220,161,139)),(104,(224,174,138))]
    i=next((i for i in range(1,len(bands)) if y<bands[i][0]),3)
    a,c=bands[i-1]; b,e=bands[i]; t=min(1,(y//3*3-a)/(b-a))
    rect((0,y,449,y),tuple(round(v+(z-v)*t) for v,z in zip(c,e)))
d.ellipse((327,16,372,61),fill="#ffd398")
for x,y,w in [(74,33,63),(204,17,38),(295,51,62),(354,46,43),(166,64,80),(28,56,35)]:
    for i in range(5):
        a=x+R.randrange(-16,17); yy=y+i*2
        ln((a,yy,a+w-R.randrange(18),yy),R.choice(["#c98f91","#d7a19c","#e0a59a","#ecb69f"]))
for idx,(ys,c) in enumerate([
    ([80,56,49,61,71,63,41,28,42,61,60,68,73,56,39,33,48,65,57,63,87],"#a7818f"),
    ([76,68,76,64,55,64,71,76,68,73,71,65,76,83,72,62,55,63,75,72,89],"#776e82"),
    ([91,81,76,80,91,96,94,83,67,72,87,79,90,93,99,83,74,84,82,76,59],"#576776"),
    ([104,98,94,99,105,99,108,109,104,99,96,103,108,110,98,91,98,90,86,94,91],"#465866")
]):
    points=[]
    for i,y in enumerate(ys[:-1]):
        points.extend([(i*23,y),(i*23+6,(y*3+ys[i+1])//4+R.randrange(-3,3)),(i*23+12,(y+ys[i+1])//2+R.randrange(-3,3))])
    points+= [(460,ys[-1])]
    poly(points+[(460,140),(0,140)],c)
    for j in range(4,len(points)-3,4):
        x,y=points[j]; tx,ty=points[j+3]
        poly([(x,y),(tx,ty),(tx-14,ty+12),(x+3,y+5)],R.choice([c,["#987587","#6d667a","#51606f","#425362"][idx]]))
for x in range(0,450,2):
    y=111+int(2*math.sin(x/34))-R.randrange(7)
    ln((x,y,x,120),R.choice(["#43555a","#4a5c60","#506064"]))
for y in range(112,180):
    t=(y-112)/68
    rect((0,y,450,y),(int(138-55*t),int(124-49*t),int(107-37*t)))
def wall(x,y,w,h):
    rect((x,y,x+w,y+h),"#4c4b48")
    for row,yy in enumerate(range(y+2,y+h,5)):
        xx=x-6*(row%2)
        while xx<x+w:
            ww=R.randint(8,15)
            a=max(x,xx); b=min(x+w,xx+ww-2)
            if b>=a:
                rect((a,yy,b,min(yy+3,y+h)),R.choice(["#858076","#77766d","#686b65","#93867a","#6a6964"]))
                ln((a,yy,b,yy),"#9b8c7b")
            xx+=ww
    rect((x,y-2,x+w,y+1),"#343c43")
    ln((x,y-2,x+w,y-2),"#746f69")
wall(0,101,185,23); wall(268,101,182,23)
def roof(x,y,w,h):
    p=[(x,y+h-7),(x+8,y+h-6),(x+21,y+h-12),(x+36,y+1),
       (x+w-36,y+1),(x+w-21,y+h-12),(x+w-8,y+h-6),(x+w,y+h-7),
       (x+w-3,y+h),(x+w-10,y+h+2),(x+10,y+h+2),(x+3,y+h)]
    poly(p,"#253642")
    poly([(x+13,y+h-4),(x+29,y+h-11),(x+38,y+2),(x+w-38,y+2),(x+w-29,y+h-11),(x+w-13,y+h-4)],"#425664")
    for i in range(13):
        a=x+18+i*(w-36)//12; b=x+38+i*(w-76)//12
        ln([(b,y+3),(b+(a-b)//3,y+h//2),(a,y+h-3)],"#718087" if i%3==0 else "#536875")
        if i%3==0: pix((a,y+h-3),"#a09684")
    ln((x+36,y,x+w-36,y),"#a08d7d")
    ln([(x+1,y+h-7),(x+9,y+h-5),(x+18,y+h-5)],"#9b8d78")
    ln([(x+w-18,y+h-5),(x+w-9,y+h-5),(x+w-1,y+h-7)],"#968477")
    ln((x+11,y+h+1,x+w-11,y+h+1),"#c08c67")
def hall(x,y,w,h):
    rect((x,y,x+w,y+h),"#423b3e")
    rect((x+2,y+3,x+w-2,y+h-1),"#ad774f")
    rect((x+4,y+4,x+w-4,y+7),"#497167")
    for xx in range(x+4,x+w-6,9):
        rect((xx,y+7,xx+5,y+h-3),"#392f36")
        ln((xx+1,y+10,xx+4,y+10),"#c99064")
        ln((xx+2,y+9,xx+2,y+h-5),"#626057")
    for xx in (x,x+w//2,x+w-2):
        rect((xx,y+2,xx+2,y+h),"#633e37")
        ln((xx,y+1,xx,y+h),"#d99367")
hall(179,76,92,26); roof(151,58,148,20)
wall(172,101,106,25)
d.rounded_rectangle((210,100,240,127),radius=13,fill="#292d35")
d.rounded_rectangle((214,104,236,129),radius=8,fill="#665044")
for xx in range(217,236,4): ln((xx,109,xx,126),"#896c55")
ln((225,105,225,127),"#312f34")
for x in (38,412):
    hall(x-28,96,56,20); roof(x-52,81,104,17)
for i in range(1400):
    x=R.randrange(450); y=R.randrange(126,180)
    col=R.choice(["#766e60","#837668","#968271","#ac9380","#645f56","#a38c71"])
    ln((x,y,x+R.randint(1,4),y),col)
for y in [134,143,155,171]:
    ln((0,y,450,y),"#716a5c")
    for x in range(-50+R.randrange(40),460,42+(y-134)//2):
        ln((x,y,x-8+(x-200)//20,y+6),"#6d6559")
        ln((x+3,y+1,x+25,y+1),"#ab9580")
for x in (20,430):
    rect((x-6,124,x+6,142),"#383e41"); rect((x-4,125,x+4,138),"#685f54")
    rect((x-3,116,x+3,124),"#463b37")
    rect((x-2,117,x+2,121),"#f5aa63"); pix((x,118),"#ffdfae")
    ln((x-6,115,x+6,115),"#a47857")
    poly([(x-8,115),(x,110),(x+8,115)],"#373940")
for edge in (0,449):
    sign=1 if edge==0 else -1
    for i in range(55):
        x=edge+sign*R.randrange(50); y=R.randrange(149,180)
        if abs(x-edge)<(y-146)*1.8:
            ln((x,y,x+sign*R.randrange(-4,5),y-R.randint(1,7)),R.choice(["#384743","#485347","#626253","#7a7356"]))
im.save(out/"arena.png",optimize=True)

def actor(is_ally,frame):
    global d
    s=Image.new("RGBA",(64,64)); d=ImageDraw.Draw(s)
    ox = [0, 0, 5 if is_ally else 3, 0][frame]
    oy = [0, 1, 0, 3][frame]
    def moved_y(y):
        return y + min(oy, max(0, 59-y))
    def p(points,c): poly([(x+ox,moved_y(y)) for x,y in points],c)
    def l(points,c,w=1): ln([(x+ox,moved_y(y)) for x,y in points],c,w)
    def r(b,c): rect((b[0]+ox,moved_y(b[1]),b[2]+ox,moved_y(b[3])),c)
    k="#19222c"
    if is_ally:
        ink="#293743"; iron="#45616d"; steel="#77939c"; light="#b1bdac"; silk="#477e76"; gold="#ccab71"
        p([(18,27),(25,24),(34,23),(41,30),(38,48),(33,52),(18,47),(14,55),(9,54),(14,44)],k)
        p([(18,31),(22,27),(31,26),(32,42),(27,51),(17,48),(12,53),(16,40)],"#315b59")
        p([(17,45),(27,47),(25,56),(21,61),(10,61),(10,57),(15,55)],k)
        p([(27,46),(36,45),(42,54),(48,58),(47,61),(35,61),(30,55)],k)
        l([(16,56),(20,54),(23,54)],iron,3); l([(34,52),(38,55),(43,57)],iron,3)
        l([(11,60),(21,60)],steel); l([(36,60),(46,60)],steel)
        p([(15,31),(22,25),(35,24),(41,30),(37,39),(35,47),(22,49),(17,44)],iron)
        p([(18,29),(26,26),(35,26),(34,32),(20,34)],steel)
        for y in (35,38,41,45):
            l([(20,y+1),(34,y)],ink)
            l([(23,y),(31,y-1)],light if y==35 else steel)
        r((24,43,27,46),gold)
        p([(20,9),(23,5),(31,4),(36,7),(41,12),(41,21),(37,27),(25,28),(18,23),(18,14)],k)
        p([(20,12),(25,7),(32,6),(38,10),(40,16),(23,19),(20,17)],steel)
        p([(24,8),(30,5),(32,6),(34,10),(25,12)],light)
        l([(20,17),(30,16),(40,14)],gold,2)
        p([(31,18),(39,16),(40,19),(38,21),(34,22),(34,25),(30,23)],"#bb8c65")
        l([(34,18),(38,18)],k)
        p([(20,19),(29,18),(29,23),(33,27),(25,28),(20,25)],ink)
        if frame==2:
            p([(29,32),(39,30),(46,25),(48,28),(44,34),(37,38),(29,37)],steel)
            l([(45,28),(55,19)],gold,3); l([(49,24),(56,11)],light,2)
        sy=-11 if frame==3 else 0
        q=[(35,29+sy),(48,27+sy),(55,32+sy),(54,44+sy),(48,54+sy),(39,50+sy),(34,42+sy)]
        p(q,k)
        p([(37,31+sy),(48,29+sy),(53,32+sy),(52,44+sy),(48,51+sy),(41,48+sy),(36,41+sy)],gold)
        p([(39,33+sy),(48,31+sy),(51,34+sy),(50,44+sy),(47,48+sy),(42,46+sy),(38,40+sy)],silk)
        l([(41,35+sy),(48,34+sy),(50,37+sy)],"#8db1a0")
        r((43,38+sy,46,42+sy),light)
        r((44,39+sy,47,41+sy),light)
        for x,y in [(40,33),(50,33),(40,43),(48,46)]: r((x,y+sy,x,y+sy),light)
    else:
        stone="#687176"; face="#ad7459"; shade="#683c42"; sash="#9b4b46"; gleam="#c3a47c"
        p([(19,37),(34,34),(47,40),(48,51),(51,58),(46,61),(36,61),(33,56),(28,51),(25,56),(23,61),(13,61),(10,58),(16,49)],k)
        p([(17,46),(28,48),(25,55),(21,57),(14,56)],stone); p([(34,48),(45,47),(48,56),(44,57),(37,54)],stone)
        l([(13,60),(22,60)],gleam); l([(37,60),(47,60)],gleam)
        p([(17,26),(24,20),(38,19),(46,23),(50,32),(45,40),(43,48),(21,50),(16,43),(10,39),(11,31)],k)
        p([(16,28),(24,23),(38,22),(47,26),(46,36),(41,40),(40,46),(23,46),(17,38),(13,35)],face)
        p([(15,28),(23,25),(25,30),(21,36),(16,35),(13,33)],"#ce9272")
        p([(38,25),(45,26),(48,31),(44,39),(39,41),(37,37)],"#794a46")
        p([(24,35),(36,32),(44,39),(40,46),(22,49),(20,43)],shade)
        p([(23,39),(34,35),(43,40),(39,44),(25,46)],sash)
        l([(25,43),(34,41),(39,39)],"#d18a67",2)
        r((32,42,35,45),gleam)
        p([(21,15),(21,7),(16,1),(25,4),(29,10),(36,8),(42,6),(49,2),(47,11),(43,17),(43,24),(37,31),(25,30),(20,25),(16,23),(17,18)],k)
        p([(23,14),(22,7),(19,3),(25,6),(28,11)],gleam)
        p([(39,13),(43,7),(47,5),(45,11),(42,16)],gleam)
        p([(22,16),(27,12),(35,11),(42,15),(42,22),(38,28),(26,28),(21,24),(19,21)],face)
        p([(21,18),(29,17),(32,19),(34,17),(41,16),(41,20),(35,21),(30,22),(23,21)],shade)
        l([(23,19),(27,19)],"#ffda87",2); l([(35,18),(38,17)],"#ffda87",2)
        r((28,22,36,24),k); r((27,23,29,26),gleam); r((35,22,37,25),gleam)
        if frame==2:
            a,b=(39,43),(49,24)
        elif frame==3:
            a,b=(41,31),(50,12)
        else:
            a,b=(40,36),(50,22)
        l([a,b],k,6); l([a,b],"#7f5c49",3)
        x,y=b
        p([(x-9,y-2),(x-4,y-9),(x+6,y-8),(x+9,y-2),(x+6,y+5),(x-5,y+6)],k)
        p([(x-7,y-2),(x-3,y-7),(x+5,y-6),(x+7,y-2),(x+5,y+3),(x-4,y+4)],stone)
        l([(x-6,y-2),(x-3,y-6),(x+4,y-5)],"#a6a491")
        l([(x,y-6),(x-1,y-2),(x+2,y),(x+1,y+3)],"#414b55")
        p([(a[0]-3,a[1]-4),(a[0]+3,a[1]-4),(a[0]+4,a[1]+3),(a[0]-3,a[1]+4)],face)
        s=s.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    return s
for ally,file in [(True,"ally.png"),(False,"enemy.png")]:
    strip=Image.new("RGBA",(256,64))
    for frame in range(4): strip.paste(actor(ally,frame),(64*frame,0))
    strip.save(out/file,optimize=True)
