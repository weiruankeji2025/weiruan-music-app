#!/usr/bin/env python3
"""威软音乐 APP 效果图：Windows / 安卓 / 鸿蒙"""
from PIL import Image, ImageDraw, ImageFont
import math, os, sys
LIGHT = len(sys.argv)>1 and sys.argv[1]=='light'
SUF = '-light' if LIGHT else ''

OUT = os.path.dirname(os.path.abspath(__file__))
SANS = "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"
SERIFB = "/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc"

def F(size, bold=False):
    return ImageFont.truetype(SERIFB if bold else SANS, size)

if LIGHT:
    BG = (247, 248, 250); PANEL = (255, 255, 255); PANEL2 = (238, 240, 244)
    TEXT = (26, 29, 38); MUTED = (110, 118, 135); RED = (229, 45, 55)
else:
    BG = (13, 16, 23); PANEL = (22, 27, 38); PANEL2 = (29, 35, 49)
    TEXT = (235, 238, 245); MUTED = (148, 158, 178); RED = (229, 45, 55)
ACCENT = (255, 90, 95); GREEN = (52, 199, 123)

SONGS = [
    ("晴天", "周杰伦", "叶惠美", "FLAC", "4:29", (66, 103, 178)),
    ("夜曲", "周杰伦", "十一月的萧邦", "FLAC", "3:46", (52, 58, 92)),
    ("海阔天空", "Beyond", "乐与怒", "MP3 320K", "5:24", (180, 96, 44)),
    ("光辉岁月", "Beyond", "命运派对", "FLAC", "4:58", (150, 70, 60)),
    ("成都", "赵雷", "无法长大", "MP3 320K", "5:28", (70, 140, 110)),
    ("平凡之路", "朴树", "猎户星座", "FLAC", "5:02", (96, 120, 160)),
    ("起风了", "买辣椒也用券", "起风了", "M4A", "5:11", (110, 160, 190)),
    ("光年之外", "邓紫棋", "光年之外", "FLAC", "3:55", (120, 80, 170)),
]

def rr(d, box, r, fill):
    d.rounded_rectangle(box, r, fill=fill)

def cover(d, x, y, s, color, ch):
    rr(d, (x, y, x+s, y+s), int(s*0.14), color)
    f = F(int(s*0.44), True)
    d.text((x+s/2, y+s/2), ch, font=f, fill=(255,255,255), anchor="mm")

def play_btn(d, cx, cy, r, playing=True):
    d.ellipse((cx-r, cy-r, cx+r, cy+r), fill=RED)
    if playing:
        w = r*0.16; h = r*0.42
        d.rectangle((cx-w*1.7, cy-h, cx-w*0.5, cy+h), fill=(255,255,255))
        d.rectangle((cx+w*0.5, cy-h, cx+w*1.7, cy+h), fill=(255,255,255))
    else:
        d.polygon([(cx-r*0.3, cy-r*0.45), (cx-r*0.3, cy+r*0.45), (cx+r*0.5, cy)], fill=(255,255,255))

def skip_btn(d, cx, cy, r, direction=1):
    # direction 1 = next, -1 = prev
    for i in range(2):
        ox = cx + direction*(i*r*0.55 - r*0.28)
        pts = [(ox-direction*r*0.35, cy-r*0.42), (ox-direction*r*0.35, cy+r*0.42), (ox+direction*r*0.35, cy)]
        d.polygon(pts, fill=TEXT)

def progress(d, x, y, w, frac=0.38):
    d.rounded_rectangle((x, y-3, x+w, y+3), 3, fill=(214, 219, 228) if LIGHT else (58, 66, 84))
    d.rounded_rectangle((x, y-3, x+w*frac, y+3), 3, fill=RED)
    d.ellipse((x+w*frac-8, y-8, x+w*frac+8, y+8), fill=(255,255,255))

# ---------- Windows ----------
def windows():
    W, H = 1600, 1000
    img = Image.new("RGB", (W, H), BG); d = ImageDraw.Draw(img)
    # title bar
    d.rectangle((0, 0, W, 52), fill=(255,255,255) if LIGHT else (17, 20, 29))
    d.ellipse((20, 16, 40, 36), fill=RED)
    d.text((52, 26), "威软音乐", font=F(20, True), fill=TEXT, anchor="lm")
    d.text((W-30, 26), "—   □   ✕", font=F(18), fill=MUTED, anchor="rm")
    # sidebar
    d.rectangle((0, 52, 300, H-110), fill=PANEL)
    items = [("我的曲库", True), ("专辑", False), ("歌手", False), ("歌单", False),
             ("收藏", False), ("最近播放", False)]
    y = 96
    for name, sel in items:
        if sel: rr(d, (16, y-26, 284, y+26), 12, (252, 232, 233) if LIGHT else (44, 34, 40))
        d.text((44, y), name, font=F(22, sel), fill=ACCENT if sel else TEXT, anchor="lm")
        y += 64
    y += 16
    d.text((44, y), "存储源", font=F(18), fill=MUTED, anchor="lm"); y += 48
    for name, st, col in [("夸克网盘", "已连接", GREEN), ("阿里云盘", "未登录", MUTED),
                          ("百度网盘", "未登录", MUTED), ("WebDAV", "未添加", MUTED)]:
        d.ellipse((44, y-6, 56, y+6), fill=col)
        d.text((68, y), name, font=F(20), fill=TEXT, anchor="lm")
        d.text((284, y), st, font=F(16), fill=MUTED, anchor="rm")
        y += 52
    # main
    d.text((348, 110), "我的曲库", font=F(38, True), fill=TEXT, anchor="lm")
    d.text((348, 152), "夸克网盘 / 我的音乐 · 共 1,286 首 · 歌曲存网盘，本地不占空间",
           font=F(19), fill=MUTED, anchor="lm")
    rr(d, (1120, 82, 1560, 138), 28, PANEL2)
    d.text((1152, 110), "搜索歌名 / 歌手", font=F(19), fill=MUTED, anchor="lm")
    # table header
    hy = 196
    for x, t in [(348, "#"), (410, "歌曲"), (860, "专辑"), (1180, "音质"), (1420, "时长")]:
        d.text((x, hy), t, font=F(17), fill=MUTED, anchor="lm")
    y = 246
    for i, (name, singer, album, q, dur, col) in enumerate(SONGS):
        if i == 0:
            rr(d, (332, y-38, 1568, y+38), 14, (252, 232, 233) if LIGHT else (44, 34, 40))
        d.text((348, y), str(i+1), font=F(19), fill=ACCENT if i == 0 else MUTED, anchor="lm")
        cover(d, 410, y-30, 60, col, name[0])
        d.text((492, y-14), name, font=F(22, i == 0), fill=ACCENT if i == 0 else TEXT, anchor="lm")
        d.text((492, y+18), singer, font=F(17), fill=MUTED, anchor="lm")
        d.text((860, y), album, font=F(19), fill=MUTED, anchor="lm")
        rr(d, (1180, y-16, 1180+len(q)*13+24, y+16), 8, PANEL2)
        d.text((1192, y), q, font=F(16), fill=GREEN if q == "FLAC" else MUTED, anchor="lm")
        d.text((1420, y), dur, font=F(19), fill=MUTED, anchor="lm")
        y += 82
    # player bar
    d.rectangle((0, H-110, W, H), fill=(255,255,255) if LIGHT else (17, 20, 29))
    cover(d, 24, H-92, 74, SONGS[0][5], "晴")
    d.text((118, H-72), "晴天", font=F(23, True), fill=TEXT, anchor="lm")
    d.text((118, H-38), "周杰伦 · FLAC 无损 · 夸克串流", font=F(17), fill=MUTED, anchor="lm")
    skip_btn(d, 690, H-72, 26, -1); play_btn(d, 800, H-72, 34); skip_btn(d, 910, H-72, 26, 1)
    d.text((560, H-72), "随机", font=F(17), fill=MUTED, anchor="mm")
    d.text((1040, H-72), "循环", font=F(17), fill=MUTED, anchor="mm")
    d.text((420, H-28), "1:42", font=F(16), fill=MUTED, anchor="mm")
    progress(d, 470, H-28, 660)
    d.text((1180, H-28), "4:29", font=F(16), fill=MUTED, anchor="mm")
    d.text((W-40, H-55), "歌词", font=F(19), fill=TEXT, anchor="rm")
    img.save(f"{OUT}/mockup-windows{SUF}.png")

# ---------- Mobile (Android / Harmony) ----------
def mobile(fname, title, subtitle):
    W, H = 720, 1440
    img = Image.new("RGB", (W, H), BG); d = ImageDraw.Draw(img)
    d.text((40, 54), "9:41", font=F(24, True), fill=TEXT, anchor="lm")
    d.text((W-40, 54), "5G  ▰▰▰", font=F(20), fill=MUTED, anchor="rm")
    d.text((40, 130), title, font=F(42, True), fill=TEXT, anchor="lm")
    d.text((40, 182), subtitle, font=F(21), fill=MUTED, anchor="lm")
    # source card
    rr(d, (40, 222, W-40, 330), 24, PANEL)
    d.ellipse((72, 252, 92, 272), fill=GREEN)
    d.text((112, 262), "夸克网盘 · 已连接", font=F(24, True), fill=TEXT, anchor="lm")
    d.text((72, 300), "我的音乐 · 1,286 首 · 串流播放不占本地空间", font=F(20), fill=MUTED, anchor="lm")
    # tabs
    tabs = ["歌曲", "专辑", "歌手", "歌单"]
    x = 40
    for i, t in enumerate(tabs):
        w = 128
        rr(d, (x, 362, x+w, 420), 29, RED if i == 0 else PANEL2)
        d.text((x+w/2, 391), t, font=F(22, i == 0), fill=(255,255,255) if i == 0 else MUTED, anchor="mm")
        x += w + 20
    y = 500
    for i, (name, singer, album, q, dur, col) in enumerate(SONGS[:6]):
        if i == 0: rr(d, (24, y-52, W-24, y+52), 18, (252, 232, 233) if LIGHT else (44, 34, 40))
        cover(d, 40, y-40, 80, col, name[0])
        d.text((144, y-18), name, font=F(27, i == 0), fill=ACCENT if i == 0 else TEXT, anchor="lm")
        d.text((144, y+22), f"{singer} · {album}", font=F(20), fill=MUTED, anchor="lm")
        d.text((W-40, y), dur, font=F(20), fill=MUTED, anchor="rm")
        y += 118
    # mini player
    rr(d, (24, H-240, W-24, H-120), 26, PANEL2)
    cover(d, 44, H-222, 84, SONGS[0][5], "晴")
    d.text((148, H-198), "晴天", font=F(27, True), fill=TEXT, anchor="lm")
    d.text((148, H-160), "周杰伦 · FLAC", font=F(20), fill=MUTED, anchor="lm")
    skip_btn(d, W-210, H-180, 26, -1); play_btn(d, W-110, H-180, 36)
    progress(d, 44, H-108, W-88)
    # bottom nav
    for i, t in enumerate(["曲库", "发现", "歌单", "我的"]):
        cx = W*(i*2+1)/8
        d.text((cx, H-52), t, font=F(22, i == 0), fill=ACCENT if i == 0 else MUTED, anchor="mm")
    img.save(f"{OUT}/{fname.replace(chr(46)+'png', SUF+'.png')}")

# ---------- Playing page ----------
def playing():
    W, H = 720, 1440
    img = Image.new("RGB", (W, H), (245,247,252) if LIGHT else (16, 20, 34)); d = ImageDraw.Draw(img)
    # blurred-ish backdrop circles
    for (cx, cy, r, col) in ([(120, 200, 260, (214, 226, 248)), (640, 420, 300, (232, 220, 246)),
                             (360, 900, 340, (220, 232, 246))] if LIGHT else
                            [(120, 200, 260, (40, 60, 110)), (640, 420, 300, (70, 40, 90)),
                             (360, 900, 340, (30, 50, 80))]):
        d.ellipse((cx-r, cy-r, cx+r, cy+r), fill=col)
    d.line([(28,58),(52,82),(76,58)], fill=TEXT, width=5)
    d.text((W/2, 70), "夸克网盘 · 我的音乐", font=F(21), fill=MUTED, anchor="mm")
    cover(d, 110, 150, 500, SONGS[0][5], "晴")
    d.text((W/2, 730), "晴天", font=F(44, True), fill=TEXT, anchor="mm")
    d.text((W/2, 786), "周杰伦 · 叶惠美", font=F(24), fill=MUTED, anchor="mm")
    lyrics = ["故事的小黄花", "从出生那年就飘着", "童年的荡秋千", "随记忆一直晃到现在"]
    y = 866
    for i, line in enumerate(lyrics):
        cur = i == 1
        d.text((W/2, y), line, font=F(28 if cur else 23, cur),
               fill=TEXT if cur else MUTED, anchor="mm")
        y += 56
    d.text((70, 1140), "1:42", font=F(20), fill=MUTED, anchor="mm")
    progress(d, 130, 1140, W-260)
    d.text((W-70, 1140), "4:29", font=F(20), fill=MUTED, anchor="mm")
    d.text((90, 1280), "随机", font=F(21), fill=MUTED, anchor="mm")
    skip_btn(d, 220, 1280, 34, -1); play_btn(d, W/2, 1280, 52); skip_btn(d, W-220, 1280, 34, 1)
    d.text((W-90, 1280), "循环", font=F(21), fill=MUTED, anchor="mm")
    d.text((W/2, 1386), "FLAC 无损 · 夸克串流 · 不占本地空间", font=F(19), fill=MUTED, anchor="mm")
    img.save(f"{OUT}/mockup-playing{SUF}.png")

if __name__ == "__main__":
    windows()
    mobile("mockup-android.png", "威软音乐", "安卓版 · 曲库")
    mobile("mockup-harmony.png", "威软音乐", "鸿蒙版 · 曲库")
    playing()
    print("done")
