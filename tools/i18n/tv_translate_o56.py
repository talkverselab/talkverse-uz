#!/usr/bin/env python3
"""필수 회화 등 새 뜻풀이를 Opus 5.6(claude -p, 12-25 NOTICES)으로 언어마다 하나씩 번역해 content_tr/<L>/dialogues.json 에 합친다.
  python3 tools/i18n/tv_translate_o56.py [언어…]
검사: 개수·{자리표}·한글 없음. 실패한 언어는 합치지 않고 이름만 찍는다."""
import json, os, re, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W = '/private/tmp/claude-501/s/191749049169/scratchpad/tvtr'; os.makedirs(W, exist_ok=True)
NAMES = {'de': 'German', 'en': 'English', 'es': 'Spanish', 'fil': 'Filipino', 'fr': 'French', 'hi': 'Hindi', 'id': 'Indonesian', 'it': 'Italian', 'ja': 'Japanese',
         'kk': 'Kazakh (Cyrillic)', 'km': 'Khmer', 'lo': 'Lao', 'mn': 'Mongolian (Cyrillic)', 'ms': 'Malay', 'my': 'Burmese', 'nl': 'Dutch', 'pt': 'Portuguese (Brazil)',
         'th': 'Thai', 'vi': 'Vietnamese', 'zh-Hant': 'Traditional Chinese (Taiwan)'}
brief = open(f'{R}/data/i18n/TRANSLATE_CONTENT_BRIEF.md', encoding='utf-8').read()
src = json.load(open(f'{R}/data/i18n/content_src/dialogues.json', encoding='utf-8'))
HAN = re.compile('[가-힣ㄱ-ㆎ]')
for L in sys.argv[1:] or sorted(NAMES):
    p = f'{R}/data/i18n/content_tr/{L}/dialogues.json'
    have = json.load(open(p, encoding='utf-8'))
    todo = [e for e in src if e['ko'] not in have]
    if not todo: print(L, '할 것 없음'); continue
    items = '\n'.join(f'{i}. ko: {e["ko"]}' + (f'\n   tl: {e["tl"]}' if e.get('tl') else '') for i, e in enumerate(todo, 1))
    prompt = f'''Translate the following {len(todo)} items into {NAMES[L]}, following this brief (written in Korean):

{brief}

Do not use any tools. Output ONLY a JSON array of exactly {len(todo)} strings, in the same order as the numbered items, with nothing before or after it.

Items:
{items}
'''
    open(f'{W}/{L}.txt', 'w').write(prompt)
    r = subprocess.run([f'{R}/tools/newconv/o56.sh', f'{W}/{L}.txt', f'{W}/{L}.out'], capture_output=True, text=True)
    if r.returncode: print(L, 'FAIL', (r.stdout + r.stderr).strip()[-200:]); continue
    raw = open(f'{W}/{L}.out', encoding='utf-8').read().strip()
    raw = raw[raw.find('['): raw.rfind(']') + 1]
    try: out = json.loads(raw)
    except Exception as x: print(L, 'JSON', x); continue
    bad = []
    if len(out) != len(todo): bad.append(f'count {len(out)}/{len(todo)}')
    else:
        for e, t in zip(todo, out):
            if sorted(re.findall(r'\{\w+\}', e['ko'])) != sorted(re.findall(r'\{\w+\}', t)): bad.append('ph ' + e['ko'][:20])
            if HAN.search(t): bad.append('hangul ' + t[:20])
    if bad: print(L, 'BAD', bad[:5]); continue
    have.update({e['ko']: t for e, t in zip(todo, out)})
    json.dump(have, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(L, 'OK', len(out), flush=True)
