import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/core/embed_env.dart';
import 'package:uz_app/core/ui_lang.dart';

/// 이름이 든 회화 문장(틀)이 영어 말고 다른 화면 언어에서도 영어로 나오던 것(12-26) — 틀은 먼저 맞는 것을 쓴다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// 이름이 든 문장 원고 {한국어: 번역}.
  Map<String, String> src(String code) => {
        for (final f in Directory('data/i18n/content_tr/$code').listSync().whereType<File>().where((f) => f.path.endsWith('.json')))
          for (final e in (json.decode(f.readAsStringSync()) as Map).entries)
            if ('${e.key}'.contains('{name}')) '${e.key}': '${e.value}',
      };

  test('이름이 든 문장은 20개 화면 언어 모두 고른 언어로 나온다', () async {
    final dir = Directory.systemTemp.createTempSync('name_tpl');
    addTearDown(() async {
      UiLang.code = 'ko';
      await UiLang.reload();
      dir.deleteSync(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);

    final langs = UiLang.langs.map((l) => l.$1).where((c) => c != 'ko').toList();
    expect(langs.length, 20);
    final all = {for (final c in langs) c: src(c)};
    expect(all['en'], isNotEmpty);
    for (final c in langs) {
      // 기기에 받아 둔 뜻풀이 묶음. 「시험용」 틀은 화면 문구 묶음에 없는 것 — 싣는 차례만으로 이기는지 본다
      File('${dir.path}/${pk('i18n_content')}_$c.json').writeAsStringSync(json.encode({
        's': {'시험 문장': 'S-$c'},
        't': [
          for (final e in all[c]!.entries) [e.key.replaceAll('{name}', '{0}'), e.value.replaceAll('{name}', '{0}')],
          ['시험용 {0} 틀', '$c <{0}>'],
          if (c == 'en') ['영어만 {0} 있음', 'only en {0}'],
        ],
      }));
    }
    for (final c in langs) {
      expect(all[c]!.keys.toSet(), all['en']!.keys.toSet(), reason: c);
      UiLang.code = c;
      await UiLang.reload();
      for (final e in all[c]!.entries) {
        expect(UiLang.tr(e.key.replaceAll('{name}', 'Alex')), e.value.replaceAll('{name}', 'Alex'), reason: c);
      }
      expect(UiLang.tr('시험용 Alex 틀'), '$c <Alex>');
      expect(UiLang.tr('시험 문장'), 'S-$c');
      expect(UiLang.tr('영어만 Alex 있음'), 'only en Alex', reason: '고른 언어에 없으면 영어라도');
      // 깔린 앱: 화면 문구 묶음에도 같은 틀이 있다
      final t = {for (final x in (json.decode(File('assets/data/i18n/$c.json').readAsStringSync()) as Map)['t'] as List) x[0]: x[1]};
      for (final e in all[c]!.entries) {
        expect(t[e.key.replaceAll('{name}', '{0}')], e.value.replaceAll('{name}', '{0}'), reason: c);
      }
    }
  });
}
