# 우즈베크어앱(uz) HANDOFF

## ▶▶ 12-27 튀르키예어 세션에 넘김 (사용자 결정, uk 전달)
사용자 「튀크키예어 우즈벡어 카자흐어를 한 묶음으로 하고 튀르키예어를 중심으로 해」. 기준 코드는 `~/talkverse/tr`, 이어받는 쪽은 튀르키예어 세션. 우즈베크어 세션은 이 글을 쓰고 닫힘. 그림·서버는 같이 쓰고 스토어 앱(번들 ID·상품)은 따로 둠. **합칠 때 볼 것은 `MERGE_ANSWERS.md`.**

**지금 상태**
- **12-29 유료 문장 구멍 확인(uk)** — 문장 카드·말하기는 편 단위로 잠겨 있고 문장 찾기·이어 읽기 카드는 없음. 커리큘럼 복습의 오답 보기에 잠긴 편의 뜻이 섞이던 것만 뺌. 듣기는 이미 녹음 먼저.
- 하던 일 없음. 앱 코드 마지막 커밋 97371f9, 시험 64개 통과(12-26). 커밋 안 된 것 없음. 돌고 있는 명령·하위 에이전트·크롬 없음.
- 서버 원고 rev 17. 회화 30편(L1 20 + 필수 10), 화면 언어 20개 번역 다 됨, 회화 음성 600개, 그림 0장.
- 나간 빌드: 안드로이드 11(https://apps.talkverse.uk/op1L2/1533) · 아이폰 TestFlight 0.1.0 (2612251825), 둘 다 fc85119. **폰에서 켜 본 확인은 아직 없음**(첫 실행 언어·아이콘·소리·구독).

**다음 빌드에 들어갈 것(이미 커밋됨)**: 켤 때 첫 화면 바로 그리기 · 내려받기 「나중에」 기억과 설정에서 이어 받기 · 이름이 든 문장 순서 · 회화 그림 컷 나누기 · 낱말 칩 짧은 뜻.

**기다리는 일**
- 사용자가 「빌드」라고 할 때만: `tools/ios_release.sh` 성공 판정부터 고침(본보기 el 89e4a859) → 번호 12 로 빌드 → 새로 설치해 켜지는 시간과 내려받기 화면 확인.
- 사용자: 폰에서 소리·첫 화면·아이콘 확인, TestFlight 내부 그룹에 본인 추가, 상품 `lang_uz_1m/3m/1y/life` 스토어 등록.
- PC 가 돌아오면 APK·IPA 백업(파일은 치웠으니 IPA 는 다시 만들어야 함).
- 지시 없음: 심사 제출, 회화 그림(계획 20편 있음), L2 회화 30편(밑글 `data/newconv/draft/l2.txt`), L0·단어·글자 자료.
- 아티팩트 「우즈베크어 필수 회화」는 검수 전 글이 그대로 남아 있음.

**자주 쓰는 명령**(저장소 루트에서)
- 검사: `flutter analyze lib test` · `flutter test`. 번역이 서버와 같은지 `python3 ~/talkverse-uk/tools/i18n_server_diff.py`.
- 빌드: `~/talkverse/READY/build_turn.sh uz <명령>` 을 백그라운드로(줄 보기 `--list`). 명령은 아래 「앱 운영 사실」.
- 서버 원고: `python3 tools/script_publish.py`(미리 보기) → 「빠짐」이 1 이상이면 uk 에 먼저 물음 → 서버 사본을 `~/talkverse/READY/backup_uz_script_rev<N>_<날짜>/` 에 둠 → `--publish` → 다시 받아 해시 대조 → `assets/data/script_rev.json` 커밋.
- 화면 문구: `python3 tools/i18n/extract_ui.py` → `data/i18n/tr/<언어>.json` 채움 → `python3 tools/i18n/pack_ui.py` → 원고 올리기.
- 뜻풀이 번역: `python3 tools/i18n/extract_content.py` → `data/i18n/content_tr/<언어>/` → `python3 tools/i18n/pack_content.py --upload`.
- 회화 원고: `data/newconv/review/*.txt` 를 고침 → `python3 tools/newconv/to_app.py` → 번역 → 원고 올리기.
- 제미나이 검수: `/usr/bin/python3 ~/talkverse/READY/gemini_turn.py uz <질문 파일> <답 파일>`.

**사용자가 정한 것**(자세히는 아래 「정해진 것」)
- 낱말은 상위 1,000위까지(밖은 회화에 나오면 더함) · 회화 150편 · L3 까지 · 내용은 제미나이 검수를 거침.
- 언어 이름 「Oʻzbekcha」, 아이콘 「Oʻ」. 빌드는 사용자가 말할 때만. 출시국은 `LAUNCH_COUNTRIES.md` 만.
- 일상 업무는 Opus 5.6, 기획과 필수 회화 대본은 Fable.
- 결정할 것은 사용자에게 고르는 방식으로 직접 물음(알림과 함께).
- 저장소는 공개: 비밀·개인 정보·전자책 본문을 넣지 않음. CLAUDE.md 를 만들지 않음.

_2026-12-03 vi `7690f90` 을 복제해 시작. **12-13 외부 리뷰 수정·빌드 10(아래 첫 절)** · 2026-12-10 사용자 지시(uk 전달)로 세션 닫음 — 화면 리뷰 통과(uk 판정, 빌드 7) 뒤 심사 4건(빌드 8)·영어 화면 확인(빌드 9)까지, 심사 제출 대기. 다시 열기 = `~/logs/rc/start_uz_lab.sh`._

## ▶ 지금 상태 (12-25 18:30)
- **빌드 11 나옴**: 커밋 fc85119, https://apps.talkverse.uk/op1L2/1533 , 서명 SHA-1 아래 「앱 운영 사실」 값과 같음, 시험 46개 통과. 폰에서 켜 본 확인은 아직 없음(첫 실행 언어·새 아이콘 「Oʻ」·구독 바꾸기 실구매).
- **서버 원고 rev 11**(12-25): 화면 문구 20개 언어·`grammar/points_uz.json` 올리고 옛 베트남어 자료 26개를 목록에서 뺌(uk 확인). 다시 받아 52개 해시 모두 일치. 서버 파일 자체는 남아 있음. 전 사본 `~/talkverse/READY/backup_uz_script_rev10_20261225/`. 화면 목록 30쪽은 uk 가 올림.
- **서버 원고 rev 12**(12-25 저녁): 필수 회화 1편(tv_01) 두 사람 전화번호를 끝자리까지 부르지 않게(사용자 결정) — 3·7·8·9·10·12줄, 대사 Fable, 제미나이 검수(`data/newconv/gemini/tv/*_phone1225.txt`), 20개 언어 번역. 한글 독음 「콩ʻ이러크」 → 「콘기러크」(to_app.py 의 ngʻ 처리)도 고침. 전 사본 `READY/backup_uz_script_rev11_20261225/`(번역 묶음 포함). 녹음이 없어 다시 녹음할 줄 없음. **빌드 11 앱 안 원고는 옛 번호 그대로**라 서버에서 받아야 바뀜 → 다음 빌드 때 저절로 들어감.
- **서버 원고 rev 13**(12-25 밤): 내려받기 화면 태국어 안내문 속 「나중에」를 단추 글자(ไว้ทีหลัง)와 같게. 나머지 19개 언어는 이미 같음. 전 사본 `READY/backup_uz_script_rev12_20261225/`(th.json·index.json).
- **첫 실행 내려받기(12-25 밤, 사용자 승인, 화면은 다음 빌드부터 · 서버 원고 rev 14)**: 「나중에」를 고르면 켤 때마다 묻지 않음(서버 파일이 바뀌면 다시 물음, 학습자 성별만 바꾼 것으로는 안 물음 = `_askVersion`). 「설정 및 프로필」 → 설정 → 「그림·음성 내려받기」에서 남은 개수·크기를 보고 이어 받기·멈추기. 멈추면 받던 연결도 끊고, 바로 다시 눌러도 새로 받음. 크기는 음성 평균 37KB(서버 400개 실측)로 계산 → 300개 약 11MB. **서버에 우즈베크어 그림은 아직 0장**(받는 것은 음성뿐) — 그림을 올리면 `estimate` 의 그림 크기를 재서 고칠 것. 빌드 11 이 쓰는 옛 문구 6개는 `data/i18n/compat.json` 에 남김. 시험 `test/sync_screen_test.dart`. 전 사본 `READY/backup_uz_script_rev13_20261225/`.
- **이름이 든 회화 문장(12-26, uk 제보) · 서버 원고 rev 15**: 「{0}이 친구를 만난다」 같은 33문장이 영어 말고 19개 화면 언어에서도 영어로 나오던 것 — 틀(`t`)은 먼저 맞는 것을 쓰는데 영어 뜻풀이를 먼저 실었음. ① `ui_lang.dart` 가 틀을 화면 문구 → 고른 언어 → 영어 차례로 쌓음(다음 빌드) ② `pack_ui.py` 가 이름 틀을 화면 문구 묶음에도 실어 깔린 빌드도 서버 원고를 받으면 고쳐짐(옛 코드로 시험해 확인). **이름이 든 문장의 번역을 바꾸면 `pack_content.py --upload` 와 함께 `pack_ui.py` → `script_publish.py --publish` 도 할 것.** 시험 `test/ui_lang_name_template_test.dart`. 전 사본 `READY/backup_uz_script_rev14_20261226/`.
- **엉뚱한 뜻 확인(12-26, 사용자 지시, uk WORDCHECK2) · 서버 원고 rev 16**: 우즈베크어는 단어표·낱말 칩이 아직 없어(칩 0개, 그림 목록 0장) 낱말을 눌러 뜻을 보는 곳이 없음. 회화 30편의 제목·장면·장소·대사 뜻 × 20개 언어가 원고 번역과 같음. 편 끝 「핵심 표현」 가운데 대사에 없던 3개만 대사에 있는 말로 바꿈(tv_05 Oyiga/Jami qancha? → Ijaraga … qidiryapman. / Yana qanday xarajat bor?, l1_sh_17 raqsga tushmoq → raqsga tushirmoqchi). 시험 `test/meaning_check_test.dart` 가 앞으로도 봄. **단어표·칩을 넣을 때 조심**: 낱말 뜻을 화면 문구 번역이 먼저 가로챔(회사 → Office 식) — 낱말 뜻은 따로 찾게 만들 것. 전 사본 `READY/backup_uz_script_rev15_20261226/`.
- **회화 그림 컷 나누기(12-26, uk `READY/CUT_SPLIT_20261226.md`)**: 두 줄에 한 컷 → 대사 줄을 그 편의 컷 수로 고르게(`ArtService.pickCut`, 시험 `test/scene_cut_test.dart`). 지금 uz 장면 그림은 0장이라 보이는 변화 없음, 다음 빌드부터.
- **이어 붙인 줄에 남던 한국어(12-26, WORDCHECK2 마~자) · 서버 원고 rev 17**: 배지 줄 「· 3일 연속」, 커리큘럼 「연습 1/5」·「지난 시험」·「통과」, 시험 문제 머리글, 회화 머리글 「새 회화」, 말하기 세트의 「8문장 / 10초…」, 배지 설명, 「인식: (없음)」이 20개 언어에서 한국어로 남던 것 — `pack_ui.py` 의 `joined()` 가 이미 있는 번역을 이어 만들어 싣는다(조각 번역 `data/i18n/joined.json`). 깔린 빌드 11 코드로도 시험함. **화면에서 글을 이어 붙이면 `joined()` 와 `test/joined_text_test.dart` 에도 더할 것.** 낱말 칩의 짧은 뜻은 옮긴 뒤 자르게 고침(다음 빌드, 지금 칩은 0개). 마·바·사·자는 해당 없음(칩·새 단어·표현 메모 표시·뜻으로 찾기가 없음). 번역이 한 줄 밀린 곳도 `shift_scan.py` 로 못 찾음. 전 사본 `READY/backup_uz_script_rev16_20261226/`.
- **켤 때 첫 화면(12-25 밤, 다음 빌드부터)**: 로고만 오래 보이던 것 — `BootScreen`(「Oʻzbekcha」+도는 표시)을 바로 그리고, `embedInit` 은 기기 안의 것만 읽고 끝남. 서버 원고(3초까지)·그림 목록(8초까지)은 `startupWork` 가 뒤에서 함께 받고, 원고가 늦게 오면 `DialogueRepository.revision` 이 올라 떠 있는 목록이 다시 읽음. `ScriptSync.init` 은 읽는 중이면 끝나기를 기다림. 통합 앱도 같은 길(시험 `test/startup_test.dart`). 기기에서 시간을 재 보지는 않음 — 빌드 뒤 새로 설치해 확인할 것.
- **아이폰 = 0.1.0 (2612251825)** App Store Connect 올림(12-25 18:29, 안드로이드 11 과 같은 커밋 fc85119, Sign in with Apple 권한 들어 있음). TestFlight 에 뜨는지·기기 실행은 확인 전. APK·IPA 둘 다 PC 백업 안 함(PC 재개 뒤, 파일은 치웠으니 IPA 는 다시 만들어야 함). 심사 제출은 지시 없음.

## 12-25 베트남어 앱 잔재 정리 · 회화 문화 점검 8건 · 안드로이드 구독 넘기기 (사용자 결정, uk 전달 앱 비교)
- **회화 8건**(l1_sh_01·12·16·19, tv_01·tv_05) 고침 → 제미나이 검수 → 20개 언어 번역 → **서버 원고 rev 10**. 올리기 전 사본 `~/talkverse/READY/backup_uz_script_rev9_20261225/`. 올린 뒤 다시 받아 해시 전부 일치.
- **숨겨 둔 베트남어 화면·자료 삭제**: 글자와 발음·키보드·언어감각·L0·단어·퀴즈·문장 카드·동네 지도·앱 소개·호칭·성조 팝업·방언 선택, 그 자료(`alphabet`·`cliff`·`freq`·`sentences`·`words`·`wordsets`·`opi`…), 그림(`assets/images`·`character`·`weapons`), 만들던 도구(`tools/*_vi.py`·`tool/`). 되찾을 것이 있으면 커밋 d979d8f 에 있다. 우즈베크어 자료가 생기면 vi 의 지금 화면을 새로 옮겨 온다.
- 회화의 「누적 단어 포함」 단추도 뺌(베트남어 단어장을 우즈베크어 문장에 대던 것). 회화 앞 「새 단어」는 편 파일에 `lemmas` 가 생기면 나온다. 문장 표시는 `lib/widgets/lemma_text.dart`.
- 파일 이름: `curriculum_uz.json`·`grammar/points_uz.json`·`turn_lock.json`·`tools/usage_catalog_uz.py`. 폴더 `dialogues/south/` 는 깔린 빌드 10 과 서버가 쓰는 자리 이름이라 그대로.
- `tools/zealot_push.sh` 앱 이름·서명이 베트남어 앱 값이던 것을 고침(아직 이 도구로 올려 본 적은 없음).
- 서버의 옛 자료 26개는 rev 11 에서 목록에서 뺌(위 「지금 상태」).
- 빌드 10 이 쓰는 옛 문구 번역은 `data/i18n/compat.json` 에 남겨 묶음에 넣는다(빌드 10 을 쓰는 사람이 없어지면 지움).
- 안드로이드 구독(5c6ef66): 기간을 바꾸면 옛 구독을 넘김. **실제 스토어 결제로는 시험 안 함**(상품 등록 전).
- 그림 계획 21건 고침: `~/talkverse/grammar-anim/anim/conv_new/plans_1221/uz.json`(고치기 전 사본 `~/talkverse/READY/backup_uz_plans_20261225/`). 그림은 안 그림.
- 여자 학습자판 연애 상대: 해당 없음(학습자의 연애 상대가 나오는 편이 없고 여자판 줄도 없음).
- **아이콘 = 「Oʻ」, 다른 언어 앱과 같은 공용 모양**(사용자 확정 12-25, 다음 빌드부터; 말풍선 「Uz」 시안은 버림). 다시 만들기: 저장소 루트에서 `~/.venvs/img/bin/python ~/talkverse/branding/make_icon.py "O‘" --font /System/Library/Fonts/HelveticaNeue.ttc --index 10`. 규격 `~/talkverse/branding/ICON_SPEC.md` — `flutter_launcher_icons` 는 쓰지 않음(뺐음).
- `data/` 안의 옛 베트남어 작업 기록(`data/review`·`tts`·`cliff`…)은 앱에 안 들어가 그대로 둠.

## 12-25 토크버스 필수 회화 10편 서버에 올림 — 원고 rev 9 (사용자 승인, uk 전달 NOTICES 12-25)
- Fable 밑글 → 제미나이 검수(M6 크롬 9226, `READY/gemini_turn.py`) → 고칠 줄 고르기·반영 Opus 5.6 → **확정본 `data/newconv/review/tv.txt`**. 프롬프트·답·받은/안 받은 수정 = `data/newconv/gemini/tv/`(`revised_*.txt` 끝 CHANGES).
- 앱 파일: `tools/newconv/to_app.py` 가 확정본을 `south/L1/<분야>/tv_NN.json` 으로(series 태그·전부 무료·목록 맨 앞). 20개 언어 번역 226문장 = `tools/i18n/tv_translate_o56.py`(Opus 5.6, `tools/newconv/o56.sh`) → `pack_content.py --upload`.
- 올리기 전 서버 사본(rev 8) `~/talkverse/READY/backup_uz_script_rev8_20261225/`. 올린 뒤 서버에서 다시 읽어 파일 해시 전부 일치 확인. 테스트 59개 통과.
- 빌드 10 은 뱃지 코드(07ba9f2)가 없어 필수 편이 분야 주제(생활·친구·여행)에 섞여 보인다(코드로 본 것, 화면 확인 안 함). 맨 위 줄·★ 필수는 다음 일괄 빌드부터.
- 남은 것: 그림·음성 없음(이번 승인 밖) · 이용권 문구는 「회화 L1 30편 전부(무료는 20편)」로 고침(uk 판단, 20개 언어, 다음 빌드부터). 옛 문구 번역은 `compat.json` 으로 묶음에 남김 · PC `D:\OneDrive\app project\uz` 폴더에 파일 쓰기가 안 됨(12-18 드라이브 정리 뒤, 다음 빌드 백업 전에 확인).

## 12-21 토크버스 필수 회화 10편 밑글 + 아티팩트 (uk 전달 `READY/RELAY_tv_from_ko_20261221.md`)
- 원고 `data/newconv/draft/tv.txt` — tv_01~10 전부 새로 씀(Fable 하위 에이전트, 140줄). 01 숫자 · 02 시간 · 03 요일 · 04 돈 · 05 큰 숫자 · 06 sen/siz · 07 호칭(aka·opa·xola…) · 08 소유 어미+bor/yoʻq · 09 격 -ga/-da/-dan · 10 시제 -di/-yap-/-a-.
- 아티팩트 「우즈베크어 필수 회화」 https://claude.ai/artifact/2TH7Nkqj2XwqH9wurqYbMp (다시 만들기 `python3 tools/newconv/tv_artifact.py` → `data/newconv/artifact/index.html`).
- **제미나이 검수 안 함**(크롬 없음). 검수 때 볼 곳: tv_01 번호를 한 자씩 부르는 것·11·13줄, tv_02 시각 구어형(oʻnta kam toʻrt), tv_07 singlim/singil 꼴, tv_08 「Oilangiz bormi」, tv_09 학습자가 일부러 틀리는 줄(2·4·6), 값(tv_04 과일값·tv_05 월세 500만 숨). 한국어판보다 설렘으로 끝나는 편이 적다(플러팅 1줄).
- 서버 올림·태그·to_app·빌드·번역·음성·그림 요청은 사용자가 말할 때까지 안 함. 아래 12-14 절의 「12-19 뒤 할 일」은 이 절로 바뀜.

## 12-14 토크버스 필수 회화 — 대기 중 (uk 전달 NOTICES 12-14 11:00·12:00·12:20)
- 앱 코드 끝: 서버 원고의 편 파일에 `series` 가 있으면 L1 맨 위 「토크버스 필수 회화」 줄 + 「★ 필수」 뱃지(커밋 07ba9f2, vi b8ba227d 와 같음). 뱃지 두 문구는 vi 번역을 가져옴(베트남어 「★ 필수」만 번역 남음).
- 원고 0편: 12-14 Fable 하위 에이전트가 한도(429)로 바로 멈춤 — Opus 로 대신 쓰지 않음(사용자 규칙), uz 는 서버에 Opus 판도 없음.
- **12-19 13:00 뒤 할 일**: 멈춘 Fable 에이전트를 SendMessage 로 이어 돌려 `data/newconv/draft/tv.txt`(l1.txt 꼴, tv_01~05, 14줄 안팎) → 제미나이 검수(Opus 하위 에이전트, 프롬프트 `READY/TV_GEMINI_REVIEW_PROMPT_20261214.md`) → `tools/newconv/to_app.py` 에 tv 편 META·`"series": "토크버스 필수 회화"` → `script_publish.py --publish` → 그림 요청서(첫 줄 「Fable 작성 원고」) → uk 한 줄. 에이전트가 사라졌으면 새 Fable 에이전트(model fable)로.
- **빌드는 하지 않는다**(12-14 12:20 사용자: 빌드는 사용자가 말할 때 한 번에, 화면 컷도 그때). 마지막 빌드 = 10.

## 12-13 외부 앱 리뷰 수정 · 빌드 10 (uk 전달 `RELAY_from_uk_20261213.md`, 사용자 지시)
- **안드로이드 최종 = 빌드 10**(0.1.0+10, 커밋 5dcc1dc) https://apps.talkverse.uk/op1L2/1380 · PC 백업 함 · 서버 원고 rev 8 · iOS 는 올리지 않음(통합 앱은 uk).
- 고친 것(high·mid): 구매·복원 예외·복원 30초 제한·기한 지난 구독은 복원됨 아님 · 영수증 400 만 버림 · 종합 이용권 공용 칸 합치기·계정 `all` 도 봄 · usage_log 공용 원본(로그인 때만, 로그아웃·탈퇴 때 비움) · 로그인·탈퇴 20초 제한, 삭제 창에 구독 따로 해지 · 결제창 X·「설정」 해지 안내·상품 없으면 구매 단추 숨김·혜택 「회화 L1 20편 전부(무료는 10편)」·환불은 스토어 정책 · 내려받기는 묻고 시작(나중에=멈춤), 시작 대기 5·8초, main 예외 처리 · 뒤로 가면 소리·인식 멈춤 · 듀오 옆 여백(`core/display_feature_inset.dart`) · 코스 시험 중 뒤로 가기 확인 · 우즈베크어 인식 없는 기기 안내 · 말하기 판정 ʻ ʼ ' ’ 같게 · 이름 뒤 조사 · 글꼴 Inter(ʻ·키릴) · APK 설치 권한·자체 업데이트 코드 삭제, Gradle 9.3.1·AGP 9.1.1·Kotlin 2.4.0 · iOS 권한 문구 영어+한국어, PrivacyInfo.xcprivacy · 개인정보처리방침 공용 주소(https://talkverse.uk/privacy/) · 스토어 문서 3개 다시 씀.
- 해당 없음 3: 탭 아래 흰 띠(uz 탭 줄은 MediaQuery 를 복사하지 않음) · 홈 연속 칩(없음) · L0 상황 지도(L0 과정이 베트남어 자료라 숨김 — 우즈베크어 L0 가 생기면 `READY/L0_MAP_GUIDE.md` 대로).
- 남김 7: 아이콘(베트남어 앱과 같은 「V」 — 새 그림) · 구독 기한을 기기에서 계산(서버 확인 필요) · 안드로이드 구독 바꿀 때 기존 구독 값(상품 등록 뒤) · 「이메일로 로그인」이 모두에게 보임(심사 데모 계정용) · 키 없을 때 디버그 키 서명(사용자 결정) · 베트남어 자료 파일 잔재(숨긴 메뉴용) · 이용권 판매 범위 줄이기(사용자 결정). 화면 컷은 찍지 않음.

## 지금 상태 (2026-12-10 닫을 때)
- **안드로이드 최종 = 빌드 9**(0.1.0+9, 커밋 318a6e1, 12-10) Zealot https://apps.talkverse.uk/op1L2/1324 — 영어 화면 네 곳 확인(`READY/EN_SCREEN_CHECK.md`): 언어감각·어근·글자 메뉴는 uz 에 없음(Scope 숨김), 커리큘럼·홈·회화·이용권 영어 컷 9장에 한글 0(`integration_test/en_check_test.dart`, 컷 `READY/shots/uz/en_check/`). 고친 것: 이용권 갱신 문구를 기간별 문장으로(「every 1 month」), 영어 「1 episodes」 → 단수(`UiLang._enOne`). PC 백업은 PC 이전 중이라 빌드 9 는 안 함. 고친 뒤 다시 찍기는 12-10 18:50 사용자 지시(토큰 절약)로 멈춤 — 단수·갱신 문구는 화면으로 확인 안 함.
- 빌드 8(커밋 1c2d191) https://apps.talkverse.uk/op1L2/1226 — 빌드 7(op1L2/1017) 위에 uk 12-10 심사 4건: ① 로그인 화면 아래 동의 문구 + 이용약관·개인정보처리방침 링크(`LegalLinks(lead:)`, 20개 언어 번역은 id 앱 것) ② 이용권 창을 열 때 상품을 못 받았으면 그때 받기(겹침 방지·10초 제한, `Purchase.reloadProducts`) → 실패면 「다시 시도/닫기」 ③ 아래 탭 이름은 12-08 부터 `UiLang.tr` 이라 고칠 것 없음 ④ 화면 언어를 바꿔도 내려받기 화면이 다시 안 나옴(`SyncScreen.passed`). 로그인 컷 `READY/shots/uz/22_login_consent_ko.png`(`integration_test/login_shot_test.dart`). · PC 백업 `D:\OneDrive\app project\uz\uz-latest.apk` · `~/talkverse/BUILD_DONE.tsv` 기록. 빌드 6 은 옛 로그인 흐름이라 무시.
- **(옛것, 위 12-25 가 최신) iOS = 0.1.0 (2612081447)** App Store Connect 업로드 성공(커밋 92fd288 기준 — 빌드 8·9 의 고침은 아직 iOS 에 없음, 제출 전에 `bash tools/ios_release.sh` 로 다시 올릴 것). 번들 ID 포털 등록·앱 레코드(사용자) 끝.
- **uk 화면 리뷰 통과**(빌드 7, 뜻풀이 20/20, 2차 화면). 화면은 `~/talkverse/READY/shots/uz/`(21장 + sheet_1~3 + uk REVIEW.md). 통합 앱 빌드 때까지 대기.
- **서버 원고 rev 7**(지금은 10, 맨 위 절)(`/art/script/uz`, `assets/data/script_rev.json`). 커리큘럼 `api/curriculum/uz` 는 서버 rev 0 → 앱 안 것 사용.
- 내용: 회화 L1 20편(무료 앞 10편). 화면 문구 20개 언어·L1 뜻풀이 335문장 × 20개 언어 다 채움(짝 수 검사 0건 어긋남, `READY/uz.md`). 남은 번역 없음 — 번역 검사에서 언어마다 「빈 것 3개」는 `ui_src.json` 에 잘못 뽑힌 정규식이라 무시.
- 커밋 안 된 것 없음. 돌고 있는 작업·하위 에이전트·크롬 없음(M4 Gemini 크롬 9274 는 12-10 끔). 시뮬레이터 끔, `flutter clean` 함.

## 남은 작은 것
- (사용자) TestFlight 내부 테스트 그룹에 본인 추가.
- (사용자 지시 필요) 상품 `lang_uz_1m/3m/1y/life` 스토어 등록 → 실기기에서 이용권 화면 확인.
- **Gemini 검수 미실시**: 12-08 사용자가 「제미나이 검수 열어줄께」로 M4 크롬(프로필 `~/chrome-gemini-uz`)을 열게 했으나 로그인 확인 전에 닫음. 다시 할 때 같은 프로필로 켜고 사용자가 로그인했다고 말하면 시작, 끝나면 직접 끈다.

## 다시 열면 할 일 (지시가 있을 때만)
1. L2 회화 30편: 밑글 `data/newconv/draft/l2.txt` 있음 → Claude 검토(줄마다 출처) → `data/newconv/review/l2.txt` → **Gemini 검수 필수** → 커밋. NOTICES 12-03 밤 「젬마 바꿔쓰기를 그만둔다 — 새 본문은 Claude 밑글 그대로」가 옛 젬마 계획보다 우선.
2. 확정되면 `tools/newconv/to_app.py`(META 에 편 줄 추가, `pubspec.yaml` assets 에 `south/L2/<분야>/`) → 테스트 → `tools/script_publish.py --publish` → 화면 목록(`python3 tools/usage_catalog_uz.py <빌드>`) → `~/talkverse/train/moss_pending/uz.tsv` 다시 → 빌드 8 → Zealot → BUILD_DONE.tsv.
3. 그 뒤 L3, 목표 150편 다 쓰면 `~/talkverse/CONV_DONE.tsv`. MOSS 음성(지금은 기기 음성 uz-UZ), L0 문장·낱말(1,000위)·글자·언어감각의 우즈베크어 자료.

## 앱 운영 사실
- Dart 패키지 `uz_app` · applicationId·번들 ID `com.talkverse.uz` · Team `QP8QRMA9CC` · 폰 이름 「우즈베크어 유니버스」/「Uzbek Universe」 · 로그인 client_id `uz`(통합 모드 `talkverse`) · 딥링크 `talkverse.uz://auth`.
- Zealot 앱 이름 **「우즈베크어유니버스」**.
- 서명: M6 debug 키(`~/.android/debug.keystore`, Doppler `ANDROID_DEBUG_KEYSTORE_B64`) — APK SHA-1 `72080258f3b8ebac2c9293fb7dbee3377e77e7bb`. 다른 키면 덮어 설치 안 됨.
- 안드로이드 빌드: `pubspec.yaml` 빌드 번호 +1 → `flutter build apk --release` → `~/bin/zealot-upload build/app/outputs/flutter-apk/app-release.apk "우즈베크어유니버스" -c "<한 줄>"` → `scp … 'pc:D:/OneDrive/app project/uz/uz-latest.apk'` → `~/talkverse/BUILD_DONE.tsv` 한 줄(`lang\tbuild\tcommit\turl\tYYYY-MM-DD HH:MM`) → `flutter clean`.
- iOS: `bash tools/ios_release.sh [--no-build] [--no-upload] [--build N]`(빌드 번호 기본 = KST yymmddHHMM, 같은 번호 재업로드 불가). `--no-build` 때 끝줄 번호는 그 시각이라 실제(아카이브) 번호와 다르다.
- 첫 실행 = (내려받기 →) 화면 언어(기본 = 기기 언어) → 홈. 스플래시·로그인 화면 없음(`lib/screens/start_screen.dart`), 로그인은 「설정 및 프로필」에서만. 딸 수 없는 배지는 숨김(`achievements.dart`), 잠긴 편은 말하기 세트·플래시카드에서 뺌.
- 화면 찍기: `python3 tools/pane_shots.py <UDID> <폴더> integration_test/review_shots_test.dart`(simctl 은 `--display=1` 필요, 스크립트에 들어 있음). 차례: `~/talkverse/READY/shots/.queue` 에 코드 줄 추가 → 맨 윗줄이 내 것이고 `.lock` 이 없을 때만 `mkdir .lock` + owner → 끝나면 owner 지우고 rmdir, 내 줄 삭제.
- 아직 없는 자료(메뉴도 없음): L0 문장·낱말·글자와 발음·언어감각·키보드 연습·동네 지도. 서버 자리(원고·커리큘럼·그림·음성·상품·기기 음성)는 전부 uz.
- 화면 문구: `tools/i18n/extract_ui.py` → `data/i18n/ui_src.json` → `data/i18n/tr/<코드>.json` → `tools/i18n/pack_ui.py`. 뜻풀이: `data/i18n/content_src/` → `content_tr/<언어>/` → 서버 `script/uz/i18n_content/`.
- GitHub `talkverselab/talkverse-uz` **공개** — 비밀·개인 정보·전자책 본문·written_by 목록(`~/talkverse/train/`) 커밋 금지. Actions 꺼 둠(`release.yml` 은 서명 secret 없이 실패).
- M6 디스크 여유 30GB 미만이면 빌드 전에 자기 산출물부터 정리(12-10 28GB).

## 정해진 것
- **가르치는 낱말 = 상위 1,000위까지**(1,000위 밖은 회화에 나오면 단어 목록에 추가). 소수언어 범위: 회화 150편 · L3 까지 · 내용 검수에 Gemini 단계.
- 구간: L0 = 1~92위 · L1 = 93~232 · L2 = 233~690 · L3 = 691~1,000. 무료 = L0 전부 · L1 절반 · L2·L3 구간마다 다섯 편.
- **출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`**, 첫 출시는 한국 1개국. 스토어 등록은 이 목록만(전 세계 선택 금지, 중국 본토 제외).
- 회화 만드는 순서: Claude 밑글 → Claude 검토 → **Gemini 검수 필수** → 커밋(젬마 바꿔쓰기는 12-03 밤 공지로 그만둠).
- 저장소 안에 CLAUDE.md 를 만들지 않는다 — 운영 사실은 이 파일에.
- 사용자 알림 대신 진행률 아티팩트(`data/cliff/progress.html`)·`CONV_DONE.tsv`·`BUILD_DONE.tsv`.

## 받았지만 시작 안 한 일
- (12-03 전자책 세션 전달) 『기적의 영어 섀도잉』 구성·방식을 기준으로 대화 프롬프트를 새로 작성(책 본문 옮겨 싣기 금지). 사용자 확인 후 시작.

## 참고 자료
- 절벽 v1: R1 63 · R2 92 · R3 232 · R4 690(반반 가중), 도구 `tools/cliff/cliff_uz.py`·`coverage_uz.py`, 요약 `data/cliff/uz_cliff_summary.json`. 진행률 아티팩트 https://claude.ai/artifact/7HrrG6z6Rb6F8qezsYwmoK (공개 페이지에 말뭉치·제공처 이름 금지).
- L1 확정본 `data/newconv/review/l1.txt`, Gemini 답 `data/newconv/gemini/raw/l1_*.md`, 프롬프트 `data/newconv/gemini/prompts/`(표·파이프 금지), 보내기 `tools/gemini_send.py`(GEMINI_RAW=1 GEMINI_AUTO=1 GEMINI_CDP_PORT=<포트>, M4 크롬은 터널 `ssh -fN -L <포트>:127.0.0.1:<포트> macmini4`).
- 바꿔쓰기 학습셋 `data/train/paraphrase/uz.jsonl` + `PROMPT_uz.md`(저장소 밖 공개 금지).
- 음성학: `~/talkverse/grammar-anim/phon/`(읽기만), 우즈베크어는 PHOIBLE Inventory 603(uzn).
- 기준 문서: `~/talkverse/VI_STANDARD.md` · `~/talkverse/NOTICES.md` · `~/talkverse/CHANGES.md`.
- 12-25 uz 문법 세션(Azure uz-UZ Madina·Sardor, 사용자 「무료 요금제 맞음, 돌려」): 회화 음성 30편 600줄 처음 올림. 도구 tools/tts/azure_pack.py(계정 id 환경변수 필요, b_gender 없으면 멈춤). 귀로 듣지 않음 — 앱에서 소리 나는지 확인 필요.
  - 같은 날 uz 세션 확인: 서버 목록 600줄(300줄 × 학습자 남·여판) = 원고와 글·독음·뜻 모두 같음, 빠진 줄 0, 파일 600개 받아 해시 일치, 무음·너무 작은 소리 0. 목소리 높낮이로 본 성별 어긋남 0(남 85~180Hz · 여 182~254Hz). uz 는 여자 학습자판 상대가 따로 없어(speakers_f 없음) 두 판의 상대가 같은 사람. 빌드 11 코드가 이 목록을 읽어 녹음을 먼저 쓰므로 새 빌드 필요 없음(코드로 확인, 기기에서 소리는 아직 안 들어 봄). 첫 실행 때 받는 음성 약 11MB(한 판).
