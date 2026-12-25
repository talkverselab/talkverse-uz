import 'package:flutter_test/flutter_test.dart';
import 'package:uz_app/account/locks.dart';
import 'package:uz_app/account/purchase.dart';
import 'package:uz_app/data/models/dialogue.dart';
import 'package:uz_app/data/repositories/dialogue_repository.dart';
import 'package:uz_app/services/curriculum_config.dart';

void main() {
  const paid = Dialogue(id: 1, topic: '', title: 'a', twist: '', lines: []);
  bool locked() => Locks.episode(DialogueRepository.fresh, paid);
  tearDown(() => Purchase.owned.value = const {});

  test('잠금 경계 — 1단계 열림·2단계 잠김·이용권 있으면 열림(PAYWALL_SPEC §5)', () {
    final p = CurriculumConfig.parseAll('{"rev":2,"stages":[{"n":1,"dialogueIds":["a"],"free":true},{"n":2,"dialogueIds":["b"],"free":false},{"n":3,"dialogueIds":["c"]}]}')!;
    final st = p.$2;
    expect(Locks.stage(st[0].free), isFalse);
    expect(Locks.stage(st[1].free), isTrue);
    expect(Locks.stage(st[2].free), isTrue); // 값 없으면 1단계만 무료
    expect(locked(), isTrue);

    Purchase.owned.value = {'lang_uz_life': 0};
    expect(Locks.stage(st[1].free), isFalse);
    expect(locked(), isFalse);

    Purchase.owned.value = {'all_1y': DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch};
    expect(locked(), isFalse); // 종합 이용권도 유효
    Purchase.owned.value = {'lang_uz_1m': DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch};
    expect(locked(), isTrue); // 기한 지난 구독은 잠김
  });
}
