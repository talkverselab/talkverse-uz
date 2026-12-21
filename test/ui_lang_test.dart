import 'package:flutter_test/flutter_test.dart';
import 'package:uz_app/core/ui_lang.dart';

void main() {
  test('한국어일 때는 그대로', () {
    expect(UiLang.tr('저장'), '저장');
  });
  test('한글이 없으면 그대로', () {
    expect('Xin chào'.tr, 'Xin chào');
  });
  test('화면 언어 29개(한국어 맨 앞) — 12-13 추가 8개는 끝에, 아랍어·페르시아어만 RTL', () {
    expect(UiLang.langs.length, 29);
    expect(UiLang.langs.first.$1, 'ko');
    expect(UiLang.langs.map((l) => l.$1).skip(21).toList(), ['zh-Hans', 'ru', 'tr', 'pl', 'hu', 'el', 'ar', 'fa']);
    expect(UiLang.langs.map((l) => l.$1).where(UiLang.isRtl).toList(), ['ar', 'fa']);
    expect(arrowFwd, '→');
  });
}
