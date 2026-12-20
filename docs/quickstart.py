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
W,H = 1080,1900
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
download = rooturl + "/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip"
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
txt(341,61,"v3.2.2",19,"B",aqua)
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

# 3. Always use the action file from this installation.
step(3,910,"Copy the full path","复制完整路径")
txt(115,985,"Use M575 Toggle on this Mac.",20,"M",grey)
txt(115,1014,"用本机的 M575 Toggle 复制。",18,"CN",grey,limit=320)
box(462,880,566,135,16,night)
button(480,905,146,81,"Button setup","按键设置")
arrow(636,946,657,aqua,3,6)
button(668,905,153,81,"Copy full path","复制完整路径",True)
cursor(786,970,.75)
arrow(831,946,852,aqua,3,6)
button(863,905,147,81,"Open Options+","打开 Options+")
path([(50,1043),(1030,1043)],hair,1.6)

# 4. Show the global profile and distinguish File from Application.
step(4,1112,"Assign one button","任选一个按键")
txt(115,1184,"Logi Options+",22,"B",ink)
txt(115,1216,"Front, rear or wheel click",20,"M",grey)
txt(115,1243,"前键、后键或滚轮中键",19,"CN",grey)
box(462,1069,566,180,16,night)
txt(490,1110,"M575",22,"B",white)
arrow(565,1103,599,aqua,3,6)
for x in [626,639]:
    for y in [1097,1110]:
        dot(x,y,5.7,aqua)
        dot(x,y,3,night)
txt(660,1110,"All Applications",21,"B",white)
txt(1000,1110,"所有应用程序",19,"CN",light,"right")
path([(484,1132),(1006,1132)],"#34515D",1.4)
box(479,1145,532,45,6,aqua)
dot(504,1167,11,ink)
dot(504,1167,4,aqua)
txt(533,1175,"Open File",22,"B",ink)
txt(990,1175,"打开文件",20,"CB",ink,"right")
path([(497,1209),(511,1223)],"#FFA6A0",3.4)
path([(511,1209),(497,1223)],"#FFA6A0",3.4)
txt(533,1223,"Open Application",20,"M",light)
txt(990,1223,"打开应用程序",19,"CN",light,"right")
cursor(833,1166,.78)
path([(50,1274),(1030,1274)],hair,1.6)

# 5. This is the Options+ field itself. Its value must be an absolute path.
step(5,1335,"Paste in Options+","替换原来的路径")
txt(115,1407,"Click the black field on the right.",20,"M",grey,limit=320)
txt(115,1435,"点右侧黑色路径框。",19,"CN",grey)
def key(x,y,text,face="Keys",size=25):
    box(x,y+3,50,44,8,hair)
    box(x,y,50,44,8,white,"#AFC3C9",1.4)
    txt(x+25,y+30,text,size,face,ink,'center')
for x,k,en,cn in [(115,'A','Select all','全选'),(309,'V','Paste','粘贴')]:
    key(x,1460,'⌘')
    key(x+57,1460,k,'B',23)
    pair(x+53,1533,en,cn,18,17,grey,grey)
arrow(241,1482,288)
txt(115,1590,"Click OK at the bottom.",20,"B",teal)
txt(115,1618,"最后点击底部「确定」。",19,"CB",teal)

# Reproduce the right-hand panel with an abbreviated, non-personal example.
box(462,1301,566,314,16,"#050708")
box(462,1301,566,58,15,"#191B1D")
box(462,1334,566,25,0,"#191B1D")
path([(500,1323),(491,1332),(500,1341)],white,2.8)
path([(491,1332),(514,1332)],white,2.8)
txt(533,1339,"Open File",22,"B",white)
txt(650,1339,"打开文件",19,"CB",white)
txt(1000,1338,"Logi Options+",18,"M",light,"right")
box(481,1376,528,100,10,"#303436")
txt(500,1404,"Example only",17,"M",light)
txt(991,1404,"仅为示意，请粘贴本机路径",17,"CN",light,"right")
box(497,1418,496,44,5,"#000000",aqua,1.7)
txt(514,1447,"/Applications/…/",22,"M",light)
txt(514+pdfmetrics.stringWidth("/Applications/…/","M",22),1447,"M575 Toggle.dpi575",22,"B",aqua)
cursor(940,1439,.77)
txt(745,1509,"/Users/… also works. Start with / and skip ~/ or quotes.",18,"M",white,"center")
txt(745,1538,"以 /Users/… 开头也正常。请勿使用 ~/ 或引号。",18,"CN",light,"center")
box(481,1556,528,44,5,aqua)
txt(714,1585,"OK",21,"B",ink,"right")
txt(739,1585,"确定",19,"CB",ink)
cursor(887,1579,.76)
path([(50,1642),(1030,1642)],hair,1.6)

# 6. A round trip works with any two saved speeds.
step(6,1700,"Press twice to test","按两次绑定键验证")
txt(115,1773,"Check the DPI at bottom left.",20,"M",grey)
txt(115,1801,"查看窗口左下角的 DPI 是否切回。",19,"CN",grey)
box(462,1670,566,139,16,night)
for x,dpi,cl in [(541,"800",white),(745,"150",aqua),(949,"800",white)]:
    txt(x,1721,dpi,37,'B',cl,'center')
    txt(x,1746,"DPI",16,'B',light,'center')
for x in (643,847):
    arrow(x-32,1714,x+32,aqua,3,7)
txt(745,1772,"When the first speed returns, you can close settings.",18,"M",white,"center")
txt(745,1797,"回到原来的速度后，即可关闭设置窗口。",17,"CN",light,"center")
box(0,1837,W,63,fill=ink)
check(64,1868,13)
txt(88,1875,"Keep Options+ running.",20,"M",white)
txt(326,1875,"保留 Options+ 后台服务。",18,"CN",light)
txt(1027,1875,"github.com/AriAlex2033/M575-Toggle",19,"M",aqua,"right")
link(638,1840,411,55,rooturl)
c.showPage()
c.save()
subprocess.run(["pdftoppm","-scale-to-x","1787","-scale-to-y","-1","-singlefile","-png",str(pdf),str(stem)],check=True)
