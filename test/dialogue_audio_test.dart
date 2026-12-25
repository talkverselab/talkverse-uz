import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/core/app_prefs.dart';
import 'package:uz_app/data/models/dialogue.dart';
import 'package:uz_app/services/content_sync.dart';
import 'package:uz_app/services/dialogue_audio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('음성이 있는 줄은 음성 본문을 쓰고, 없으면 번들 본문', () {
    ContentSync.instance.audioIndex = {
      'south': {
        'e': {
          1: {'m': const AudioLine('audio/uz/e/01_m.mp4?v=1', 1000, 'Salom, Min', '살롬 민', '안녕 민'), 'f': const AudioLine('audio/uz/e/01_f.mp4?v=1', 1000, 'Salom, Min opa', '살롬 민 오파', '안녕')},
        },
      },
    };
    AppPrefs.learnerGender.value = 'male';
    const l = DialogueLine(ep: 'e', num: 1, sp: 'B', vi: 'Salom, {name}', ko: '안녕 {name}');
    const none = DialogueLine(ep: 'e', num: 2, sp: 'B', vi: 'Ha, {name}', ko: '네');
    expect(l.viText, 'Salom, Min');
    expect(l.hasName, false);
    expect(none.hasName, true);
    AppPrefs.learnerGender.value = 'female';
    expect(l.viText, 'Salom, Min opa');
    ContentSync.instance.audioIndex = {};
    expect(DialogueAudio.line('e', 1), null);
    expect(l.hasName, true);
    expect(jsonEncode(1), '1');
  });
}
