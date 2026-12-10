// 로그인 화면 한 장(동의 문구·약관 링크 확인, uk 12-10) — python3 tools/pane_shots.py <UDID> <폴더> integration_test/login_shot_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/embed.dart';
import 'package:uz_app/screens/account_login_screen.dart';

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

  testWidgets('login shot', timeout: const Timeout(Duration(minutes: 5)), (t) async {
    SharedPreferences.setMockInitialValues({});
    (await SharedPreferences.getInstance()).clear();
    await embedInit();
    await t.pumpWidget(embedApp());
    await wait(t, 2500);
    await t.tap(find.text('한국어').first, warnIfMissed: false);
    await wait(t, 1200);
    await t.tap(find.textContaining('OK').first, warnIfMissed: false);
    await wait(t, 3000);
    AccountLoginScreen.open(t.element(find.byType(Scaffold).first));
    await wait(t, 4000);
    // ignore: avoid_print
    print('SHOT:22_login_consent_ko');
    await wait(t, 2000);
  });
}
