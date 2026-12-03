#!/usr/bin/env python3
"""Claude 밑글(data/newconv/draft/*.txt)을 한 편씩 GB10 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다(uk 전달 12-03, NOTICES 5821c62c).
  python3 tools/newconv/gemma_para.py data/newconv/draft/l1.txt   → data/newconv/gemma/<id>.json (있는 편은 건너뜀)
한 번에 한 편, 제한 30분, 실패하면 5분 뒤 다시(세 번까지). 서버 설정은 건드리지 않는다. 카자흐어앱 tools/grok/gemma_para.py 를 옮김.
밑글 줄: @id|B|제목|장면 · 화자|우즈베크어|한국어 · +|표현|뜻|쓰임(젬마에는 안 보냄)."""
import json, os, re, sys, time, urllib.request
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
URL, MODEL = 'http://100.84.94.23:11434/api/chat', 'gemma4:31b-it-qat'


def episodes(path):
    eps, cur = [], None
    for l in open(path, encoding='utf-8'):
        l = l.rstrip('\n')
        if not l or l.startswith('#'):
            continue
        if l.startswith('@'):
            i, b, title, scene = l[1:].split('|')
            cur = {'id': i, 'b': b, 'title': title, 'scene': scene, 'turns': [], 'expr': []}; eps.append(cur)
        elif l.startswith('+|'):
            _, uz, ko, use = l.split('|')
            cur['expr'].append({'uz': uz, 'ko': ko, 'use': use})
        else:
            s, uz, ko = l.split('|')
            cur['turns'].append({'s': s, 'uz': uz, 'ko': ko})
    return eps


def ask(ep):
    lines = '\n'.join(f'{n}. {t["s"]}: {t["uz"]}' for n, t in enumerate(ep['turns'], 1))
    p = (f'Quyida oʻzbek tilini oʻrganayotgan chet ellik (A) va oʻzbek (B) oʻrtasidagi qisqa dialog berilgan. Vaziyat: {ep["title"]} — {ep["scene"]}\n'
         'Har bir qatorni maʼnosini, kimga aytilganini (siz/sen) va uzunligini taxminan saqlab, Toshkentdagi yoshlar ogʻzaki gapirgandek tabiiy qilib IKKI xil qayta ayting.\n'
         'Qoidalar: faqat oʻzbek lotin alifbosi (oʻ, gʻ); ruscha soʻz qoʻshmang; {name} degan joyni oʻzgartirmang va unga qoʻshimcha qoʻshmang; kishi ismlarini oʻzgartirmang; bir nafasda aytsa boʻladigan qisqa boʻlsin.\n'
         'Javob faqat JSON boʻlsin, boshqa soʻz yozmang: {"1":["...","..."],"2":["...","..."], ...}\n\n' + lines)
    body = json.dumps({'model': MODEL, 'stream': False, 'think': False, 'options': {'temperature': 0.7, 'num_ctx': 4096},
                       'messages': [{'role': 'user', 'content': p}]}).encode()
    r = json.load(urllib.request.urlopen(urllib.request.Request(URL, body, {'Content-Type': 'application/json'}), timeout=1800))
    m = re.search(r'\{.*\}', r['message']['content'], re.S)
    v = json.loads(m.group(0))
    assert all(isinstance(v.get(str(n)), list) and len(v[str(n)]) >= 1 for n in range(1, len(ep['turns']) + 1)), '줄이 모자람'
    return v


if __name__ == '__main__':
    os.makedirs(f'{R}/data/newconv/gemma', exist_ok=True)
    for ep in episodes(sys.argv[1]):
        out = f'{R}/data/newconv/gemma/{ep["id"]}.json'
        if os.path.exists(out):
            continue
        for k in range(3):
            try:
                v = ask(ep)
                for n, t in enumerate(ep['turns'], 1):
                    t['v'] = v[str(n)][:2]
                json.dump(ep, open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1); print('OK', ep['id'], flush=True); break
            except Exception as e:
                print('FAIL', ep['id'], k + 1, repr(e)[:120], flush=True); time.sleep(300)
