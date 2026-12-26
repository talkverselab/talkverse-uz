import 'package:flutter_test/flutter_test.dart';
import 'package:uz_app/services/art_service.dart';

/// 회화 그림이 대사보다 앞서가지 않는다 — 대사 줄을 컷 수로 고르게 나눈다(12-26).
void main() {
  Map<int, String> cuts(Iterable<int> ns) => {for (final n in ns) n: '$n'};
  String seq(int total, Map<int, String> c) => [for (var i = 1; i <= total; i++) ArtService.pickCut(c, i, total)].join();

  test('줄 수와 컷 수대로 고르게 나눈다', () {
    final four = cuts([1, 2, 3, 4]);
    expect(seq(8, four), '11223344');
    expect(seq(10, four), '1112233344');
    expect(seq(12, four), '111222333444');
    expect(seq(14, four), '11112223333444');
    expect(seq(10, cuts([1, 2, 3, 4, 5])), '1122334455'); // 컷이 줄 수의 반이면 옛 방식과 같다
  });

  test('빠진 컷은 가장 가까운 컷, 컷이 없으면 null', () {
    expect(seq(8, cuts([4, 1, 3])), '11113344');
    expect(ArtService.pickCut(const {}, 1, 8), isNull);
  });
}
