import 'package:flutter_test/flutter_test.dart';

import 'package:uz_app/embed.dart';
import 'package:uz_app/screens/ui_lang_select_screen.dart';

void main() {
  group('Talkverse 앱', () {
    testWidgets('처음 켜면 화면 언어 고르기부터(로그인 화면 없음)', (tester) async {
      await tester.pumpWidget(const TalkverseApp());
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(UiLangSelectScreen), findsOneWidget);
    });
  });
}
