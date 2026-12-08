// 심사용 화면 찍기(uk 12-08) — 실행: python3 tools/pane_shots.py <UDID> <출력폴더> integration_test/review_shots_test.dart
// 'SHOT:<이름>' 줄이 나오면 호스트가 시뮬레이터 화면을 찍는다. 저장소에는 결과 그림을 두지 않는다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/core/ui_lang.dart';
import 'package:uz_app/embed.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  var n = 0;
  Future<void> shot(WidgetTester t, String name, String lang) async {
    await wait(t, 1500);
    n++;
    // ignore: avoid_print
    print('SHOT:${n.toString().padLeft(2, '0')}_${name}_$lang');
    await wait(t, 2000);
  }

  Future<bool> tap(WidgetTester t, Finder f, {int ms = 1500}) async {
    if (f.evaluate().isEmpty) {
      // ignore: avoid_print
      print('MISS: $f');
      return false;
    }
    await t.tap(f.first, warnIfMissed: false);
    await wait(t, ms);
    return true;
  }

  Future<void> back(WidgetTester t) async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).last);
    nav.maybePop();
    await wait(t, 1000);
  }

  Future<void> tab(WidgetTester t, IconData icon) => tap(t, find.byIcon(icon), ms: 1200);

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 20)), (t) async {
    SharedPreferences.setMockInitialValues({});
    (await SharedPreferences.getInstance()).clear();
    await embedInit();
    await t.pumpWidget(embedApp());
    await wait(t, 600);
    await shot(t, 'splash', 'ko');
    await wait(t, 2500);
    await shot(t, 'ui_lang_pick', 'ko');
    await tap(t, find.text('한국어'));
    await tap(t, find.textContaining('OK'), ms: 3000);
    await shot(t, 'login', 'ko');
    await tap(t, find.byKey(const ValueKey('start-skip')), ms: 3000);
    await shot(t, 'home_learn', 'ko');

    // 회화 L1 → 주제 → 편 목록 → 편
    await tap(t, find.byKey(const ValueKey('home-L1')));
    await shot(t, 'dialogue_L1_topics', 'ko');
    await tap(t, find.byKey(const ValueKey('dlg-domain-friends')));
    await shot(t, 'dialogue_list_friends', 'ko');
    await tap(t, find.text('어, 여기서 다 만나네'), ms: 3000);
    await shot(t, 'episode_name_dialog', 'ko');
    await tap(t, find.text('나중에'));
    await shot(t, 'episode_free', 'ko');
    if (await tap(t, find.text('재생'), ms: 3000)) await shot(t, 'episode_play_tts', 'ko');
    await tap(t, find.text('일시정지'), ms: 500);
    await back(t);
    await tap(t, find.byIcon(Icons.lock_rounded), ms: 3000);
    await shot(t, 'episode_locked_tap', 'ko');
    await back(t);
    await back(t);
    await back(t);
    await wait(t, 800);

    await tab(t, Icons.style_outlined);
    await shot(t, 'tab_review', 'ko');
    await tap(t, find.text('문장 말하기'), ms: 2500);
    await shot(t, 'speaking_practice', 'ko');
    await back(t);
    await tab(t, Icons.emoji_events_outlined);
    await shot(t, 'tab_achievement', 'ko');
    await tab(t, Icons.person_outline);
    await shot(t, 'tab_settings', 'ko');
    await tap(t, find.text('화면 언어'), ms: 1500);
    await shot(t, 'ui_lang_settings', 'ko');
    await back(t);
    if (await tap(t, find.textContaining('이용권'), ms: 2500)) await shot(t, 'paywall', 'ko');
    await back(t);
    await tap(t, find.textContaining('로그인'), ms: 2000);
    await shot(t, 'account_login', 'ko');
    await back(t);

    // 영어 화면으로 같은 길
    await UiLang.set('en');
    await wait(t, 3500);
    await tap(t, find.byKey(const ValueKey('start-skip')), ms: 3000);
    await shot(t, 'home_learn', 'en');
    await tap(t, find.byKey(const ValueKey('home-L1')));
    await tap(t, find.byKey(const ValueKey('dlg-domain-friends')));
    await shot(t, 'dialogue_list_friends', 'en');
    await tap(t, find.byType(ListTile), ms: 3000);
    await tap(t, find.text('Later'));
    await tap(t, find.text('나중에'));
    await shot(t, 'episode_free', 'en');
    await back(t);
    await tap(t, find.byIcon(Icons.lock_rounded), ms: 3000);
    await shot(t, 'episode_locked_tap', 'en');
    await back(t);
    await back(t);
    await back(t);
    await tab(t, Icons.person_outline);
    await shot(t, 'tab_settings', 'en');
    if (await tap(t, find.textContaining('ass'), ms: 2500)) await shot(t, 'paywall', 'en');
  });
}
