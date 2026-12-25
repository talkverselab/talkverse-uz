#!/usr/bin/env python3
"""화면 열람 기록의 화면 목록을 tool/usage_catalog.json 으로 내보낸다(USAGE_LOG.md §앱 5, 2026-11-28).
  python3 tools/usage_catalog_uz.py [빌드 번호]
화면 ID 와 tier 는 앱과 같은 기준이어야 한다 — lib/services/usage.dart(ID) · lib/account/locks.dart(잠금).
  회화: 편 id. 유료 = 편 파일에 free 가 없는 편.
회화가 늘거나 잠금 범위가 바뀌면 다시 내보내고 uk 세션에 알린다(올리기는 uk)."""
import json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = f'{R}/assets/data'
J = lambda p: json.load(open(f'{A}/{p}', encoding='utf-8'))
pages = []
add = lambda page, tier, title: pages.append({'page': page, 'tier': tier, 'title': title})

for rel in J('dialogues/south/index.json')['episodes']:
    e = J(f'dialogues/south/{rel}')
    add(e['id'], 'free' if e.get('free') else 'pro', e.get('title_ko') or e.get('title') or e['id'])   # 편 파일의 free(2026-12-02: L1 절반 · L2·L3·L4 여행 다섯 편씩)
ok = re.compile(r'^[\w./:#-]{1,120}$', re.A)
bad = [p['page'] for p in pages if not ok.match(p['page'])]
assert not bad, bad
assert len({p['page'] for p in pages}) == len(pages), '겹치는 화면 ID'
out = {'pages': pages}
if len(sys.argv) > 1:
    out = {'build': int(sys.argv[1]), **out}
os.makedirs(f'{R}/tool', exist_ok=True)
json.dump(out, open(f'{R}/tool/usage_catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('화면', len(pages), {t: sum(p['tier'] == t for p in pages) for t in ('free', 'pro')})
