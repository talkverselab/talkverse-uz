import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/core/app_prefs.dart';
import 'package:uz_app/screens/achievement_screen.dart';
import 'package:uz_app/services/achievements.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('달성률: 갈래별 전체 수가 잡히고 배지는 10개 넘게, 기록하면 오른다', () async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.load();
    final s0 = await Achieve.snapshot();
    expect(s0.badges.length, greaterThanOrEqualTo(10));
    expect(s0.earned, 0);
    expect(s0.overall, 0);
    for (final a in s0.areas) {
      expect(a.total, greaterThan(0), reason: a.key);
    }
    // 우즈베크어 자료가 없는 갈래(글자·키보드·언어감각·L0·절벽 단어)는 숨긴다(lib/core/scope.dart)
    expect(s0.areas.map((a) => a.key).toList(), ['dlg_L1']);
    expect(s0.badges.any((b) => b.id.startsWith('cliff') || b.id.startsWith('l0')), isFalse);
    await Achieve.mark('alpha', 'v_aw');
    final s1 = await Achieve.snapshot();
    expect(s1.streak, 1);
    expect(Achieve.streakOf({'2026-12-01', '2026-12-02', '2026-12-03'}, DateTime(2026, 12, 3)), 3);
    expect(Achieve.streakOf({'2026-12-01', '2026-12-02'}, DateTime(2026, 12, 3)), 2); // 오늘 아직 안 했어도 어제까지 이어짐
    expect(Achieve.streakOf({'2026-12-01'}, DateTime(2026, 12, 3)), 0);
  });

  testWidgets('달성률 탭: 전체 %·갈래 막대·배지', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(390, 2600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() => Achieve.snapshot());
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: AchievementPane())));
    for (var i = 0; i < 8; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump();
    }
    expect(find.byKey(const ValueKey('ach-overall')), findsOneWidget);
    expect(find.byKey(const ValueKey('ach-area-dlg_L1')), findsOneWidget);
    expect(find.byKey(const ValueKey('ach-badge-streak7'), skipOffstage: false), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
