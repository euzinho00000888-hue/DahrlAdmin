from PIL import Image, ImageDraw, ImageFilter
import os
S=2048
def grad(c1,c2):
    g=Image.new('RGB',(256,256))
    for y in range(256):
        for x in range(256):
            t=(x+y)/510
            g.putpixel((x,y),tuple(int(a+(b-a)*t) for a,b in zip(c1,c2)))
    return g.resize((S,S))
def mask(draw):
    m=Image.new('L',(S,S),0); draw(ImageDraw.Draw(m)); return m
def bez(p0,p1,p2,n=40):
    return [tuple((1-t)**2*a+2*(1-t)*t*b+t*t*c for a,b,c in zip(p0,p1,p2)) for t in (i/n for i in range(n+1))]
def shield(i):
    return [(1024,230+i),(1680-i,470+i*.4)]+bez((1680-i,470+i*.4),(1690-i,1470-i*.5),(1024,1870-i*1.2))+bez((1024,1870-i*1.2),(358+i,1470-i*.5),(368+i,470+i*.4))
img=grad((24,16,52),(8,12,28)).convert('RGBA')
accent=grad((168,85,247),(34,211,238)).convert('RGBA')
glow=Image.new('RGBA',(S,S),(0,0,0,0))
glow.paste(accent,(0,0),mask(lambda d:d.polygon(shield(-40),fill=170)))
img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(90)))
img.paste(accent,(0,0),mask(lambda d:d.polygon(shield(0),fill=255)))
img.paste(grad((34,24,72),(12,20,44)),(0,0),mask(lambda d:d.polygon(shield(70),fill=255)))
def D(d):
    d.polygon([(690,800),(1040,800)]+bez((1040,800),(1420,820),(1420,1130))+bez((1420,1130),(1420,1450),(1040,1470))+[(690,1470)],fill=255)
    d.polygon([(880,970),(1040,970)]+bez((1040,970),(1220,980),(1220,1135))+bez((1220,1135),(1220,1295),(1040,1300))+[(880,1300)],fill=0)
def crown(d):
    d.polygon([(760,720),(720,450),(890,570),(1024,390),(1158,570),(1328,450),(1288,720)],fill=255)
img.paste(grad((255,255,255),(186,230,253)),(0,0),mask(D))
img.paste(accent,(0,0),mask(crown))
img.resize((1024,1024),Image.LANCZOS).convert('RGB').save(os.path.join(os.path.dirname(os.path.abspath(__file__)),'DahrlAdmin_icone.png'))
