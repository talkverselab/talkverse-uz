#!/usr/bin/env python3
"""앱 아이콘 「Uz」 — 베트남어앱 아이콘(연두 바탕 + 검은 말풍선 + 흰 「Vt」)에서 글자만 바꾼다(사용자 결정 2026-12-25).
  python3 tools/make_icon_uz.py            # assets/icon/uz_icon.png · uz_icon_fg.png
그다음 dart run flutter_launcher_icons → ios/Runner.xcodeproj/project.pbxproj 는 git checkout(번들 ID 가 망가짐).
원본 = git 이력의 assets/icon/vi_icon*.png(1c599f6)."""
import io, os, subprocess
from PIL import Image, ImageDraw, ImageFont
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT = '/System/Library/Fonts/Supplemental/Arial Black.ttf'
for name in ('icon', 'icon_fg'):
    m = Image.open(io.BytesIO(subprocess.run(['git', 'show', f'1c599f6:assets/icon/vi_{name}.png'], cwd=R, capture_output=True, check=True).stdout)).convert('RGBA')
    # 흰 글자 칸 찾기 — 말풍선 안의 밝은 점
    ink = (35, 35, 35, 255)
    box = m.crop((250, 200, 780, 620)).convert('L').point(lambda v: 255 if v > 120 else 0).getbbox()
    x0, y0, x1, y1 = box[0] + 250, box[1] + 200, box[2] + 250, box[3] + 200
    d = ImageDraw.Draw(m)
    d.rectangle((x0 - 6, y0 - 6, x1 + 6, y1 + 6), fill=ink)
    size = 100
    while True:
        f = ImageFont.truetype(FONT, size + 2)
        b = d.textbbox((0, 0), 'Uz', font=f)
        if b[3] - b[1] > y1 - y0 or b[2] - b[0] > x1 - x0: break
        size += 2
    f = ImageFont.truetype(FONT, size); b = d.textbbox((0, 0), 'Uz', font=f)
    d.text(((x0 + x1) / 2 - (b[0] + b[2]) / 2, (y0 + y1) / 2 - (b[1] + b[3]) / 2), 'Uz', font=f, fill=(255, 255, 250, 255))
    m.save(f'{R}/assets/icon/uz_{name}.png'); print(name, box, ink, size)
