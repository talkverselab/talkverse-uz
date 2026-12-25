import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/screens/speaking_practice_screen.dart';
import 'package:uz_app/services/speak_match.dart';

void main() {
  test('판정: 낱말 단위, 부호·대소문자 무시, 세 낱말 이하는 전부 맞아야', () {
    expect(SpeakMatch.pass('Yaqin joyda dorixona bormi?', 'yaqin joyda dorixona bormi'), isTrue);
    expect(SpeakMatch.pass('Men hali oʻzbekcha yaxshi gapira olmayman.', 'men hali oʻzbekcha yaxshi gapira'), isTrue); // 6 중 5
    expect(SpeakMatch.pass('Men hali oʻzbekcha yaxshi gapira olmayman.', 'men hali oʻzbekcha'), isFalse);
    expect(SpeakMatch.pass('Katta rahmat sizga.', 'katta rahmat'), isFalse);
    expect(SpeakMatch.pass('Ha.', 'ha'), isTrue);
    expect(SpeakMatch.words('oʻzbekcha').length, 1); // ʻ 에서 낱말이 갈리지 않는다
  });

  test('메달: 80% 축하 · 100% 클리어 · 세 단계 모두면 투썸·마스터', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await SpeakMedals.record('t', 1, 80), ['🎉 축하 메달']);
    expect(await SpeakMedals.record('t', 1, 70), isEmpty); // 최고 기록만
    expect(await SpeakMedals.record('t', 2, 90), ['🎉 축하 메달']);
    expect(await SpeakMedals.record('t', 3, 100), ['🏅 클리어 메달', '👍 투썸 메달']);
    await SpeakMedals.record('t', 1, 100);
    expect(await SpeakMedals.record('t', 2, 100), ['🏅 클리어 메달', '👑 마스터 메달']);
    expect(SpeakMedals.master(await SpeakMedals.rates('t')), isTrue);
  });

  testWidgets('학습한 회화가 없으면 안내만', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(const MaterialApp(home: SpeakingPracticeScreen()));
    await t.pumpAndSettle();
    expect(find.text('예시 10문장'), findsNothing);
    expect(find.text('3초'), findsOneWidget);
  });
}
