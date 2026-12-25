#!/usr/bin/python3
"""회화 음성(우즈베크어) — Azure uz-UZ(여 MadinaNeural·남 SardorNeural)으로 턴별 남성판·여성판 mp4 → R2 `audio/uz/<편>/<턴>_<m|f>.mp4` + D1 `audio_lines`.
MOSS·VoxCPM 이 우즈베크어를 못 읽어 클라우드 TTS 를 쓴다(무료 요금제 한도 안에서 — 사용자 2026-12-25 문법 창 「무료 요금제 맞음, 돌려」). 카자흐어앱 tools/tts/azure_pack.py 를 옮김.
학습자(A) 이름 자리는 남성판 「Alex」, 여성판 「Stella」. 상대(B)의 성별은 편 파일의 b_gender. 목소리가 둘뿐이라 이름마다 높낮이·빠르기를 조금씩 달리한다.
  CLOUDFLARE_ACCOUNT_ID=<토크버스 계정> doppler run -p keys -c prd --no-check-version -- python3 tools/tts/azure_pack.py <편id…|all> [--upload]
목록 = data/tts/audio_uz.json."""
import datetime, glob, hashlib, html, json, os, subprocess, sys, tempfile, time, urllib.request, zlib
from concurrent.futures import ThreadPoolExecutor
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EP = {os.path.basename(p)[:-5]: p for p in glob.glob(f'{R}/assets/data/dialogues/south/*/*/*.json')}
L0 = {}
NAME = {'m': ('Alex', '알렉스', '알렉스'), 'f': ('Stella', '스텔라', '스텔라')}
EMO = {}
W = ['npx', '-y', 'wrangler@4.167.0']; MF = f'{R}/data/tts/audio_uz.json'
VAR = [('0%', '0%'), ('+3%', '+2%'), ('-4%', '-2%'), ('+5%', '0%'), ('-6%', '-4%'), ('-2%', '+3%')]


def voice(name, g, sex=None):
    """(azure 목소리, 높낮이, 빠르기, 이름표). 같은 이름은 늘 같은 높낮이(이름으로 고름)."""
    if name == '{name}':
        return ('uz-UZ-SardorNeural', '0%', '0%', 'am') if g == 'm' else ('uz-UZ-MadinaNeural', '0%', '0%', 'af')
    if sex not in ('male', 'female'):
        sys.exit(f'성별 없음: {name} — 편 파일에 b_gender 를 넣을 것')
    p, r = VAR[zlib.crc32(name.encode()) % len(VAR)]
    return ('uz-UZ-MadinaNeural' if sex == 'female' else 'uz-UZ-SardorNeural', p, r, name)


def pct(a, b):
    return f'{int(a[:-1]) + int(b[:-1]):+d}%'


def synth(text, v, emo, out):
    p, r = v[1], v[2]
    if emo in EMO:
        p, r = pct(p, EMO[emo][0]), pct(r, EMO[emo][1])
    ssml = (f"<speak version='1.0' xml:lang='uz-UZ'><voice name='{v[0]}'><prosody pitch='{p}' rate='{r}'>"
            f"{html.escape(text)}</prosody></voice></speak>").encode()
    reg = os.environ.get('AZURE_SPEECH_REGION', 'koreacentral')
    for i in range(5):
        try:
            q = urllib.request.Request(f'https://{reg}.tts.speech.microsoft.com/cognitiveservices/v1', data=ssml, headers={
                'Ocp-Apim-Subscription-Key': os.environ['AZURE_SPEECH_KEY'], 'Content-Type': 'application/ssml+xml',
                'X-Microsoft-OutputFormat': 'riff-24khz-16bit-mono-pcm', 'User-Agent': 'talkverse-uz'})
            open(out + '.wav', 'wb').write(urllib.request.urlopen(q, timeout=60).read())
            break
        except Exception as e:
            if i == 4:
                raise
            time.sleep(3 * (i + 1))
    subprocess.run(['ffmpeg', '-y', '-i', out + '.wav', '-af', 'apad=pad_dur=0.12,loudnorm=I=-18:TP=-1.5:LRA=11,aresample=44100', '-ac', '1',
                    '-c:a', 'aac', '-b:a', '80k', '-movflags', '+faststart', '-f', 'mp4', '-map_metadata', '-1', out], check=True, capture_output=True)
    os.remove(out + '.wav')
    return int(float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', out], capture_output=True, text=True).stdout) * 1000)


def rows(ep, tmp):
    d = L0[ep] if ep in L0 else json.load(open(EP[ep], encoding='utf-8')); out = []
    for t in d['turns']:
        for g in 'mf':
            # 여자 학습자판은 상대가 다를 수 있다(speakers_f·genders_f) — 없으면 남자 학습자판과 같다
            sp = {**d['speakers'], **(d.get('speakers_f') or {})} if g == 'f' else d['speakers']
            gd = {'B': d.get('b_gender'), **(d.get('genders') or {})}
            nm = sp.get(t['speaker'], '')
            n = NAME[g]; text = t['tl'].replace('{name}', n[0])
            if not ''.join(c for c in text if c.isalpha()):
                continue
            v = voice(nm, g, gd.get(t['speaker'])); f = f"{tmp}/{ep}_{t['num']:02d}_{g}.mp4"
            out.append(dict(turn=t['num'], voice=g, speaker=v[3], emotion=t.get('emotion', ''), key=f"audio/uz/{ep}/{t['num']:02d}_{g}.mp4",
                            text=text, reading='', rd=t.get('rd', '').replace('{name}', n[1]), ko=t['ko'].replace('{name}', n[2]), f=f, v=v))
    return out


def make(r):
    ms = synth(r['text'], r['v'], r['emotion'], r['f'])
    r['ms'] = ms; r['sha1'] = hashlib.sha1(open(r['f'], 'rb').read()).hexdigest()
    return r


def put(r):
    for _ in range(3):
        x = subprocess.run(W + ['r2', 'object', 'put', f"talkverse-art/{r['key']}", '--file', r['f'], '--content-type', 'audio/mp4', '--remote'], cwd=R, capture_output=True, text=True)
        if x.returncode == 0:
            return None
    return r['key'] + ' ' + x.stderr[-200:]


def main():
    UP = '--upload' in sys.argv; eps = [x for x in sys.argv[1:] if x != '--upload']
    eps = sorted(EP) if eps == ['all'] else sorted(L0) if eps == ['l0'] else eps
    q = lambda s: "'" + s.replace("'", "''") + "'"
    for ep in eps:
        tmp = tempfile.mkdtemp()
        with ThreadPoolExecutor(4) as ex:
            rs = list(ex.map(make, rows(ep, tmp)))
        if UP:
            with ThreadPoolExecutor(8) as ex:
                err = [e for e in ex.map(put, rs) if e]
            if err:
                sys.exit('R2 실패 ' + ' | '.join(err[:3]))
            now = datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%d %H:%M:%S')
            sql = [f"DELETE FROM audio_lines WHERE lang='uz' AND episode='{ep}';"] + [
                "INSERT INTO audio_lines (lang,episode,turn,voice,speaker,emotion,key,ms,sha1,text,reading,rd,ko,created_at) VALUES "
                f"('uz','{ep}',{r['turn']},'{r['voice']}',{q(r['speaker'])},'{r['emotion']}','{r['key']}',{r['ms']},'{r['sha1']}',{q(r['text'])},'',{q(r['rd'])},{q(r['ko'])},'{now}');" for r in rs]
            sf = f'{tmp}/{ep}.sql'; open(sf, 'w', encoding='utf-8').write('\n'.join(sql) + '\n')
            x = subprocess.run(W + ['d1', 'execute', 'talkverse-db', '--remote', '--file', sf, '-y'], cwd=R, capture_output=True, text=True)
            if x.returncode:
                sys.exit('D1 실패 ' + ep + x.stderr[-400:] + x.stdout[-300:])
        M = json.load(open(MF, encoding='utf-8')) if os.path.exists(MF) else {}
        M[ep] = [{k: v for k, v in r.items() if k in ('turn', 'voice', 'speaker', 'emotion', 'key', 'ms', 'sha1')} for r in rs]
        json.dump(M, open(MF, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
        subprocess.run(['rm', '-rf', tmp])
        print(ep, len(rs), '줄', sum(r['ms'] for r in rs) // 1000, '초', '올림' if UP else '안 올림', flush=True)


if __name__ == '__main__':
    main()
