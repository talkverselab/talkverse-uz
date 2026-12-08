# 우즈베크어앱(uz) HANDOFF

_2026-12-03 사용자 지시 「베트남어 최신 빌드 가져와서 빌드하세요」로 vi `7690f90` 을 그대로 복제(처음엔 로컬 git)._

## 앱 운영 사실
- 이름: Dart 패키지 `uz_app` · applicationId·번들 ID `com.talkverse.uz` · 폰 이름 「우즈베크어 유니버스」/「Uzbek Universe」 · 로그인 client_id `uz`(통합 모드 `talkverse`) · 딥링크 `talkverse.uz://auth`.
- Zealot 앱 이름 **「우즈베크어유니버스」**. 빌드 1(0.1.0+1) https://apps.talkverse.uk/op1L2/888 (2026-12-03). **빌드 2(0.1.0+2, 커밋 e3de0af) https://apps.talkverse.uk/op1L2/941 (2026-12-03 20:06)** — L1 20편·화면 언어 20개·서버 자리 uz. PC 백업 `D:\OneDrive\app project\uz\uz-latest.apk`, `~/talkverse/BUILD_DONE.tsv` 에 적음, 올린 뒤 flutter clean. 실제 기기에서 켜 보지는 않음.
- 서명: 키 없이 M6 debug 키 폴백(`~/.android/debug.keystore`, Doppler `ANDROID_DEBUG_KEYSTORE_B64`) — APK SHA-1 `72080258f3b8ebac2c9293fb7dbee3377e77e7bb`. 다른 키로 빌드하면 덮어 설치 안 됨.
- 빌드: `flutter build apk --release --build-number=<이전+1>` → `~/bin/zealot-upload build/app/outputs/flutter-apk/app-release.apk "우즈베크어유니버스" -c "<한 줄>"`. `tools/zealot_push.sh` 는 vi 값(앱 이름·SHA-1) 그대로라 아직 쓰지 말 것.
- **아직 베트남어 그대로인 것**: 화면 콘텐츠 전부(회화·단어·성조연습·북부/남부·L0 문장 등), `tools/*_vi.py`, 결제 상품 id(`lang_vi_*`), 서버 커리큘럼 호출 언어 코드. 로그인은 서버에 client_id `uz`·`talkverse.uz` 가 등록돼야 됨(uk 확인 필요). iOS·TestFlight·GitHub 원격·PC 백업은 안 함.
- M4 Gemini 크롬: 포트 9262, 프로필 `~/chrome-gemini-uz`(12-03 13:30 켬, 사용자 구글 로그인용). 작업 끝나면 직접 끈다.

## 정해진 것
- **가르치는 낱말 = 상위 1,000위까지**(2026-12-03 사용자 결정 「1,000까지만 하자… 회화에서 생기면 추가」; 덮는 몫 83.2%, 어미 빼면 960개. 1,000위 밖은 목표에서 빼고 회화에 나오면 단어 목록에 추가 — 회화를 1,000위 안으로 억지로 묶지 않음). 그 밖의 소수언어 범위: 회화 150편 · R3 까지(R4 없음) · 내용 검수에 Gemini 단계.
- **출시국 43개국 — ~/talkverse/LAUNCH_COUNTRIES.md**(2026-12-02 확정). uz 에 걸리는 점:
  - 우즈베키스탄은 '중앙아시아·몽골' 묶음으로 출시국에 들어 있다. 다만 **첫 출시는 한국 1개국**이고, 우즈베키스탄 스토어는 그 나라에서 통하는 설명 언어판이 생길 때 연다.
  - 우즈베크어앱은 한국어 사용자가 우즈베크어를 배우는 앱 → 첫 출시 대상은 한국. 스토어 등록 때는 이 43개국만 고른다(전 세계 선택 금지, 중국 본토 제외).
  - 스토어 설명문·등록 문서의 나라 목록은 LAUNCH_COUNTRIES.md 그대로 쓴다.
- 저장소 안에 CLAUDE.md 를 만들지 않는다 — 앱 이름·번들 ID·서명 키 Doppler 이름·빌드 명령 같은 운영 사실은 이 파일에 적는다.

## 받았지만 아직 시작 안 한 일
- (2026-12-03 전자책 세션 전달, "사용자 지시") 『기적의 영어 섀도잉 [라이언 강]』(N7bfdd8) 섀도잉 구성·방식을 기준으로 대화 프롬프트를 처음부터 새로 작성(에피소드별로 나눠도 됨, 책 본문 옮겨 싣기 금지). uz 에는 기존 대화 프롬프트가 없어 지울 것은 없음. 사용자가 이 세션에 "새 작업은 지시를 기다려"라고 했으므로 사용자 확인 후 시작.
- (2026-12-03 uk 전달, NOTICES 5821c62c — 65497f6c 「Gemini 에게 맡김」을 대체) 소수언어 회화 순서: ① Claude 가 새 프롬프트 형식(섀도잉 책 기준)으로 밑글 → ② 한 편씩 GB10 젬마로 패러프레이징: `POST http://100.84.94.23:11434/api/chat`, `{"model":"gemma4:31b-it-qat","stream":false,"think":false,"options":{"temperature":0.7,"num_ctx":4096},"messages":[…]}`, 한 번에 한 편·제한 시간 30분 → ③ Claude 검토, 본문은 젬마 문장(조금 수정 가능) → ④ **Gemini 검수 필수** → ⑤ 저장소 커밋까지만. 회화를 시작할 때 이 순서로.

## 절벽·회화 진행 (2026-12-03)
- **절벽 v1 확정(2026-12-03, 사용자가 uk 창에서 「거기서 판단하라고해」 → uz 가 반반·63/92/232/690 그대로 확정)** — 구어 자막 ~12만 + 웹 문장 ~128만 낱말을 「반반」 가중으로 섞음(사용자 지시 "섞자"). 원형+어미 토큰, 누적 55/60/70/80% → R1 63 · R2 92 · R3 232 · R4 690, 상위 1,500 = 86.4%. 다른 안(그대로 합침·웹만·구어만)은 `data/cliff/uz_cliff_summary.json`. 도구 `tools/cliff/cliff_uz.py`(말뭉치 `~/corpus/uz/raw`, 출력 `~/corpus/uz/out`), 회화 커버 `tools/cliff/coverage_uz.py` → `data/cliff/coverage.json`.
- 진행률 아티팩트 「우즈베크어 절벽구간과 진행률」 https://claude.ai/artifact/7HrrG6z6Rb6F8qezsYwmoK (원본 `data/cliff/progress.html`, 공개 페이지에 말뭉치·제공처 이름 금지).
- L1 20편 초안 `data/newconv/draft/l1.txt` · 젬마 1~3편 `data/newconv/gemma/` · 검토·Gemini 검수 확정 1~3편 `data/newconv/review/l1.txt`(줄 끝 출처 gemma/gemma+claude/draft/gemini). 젬마 4편부터는 uk 「젬마 시작」 차례에 이어서, 우즈베크어 차례가 끝나면 uk 에 「젬마 끝」.
- 커버(L1 20편): R1 88.9% · R2 55.2% · R3 37.9% · R4 15.5% · ~1500 7.3% → 다음 편에 빠진 R2·R3 낱말(va·odam·agar·mumkin·yoki…)을 먼저 넣는다.
- Gemini 검수 프롬프트 `data/newconv/gemini/prompts/`(표·파이프 금지, 평문 목록으로 받아야 안 잘림), M4 크롬 9262 + `tools/gemini_send.py`(GEMINI_RAW=1 GEMINI_AUTO=1 GEMINI_CDP_PORT=9262).
- **vi 일주일 체크리스트(12-03, `~/talkverse/vi/docs/WEEK_CHECKLIST_20261203.md`)**: uz 는 vi `7690f90` 복제라 [공통] 기능 코드는 다 있음(그 뒤 vi 의 lib 변경 없음, `script_publish.py` opi 한 줄만 옮김). 남은 것 = 서버 주소·자료 이름이 전부 vi(`lib/core/embed_env.dart` code, art·video·curriculum·script 경로, `*_vi.json`, TTS·STT vi-VN, 상품 id). 서버의 uz 자리는 비어 있음(curriculum rev 0).
  - 사용자 결정(12-03): ① 서버 주소를 우즈베크어로 돌리는 것은 **L1 20편 확정 뒤** ② 베트남어 전용 화면은 **지움**(성조연습·남부/북부 전환·방언 고르기·OPI 실전연습·수능/OPI 어휘 부록 — 12-03 삭제, 키보드 연습은 남김. `packages/talkverse_pitch` 의존은 아직 pubspec 에 남음) ③ **지금은 빌드하지 않음**, iOS 는 우즈베크어 내용이 들어간 뒤(그때 사용자에게 App Store Connect 레코드 요청).
  - `test/widget_test.dart`(스플래시 타이머)는 복제 때부터 실패 — 화면 삭제와 무관.

## 참고 자료
- 음성학: `~/talkverse/grammar-anim/phon/`(읽기만). 우즈베크어는 인벤토리 표에 없음 → `src/phoible/phoible.csv` Inventory 603(uzn)에서 뽑는다.
- 기준 문서: `~/talkverse/VI_STANDARD.md` · `~/talkverse/NOTICES.md`.

- **구간 이름(2026-12-03 uk 공지 4ce197d8, L0A·L0B → L0 하나)**: L0 = 1~92위 · L1 = 93~232 · L2 = 233~690 · L3 = 691~1,000위(가르치는 끝). 옛 표기 R1·R2 = L0, R3 = L1, R4 = L2. 도구 안 변수 이름(ends R1~R4)은 그대로.
- **무료 범위(2026-12-03 uk 공지 6ad76506, PAYWALL_SPEC §2 개정)**: 무료 = L0 전부 · L1 절반 · L2·L3 은 구간마다 다섯 편씩, 나머지는 이용권. 언어감각 무료 S5 그대로. 구현은 vi 방식(편 자료 free 표시 → 서버 원고, 체크리스트 2-9) — 복제본에 코드는 이미 있고, 회화를 앱에 넣을 때 편 자료에 free 를 이 기준으로 매긴다.
- 12-03 디스크 정리: `flutter clean` + `android/.gradle` 삭제(약 0.3GB). M6 여유 30GB 미만이면 빌드 미룸.

- **L1 20편 확정(2026-12-03)**: 젬마 → Claude 검토 → Gemini 검수(4묶음, 답 `data/newconv/gemini/raw/l1_*.md`) 반영, `data/newconv/review/l1.txt`. Gemini 제안 중 안 받은 것: 7편 1줄(bera olasizmi 유지 — 표준형), osh 의 한국어 표기 「오쉬」(플롭 유지), 14·16편 몇 줄(지금도 자연스러움). 커버: L0 78/92 · L1 54/140 · L2 70/458 · L3 29/310. 다음 = L2 30편(12턴) 밑글 — 빠진 L0·L1 낱말부터. 앱·서버·음성에는 아직 안 넣음(사용자 리뷰 뒤), 서버 주소를 uz 로 돌리는 것도 이때.
- M4 Gemini 크롬 9262 는 12-03 L1 검수 뒤 끔. 다시 쓸 때 M4 에서 프로필 `~/chrome-gemini-uz` 로 켜고 터널 `ssh -fN -L 9262:127.0.0.1:9262 macmini4`.
- **화면 언어 고르기(2026-12-03, NOTICES c9ea6be2·11afb18e)**: vi 구현을 옮김(`lib/core/ui_lang.dart`·`tr_text.dart`·`lib/screens/ui_lang_select_screen.dart`·`tools/i18n/`). 목록 21개 = 한국어 + 번역 20개(우즈베크어 빼고 베트남어 넣음). 화면 문구 695개(문장 574·틀 121), 번역 원고 `data/i18n/tr/<코드>.json` → `python3 tools/i18n/pack_ui.py` → `assets/data/i18n/`. 19개 언어는 vi 번역 재사용(앱 이름·로그인 안내만 고침), 베트남어는 새로 번역(haiku 하위 에이전트, 자체 검사 통과). 묶음마다 문장 573/574·틀 109/121(빈 값 = 개발용 기록 문구).
  - **서버에는 아직 안 올림**: 앱의 서버 언어 코드가 아직 `vi`(`lib/core/embed_env.dart`)라 `script_publish.py --publish` 를 돌리면 베트남어앱 서버 원고를 덮어쓴다 → 코드를 uz 로 돌린 뒤에만 올릴 것.
  - 베트남어앱 문구 25개쯤(성조·남부/북부·「베트남어로 말해 보기」)이 아직 화면 문구에 남아 있음 — 우즈베크어 내용으로 바꿀 때 문구를 고치고 `extract_ui.py` → 빠진 키만 번역.
  - 뜻풀이(학습 자료 한국어 뜻) 번역은 우즈베크어 자료가 앱에 들어간 뒤, 영어 먼저. 번역 에이전트는 동시에 2개까지(계정 한도 공용), 429 가 나면 한 시간 뒤 끊긴 자리부터.
- `tool/usage_catalog.json` 은 vi 것 그대로(uk 가 서버에 안 올림) — 우즈베크어 회화가 앱 자산에 들어갈 때 다시 내서 uk 에 알린다.
- **언어 코드(2026-12-03)**: `Embed.code` = `uz` 로 돌림 — 저장 키(`uz_…`)·열람 기록(UsageLog lang)·이용권 언어·뜻풀이 번역 묶음 주소가 uz. **서버 원고(`script_sync.dart` root `/art/script/vi`)·그림·음성·영상·커리큘럼 주소와 `*_vi.json` 자료 이름은 아직 vi 자리를 읽기만 한다.** uk 못박음: 이 주소들을 uz 로 돌리기 전에는 서버 원고·화면 목록·열람 목록 어느 것도 올리지 않는다(`script_publish.py --publish` 금지 — 베트남어 서버 자료가 덮임). 주소 전환은 우즈베크어 회화를 앱 자산으로 넣을 때 함께.
- **바꿔쓰기 학습셋(2026-12-03, NOTICES 172447bd)**: `data/train/paraphrase/uz.jsonl`(L1 160줄: g 57·gc 27·d 76, 제미나이 검수로 바뀐 줄 32, 안 고른 변형 197) + `PROMPT_uz.md`, 같은 파일을 `~/talkverse/train/paraphrase/` 에 복사. 저장소 밖(공개 페이지·아티팩트)에 올리지 않는다. **다음 편(L2)부터는 젬마를 돌리면서 바로 쌓고, 버리는 변형의 사유(뜻 달라짐·비문·말씨)를 고를 때 적는다** — L1 은 사유를 안 남겨 「안 고름」으로만 들어갔다.
- **화면 언어 추가 지시(2026-12-03 저녁, vi 전달)**: 메뉴(화면 문구)는 Fable 로, 학습 자료 뜻풀이는 Sonnet 으로 나중에. uz 상태 — 화면 문구 20개 언어 묶음 있음(19개는 vi 의 번역 재사용, 베트남어 묶음은 haiku 번역을 Fable 이 전부 읽고 22곳 고침). vi 5286523 의 「번역 언어에서 한글 독음 숨김·뜻풀이 없으면 영어」도 옮김(`UiLang.show`). 뜻풀이 도구 `tools/i18n/extract_content.py`·`pack_content.py` 는 들어와 있으나 **돌리지 않음** — 앱 자산이 아직 베트남어 자료라 우즈베크어 자료를 넣은 뒤 뽑는다(extract_content.py 의 AREAS·CTX 에 vi 전용 이름 `tone_drill.json`·`curriculum_vi.json`·`vi` 칸이 있어 그때 uz 에 맞게 고칠 것). 빌드는 디스크 30GB 미만이라 보류.
- **새 회화 앱 반영(2026-12-03 밤, NOTICES 45f54f75 「넘어가라고 해」)**: L1 20편이 앱 자산과 서버 원고에 들어감.
  - 변환 `python3 tools/newconv/to_app.py`: `data/newconv/review/l*.txt` → `assets/data/dialogues/south/<L?>/<분야>/<id>.json` + index.json(폴더 이름 south 는 옮겨 온 코드가 읽는 자리일 뿐). 새 편을 넣을 때 도구 안 META(분야·장소·B 성별)에 줄을 더하고 `pubspec.yaml` assets 에 새 폴더(`south/L2/<분야>/`)를 적을 것 — 안 적으면 앱이 편을 못 읽는다. 무료 = L1 앞 10편(L2 부터 다섯 편씩), `cliff` = 단계, `written_by`(c/cg, NOTICES da7bf34e) 포함. 한글 독음(rd)은 규칙 생성(o 어·oʻ 오·q ㅋ, 받침 n m ng l) — 사람 검토 안 함. `lemmas` 는 비움(낱말 뜻 목록이 앱에 들어간 뒤).
  - 베트남어 회화(옛 R1·R2·플러팅 묶음, 북부판)는 비우거나 지움. 편 앞 「문법 한 장」 자료(`grammar/points_vi.json`)도 비움(베트남어 문법이 우즈베크어 편에 뜨지 않게).
  - **서버 자리 uz 전환 끝**: 원고 `/art/script/uz`(rev 1, 67파일 올림 — `tools/script_publish.py` PREFIX = script/uz, 베트남어 자리 rev 55 는 그대로임을 확인), 커리큘럼 `api/curriculum/uz`(서버 rev 0 → 앱 안 것 사용, 1단계 = L1 20편), 그림·음성·영상 `/art/uz/…`(서버 비어 있음), 상품 `lang_uz_1m/3m/1y/life`(시험 상품 3개는 뺌 — 시험 화면 없음, **스토어 미등록**), 기기 음성·음성 인식 `uz-UZ`. 이제 `script_publish.py --publish` 는 uz 자리에만 올린다.
  - **아직 베트남어 그대로인 자료**: L0 자주 쓰는 문장·낱말(절벽 단어)·글자와 발음·언어감각 과정·키보드 연습·동네 지도 장소. 파일 이름의 `_vi`(curriculum_vi.json 등)도 그대로.
  - 화면 목록 `tool/usage_catalog.json` 다시 냄(빌드 2, 52화면: 회화 20 = 무료 10·유료 10, L0 일차 12·언어감각 20 은 베트남어 자료 기준). 올리기는 uk.
  - 테스트 58 통과(스플래시 1개는 전부터 실패). 베트남어 내용에 묶인 테스트는 우즈베크어 상태로 고침, `grammar_intro_test` 삭제.
  - **빌드 안 함**: M6 디스크 여유 13GB(30GB 규칙). pubspec 은 0.1.0+2 로 올려 둠.
- **화면 문구 전부 Fable(NOTICES e4801da1)**: 19개 언어는 vi 의 Fable 판을 그대로(12-03 밤 다시 맞춤), 베트남어 묶음은 Fable 하위 에이전트가 처음부터 다시 옮김(681문구 + 빈 값 14).
- **멈춤(2026-12-03 밤, 사용자 「언어세션에 지금 하던 작업 다 멈추고」 uk 전달)**: 모든 작업을 멈추고 다음 지시를 기다림. 멈춘 자리 — 커밋 55f07ea 까지 끝(새 회화 L1 20편 앱·서버 반영, 메뉴 20개 Fable). 돌고 있는 작업·하위 에이전트·올리기 없음, 커밋 안 된 변경 없음. 시작하지 않은 것: 빌드(디스크 13GB), L2 30편 밑글, 160줄 녹음, 뜻풀이 추출, L0·낱말·언어감각의 우즈베크어 자료.
- **MOSS 대기 표시(2026-12-03 밤, NOTICES 58b2f1a1)**: 음성은 지금 만들지 않는다. `~/talkverse/train/moss_pending/uz.tsv`(편 id·턴·목소리·본문·까닭) — L1 160줄 new. A(학습자) 줄은 m 로 적음(여성 학습자용 f 판은 따로 안 적음). MOSS 가 우즈베크어를 읽는지는 아직 시험 못 함(nomoss 표시 안 함). 새 회화를 앱에 넣을 때마다 `to_app.py` 뒤에 이 표를 다시 낸다. 그때까지 앱은 기기 음성(uz-UZ).
- **진행 알림 방식(2026-12-03 밤, NOTICES 53757f4b)**: 사용자 알림은 보내지 않는다. 진행률 아티팩트(`data/cliff/progress.html`, id="now" 두 줄 「회화」「빌드」)를 바뀔 때마다 고쳐 올리고(artifact slug 32f173f8…, 마지막 판 1796295870-929e), 회화를 **목표 편수까지 다 쓰면** `~/talkverse/CONV_DONE.tsv`(lang·편수·커밋·시각), 빌드가 끝나면 `~/talkverse/BUILD_DONE.tsv`(lang·빌드 번호·커밋·설치 주소·시각)에 한 줄. 지금: 회화 20/150(L2 30편 밑글 끝·바꿔쓰기 중 → CONV_DONE 아직 아님), 빌드 2 만드는 중.
- **세션 닫음(2026-12-03 밤, 사용자 지시·허브 전달) — 다음 할 일**
  1. L2 바꿔쓰기 이어서: `python3 tools/newconv/gemma_para.py data/newconv/draft/l2.txt`(있는 편은 건너뜀 — 01~08 끝, 09~30 남음). 돌리면서 `data/train/paraphrase/uz.jsonl` 에 바로 쌓고 버리는 변형의 까닭을 적을 것.
  2. L2 30편 Claude 검토(줄마다 출처) → `data/newconv/review/l2.txt` → Gemini 검수(M4 크롬 `~/chrome-gemini-uz` 포트 9262, 구글 로그인은 사용자) → 확정.
  3. 확정되면 `tools/newconv/to_app.py`(META 에 L2 편 줄 추가, pubspec assets 에 `south/L2/<분야>/` 추가) → 테스트 → `tools/script_publish.py --publish` → 화면 목록 다시(`python3 tools/usage_catalog_vi.py <빌드>`) → moss_pending 표 다시 → 빌드 3 → Zealot → `BUILD_DONE.tsv`·진행률 아티팩트(마지막 판 1796296023-6527).
  4. 그 뒤 L3 100편 안팎 밑글. 목표 150편을 다 쓰면 `~/talkverse/CONV_DONE.tsv` 에 한 줄.
  5. 남은 큰 일: L0 문장·낱말(1,000위 목록과 뜻)·글자·언어감각의 우즈베크어 자료, 뜻풀이 추출, 상품 스토어 등록, 아이폰판.
- **GitHub(2026-12-04 사용자 「git만들고 푸쉬」)**: `talkverselab/talkverse-uz` — 처음 비공개로 만들었다가 **2026-12-04 사용자 「공개로 해」로 공개**. 공개 저장소이므로 앞으로 비밀·개인 정보·전자책 본문·written_by 목록(`~/talkverse/train/`)은 커밋하지 않는다. GitHub Actions 는 저장소 설정에서 꺼 둠 — `.github/workflows/release.yml` 은 vi 에서 옮긴 것이라 서명 키 secret 없이는 실패한다. 켜려면 secret `ANDROID_DEBUG_KEYSTORE_BASE64` 등록 뒤.
- **2026-12-04 화면 문구 번역표·뜻풀이 20개 언어(uk NOTICES 12-04)**: ① 번역표 반영 끝(고친 표·vi 채움까지, `MENU_DONE.tsv`). ② L1 회화·단계 이름 뜻풀이 335문장을 20개 언어로 번역(Sonnet 하위 에이전트 2개, 원어민 검수 없음) → `data/i18n/content_tr/` → 서버 `script/uz/i18n_content/` 올림. 서버 원고 rev 4.
- **중지(2026-12-04 uk 전달, 사용자 「지금 에이전트만 마무리하고 추가 작업은 중지.... 토큰 없음」)** — 다시 시작은 사용자가 말할 때. 남은 것: 빌드 3(번호 올림) → Zealot → `BUILD_DONE.tsv`·`TR_DONE.tsv` 한 줄 → uk 에 알림 → 진행률 페이지 갱신. 낱말 뜻풀이는 우즈베크어 낱말 자료가 아직 없어 대상이 없었다(남은 베트남어 자료는 옮기지 않음).
- 새 회화 이어 쓸 때: NOTICES 12-03 밤 「젬마 바꿔쓰기를 그만둔다 — 새 본문은 Claude 밑글 그대로」를 먼저 읽는다(위의 L2 바꿔쓰기 09~30 계획보다 이것이 새 지시).

## 12-08 심사 화면·빌드 7
- 빌드 7(d4f0699) Zealot https://apps.talkverse.uk/op1L2/1017, BUILD_DONE.tsv 기록.
- 첫 실행 = (내려받기 →) 화면 언어 → 홈. 스플래시·로그인 화면은 없앰(`lib/screens/start_screen.dart`), 로그인은 「설정 및 프로필」에서만.
- 화면 찍기: `python3 tools/pane_shots.py <UDID> <폴더> integration_test/review_shots_test.dart` — 이 맥의 simctl 은 `screenshot` 에 `--display=1` 이 있어야 찍힌다(없으면 Invalid argument). 결과는 `~/talkverse/READY/shots/uz/`(커밋 안 함), 찍기 전 `READY/shots/.lock` 을 mkdir 로 잡고 끝나면 rmdir.
- 딸 수 없는 배지는 편 수에 맞춰 숨김(achievements.dart), 잠긴 편은 말하기 세트에서 뺌.
- 남은 것: 이용권 화면의 스토어 상품은 실기기·상품 등록 뒤 확인. L2 이상 회화·음성·L0 내용은 지시가 있을 때.

## 12-08 iOS 첫 업로드
- 번들 ID com.talkverse.uz 포털 등록, App Store Connect 앱 레코드는 사용자가 만듦. 첫 업로드 = 0.1.0 (2612081447), 커밋 92fd288 — `bash tools/ios_release.sh`. `--no-build` 로 올리면 끝줄에 찍히는 빌드 번호는 그때 시각이라 실제 번호(아카이브 것)와 다르다.
- 남은 것(사용자): TestFlight 내부 테스트 그룹에 본인 추가.
