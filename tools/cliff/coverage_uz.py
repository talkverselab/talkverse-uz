#!/usr/bin/env python3
"""회화 커버률 — 절벽 구간별로 「구간 낱말 중 회화에 나온 수 ÷ 구간 낱말 수」(기본형·접사 토큰, uk 전달 12-03 NOTICES 3f9a82f5).
  python3 tools/cliff/coverage_uz.py <말뭉치 폴더> [회화 파일 …]     (기본: data/newconv/review/l1.txt, 없는 편은 draft/l1.txt)
구간 = 구어·웹 반반(balanced) 순위의 R1~R4 끝 + 1,000위(사용자 결정 2026-12-03: 가르치는 낱말 = 상위 1,000위, 밖의 낱말은 회화에 나오면 추가). 결과는 data/cliff/coverage.json, 안 나온 낱말은 구간별 missing.
"""
import json, re, sys
from collections import Counter
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import cliff_uz as C

R = Path(__file__).resolve().parents[2]


def dialogue_lines(paths):
    eps = {}
    for p in paths:
        cur = None
        for l in open(p, encoding='utf-8'):
            l = l.rstrip('\n')
            if l.startswith('@'):
                cur = l[1:].split('|')[0]
                if cur in eps:
                    cur = None  # 앞 파일(검토본)이 이미 가진 편
                else:
                    eps[cur] = []
            elif cur and l[:2] in ('A|', 'B|'):
                eps[cur].append(l.split('|')[1])
    return eps


def main(src, paths):
    sp, web = C.load(src, 'spoken'), C.load(src, 'web')
    surf = Counter(w for l in sp for w in C.words(l)); web_c = Counter(w for l in web for w in C.words(l))
    allc = surf + web_c
    seg = C.build_seg({w: f for w, f in allc.items() if f >= 3})
    tok = {'spoken': Counter(), 'web': Counter()}
    for k, c in (('spoken', surf), ('web', web_c)):
        for w, f in c.items():
            for t in C.lemma_tokens(w, seg):
                tok[k][t] += f
    wgt = sum(tok['web'].values()) / sum(tok['spoken'].values())
    bal = Counter({t: f * wgt for t, f in tok['spoken'].items()}); bal.update(tok['web'])
    rows, ends, _, _ = C.cliff(bal)
    rank = {t: r for r, t, _, _ in rows}
    # 구간 이름(2026-12-03 uk 공지 4ce197d8: L0A·L0B 를 L0 하나로) — L0 = 60%까지, L1 70%, L2 80%, L3 = 가르치는 끝 1,000위
    cuts = [('L0', 1, ends['R2']), ('L1', ends['R2'] + 1, ends['R3']), ('L2', ends['R3'] + 1, ends['R4']), ('L3', ends['R4'] + 1, 1000)]
    eps = dialogue_lines(paths)
    seen, per_ep = set(), {}
    for e, lines in eps.items():
        ts = set()
        for l in lines:
            n = C.norm(l.replace('{name}', ' '))
            for w in C.words(n):
                ts.update(t for t in C.lemma_tokens(w, seg) if t)
        per_ep[e] = sorted(ts); seen |= ts
    bands = []
    for name, a, b in cuts:
        words = [t for r, t, _, _ in rows[a - 1:b]]
        hit = [t for t in words if t in seen]
        bands.append({'band': name, 'ranks': [a, b], 'size': len(words), 'hit': len(hit),
                      'pct': round(100 * len(hit) / len(words), 1) if words else 0,
                      'missing': [t for t in words if t not in seen]})
    out = {'episodes': len(eps), 'cliff_ends': ends, 'bands': bands,
           'outside_1000': sorted(t for t in seen if rank.get(t, 10**9) > 1000)}
    (R / 'data/cliff').mkdir(parents=True, exist_ok=True)
    json.dump(out, open(R / 'data/cliff/coverage.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    for b in bands:
        print(f"{b['band']:<7} {b['ranks'][0]:>4}–{b['ranks'][1]:<5} {b['hit']:>4}/{b['size']:<4} {b['pct']}%")
    print('편', len(eps), '· 1,000위 밖 낱말', len(out['outside_1000']))


if __name__ == '__main__':
    a = sys.argv[1:]
    main(a[0], a[1:] or [str(R / 'data/newconv/review/l1.txt'), str(R / 'data/newconv/draft/l1.txt')])
