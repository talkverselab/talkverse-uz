import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/core/embed_env.dart';
import 'package:uz_app/core/ui_lang.dart';
import 'package:uz_app/data/models/dialogue.dart';

/// 엉뚱한 뜻이 나오지 않는지(12-26, uk WORDCHECK2) — 회화 글 전부 × 화면 언어 20개를 앱과 같은 길로 옮겨 원고와 견주고, 칩의 낱말이 대사에 있는지 본다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final eps = [
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.json') && !f.path.endsWith('index.json')) Dialogue.fromEpisode(json.decode(f.readAsStringSync()) as Map<String, dynamic>, 1),
  ];
  Map<String, String> read(String p) => ((json.decode(File(p).readAsStringSync()) as Map)).map((k, v) => MapEntry('$k', '$v'));

  test('회화 제목·장면·장소·대사 뜻은 20개 언어 모두 원고의 번역 그대로 나오고, 옮긴 글을 다시 옮겨도 그대로다', () async {
    final dir = Directory.systemTemp.createTempSync('meaning');
    addTearDown(() async {
      UiLang.code = 'ko';
      await UiLang.reload();
      dir.deleteSync(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final langs = UiLang.langs.map((l) => l.$1).where((c) => c != 'ko').toList();
    final src = <String, Map<String, String>>{};
    // 서버 묶음과 같게 화면 문구와 겹치는 글은 뺀다(tools/i18n/pack_content.py)
    final uiKeys = {...((json.decode(File('data/i18n/ui_src.json').readAsStringSync()) as Map)['s'] as List)};
    for (final c in langs) {
      src[c] = {
        for (final f in Directory('data/i18n/content_tr/$c').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) ...read(f.path),
      };
      File('${dir.path}/${pk('i18n_content')}_$c.json').writeAsStringSync(json.encode({
        's': {for (final e in src[c]!.entries) if (!e.key.contains('{name}') && !uiKeys.contains(e.key)) e.key: e.value},
        't': [for (final e in src[c]!.entries) if (e.key.contains('{name}')) [e.key.replaceAll('{name}', '{0}'), e.value.replaceAll('{name}', '{0}')]],
      }));
    }
    expect(eps.length, greaterThanOrEqualTo(30));
    for (final c in langs) {
      final ui = (json.decode(File('assets/data/i18n/$c.json').readAsStringSync()) as Map)['s'] as Map;
      UiLang.code = c;
      await UiLang.reload();
      void check(String ko, {bool place = false}) {
        if (ko.isEmpty) return;
        // 장소 이름(시장·집…)은 화면 문구와 같은 낱말을 쓴다. 대사·제목·장면은 회화 원고의 번역이어야 한다
        final want = (place ? ui[ko] ?? src[c]![ko] : src[c]![ko]) as String?;
        expect(want, isNotNull, reason: '$c 번역 없음: $ko');
        final got = UiLang.show(ko.replaceAll('{name}', 'Alex'));
        expect(got, want!.replaceAll('{name}', 'Alex'), reason: '$c $ko');
        expect(UiLang.show(got), got, reason: '$c 두 번 옮김: $ko');
      }

      for (final d in eps) {
        check(d.title);
        check(d.sceneM);
        check(d.topic, place: true);
        for (final l in d.lines) {
          check(l.ko);
        }
      }
    }
  });

  test('핵심 표현과 낱말 칩은 그 편 대사에 실제로 있는 말이다', () {
    String n(String s) => s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
    for (final d in eps) {
      final lines = [for (final l in d.lines) ' ${n(l.vi)} '];
      for (final t in d.targets) {
        // 「가 / 나」는 짝(높임·반대말)이라 하나만 있으면 되고, 「…」 자리에는 아무 말이나 온다
        final ok = t.split('/').any((alt) {
          final parts = alt.split('…').map(n).where((x) => x.isNotEmpty);
          return lines.any((l) => parts.every((p) => l.contains(' $p ')));
        });
        expect(ok, isTrue, reason: '${d.key} 대사에 없는 핵심 표현: $t');
      }
      for (final l in d.lines) {
        for (final m in l.lemmasM) {
          expect(' ${n(l.vi)} ', contains(' ${n(m.surface)} '), reason: '${d.key} ${l.num} 대사에 없는 낱말 칩');
        }
      }
    }
  });
}
