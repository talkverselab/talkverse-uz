#!/usr/bin/env python3
"""확정본(data/newconv/review/<단계>.txt)을 앱 편 파일로 — assets/data/dialogues/south/<L?>/<분야>/<id>.json + index.json.
  python3 tools/newconv/to_app.py
· 폴더 이름 south 는 베트남어앱에서 옮긴 코드가 읽는 자리(방언 뜻 없음). 편 순서 = 확정본 순서.
· 무료 = L1 앞 절반, L2 부터 다섯 편씩(NOTICES 12-03). cliff = 단계.
· rd(한글 독음)는 규칙으로 만든다(hangul()) — o 어 · oʻ 오 · q ㅋ · x/h ㅎ, 받침은 n m ng l 만, 나머지 끝소리는 「으」를 붙임.
· lemmas 는 비워 둔다(낱말 뜻 목록이 앱에 들어간 뒤 채움).
"""
import json, os, re, glob, shutil
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = f'{R}/assets/data/dialogues/south'
# 편 → (분야 폴더, 장소 이름, B 성별)
META = {
 'l1_sh_01': ('life', '집', 'f'), 'l1_sh_02': ('friends', '시장', 'm'), 'l1_sh_03': ('travel', '길', 'm'), 'l1_sh_04': ('friends', '모임', 'f'),
 'l1_sh_05': ('travel', '택시', 'm'), 'l1_sh_06': ('friends', '길', 'f'), 'l1_sh_07': ('travel', '여행', 'm'), 'l1_sh_08': ('friends', '전화', 'm'),
 'l1_sh_09': ('life', '전화', 'f'), 'l1_sh_10': ('friends', '찻집', 'm'), 'l1_sh_11': ('love', '카페', 'm'), 'l1_sh_12': ('life', '시장', 'f'),
 'l1_sh_13': ('life', '찻집', 'm'), 'l1_sh_14': ('life', '가게', 'f'), 'l1_sh_15': ('work', '회사', 'm'), 'l1_sh_16': ('travel', '여행', 'f'),
 'l1_sh_17': ('friends', '공원', 'f'), 'l1_sh_18': ('life', '공원', 'm'), 'l1_sh_19': ('work', '카페', 'm'), 'l1_sh_20': ('work', '학교', 'f'),
}
FREE = {'L1': None, 'L2': 5, 'L3': 5}   # None = 절반

V = {'a': 0, 'e': 5, 'i': 20, 'o': 4, 'oʻ': 8, 'u': 13}                       # ㅏ ㅔ ㅣ ㅓ ㅗ ㅜ
YV = {'a': 2, 'e': 7, 'i': 20, 'o': 6, 'oʻ': 12, 'u': 17}                     # ㅑ ㅖ ㅣ ㅕ ㅛ ㅠ
C = {'b': 7, 'd': 3, 'f': 17, 'g': 0, 'gʻ': 0, 'h': 18, 'x': 18, 'j': 12, 'k': 15, 'q': 15, 'l': 5, 'm': 6, 'n': 2, 'p': 17,
     'r': 5, 's': 9, 't': 16, 'v': 7, 'z': 12, 'sh': 9, 'ch': 14, 'ts': 14, 'w': 11}
CODA = {'n': 4, 'm': 16, 'ng': 21, 'l': 8}
EU, I = 18, 20


def syl(on, v, coda=0):
    return chr(0xAC00 + (on * 21 + v) * 28 + coda)


def phon(w):
    w = w.lower().replace('ʼ', '').replace("'", '')
    out, i = [], 0
    while i < len(w):
        for n in (2, 1):
            p = w[i:i + n]
            if p == 'ng' and w[i + 2:i + 3] == 'ʻ': continue   # ngʻ = n + gʻ (qoʻngʻiroq)
            if n == 2 and p in ('oʻ', 'gʻ', 'sh', 'ch', 'ng', 'ts') or n == 1 and (p in V or p in C or p == 'y'):
                # 'ng' 뒤에 모음이 오고 n+g 로 갈리는 말은 드물어 한 소리로 본다
                out.append(p); i += n; break
        else:
            out.append(w[i]); i += 1
    return out


def hangul_word(w):
    ph, out, i = phon(w), [], 0
    isv = lambda k: 0 <= k < len(ph) and ph[k] in V
    while i < len(ph):
        p = ph[i]
        if p in V or p == 'y' or p in C or p == 'ng':
            on, yv = 11, False
            if p == 'ng':
                if out: out[-1] = out[-1][:-1] + (21,) if len(out[-1]) == 3 and out[-1][2] == 0 else out[-1]
                if isv(i + 1): on = 0   # ng + 모음 → 받침 ㅇ + ㄱ
                else: i += 1; continue
                i += 1; p = ph[i]
            elif p in C:
                if not (isv(i + 1) or (i + 1 < len(ph) and ph[i + 1] == 'y' and isv(i + 2))):
                    if p in CODA and out and out[-1][2] == 0:
                        out[-1] = (out[-1][0], out[-1][1], CODA[p])
                    else:
                        out.append((C[p], I if p in ('sh', 'ch', 'j') else EU, 0))
                    i += 1; continue
                if p == 'l' and out and out[-1][2] == 0: out[-1] = (out[-1][0], out[-1][1], 8)
                on = C[p]; i += 1; p = ph[i]
            if p == 'y':
                if isv(i + 1): yv = True; i += 1; p = ph[i]
                else: out.append((11, I, 0)); i += 1; continue
            v = (YV if yv else V)[p]
            if on == 9 and ph[i - 1 - yv] == 'sh' and not yv: v = {0: 2, 5: 7, 20: 20, 4: 6, 8: 12, 13: 17}[v]   # sh + 모음 → 샤 셰 시 셔 쇼 슈
            out.append((on, v, 0)); i += 1
        else:
            out.append(p); i += 1
    return ''.join(syl(*x) if isinstance(x, tuple) else x for x in out)


def hangul(s):
    return re.sub(r"[A-Za-zʻʼ']+", lambda m: hangul_word(m.group(0)), s.replace('{name}', '\0')).replace('\0', '{name}')


def episodes(path):
    eps, cur = [], None
    for l in open(path, encoding='utf-8'):
        l = l.rstrip('\n')
        if not l or l.startswith('#'): continue
        if l.startswith('@'):
            i, b, title, scene = l[1:].split('|'); cur = {'id': i, 'b': b, 'title': title, 'scene': scene, 'turns': [], 'expr': []}; eps.append(cur)
        elif l.startswith('+|'):
            _, uz, ko, use = l.split('|'); cur['expr'].append({'tl': uz, 'ko': ko, 'use': use})
        else:
            s, uz, ko = l.split('|')[:3]; cur['turns'].append((s, uz, ko))
    return eps


def written_by():
    """편마다 글쓴이(NOTICES da7bf34e) — c = 밑글 그대로 · cg = 밑글 + 바꿔쓰기 모델. 학습셋(data/train/paraphrase/uz.jsonl)의 줄 출처로 정한다. 기록이 없으면 '?'."""
    by = {}
    try:
        for l in open(f'{R}/data/train/paraphrase/uz.jsonl', encoding='utf-8'):
            r = json.loads(l); by.setdefault(r['dialogue'], set()).add(r['source'])
    except FileNotFoundError:
        pass
    return {k: 'cg' if v & {'g', 'gc'} else 'c' for k, v in by.items()}


if __name__ == '__main__':
    WB = written_by()
    shutil.rmtree(OUT, ignore_errors=True)
    index = []
    for path in sorted(glob.glob(f'{R}/data/newconv/review/l*.txt')):
        lv = os.path.basename(path)[:2].upper()
        eps = episodes(path)
        nfree = FREE.get(lv) or len(eps) // 2
        for k, e in enumerate(eps):
            dom, place, g = META[e['id']]
            j = {'id': e['id'], 'cliff': lv, 'variant': 'south', 'place': place, 'domain': [dom], 'title': e['title'], 'scene': e['scene'],
                 'speakers': {'A': '{name}', 'B': e['b']}, 'register': 'polite', 'free': k < nfree, 'written_by': WB.get(e['id'], '?'),
                 'expressions': [x['tl'] for x in e['expr']], 'expression_notes': e['expr'], 'b_gender': 'female' if g == 'f' else 'male',
                 'turns': [{'num': n, 'speaker': s, 'tl': uz, 'rd': hangul(uz), 'ko': ko, 'twist': False, 'lemmas': []} for n, (s, uz, ko) in enumerate(e['turns'], 1)]}
            rel = f'{lv}/{dom}/{e["id"]}.json'
            os.makedirs(os.path.dirname(f'{OUT}/{rel}'), exist_ok=True)
            json.dump(j, open(f'{OUT}/{rel}', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            index.append(rel)
    # 토크버스 필수 회화(review/tv.txt) — L1 맨 앞, 편 파일의 series 태그로 앱이 맨 위 줄·★ 필수 뱃지(07ba9f2). 전부 무료.
    # 분야·장소·B 성별은 편 머리 다음의 「# B성별 m · 분야 life · 장소 수리점」 줄에서 읽는다(분야는 옛 앱 판이 아는 주제라 그 판에서도 깨지지 않음).
    tvp = f'{R}/data/newconv/review/tv.txt'
    if os.path.exists(tvp):
        tvm = {m[0]: m[1:] for m in re.findall(r'(?m)^@(tv_\d+)\|[^\n]*\n(?:#[^\n]*\n)*?# B성별 (\w) · 분야 (\w+) · 장소 (\S+)', open(tvp, encoding='utf-8').read())}
        tv = []
        for e in episodes(tvp):
            g, dom, place = tvm[e['id']]
            n = len(e['turns'])
            j = {'id': e['id'], 'cliff': 'L1', 'variant': 'south', 'place': place, 'domain': [dom], 'title': e['title'], 'scene': e['scene'],
                 'speakers': {'A': '{name}', 'B': e['b']}, 'register': 'polite', 'free': True, 'series': '토크버스 필수 회화', 'written_by': 'c',
                 'expressions': [x['tl'] for x in e['expr']], 'expression_notes': e['expr'], 'b_gender': 'female' if g == 'f' else 'male',
                 'turns': [{'num': k, 'speaker': s, 'tl': uz, 'rd': hangul(uz), 'ko': ko, 'twist': k == n, 'lemmas': []} for k, (s, uz, ko) in enumerate(e['turns'], 1)]}
            rel = f'L1/{dom}/{e["id"]}.json'
            os.makedirs(os.path.dirname(f'{OUT}/{rel}'), exist_ok=True)
            json.dump(j, open(f'{OUT}/{rel}', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            tv.append(rel)
        index = tv + index
    json.dump({'episodes': index}, open(f'{OUT}/index.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(len(index), '편')
