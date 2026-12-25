#!/bin/zsh
# Opus 5.6 한 번 부르기(12-25 NOTICES 덧붙임 방법): o56.sh <프롬프트파일> <결과텍스트파일>
# 빈 작업 폴더에서 도구 없이 글만 받고, modelUsage 가 claude-opus-5-6 이 아니면 실패.
set -e
IN=$(cd $(dirname "$1") && pwd)/$(basename "$1"); OUT=$(cd $(dirname "$2") && pwd)/$(basename "$2")
W=$(mktemp -d /private/tmp/claude-501/o56.XXXX); cd $W
CLAUDE_CONFIG_DIR=$HOME/.claude-debug ~/.local/bin/claude -p --model claude-opus-5-6 --output-format json < "$IN" > out.json
/usr/bin/python3 - "$OUT" <<'PY'
import json,sys
d=json.load(open('out.json')); m=list(d.get('modelUsage',{}))
if m!=['claude-opus-5-6']: sys.exit('MODEL '+str(m))
open(sys.argv[1],'w').write(d['result'].strip()+'\n'); print('OK',m)
PY
rm -rf $W
