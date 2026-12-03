#!/usr/bin/env python3
"""우즈베크어 절벽구간 산출 — 카자흐어·몽골어앱과 같은 방식(누적 55·60·70·80% 에 처음 닿는 순위 = R1~R4 끝).

  python3 tools/corpus/cliff_uz.py <말뭉치 폴더> <출력 폴더>

- 말뭉치(사용자 결정 2026-12-03 「섞자」): 구어 = 강연·교육 영상 자막(약 12만 낱말), 웹 = 웹 문장(수백만 낱말).
  공개 저장소라 제공처 이름은 적지 않는다. 폴더 안 spoken_*.txt.gz · web_*.txt.gz 를 읽는다.
  섞는 법 두 가지를 다 낸다: plain(그냥 합침) · balanced(구어와 웹이 토큰 수로 반반이 되게 구어에 가중치).
- 표기: 라틴 문자. 우즈베크 키릴 줄(ў қ ғ ҳ 가 있는 줄)은 라틴으로 옮기고, 그 밖의 키릴 줄(러시아어)은 뺀다.
  oʻ gʻ 의 여러 따옴표(' ` ‘ ’ ʼ)는 ʻ(U+02BB)로, 끊는 소리는 ʼ(U+02BC)로 맞춘다.
- 단위: 낱말 = 기본형 하나(동사는 사전형 -moq) + 굴절 접사 하나하나(복수·소유·격·부정·시제·인칭·의문 등)를 각각 한 토큰(카자흐어와 같은 뜻).
  형태소 분석기는 외부 패키지 대신 규칙으로: 끝에서 접사를 떼되, 남은 줄기가 말뭉치에 홀로 3번 이상 나온 낱말일 때만 뗀다.
  분석 오류가 있다(동음 어미, 불규칙 줄기) — 순위표 위쪽은 사람이 한 번 본다.
출력: uz_full_<mix>.csv(token,freq,kind) · uz_top2500_<mix>.csv(rank,token,kind,freq,cum_pct) · uz_cliff_summary.json
"""
import csv, gzip, json, re, sys
from collections import Counter
from pathlib import Path

CYR_UZ = re.compile(r'[ўқғҳЎҚҒҲ]')
CYR = re.compile(r'[А-Яа-яЁё]')
T = {'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e', 'ё': 'yo', 'ж': 'j', 'з': 'z', 'и': 'i', 'й': 'y', 'к': 'k', 'л': 'l',
     'м': 'm', 'н': 'n', 'о': 'o', 'п': 'p', 'р': 'r', 'с': 's', 'т': 't', 'у': 'u', 'ф': 'f', 'х': 'x', 'ц': 'ts', 'ч': 'ch', 'ш': 'sh',
     'щ': 'sh', 'ъ': 'ʼ', 'ы': 'i', 'ь': '', 'э': 'e', 'ю': 'yu', 'я': 'ya', 'ў': 'oʻ', 'қ': 'q', 'ғ': 'gʻ', 'ҳ': 'h'}


def cyr2lat(s):
    out = []
    for i, ch in enumerate(s):
        lo = ch.lower()
        if lo == 'е' and (i == 0 or not s[i - 1].isalpha() or s[i - 1].lower() in 'аеёиоуўэюяъь'):
            r = 'ye'
        else:
            r = T.get(lo, ch)
        out.append(r.capitalize() if ch.isupper() and r else r)
    return ''.join(out)


APOS = "'`‘’ʼʻ´"
APO_OG = re.compile(r'([oOgG])[' + APOS + r']')
APO_REST = re.compile(r'[' + APOS + r']')
WORD = re.compile(r"[a-zʻʼ]+")


PAREN = re.compile(r'\([^)]*\)|\[[^\]]*\]|♪')


def norm(line):
    line = PAREN.sub(' ', line)
    if CYR.search(line):
        if not CYR_UZ.search(line):
            return None
        line = cyr2lat(line)
    line = APO_OG.sub(lambda m: m.group(1) + 'ʻ', line)
    line = APO_REST.sub(lambda m: m.group(0) if m.group(0) == 'ʻ' else 'ʼ', line)
    return line.lower()


def words(line):
    for w in WORD.findall(line):
        w = w.strip('ʼ')
        if len(w) >= 1 and not w.startswith('ʻ'):
            yield w


# 접사: (겉모양, 표시, 갈래) — 갈래 V 는 동사 접사(떼면 줄기를 -moq 사전형으로), N 은 명사류, P 는 둘 다.
SUF = [
    ('moqchi', '-moqchi (의도)', 'V'), ('yapti', '-yap (진행)', 'V'), ('yap', '-yap (진행)', 'V'), ('ayap', '-yap (진행)', 'V'),
    ('yotgan', '-yotgan (진행 분사)', 'V'), ('ayotgan', '-yotgan (진행 분사)', 'V'), ('yotib', '-yotib (진행 부동사)', 'V'),
    ('gani', '-gani (목적)', 'V'), ('gan', '-gan (과거 분사)', 'V'), ('kan', '-gan (과거 분사)', 'V'), ('qan', '-gan (과거 분사)', 'V'),
    ('adigan', '-adigan (미래 분사)', 'V'), ('ydigan', '-adigan (미래 분사)', 'V'), ('adi', '-adi (현재·미래)', 'V'), ('ydi', '-adi (현재·미래)', 'V'),
    ('ishi', '-ishi (동명사+소유)', 'V'), ('ish', '-ish (동명사)', 'V'),
    ('ib', '-ib (부동사)', 'V'), ('masdan', '-masdan (부정 부동사)', 'V'), ('mas', '-mas (부정 미래)', 'V'),
    ('sangiz', '-sa (조건)', 'V'), ('sang', '-sa (조건)', 'V'), ('sam', '-sa (조건)', 'V'), ('sa', '-sa (조건)', 'V'),
    ('ylik', '-aylik (청유)', 'V'), ('aylik', '-aylik (청유)', 'V'), ('ay', '-ay (1인칭 의지)', 'V'), ('ing', '-ing (명령 존대)', 'P'),
    ('ingiz', '-ingiz (소유 2존대)', 'N'), ('ngiz', '-ingiz (소유 2존대)', 'N'), ('imiz', '-imiz (소유 1복)', 'N'), ('miz', '-miz (인칭·소유 1복)', 'P'),
    ('siz', '-siz (인칭 2존대)', 'V'), ('man', '-man (인칭 1)', 'V'), ('san', '-san (인칭 2)', 'V'),
    ('dingiz', '-di (과거)', 'V'), ('dilar', '-di (과거)', 'V'), ('dim', '-di (과거)', 'V'), ('ding', '-di (과거)', 'V'), ('dik', '-di (과거)', 'V'),
    ('di', '-di (과거)', 'V'), ('ti', '-di (과거)', 'V'),
    ('lar', '-lar (복수)', 'N'),
    ('ning', '-ning (속격)', 'N'), ('dagi', '-dagi (처소 형용)', 'N'), ('dan', '-dan (탈격)', 'N'), ('gacha', '-gacha (까지)', 'N'),
    ('ga', '-ga (여격)', 'N'), ('ka', '-ga (여격)', 'N'), ('qa', '-ga (여격)', 'N'), ('da', '-da (처격)', 'N'), ('ni', '-ni (대격)', 'N'),
    ('im', '-im (소유 1)', 'N'), ('ng', '-ing (소유 2)', 'N'), ('si', '-i (소유 3)', 'N'), ('i', '-i (소유 3)', 'N'), ('m', '-im (소유 1)', 'N'),
    ('ar', '-ar (현재·미래 분사)', 'V'), ('r', '-ar (현재·미래 분사)', 'V'), ('a', '-a (현재 어간)', 'V'), ('y', '-a (현재 어간)', 'V'),
    ('sh', '-ish (동명사)', 'V'), ('b', '-ib (부동사)', 'V'),
    ('ma', '-ma (부정)', 'V'), ('mi', '-mi (의문)', 'P'), ('chi', '-chi (되묻기)', 'P'), ('ku', '-ku (강조)', 'P'),
]
SUF.sort(key=lambda x: -len(x[0]))
MIN_STEM = 2
VOW = set('aeiouʻ')  # oʻ 의 ʻ 도 모음 끝으로 본다
# 모음 뒤에만 붙는 꼴 / 자음 뒤에만 붙는 꼴
AFTER_V = {'m', 'ng', 'si', 'miz', 'ngiz', 'ylik', 'ydi', 'ydigan', 'y', 'r', 'sh', 'b'}
AFTER_C = {'im', 'ing', 'i', 'imiz', 'ingiz', 'aylik', 'adi', 'adigan', 'ib', 'ish', 'ishi', 'ayap', 'ayotgan', 'ar', 'a'}
VONLY = {'ar', 'r', 'a', 'y', 'sh', 'b'}  # 동사 줄기 뒤에서만 뗀다
# 접사처럼 끝나지만 통째로 한 낱말인 흔한 말
PROTECT = {'nima', 'yoki', 'boshqa', 'odam', 'hamma', 'emas', 'kerak', 'bilan', 'uchun', 'balki', 'endi', 'hali', 'yana', 'kimdir',
           'nimadir', 'qanday', 'shunday', 'bunday', 'ammo', 'lekin', 'faqat', 'agar', 'chunki', 'hamda', 'ozgina', 'kecha', 'ertaga',
           'bugun', 'hozir', 'doim', 'yaxshi', 'katta', 'kichik', 'bola', 'ona', 'ota', 'aka', 'opa', 'uka', 'dada', 'oyi', 'mana',
           'ana', 'xuddi', 'albatta', 'kabi', 'qadar', 'tashqari', 'ichida', 'orqali', 'haqida', 'xursand', 'tayyor', 'mumkin', 'deyarli', 'tizim', 'qism', 'unga', 'undan', 'uning', 'yordam', 'yomon', 'oʻzi', 'oʻzim'}
RATIO = 0.1  # 뗀 줄기가 원래 낱말의 1/10 보다 드물면 떼지 않는다(odam → oda+m 같은 오분석 막기)


VSIG = ('di', 'gan', 'adi', 'ydi', 'ib', 'ish', 'yap', 'moq', 'sa', 'ma', 'yapti', 'moqchi', 'sh', 'b', 'gani', 'yotgan')


def verb_stems(lex):
    """동사 어미 서로 다른 3가지 이상과 함께 나오는 줄기 = 동사 줄기."""
    seen = {}
    for w in lex:
        for e in VSIG:
            if w.endswith(e) and len(w) - len(e) >= MIN_STEM:
                seen.setdefault(w[:-len(e)], set()).add(e)
    vs = {st for st, es in seen.items() if len(es) >= 3 and st not in PROTECT and (len(st) >= 3 or st in ('de', 'ye'))}
    # oʻq·oʻqi 처럼 둘 다 잡히면 모음으로 끝나는 쪽(oʻqi)이 진짜 줄기
    # 단 boʻl·boʻla 처럼 -a 만 붙은 쪽은 현재 어간(boʻla+di)이므로 짧은 쪽(boʻl)이 줄기
    return {st for st in vs if not (st[-1] == 'a' and st[:-1] in vs)
            and not any(st + v in vs for v in 'eiou')}


def build_seg(lex):
    memo = {}
    vst = verb_stems(lex)

    def seg(w, depth=0):
        """w → (줄기, [접사…]). 한 겹 떼어 남은 것이 말뭉치 낱말(빈도 3↑, 원래 낱말의 1/10↑)이거나 동사 줄기이면 뗀다.
        남은 것이 홀로 안 나와도 거듭 떼어 끝 줄기가 사전에 있으면 뗀다(ketyapman → ket+yap+man)."""
        if w in memo:
            return memo[w]
        best = (w, [])
        if depth < 6 and w not in PROTECT:
            for s, lab, kind in SUF:
                if not w.endswith(s) or len(w) - len(s) < MIN_STEM:
                    continue
                rest = w[:-len(s)]
                v = rest[-1] in VOW
                if (s in AFTER_V and not v) or (s in AFTER_C and v):
                    continue
                ok_v = kind in 'VP' and rest in vst
                if s in VONLY and not ok_v:
                    continue
                direct = ok_v or (rest in lex and lex[rest] >= RATIO * lex.get(w, 0))
                stem, sufs = seg(rest, depth + 1)
                chain = bool(sufs) and (stem in vst or lex.get(stem, 0) >= 50) and rest not in lex
                if direct or chain:
                    best = (stem, sufs + [(lab, kind)])
                    break
        memo[w] = best
        return best
    seg.vst = vst
    return seg


PARTICLE = {'ni': '-ni (대격)', 'ga': '-ga (여격)', 'da': '-da (처격)', 'dan': '-dan (탈격)', 'mi': '-mi (의문)', 'ku': '-ku (강조)',
            'chi': '-chi (되묻기)', 'u': None}
KEEP1 = {'u', 'e'}  # 한 글자 낱말 중 남길 것(u 그·그녀, e 에이)
NOISE2 = {'ta', 'ya', 'ka', 'so', 'in', 'no', 've', 'un', 'ne', 'ra', 'la', 'ma', 'na', 'sa', 'ay', 'qis', 'tiz', 'un'}


# 규칙으로 못 잡은 것 손으로(v1 순위표 위쪽을 보고 고침)
FIX = {'un': 'u', 'olamoq': 'olmoq', 'oʻzmoq': 'oʻz', 'chimoq': '-chi (되묻기)', 'ola': 'olmoq', 'oʻqmoq': 'oʻqimoq', 'hudmoq': 'xuddi', 'huddi': 'xuddi', 'hayomoq': 'hayot', 'qil': 'qilmoq', 'ber': 'bermoq', 'ermoq': 'emoq'}


def lemma_tokens(w, seg):
    return [FIX.get(t, t) for t in _lemma_tokens(w, seg)]


def _lemma_tokens(w, seg):
    if w in PARTICLE and PARTICLE[w]:
        return [PARTICLE[w]]
    if (len(w) == 1 and w not in KEEP1) or w in NOISE2:
        return []
    if w.endswith('moq') and w[:-3] in seg.vst:
        return [w]
    stem, sufs = seg(w)
    if not sufs and stem in seg.vst and stem not in PROTECT:
        return [stem + 'moq']  # 맨 줄기 = 명령형
    if any(k == 'V' for _, k in sufs):
        lem = stem + 'moq'
    else:
        lem = stem
    return [lem] + [lab for lab, _ in sufs]


def load(folder, prefix):
    lines = []
    for f in sorted(Path(folder).glob(prefix + '_*.txt.gz')):
        for l in gzip.open(f, 'rt', encoding='utf-8', errors='replace'):
            n = norm(l.strip())
            if n:
                lines.append(n)
    return lines


def cliff(counter):
    total = sum(counter.values())
    rows, cum, ends = [], 0, {}
    for r, (tok, f) in enumerate(counter.most_common(), 1):
        cum += f
        pct = 100 * cum / total
        rows.append((r, tok, f, round(pct, 2)))
        for k, th in (('R1', 55), ('R2', 60), ('R3', 70), ('R4', 80)):
            if k not in ends and pct >= th:
                ends[k] = r
    cov = {n: rows[n - 1][3] for n in (1500, 2500) if len(rows) >= n}
    return rows, ends, cov, total


def main(src, out):
    out = Path(out); out.mkdir(parents=True, exist_ok=True)
    sp, web = load(src, 'spoken'), load(src, 'web')
    surf = {'spoken': Counter(w for l in sp for w in words(l)), 'web': Counter(w for l in web for w in words(l))}
    allc = surf['spoken'] + surf['web']
    lex = {w: f for w, f in allc.items() if f >= 3}
    seg = build_seg(lex)
    toks = {}
    for k, c in surf.items():
        tc = Counter()
        for w, f in c.items():
            for t in lemma_tokens(w, seg):
                tc[t] += f
        toks[k] = tc
    ns, nw = sum(toks['spoken'].values()), sum(toks['web'].values())
    mixes = {'plain': toks['spoken'] + toks['web'], 'spoken': toks['spoken'], 'web': toks['web']}
    wgt = nw / ns if ns else 1
    bal = Counter({t: f * wgt for t, f in toks['spoken'].items()}); bal.update(toks['web'])
    mixes['balanced'] = bal
    summary = {'surface_words': {'spoken': sum(surf['spoken'].values()), 'web': sum(surf['web'].values())},
               'tokens': {'spoken': ns, 'web': nw}, 'balanced_spoken_weight': round(wgt, 2), 'mixes': {}}
    kind = lambda t: 'SUFF' if t.startswith('-') else ('VERB' if t.endswith('moq') else 'WORD')
    for name, c in mixes.items():
        rows, ends, cov, total = cliff(c)
        if not total:
            continue
        summary['mixes'][name] = {'R': ends, 'coverage_at': cov, 'types': len(rows),
                                  'suffix_share_pct': round(100 * sum(f for t, f in c.items() if t.startswith('-')) / total, 1)}
        with open(out / f'uz_top2500_{name}.csv', 'w', newline='', encoding='utf-8') as fh:
            w = csv.writer(fh); w.writerow(['rank', 'token', 'kind', 'freq', 'cum_pct'])
            for r, t, f, p in rows[:2500]:
                w.writerow([r, t, kind(t), round(f, 1), p])
    json.dump(summary, open(out / 'uz_cliff_summary.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(json.dumps(summary, ensure_ascii=False, indent=1))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
