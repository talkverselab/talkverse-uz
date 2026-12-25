import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final files = Directory('assets/data').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json') && !f.path.endsWith('script_rev.json')).toList();

  test('앱 묶음 원고에 작업 기록 칸(AI 이름·출처)이 없다 — 심사 점검 11-23', () {
    const keys = {'review', 'grok', 'grok_rewrite', 'draft', 'prev', 'src', '_note'};
    final bad = <String>[];
    void walk(Object? o, String f) {
      if (o is Map) {
        for (final e in o.entries) {
          if (keys.contains(e.key)) bad.add('$f#${e.key}');
          walk(e.value, f);
        }
      } else if (o is List) {
        for (final v in o) {
          walk(v, f);
        }
      }
    }

    for (final f in files) {
      walk(json.decode(f.readAsStringSync()), f.path);
    }
    expect(bad, isEmpty);
  });

  test('베트남어 앱에서 온 자료가 없다 — 베트남어 글자는 화면 언어 vi 번역에만(앱 비교 12-25)', () {
    final vi = RegExp('[ăđơưạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ]', caseSensitive: false);
    final bad = [
      for (final f in files)
        if (!f.path.endsWith('i18n/vi.json') && !f.path.endsWith('i18n/mn.json') && vi.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(bad, isEmpty);
    expect(files.where((f) => f.path.contains('_vi')), isEmpty);
  });
}
