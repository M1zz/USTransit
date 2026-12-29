#!/usr/bin/env python3
"""앱 아이콘: 길찾기 시리즈와 같은 열차 정면. 색과 앞 유리창만 이 나라 것.
남색 바탕(#0A3161). 유리창은 흰 별, 표시판과 전조등은 빨강(#B31942): 성조기를 떠올리게

  python3 scripts/make_app_icon.py

열차 모양은 일본길찾기 · KORA 와 같다. 모양을 고치면 시리즈 전부를 같이 고친다.
국기를 그대로 옮기지 않는다: 떠올리게만 한다.
"""
import math
import pathlib
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[1]
S = 4
N = 1024 * S
TOP = (16, 58, 112)
BOTTOM = (6, 30, 66)
LAMP = (179, 25, 66)
SIGN = (179, 25, 66)
WHITE = (255, 255, 255)
# 앞 유리창
WX, WY, WW, WH = 330, 304, 364, 216


def s(*v):
    return [round(x * S) for x in v]


def flag(d):
    """유리창 안 그림. 좌표는 유리창 왼쪽 위가 (0, 0), 크기 WW x WH."""
    d.rectangle(s(0, 0, WW, WH), fill=(10, 49, 97))
    # 남색 바탕에 흰 별: 다섯, 넷, 다섯
    for row, count in enumerate((5, 4, 5)):
        for i in range(count):
            cx = WW * (i + 1) / (count + 1) if count == 5 else WW * (i + 1.5) / 6
            cy = WH * (row + 1) / 4
            pts = []
            for k in range(10):
                r = 23 if k % 2 == 0 else 9.5
                a = -math.pi / 2 + k * math.pi / 5
                pts += s(cx + r * math.cos(a), cy + r * math.sin(a))
            d.polygon(pts, fill=WHITE)


def main():
    img = Image.new("RGB", (N, N))
    d = ImageDraw.Draw(img)
    for y in range(N):
        t = y / (N - 1)
        d.line([(0, y), (N, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(TOP, BOTTOM)))
    d.rounded_rectangle(s(272, 176, 752, 760), radius=120 * S, fill=WHITE)
    d.rounded_rectangle(s(402, 222, 622, 262), radius=20 * S, fill=SIGN)
    window = Image.new("RGB", (WW * S, WH * S))
    flag(ImageDraw.Draw(window))
    mask = Image.new("L", window.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, WW * S - 1, WH * S - 1], radius=48 * S, fill=255)
    img.paste(window, (WX * S, WY * S), mask)
    for cx in (392, 632):
        d.ellipse(s(cx - 38, 610, cx + 38, 686), fill=LAMP)
    for x0, x1 in ((392, 330), (632, 694)):
        d.line(s(x0, 740, x1, 852), fill=WHITE, width=44 * S)
        d.ellipse(s(x1 - 22, 830, x1 + 22, 874), fill=WHITE)
    d.rounded_rectangle(s(232, 852, 792, 892), radius=20 * S, fill=WHITE)
    out = ROOT / "USTransit/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
    img.resize((1024, 1024), Image.LANCZOS).save(out)
    print(out)


if __name__ == "__main__":
    main()
