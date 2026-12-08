import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uz_app/embed.dart';
import 'package:uz_app/screens/splash_screen.dart';

void main() {
  group('Talkverse 앱', () {
    testWidgets('앱이 스플래시 화면으로 부팅된다', (tester) async {
      await tester.pumpWidget(const TalkverseApp());
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SplashScreen), findsOneWidget);
      // 스플래시는 1.8초 뒤 다음 화면으로 넘어가는 타이머를 건다 — 그 타이머가 끝나게 둔 뒤 화면을 걷는다
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
