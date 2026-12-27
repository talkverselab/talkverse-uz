# 우즈베크어앱을 튀르키예어앱 코드로 합칠 때 (2026-12-27, uz 세션 → tr 세션)

기준 코드 = `~/talkverse/tr`(사용자 결정, uk 전달). uz 97371f9 와 tr 06cf0f6 을 읽어서 견줬다. **읽기만 했고 합쳐서 돌려 보지는 않았다.**
비교: uz lib 56개 · tr lib 85개 · 이름이 같은 파일 30개(내용까지 같은 것은 `usage_log.dart`·`core/display_feature_inset.dart` 둘).
기준을 tr 로 잡는 데 이견 없음 — 단어장·문법·L0·언어감각·퀴즈가 tr 에만 있고, uz 는 회화 30편뿐이다.

## 1. uz 가 나은 곳

### 옮길 것
| uz 파일 | 무엇 | tr 은 지금 |
|---|---|---|
| `account/entitlement.dart` | 계정의 종합 이용권(`Account.has('all')`)도 봄 | **`Account.has(lang)` 과 기기 구매만 봄** → 다른 기기에서 종합 이용권을 산 사람이 로그인해도 안 열릴 수 있음. 서버가 언어별로 풀어 주는지는 확인 안 함 |
| `account/account.dart`·`entitlement.dart` | 말하기 시험 권한(`exam`, 프로+OPI) | 없음(uz 에도 파는 시험 상품은 없음, 틀만) |
| `services/speak_match.dart` | ʻ ʼ ‘ ’ ' ` 를 **지우고** 견줌 | 문장부호를 **빈칸으로** 바꿔 o'zbek 이 「o zbek」으로 갈라짐 → 우즈베크어 말하기가 맞게 말해도 틀림이 됨. **꼭 옮길 것** |
| `services/content_sync.dart` 의 `_askVersion` | 학습자 성별만 바꾼 것으로는 내려받기를 다시 안 물음. 음성도 함께 내려받음 | 그림만 내려받고 음성은 `dialogue_audio.dart` 가 따로 |
| `core/ui_lang.dart` | 화면 문구 → 고른 언어 → 영어 차례로 틀을 찾음(이름이 든 문장 33개) | 틀 쌓는 방식이 다름 — uz 자료로 `test/ui_lang_name_template_test.dart` 를 돌려 볼 것 |
| `tools/i18n/pack_ui.py` 의 `joined()` + `data/i18n/joined.json` | 이어 붙인 줄(배지·커리큘럼·말하기 세트)의 번역. 깔린 앱도 서버로 고쳐짐 | 코드에서 조각마다 번역해 붙임(그쪽이 더 나은 방식). 합친 뒤에도 **빌드 11 이 남아 있는 동안 uz 묶음에는 `joined()` 를 계속 실을 것** |
| `widgets/lemma_chips.dart` 의 `shortGloss` | 짧은 뜻을 옮긴 뒤 자름 | 넘겨받은 글을 자름 — 부르는 쪽이 이미 옮긴 글을 주는지만 확인 |

### 비슷해서 tr 것을 쓰면 되는 것
첫 화면 바로 그리기, 구독 바꾸기, 상품 다시 불러오기, 시험 중 뒤로 가기 확인, 컷 나누기(`cutNo`·`pickCut`), 「나중에」 기억, 필수 회화 묶음(`series`), 두 화면 기기 여백.
낱말 뜻 번역은 tr 의 `trWord` 가 낫다(uz 에는 없음).

### uz 에만 있는 파일의 역할
| 파일 | 역할 | tr 의 짝 |
|---|---|---|
| `account/` 4개 | 로그인(account) · 이용권 판정(entitlement) · 편·단계 잠금(locks) · 스토어 결제(purchase) | `data/account·entitlement·purchase.dart` |
| `core/scope.dart` | 편이 있는 회화 단계만 보이기(`{'L1'}`) | 없음 → 언어 설정값으로 |
| `core/app_prefs.dart` | 독음 표시·학습자 이름/성별·마지막 편·들은 편 | `learner_prefs`·`ko_reading`·`dialogue_service` |
| `screens/boot_screen.dart` | 준비하는 동안의 첫 화면(「Oʻzbekcha」) | `embed.dart` 의 `StartingScreen` |
| `screens/start_screen.dart` | 첫 실행 갈림길: 화면 언어 고르기 → 홈 | `embed.dart` |
| `screens/home_shell_screen.dart` | 탭 4개: 배우기·복습·달성률·설정 및 프로필 | `main_screen.dart` |
| `screens/dialogue_home_screen.dart` | 회화 목록: 단계 → 주제 → 편, 필수 회화가 맨 위 | `dialogue_screen`·`conversation_screen` |
| `screens/dialogue_flashcard_screen.dart` | 회화 한 편을 카드로 | `dialogue_card_screen` |
| `screens/achievement_screen.dart` + `services/achievements.dart` | 달성률 탭·배지·연속 일수. 딸 수 없는 배지는 숨김 | `achievement_desk`·`achievement_service`·`progress_screen`(배지 구성이 다름) |
| `services/curriculum_config.dart` | 커리큘럼 단계 목록: 앱 안 json 과 서버 중 rev 가 큰 것 | `curriculum.dart` 의 `CurriculumContent` |
| `services/curriculum_store.dart` | 커리큘럼 진행 기록(코스·복습·연속) | `curriculum.dart` 의 `Curriculum` |
| `services/stt_service.dart` · `core/speech_service.dart` | 음성 인식 · 기기 음성 읽기 | `speech_service` · `tts_service`(**이름이 엇갈리니 주의**) |
| `widgets/dream_sky.dart` | 파스텔 그라데이션 바탕 | `tr_decor`·`spanish_decor` |
| `widgets/lemma_text.dart` | 낱말 밑줄·누르면 뜻 창. 지금 uz 는 낱말 표시가 0개라 그냥 글 | 같은 이름 파일 있음 |
| `widgets/episode_word_intro` · `episode_grammar_intro` | 회화 앞 새 단어 · 문법(uz 는 자료 0) | `episode_intro.dart` |

## 2. 한 벌로 맞추면 안 되는 값

| 항목 | 우즈베크어 값 |
|---|---|
| 언어 코드 · 저장 접두 | `uz` · `uz_`(tr 은 `storePrefix`) |
| Dart 패키지 이름 | `uz_app` — 통합 앱 `~/talkverse/talkverse-app` 이 `uz_app/embed.dart`·`account/account.dart`·`account/purchase.dart` 를 부름. 자리를 옮기면 통합 앱도 고쳐야 함(uk 몫) |
| 안드로이드 applicationId · iOS 번들 ID | 둘 다 `com.talkverse.uz` (tr 은 안드로이드 `…turkish_universe`, iOS `…turkishUniverse` 로 서로 다름) |
| 로그인 | client_id `uz`, 딥링크 `talkverse.uz` |
| 상품 ID | `lang_uz_1m` `lang_uz_3m` `lang_uz_1y` `lang_uz_life` + 공통 `all_1y` `all_life` |
| 앱 이름 | 우즈베크어 유니버스 / Uzbek Universe. Zealot 「우즈베크어유니버스」 |
| 아이콘 | 「Oʻ」(사용자 확정 12-25) |
| 음성 | 읽기 `uz-UZ`, 인식 `uz_UZ`. 기기에 없으면 안내 |
| 화면 언어 | 20개 + 한국어. 가르치는 말인 `uz` 는 뺌. tr 은 `uz` 를 넣고 `tr` 을 뺌 |
| 글자 | 라틴 문자, ʻ(U+02BB)·ʼ(U+02BC). 글꼴 Inter. **소문자 바꾸기는 보통 `toLowerCase`** — tr 의 `trLower`(I→ı)를 쓰면 Ism → ısm 이 되어 낱말을 못 찾음(`trLower`·`art_service._lower`·`dialogue_audio.sameText`·`episode_intro._low`). `sameText` 는 두 쪽을 같게 바꾸므로 괜찮음 |
| 독음 | uz 규칙은 `tools/newconv/to_app.py`(ngʻ → 「ㄴㄱ」). tr 의 `rd_tr.py`·`tr_phonetics` 를 쓰지 말 것 |
| 접사·모음조화 | `tr_affixes`·`tr_phonetics`·`tr_sound_sheet` 는 튀르키예어 전용. 표준 우즈베크어는 모음조화가 없음 |
| 자료 범위 | 낱말 상위 1,000위 · 회화 목표 150편(지금 30) · L3 까지. L0 1~92 · L1 93~232 · L2 233~690 · L3 691~1,000위 |
| 무료 범위 | L0 전부 · L1 절반(필수 10편은 모두 무료) · L2·L3 은 구간마다 다섯 편. 편 파일의 `free` |

**uz 에서 끌 메뉴(자료가 없음)**: 글자와 발음 · L0 문장·동네 지도 · 언어감각 · 단어장·주제별 단어·단어 카드·퀴즈 · 문장 카드·청크 검색 · 접사·동사 · 문법 강의·문법 시험(`points_uz.json` 0개).
켜 둘 것: 회화 · 회화 카드 · 말하기 연습 · 커리큘럼 · 달성률 · 설정 및 프로필. 나만의 대본은 지금 꺼져 있음(`kCustomScriptLive = false`).

### 깔린 앱의 학습 기록 — 그냥 바꾸면 사라짐
접두는 둘 다 `<언어>_` 이지만 이름·모양이 다르다. 업데이트 때 한 번 옮기는 코드가 필요하다.
| 기록 | uz | tr |
|---|---|---|
| 끝까지 들은 편 | `uz_done_episodes` 목록, 값 `<저장소키>:<편id>` | `tr_achievements_v1` JSON 의 `episodes` |
| 마지막 편 | `uz_last_episode` | `tr_dialogue_last` |
| 말하기 | `uz_speak_rate_<편>_<단계>` · `uz_speak_best_<편>_<줄>` | `tr_speak_best_<턴 id>` |
| 커리큘럼 | `uz_curriculum_v1`, `dailyGoal` 이 숫자(1·2·3) | `tr_curriculum_v1`, `dailyGoal` 이 글자(`normal` 등) |
| 화면 언어 | `uz_ui_lang` | 열쇠 이름 `app_lang` |
| 독음 표시 | `uz_show_ko_reading_v2` | 열쇠 이름 `show_ko_reading` |
| 달성률 날짜 | `uz_ach_days`·`uz_ach_*` | `achievements_v1` 안 |
| 구매 | `uz_iap_owned2`·`uz_entitlement_v1`·`uz_iap_pending` | 같은 이름, 접두만 다름 |
| 받은 그림·음성 | `<지원 폴더>/uz_art` | `<지원 폴더>/tr/art` |
| 받은 원고 | `<지원 폴더>/uz/script` | `<지원 폴더>/tr/script`(같은 꼴) |

⚠ tr 의 `Prefs._migrate` 는 접두가 없는 열쇠를 **모두** 옮기고 지운다. uz 접두로 그대로 돌리면 학습자 이름·성별 같은 공통 열쇠까지 `uz_` 로 옮겨지고, 접두가 `uz_` 로 시작하지 않는 것은 전부 대상이 된다. uz 는 정한 열쇠만 옮긴다(`embed.dart` `migrateStorage`).

### 회화 자료의 모양
uz 는 `dialogues/south/L1/<분야>/<편>.json`, 단계 칸 `cliff`, 여성·남성 칸 `b_gender`. tr 은 `dialogues/R0~R3/<분야>/`, 단계 칸 `region`·`island`, 목록 `_release.json`. 줄 칸(`num`·`speaker`·`tl`·`rd`·`ko`)은 같다.
편 id 는 바꾸지 말 것 — 녹음 600개·학습 기록·커리큘럼·번역이 모두 편 id 에 묶여 있다.

## 3. 그림 — 같이 쓰면 안 되는 것
서버의 uz 그림은 **낱말 0장·장면 0장**이라 옮길 그림도, uz 만의 금지 목록도 아직 없다. 아래는 tr·kk 그림 목록의 이름을 보고 고른 것이다. **그림을 눈으로 하나씩 보지는 않았고, 우즈베크어 낱말은 사전과 대조하지 않았다.**

- **철자로 잇지 말고 뜻(concept)으로 이을 것.** 튀르키예어와 철자가 같아도 뜻이 다르다: dil(tr 언어·혀 / uz 마음), ot(tr 풀 / uz 말), son(tr 끝 / uz 숫자), kul(tr 종 / uz 재).
- **튀르키예 음식·물건**: çay(튤립 모양 잔), simit, Türk kahvesi, kahvaltı, döner, lahmacun, pide, İskender, baklava, künefe, lokum, dondurma, boza, salep, şalgam, kokoreç, kumpir, midye dolma. 이름이 닮아도 모양이 다른 것: pilav ≠ palov(osh), mantı(아주 작음) ≠ manti(큼), ekmek ≠ non(둥근 무늬 빵).
- **나라가 드러나는 낱말**: 나라·국기·지도·국민·돈·군인·대통령·결혼식·가족·집·전통옷. 튀르키예판이나 카자흐판을 쓰지 말고 새로 그림.
- **카자흐 고유**: 말고기(қазы·қарта·жал-жая), қымыз, шұбат, бешбармақ, 유르트·초원 배경, 돔브라, 카자흐 전통옷.
- **카자흐와 같이 써도 될 만한 것(눈으로 본 뒤)**: 만트, 락만, 삼사, 샤시륵, 아이란, 쿠르트, 카이막, 과일·견과. 난은 무늬가 다를 수 있음.
- **종교·술**: tr 이 떼어 놓은 allah·içki 와 kk 에서 숨긴 신·고개(십자가) 그림은 uz 에도 쓰지 않음.
- **장면 그림은 같이 쓰지 말 것**: 편 id 가 겹치면 남의 회화 그림이 붙는다. 실제로 kk 와 uz 는 `l1_sh_01` 같은 id 가 겹치고 내용이 다르다. 주소에 언어를 꼭 넣을 것.
- uz 장면 그림 계획 20편은 `~/talkverse/grammar-anim/anim/conv_new/plans_1221/uz.json`(타슈켄트·사마르칸트·리슈톤 배경, 편마다 4컷). 필수 회화 10편은 계획이 없음.

## 4. 서버
| | uz | tr |
|---|---|---|
| 원고 | `/art/script/uz` rev **17**, 파일 52개 | `/art/script/tr` rev 48, 332개 |
| 뜻풀이 번역 | `script/uz/i18n_content/<언어>.json` 20개(원고 목록 밖, ETag 로 확인) | 같은 꼴 |
| 회화 음성 | `/art/uz/audio/manifest` 600줄(300줄 × 학습자 남·여판) | 3,658줄 |
| 그림 | 낱말 0 · 장면 0 | 1,675 · 56 |
| 커리큘럼 | `talkverse.uk/api/curriculum/uz` rev 0(빈 것) → 앱 안 `curriculum_uz.json` rev 1 사용 | rev 3 |

- **깔린 uz 앱(빌드 10·11, TestFlight)은 지금 주소와 파일 자리를 계속 읽는다.** 새 앱이 다른 모양을 읽더라도 `dialogues/south/…`·`grammar/points_uz.json`·`i18n/…` 를 지우거나 모양을 바꾸지 말 것. 새 모양은 새 자리에 더한다.
- rev 는 앱마다 따로 세고, 앱에 든 rev 보다 커야 받는다. uz 의 다음은 18. **tr 의 48 을 uz 에 이어 쓰거나 번호를 되돌리지 말 것.**
- 그림 표는 언어 칸(`lang`)으로 나뉜다. 같이 쓸 그림은 파일을 복사하지 말고 uz 줄이 공용 그림을 가리키게 한다(tr·kk 도 다른 언어 그림을 그렇게 쓴다).
- 녹음은 줄의 글이 원고와 같을 때만 나온다. 대사를 고치면 그 줄은 기기 음성으로 바뀐다.
- 이름이 든 문장의 번역을 바꾸면 `pack_content.py --upload` 와 `pack_ui.py` + 원고 올리기를 함께 해야 한다.
- 옛 빌드가 쓰는 문구 번역은 `data/i18n/compat.json` 에 있다. 빌드 10·11 이 남아 있는 동안 빼지 말 것.
- 서버 파일 지우기는 uk 만 한다.

## 5. 빌드
| | uz | tr 과 다른 점 |
|---|---|---|
| 버전 | `0.1.0+11`, 다음 안드로이드 번호는 **12** | tr 은 빌드 74 까지 나감. 번호를 같이 쓰면 안 됨(uz 를 75 로 올리면 되돌릴 수 없음) |
| 안드로이드 서명 | `android/key.properties` 가 없어 이 맥의 디버그 키로 서명. SHA-1 `72:08:02:58:…:77:E7:BB` | tr 은 `key.properties` 의 다른 키(SHA-1 `9C:C4:BC:…`). **tr 키로 uz 를 빌드하면 덮어 설치가 안 되고 학습 기록이 사라짐** |
| iOS | 팀 `QP8QRMA9CC` 자동 서명, 최소 iOS 15.0, 빌드 번호 = 시각(yymmddHHMM). 마지막 `2612251825` | 같은 방식 |
| 권한 | 마이크·음성 인식, Sign in with Apple, `PrivacyInfo.xcprivacy`, 권한 문구 영어+한국어 | 문구에 언어 이름이 들어감 |

- `tools/ios_release.sh` 는 **tr 것을 쓸 것**: PC 백업 건너뛰기(`IOS_PC=none`)와 실제 빌드 번호 읽기가 있다. 여기에 성공 판정을 `** EXPORT SUCCEEDED **` 로만 하는 고침(본보기 el `89e4a859`)을 넣을 것. uz 스크립트는 이 고침 전이라 실패해도 「업로드 끝」이라고 나올 수 있다.
- 두 앱을 이어 빌드할 때 `build/` 를 같이 쓰면 앞 앱의 결과가 올라갈 수 있다. 앱마다 `flutter clean` 하거나 폴더를 나누고, 올리기 전에 번들 ID·서명·번호를 확인할 것.
- 기다리는 일(모두 사용자 지시·확인이 있어야 함): 다음 빌드 12, 상품 4개 스토어 등록, TestFlight 내부 그룹, 심사 제출, PC 백업.
