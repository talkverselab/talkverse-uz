import '../data/models/dialogue.dart';
import '../data/repositories/dialogue_repository.dart';
import 'entitlement.dart';

/// 이용권 잠금(PAYWALL_SPEC §2, 2026-11-23 · 회화는 2026-12-02 사용자 「L0 L1(반)은 무료, L2 L3 L4(여행)는 제일 재밌는 걸로 5개씩만」).
/// 무료 = 회화 편 파일에 `free` 가 붙은 편(L1 절반 + 필수 회화 전부). 유료 = 그 밖의 회화 편.
/// 잠긴 곳은 숨기지 않고 자물쇠 → 결제 화면.
class Locks {
  static bool get premium => Entitlement.premium;

  /// 이 편이 잠겼는가 — 새 회화는 편 파일의 `free` 가 붙은 편만 열린다.
  static bool episode(DialogueRepository r, Dialogue d) => !premium && !d.free;

  /// 커리큘럼 단계가 잠겼는가.
  static bool stage(bool free) => !premium && !free;
}
