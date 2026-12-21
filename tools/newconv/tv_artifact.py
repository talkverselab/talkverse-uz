#!/usr/bin/env python3
"""필수 회화 밑글(data/newconv/draft/tv.txt) → 한 장 아티팩트 data/newconv/artifact/index.html (한 화면 한 편, 채팅형).
  python3 tools/newconv/tv_artifact.py"""
import json, os, html
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
eps, cur = [], None
for l in open(f'{R}/data/newconv/draft/tv.txt', encoding='utf-8'):
    l = l.rstrip('\n')
    if l.startswith('@'):
        i, b, title, scene = l[1:].split('|', 3)
        cur = {'id': i, 'b': b, 'title': title, 'scene': scene, 'topic': '', 'why': '', 'lines': [], 'ex': []}
        eps.append(cur)
    elif not cur or not l: continue
    elif l.startswith('# 주제:'):
        t, _, w = l[len('# 주제:'):].partition('— 고른 까닭:')
        cur['topic'], cur['why'] = t.strip(), w.strip()
    elif l.startswith('#'): continue
    elif l.startswith('+|'): cur['ex'].append(l[2:].split('|'))
    else: cur['lines'].append(l.split('|', 2))
e = html.escape
out = []
for n, x in enumerate(eps, 1):
    name = lambda s: e(s).replace('{name}', '<span class="nm">학습자</span>')
    rows = ''.join(f'<div class="row {"me" if sp == "A" else "you"}"><div class="who">{"학습자" if sp == "A" else e(x["b"])}</div>'
                   f'<div class="bub{" last" if k == len(x["lines"]) - 1 else ""}"><p class="uz" lang="uz">{name(tl)}</p><p class="ko">{name(ko)}</p></div></div>'
                   for k, (sp, tl, ko) in enumerate(x['lines']))
    ex = ''.join(f'<li><span class="uz" lang="uz">{e(a)}</span><span class="ko">{e(b)} · {e(c)}</span></li>' for a, b, c in x['ex'])
    out.append(f'<section class="ep" id="{x["id"].replace("_", "-")}" aria-label="{e(x["title"])}"><header><p class="num">{n:02d} / {len(eps)} · {x["id"]}</p>'
               f'<h2>{e(x["title"])}</h2><p class="topic"><b>주제</b> {e(x["topic"])}</p><p class="topic"><b>고른 까닭</b> {e(x["why"])}</p>'
               f'<p class="scene">{name(x["scene"])}</p></header><div class="chat">{rows}</div><ul class="ex">{ex}</ul></section>')
nav = ''.join(f'<a href="#{x["id"].replace("_", "-")}">{n:02d}</a>' for n, x in enumerate(eps, 1))
page = open(f'{R}/tools/newconv/tv_artifact.tpl.html', encoding='utf-8').read().replace('<!--NAV-->', nav).replace('<!--EPS-->', '\n'.join(out))
open(f'{R}/data/newconv/artifact/index.html', 'w', encoding='utf-8').write(page)
print(len(eps), '편', sum(len(x['lines']) for x in eps), '줄')
