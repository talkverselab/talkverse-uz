// 영어 화면 확인(uk 12-10 EN_SCREEN_CHECK) — python3 tools/pane_shots.py <UDID> <폴더> integration_test/en_check_test.dart
// 우즈베크어앱은 언어감각·어근·글자 메뉴가 없다(Scope 로 숨김) → 홈·커리큘럼·회화·이용권을 영어로 찍고, 남은 한글을 HANGUL:<컷>:<글> 로 찍는다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/core/ui_lang.dart';
import 'package:uz_app/embed.dart';
import 'package:uz_app/screens/curriculum_screen.dart';
import 'package:uz_app/screens/paywall_screen.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final hangul = RegExp(r'[가-힣]');

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  void scan(WidgetTester t, String name) {
    final seen = <String>{};
    for (final e in find.byType(RichText).evaluate()) {
      final s = (e.widget as RichText).text.toPlainText();
      if (hangul.hasMatch(s) && seen.add(s)) {
        // ignore: avoid_print
        print('HANGUL:$name:${s.replaceAll('\n', ' ')}');
      }
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1800);
    scan(t, name);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  Future<void> step(String name, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      // ignore: avoid_print
      print('SKIP:$name $e');
    }
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);
  Future<void> back(WidgetTester t) async {
    while (nav(t).canPop()) {
      nav(t).pop();
      await wait(t, 500);
    }
  }

  Future<bool> tap(WidgetTester t, Finder f, {int ms = 2000}) async {
    if (f.evaluate().isEmpty) {
      // ignore: avoid_print
      print('MISS: $f');
      return false;
    }
    await t.tap(f.first, warnIfMissed: false);
    await wait(t, ms);
    return true;
  }

  testWidgets('en check', timeout: const Timeout(Duration(minutes: 15)), (t) async {
    SharedPreferences.setMockInitialValues({});
    (await SharedPreferences.getInstance()).clear();
    await embedInit();
    await t.pumpWidget(embedApp());
    await wait(t, 2500);
    await tap(t, find.text('English'), ms: 800);
    await tap(t, find.textContaining('OK'), ms: 3000);
    await UiLang.set('en');
    await wait(t, 10000); // 서버 뜻풀이 묶음(i18n_content/en) 받기
    await shot(t, '01_home_en');

    await step('curriculum', () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const CurriculumScreen()));
      await wait(t, 4000);
      await shot(t, '02_curriculum_stages_en');
      await tap(t, find.textContaining('Stage 1'), ms: 4000);
      await shot(t, '03_curriculum_stage1_en');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await wait(t, 800);
      await shot(t, '04_curriculum_stage1_lower_en');
      await back(t);
    });
    await step('dialogue', () async {
      await tap(t, find.byKey(const ValueKey('home-L1')));
      await shot(t, '05_dialogue_topics_en');
      await tap(t, find.byKey(const ValueKey('dlg-domain-friends')));
      await shot(t, '06_dialogue_list_en');
      await tap(t, find.byType(ListTile), ms: 3500);
      await tap(t, find.text('Later'), ms: 1500);
      await shot(t, '07_episode_en');
      await back(t);
    });
    await step('paywall', () async {
      PaywallScreen.show(t.element(find.byType(Scaffold).first));
      await wait(t, 13000);
      await shot(t, '08_paywall_en');
      await t.drag(find.byType(Scrollable).last, const Offset(0, -900));
      await wait(t, 800);
      await shot(t, '09_paywall_lower_en');
    });
  });
}
