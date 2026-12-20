# SPDX-License-Identifier: GPL-3.0-only
"""Render the one-page guide on macOS with Python 3, ReportLab and Poppler."""
from pathlib import Path
import subprocess
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor as color
from reportlab.lib.utils import ImageReader
from trackball import draw_trackball, ANCHORS

root = Path(__file__).resolve().parents[1]
output = root / "output" / "pdf"
output.mkdir(exist_ok=True, parents=True)
stem = output / "M575-Toggle-Quick-Start"
pdf = stem.with_suffix(".pdf")
fonts = Path("/System/Library/Fonts")
for name, file, index in [
    ("H","HelveticaNeue.ttc",0), ("B","HelveticaNeue.ttc",1), ("M","HelveticaNeue.ttc",10),
    ("CN","STHeiti Light.ttc",1), ("CB","STHeiti Medium.ttc",1),
    ("Keys","Supplemental/Arial Unicode.ttf",0)
]:
    pdfmetrics.registerFont(TTFont(name,str(fonts / file),subfontIndex=index))
W,H = 1080,1330
scale = 0.56
c = canvas.Canvas(str(pdf),pagesize=(W*scale,H*scale),pageCompression=1,invariant=1)
c.setAuthor("AriAlex2033")
c.setTitle("M575 Toggle | Quick start / 快速上手")
c.setSubject("One-button DPI switching on macOS / 轨迹球一键切换两档 DPI")
c.scale(scale,scale)
c.setLineJoin(1)
c.setLineCap(1)
ink = "#0B202A"
night = "#0B1B24"
white = "#FFFFFF"
aqua = "#00E6D1"
teal = "#00796E"
grey = "#425967"
light = "#C8DCE3"
hair = "#CADADE"
ice = "#F5F9FA"
mint = "#C3F8F0"
rooturl = "https://github.com/AriAlex2033/M575-Toggle"
download = rooturl + "/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip"
logo = ImageReader(str(root / "Design/M575.png"))

def txt(x, y, s, size=20, font='H', fill=ink, align='left', limit=None):
    width = pdfmetrics.stringWidth(s,font,size)
    if limit and width > limit:
        size *= limit / width
    c.setFillColor(color(fill))
    c.setFont(font,size)
    getattr(c,dict(left='drawString',right='drawRightString',center='drawCentredString')[align])(x,H-y,s)
def box(x,y,w,h,r=0,fill=white,stroke=None,lw=1):
    c.setLineWidth(lw)
    if fill: c.setFillColor(color(fill))
    if stroke: c.setStrokeColor(color(stroke))
    c.roundRect(x,H-y-h,w,h,r,stroke=int(bool(stroke)),fill=int(bool(fill)))
def dot(x,y,r,fill):
    c.setFillColor(color(fill))
    c.circle(x,H-y,r,stroke=0,fill=1)
def path(points,stroke,lw=2,fill=None):
    p=c.beginPath()
    p.moveTo(points[0][0],H-points[0][1])
    for a,b in points[1:]: p.lineTo(a,H-b)
    if fill:
        p.close()
        c.setFillColor(color(fill))
    c.setStrokeColor(color(stroke))
    c.setLineWidth(lw)
    c.drawPath(p,fill=int(bool(fill)),stroke=1)
def arrow(x,y,x2,clr=teal,w=3,r=7):
    path([(x,y),(x2,y)],clr,w)
    path([(x2-r,y-r),(x2,y),(x2-r,y+r)],clr,w)
def pair(x,y,en,cn,sz=22,cs=19,ec=ink,cc=grey,align='center',limit=None):
    txt(x,y,en,sz,'B',ec,align,limit)
    txt(x,y+cs+9,cn,cs,'CN',cc,align,limit)
def icon(x,y,d):
    c.drawImage(logo,x,H-y-d,width=d,height=d,mask='auto')
def link(x,y,w,h,url):
    c.linkURL(url,(x,H-y-h,x+w,H-y),relative=1,thickness=0)
def step(n,y,en,cn):
    dot(73,y-10,24,ink)
    txt(73,y-2,str(n),24,'B',aqua,'center')
    txt(115,y,en,29,'B',ink,limit=318)
    txt(115,y+35,cn,23,'CB',teal,limit=317)
def cursor(x,y,s=1):
    coords=[(0,0),(4,33),(12,24),(19,38),(26,34),(19,21),(31,19)]
    path([(x+a*s,y+b*s) for a,b in coords],white,2,night)
def check(x,y,r=12):
    dot(x,y,r,aqua)
    path([(x-r*.45,y),(x-r*.1,y+r*.34),(x+r*.5,y-r*.34)],ink,2.8)
def button(x,y,w,h,en,cn,active=False):
    box(x,y,w,h,9,aqua if active else "#1C3440")
    pair(x+w/2,y+h/2-3,en,cn,21,17,ink if active else white,ink if active else light,limit=w-16)

# The entire header is the result of two presses, plus the three possible controls.
box(0,0,W,H,fill=ice)
box(0,0,W,420,fill=night)
icon(39,20,65)
txt(116,63,"M575 Toggle",33,"B",white)
txt(1028,59,"ERGO M575 for Business    /    Bluetooth    /    macOS 13+",19,"M",light,"right")
path([(52,99),(1028,99)],"#29434E",1.5)
txt(52,166,"DPI won’t switch back?",48,"B",white,limit=560)
txt(54,209,"切到慢档后，按键却切不回去？",26,"CN",light)
for x,dpi,cl in [(113,'800',white),(328,'150',aqua),(543,'800',white)]:
    txt(x,300,dpi,63,'B',cl,'center')
    txt(x,328,"DPI",17,'B',light,'center')
for x in [218,433]:
    arrow(x-24,277,x+25,aqua,4,10)
txt(54,364,"One button. Press once for precision, again for speed.",21,"M",white,limit=565)
txt(54,394,"同一个键，按一下精细定位，再按一下恢复快速移动。",20,"CN",aqua)
s=.83
x0,y0=725,113
c.saveState()
c.translate(x0,H-y0-s*360)
c.scale(s,s)
draw_trackball(c)
c.restoreState()
for px,py,lx,ly,ax,en,cn in [
    (*ANCHORS['front'],754,139,695,'Front','前键'),(*ANCHORS['back'],753,222,691,'Rear','后键'),
    (*ANCHORS['wheel'],966,153,1000,'Wheel','中键')]:
    x=x0+s*px
    y=y0+s*(360-py)
    route=[(x,y),(x+(lx-x)*.6,y),(lx,ly)]
    path(route,"#124D52",4.5)
    path(route,aqua,2)
    dot(x,y,8,ink)
    dot(x,y,5,aqua)
    pair(ax,ly-4,en,cn,19,17,white,light)
link(32,16,320,70,rooturl)

# 1. Installation and macOS permission.
step(1,493,"Install the app","安装并授权")
txt(115,566,"Unzip, move, then open.",21,"M",grey)
txt(115,596,"解压，移入应用程序，再打开。",19,"CN",grey)
icon(462,456,76)
txt(500,556,".app",19,"B",grey,"center")
arrow(554,495,590)
box(613,465,49,30,6,"#4AB7EF")
box(613,473,92,57,7,"#3CA4EA")
box(613,481,92,50,7,"#73CEFF")
path([(643,514),(659,488),(675,514)],white,4.8)
path([(639,507),(679,507)],white,4.8)
pair(659,561,"Applications","应用程序",19,17)
arrow(729,495,765)
box(792,443,234,154,13,white,hair,1.6)
pair(909,467,"Privacy & Security","隐私与安全",17,15,grey,grey)
path([(812,501),(1006,501)],hair,1)
box(877,510,64,34,17,"#12B871")
dot(924,527,14,white)
pair(909,567,"Input Monitoring","输入监控",18,15)
path([(50,628),(1030,628)],hair,1.6)
link(451,445,267,146,download)

# 2. Proportional slider illustrations match the defaults.
step(2,694,"Save two speeds","设置两档并保存")
txt(115,766,"100–2000 DPI",23,"B",grey)
txt(115,799,"50 DPI steps",19,"M",grey)
txt(246,799,"每步 50 DPI",18,"CN",grey)
box(462,656,566,168,16,night)
for i,n in enumerate([150,800]):
    y=694+i*66
    txt(489,y,"Speed "+str(i+1),18,"M",white)
    txt(578,y-1,"速度 "+str(i+1),16,"CN",light)
    txt(816,y,str(n)+" DPI",19,"B",aqua,"right")
    x=497+310*(n-100)/1900
    path([(497,y+21),(807,y+21)],"#42565D",6)
    path([(497,y+21),(x,y+21)],aqua,6)
    dot(x,y+21,10,aqua)
    dot(x,y+21,4,night)
button(853,705,145,70,"Save","保存设置",True)
cursor(963,757,.77)
path([(50,851),(1030,851)],hair,1.6)

# 3. Draw the two app controls and clipboard.
step(3,913,"Copy the path","复制本机路径")
txt(115,982,"M575 Toggle",21,"M",grey)
box(462,883,566,108,16,night)
button(482,901,213,72,"Button setup","按键设置")
arrow(713,938,758,aqua,3,8)
button(777,901,230,72,"Copy path","复制路径",True)
cursor(966,956,.78)
path([(50,1027),(1030,1027)],hair,1.6)

# 4. Select a button in Options+, then choose the bundled action file.
step(4,1090,"Assign one button","任选一个按键")
txt(115,1162,"Logi Options+",24,"B",ink)
txt(115,1195,"All Applications",20,"M",grey)
txt(115,1224,"所有应用程序",18,"CN",grey)
box(462,1056,566,69,11,night)
check(499,1090)
txt(530,1098,"Open File",23,"B",white)
txt(658,1097,"打开文件",21,"CB",aqua)
txt(996,1096,"Logi Options+",17,"M",light,"right")
def key(x,w,text,face="Keys",size=25):
    box(x,1149,w,47,8,hair)
    box(x,1146,w,47,8,white,"#AFC3C9",1.4)
    txt(x+w/2,1178,text,size,face,ink,'center')
key(466,54,'⇧')
key(528,54,'⌘')
key(590,54,'G','B',22)
arrow(660,1170,700)
key(718,54,'⌘')
key(780,54,'V','B',22)
arrow(850,1170,890)
key(908,116,'Return','B',20)
box(466,1214,24,29,3,white,teal,2)
path([(472,1224),(484,1224)],teal,2)
path([(472,1231),(480,1231)],teal,2)
txt(506,1238,"M575 Toggle.dpi575",23,"B",teal)
txt(958,1237,"Open",20,"B",teal,"right")
txt(1017,1237,"打开",18,"CB",teal,"right")
box(0,1267,W,63,fill=ink)
check(64,1298,13)
txt(88,1305,"Keep Options+ running.",20,"M",white)
txt(326,1305,"保留 Options+ 后台服务。",18,"CN",light)
txt(1027,1305,"github.com/AriAlex2033/M575-Toggle",19,"M",aqua,"right")
link(638,1270,411,55,rooturl)
c.showPage()
c.save()
subprocess.run(["pdftoppm","-scale-to","2200","-singlefile","-png",str(pdf),str(stem)],check=True)
