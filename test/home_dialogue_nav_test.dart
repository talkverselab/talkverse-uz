import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/data/models/dialogue.dart';
import 'package:uz_app/data/repositories/dialogue_repository.dart';
import 'package:uz_app/screens/dialogue_home_screen.dart';
import 'package:uz_app/screens/home_shell_screen.dart';

/// 2026-11-25 「일본어 앱처럼 · 회화 도메인은 레벨에 들어가면 · 플러팅·문장 카드는 회화 사이사이」.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('사이사이 끼우기 — 본편 4편마다 하나, 남으면 끝에', () {
    Dialogue d(int i) => Dialogue(id: i, topic: '', title: 't$i', twist: '', lines: const []);
    final base = [for (var i = 0; i < 9; i++) DomainItem.episode(d(i), DialogueRepository.fresh)];
    final extra = [for (var i = 0; i < 3; i++) DomainItem.episode(d(100 + i), DialogueRepository.flirt)];
    final out = interleave(base, extra);
    expect(out.length, 12);
    expect([for (final x in out) x.dialogue!.id], [0, 1, 2, 3, 100, 4, 5, 6, 7, 101, 8, 102]);
    expect(interleave(base, const []).length, 9);
  });

  test('단계 = 절벽구간 L1~L4 — 편 파일의 cliff 로 나뉘고, 옛 묶음(챗 대화·플러팅·문장 카드)은 L2 안에 낀다', () async {
    expect([for (final l in DialogueLevel.all) l.code], ['L1', 'L2', 'L3', 'L4']);
    final all = [for (final l in DialogueLevel.all) await loadDomains(l)];
    int fresh(Map<String, List<DomainItem>> by) => by.values.expand((x) => x).where((x) => x.repo == DialogueRepository.fresh).length;
    expect(all.map(fresh).reduce((a, b) => a + b), 30); // 새 회화 전체가 어느 한 단계에 들어 있다(지금은 L1 20편 + 토크버스 필수 회화 10편)
    expect(fresh(all[0]), 30);
    expect(all[0][kEssential]!.length, 10); // 필수 회화는 series 태그로 맨 위 줄에 모인다
    // 주제는 다섯 개(여행·생활·연애·친구·문화·일·공부)로만 — 채팅 편은 친구·문화에 묶인다
    for (final by in all) {
      expect(by.keys.toSet().difference({'travel', 'life', 'love', 'friends', 'work', kEssential}), isEmpty); // 필수 회화(series 태그)는 맨 위 줄
    }
    expect(all[0]['friends']!.length, greaterThanOrEqualTo(6));
    expect(domainLabel('friends'), '친구·문화');
  });

  for (final size in [const Size(300, 800), const Size(390, 844), const Size(1024, 768)]) {
    testWidgets('홈 ${size.width.toInt()}px — 탭 4개·줄 메뉴, 종결사·기능어 타일은 홈에 없다', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: HomeShellScreen()));
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      expect(find.text('배우기'), findsWidgets);
      expect(find.text('복습'), findsWidgets);
      // 우즈베크어 자료가 없는 메뉴(탐색 탭·L0·언어감각·절벽 단어)는 숨기고, 회화는 편이 있는 L1 만(lib/core/scope.dart)
      expect(find.text('탐색'), findsNothing);
      expect(find.byKey(const ValueKey('home-l0')), findsNothing);
      expect(find.text('언어감각 익히기'), findsNothing);
      expect(find.byKey(const ValueKey('home-cliff-words'), skipOffstage: false), findsNothing);
      expect(find.byKey(const ValueKey('home-L1'), skipOffstage: false), findsOneWidget);
      for (final k in ['home-L2', 'home-L3', 'home-L4']) {
        expect(find.byKey(ValueKey(k), skipOffstage: false), findsNothing);
      }
      expect(find.text('주제별 회화'), findsNothing);
      expect(find.text('토크버스 커리큘럼'), findsNothing);
      expect(find.text('플러팅 팩'), findsNothing);
      expect(find.text('챗 대화'), findsNothing);
      expect(find.text('종결사'), findsNothing); // 언어감각 익히기 안에만
      expect(find.text('기능어'), findsNothing);
    });
  }

  testWidgets('회화 → 레벨 → 주제 → 편 목록(폰)', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final errs = <String>[];
    final old = FlutterError.onError;
    FlutterError.onError = (d) => errs.add(d.toString(minLevel: DiagnosticLevel.info).split('\n').take(14).join('\n'));
    addTearDown(() => FlutterError.onError = old);
    try {
    await t.pumpWidget(const MaterialApp(home: DialogueHomeScreen()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 800)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('L1 · 챗으로 갈 수 있는 교두보'), findsOneWidget);
    expect(find.text('L2 · 친구를 만들 수 있는 교두보'), findsNothing); // 편이 없는 단계는 숨는다(지금은 L1 만)
    expect(find.text('친구·문화'), findsNothing); // 주제는 레벨에 들어가야 나온다
    await t.tap(find.byKey(const ValueKey('dlg-level-L1')));
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('dlg-map-L1')), findsNothing); // 지도는 베트남어 동네라 숨김
    await t.scrollUntilVisible(find.byKey(const ValueKey('dlg-domain-friends')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('친구·문화'), findsWidgets);
    await t.tap(find.byKey(const ValueKey('dlg-domain-friends')));
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('줄'), findsWidgets);
    } finally {
      FlutterError.onError = old;
    }
    expect(errs, isEmpty, reason: errs.join('\n---\n'));
  });
}
